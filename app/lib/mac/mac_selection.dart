import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core_models/models.dart';
import '../db/database.dart';
import '../library/archive_service.dart' show isZipName;
import '../ui/tokens.dart';
import 'mac_commands.dart';
import 'mac_drag.dart';

/// What the listed items are, which decides the commands they offer.
enum MacFileKind { files, archive, trash }

typedef MacFile = ({String id, String name, bool folder, bool zip});

MacFile macFileOf(NodeRow row) => (
      id: row.id,
      name: row.name,
      folder: row.kind == NodeKind.folder.index,
      zip: isZipName(row.name),
    );

/// Mac selection for one list of files and folders: click, Command-click,
/// Shift-click, arrow keys, and a drag box. There is no selection mode.
///
/// Android keeps its own selection mode, so screens create this only on macOS.
class MacFileSelection extends ChangeNotifier {
  MacFileSelection({
    required this.onOpen,
    this.kind = MacFileKind.files,
    this.loadAll,
    this.onChanged,
    this.onRestore,
    this.onPurge,
  });

  static const _doubleClick = Duration(milliseconds: 500);

  final ValueChanged<String> onOpen;
  final MacFileKind kind;

  /// Every item here in display order, including ones not loaded yet.
  final Future<List<MacFile>> Function()? loadAll;

  /// Called after a command changed files, for lists that do not watch them.
  final VoidCallback? onChanged;
  final ValueChanged<Set<String>>? onRestore;
  final ValueChanged<Set<String>>? onPurge;

  List<MacFile> _files = const [];
  var _complete = true;
  final Map<String, MacFile> _selected = {};
  final Map<String, BuildContext> _tiles = {};
  String? _anchor;
  String? _cursor;
  Rect? _cursorRect;
  var _request = 0;
  var _disposed = false;

  String? _pressed;
  var _pressPlain = false;
  var _collapseOnTap = false;
  Offset? _pressPosition;
  String? _lastTap;
  Timer? _doubleClickTimer;

  Set<String> get selected => _selected.keys.toSet();

  /// The selection in the order of the list.
  List<MacFile> get selectedFiles {
    final shown = {for (final file in _files) file.id};
    return [
      for (final file in _files)
        if (_selected[file.id] case final selected?) selected,
      for (final file in _selected.values)
        if (!shown.contains(file.id)) file,
    ];
  }

  bool isFolder(String id) => _file(id)?.folder ?? false;

  // Renaming in place. Only names that are on screen can be edited there.

  final Map<String, State> _names = {};
  VoidCallback? _focusList;
  String? _editing;

  /// The item whose name is a text field now.
  String? get editing => _editing;

  void addName(String id, State name) => _names[id] = name;

  void removeName(String id, State name) {
    if (_names[id] == name) _names.remove(id);
  }

  /// Returns false when [id]'s name is not on screen.
  bool startRename(String id) {
    final name = _names[id];
    if (name == null || !name.mounted) return false;
    _editing = id;
    _changed();
    unawaited(
      Scrollable.ensureVisible(
        name.context,
        alignmentPolicy: ScrollPositionAlignmentPolicy.explicit,
        alignment: 0.5,
      ),
    );
    return true;
  }

  void endRename({required bool focusList}) {
    _editing = null;
    if (focusList) _focusList?.call();
    _changed();
  }

  int get count => _selected.length;
  bool get isEmpty => _selected.isEmpty;
  bool get hasFiles => _files.isNotEmpty;
  bool contains(String id) => _selected.containsKey(id);
  bool get hasSelectedFile => _selected.values.any((file) => !file.folder);

  /// The selected item, or null for none or several.
  MacFile? get single => count == 1 ? _selected.values.single : null;

  /// Sets the items on screen. [complete] means none are left to load, so a
  /// selected item that is missing no longer exists here.
  void update(Iterable<MacFile> files, {bool complete = true}) {
    _files = files.toList(growable: false);
    _complete = complete;
    if (!complete || _selected.isEmpty) return;
    final ids = {for (final file in _files) file.id};
    if (_selected.keys.every(ids.contains)) return;
    _selected.removeWhere((id, _) => !ids.contains(id));
    // This runs while the screen builds.
    scheduleMicrotask(_changed);
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  void _replace(Iterable<MacFile> files) {
    _request++;
    final next = {for (final file in files) file.id: file};
    if (mapEquals(next, _selected)) return;
    _selected
      ..clear()
      ..addAll(next);
    _changed();
  }

  MacFile? _file(String id) {
    for (final file in _files) {
      if (file.id == id) return file;
    }
    return _selected[id];
  }

  void clear() {
    _anchor = _cursor = null;
    _replace(const []);
  }

  void selectOnly(String id) {
    final file = _file(id);
    if (file == null) return;
    _anchor = _cursor = id;
    _replace([file]);
  }

  void _toggle(String id) {
    final file = _file(id);
    if (file == null) return;
    _request++;
    _anchor = _cursor = id;
    if (_selected.remove(id) == null) _selected[id] = file;
    _changed();
  }

  Future<void> selectAll() async {
    if (_complete || loadAll == null) return _replace(_files);
    final request = ++_request;
    final files = await loadAll!();
    if (_disposed || request != _request) return;
    _replace(files);
  }

  /// Selects from the last clicked item to [id].
  Future<void> _extendTo(String id, {bool add = false}) async {
    final anchor = _anchor ?? _files.firstOrNull?.id;
    if (anchor == null) return;
    _anchor = anchor;
    _cursor = id;
    final before = add ? _selected.values.toList() : const <MacFile>[];
    var range = _range(_files, anchor, id);
    if (range == null && loadAll != null) {
      // Long lists drop rows far from the screen, where the range may start.
      final request = ++_request;
      final files = await loadAll!();
      if (_disposed || request != _request) return;
      range = _range(files, anchor, id);
    }
    if (range == null) return selectOnly(id);
    _replace([...before, ...range]);
  }

  static List<MacFile>? _range(List<MacFile> files, String from, String to) {
    final a = files.indexWhere((file) => file.id == from);
    final b = files.indexWhere((file) => file.id == to);
    if (a < 0 || b < 0) return null;
    return files.sublist(math.min(a, b), math.max(a, b) + 1);
  }

  /// The mouse went down on [id]. Selecting now, not on release, is what Mac
  /// lists do.
  void _press(String id, PointerDownEvent event, MacCommandCenter commands) {
    final keys = HardwareKeyboard.instance;
    _pressed = id;
    if (_editing == id) {
      // The text field handles it.
      _pressPlain = false;
      return;
    }
    _pressPosition = event.position;
    _collapseOnTap = false;
    _pressPlain = false;
    if (event.buttons == kSecondaryButton || keys.isControlPressed) {
      if (!contains(id)) selectOnly(id);
      _showMenu(commands);
    } else if (event.buttons != kPrimaryButton) {
      return;
    } else if (keys.isShiftPressed) {
      unawaited(_extendTo(id, add: keys.isMetaPressed));
    } else if (keys.isMetaPressed) {
      _toggle(id);
    } else {
      _pressPlain = true;
      if (contains(id) && count > 1) {
        // A drag may follow, so the others stay selected until release.
        _collapseOnTap = true;
      } else {
        selectOnly(id);
      }
    }
  }

  /// [id] was clicked. A second click opens it.
  void tap(String id) {
    if (_pressed != id) {
      // Pressed by VoiceOver, which has no double-click.
      if (count == 1 && contains(id)) {
        onOpen(id);
      } else {
        selectOnly(id);
      }
      return;
    }
    _pressed = null;
    final second = _pressPlain && _lastTap == id;
    _doubleClickTimer?.cancel();
    _lastTap = null;
    if (!_pressPlain) return;
    if (_collapseOnTap) selectOnly(id);
    if (second) return onOpen(id);
    _lastTap = id;
    _doubleClickTimer = Timer(_doubleClick, () => _lastTap = null);
  }

  /// Opens the right-click menu for [id] from its row button.
  void openMenu(BuildContext context, String id) {
    if (!contains(id)) selectOnly(id);
    if (_pressed != id) {
      final box = _tiles[id]?.findRenderObject() as RenderBox?;
      _pressPosition = box?.localToGlobal(box.size.center(Offset.zero));
    }
    _pressed = null;
    _showMenu(
      ProviderScope.containerOf(context, listen: false)
          .read(macCommandsProvider),
    );
  }

  void _showMenu(MacCommandCenter commands) {
    final position = _pressPosition;
    if (position == null) return;
    commands.showContextMenu?.call(position, onFile: true);
  }

  // Positions are measured in the scrolled content, so they stay valid while
  // the list scrolls.

  ScrollableState? get _scrollable {
    for (final tile in _tiles.values) {
      if (tile.mounted) return Scrollable.maybeOf(tile);
    }
    return null;
  }

  Map<String, Rect> _rects(ScrollableState scrollable) {
    final viewport = scrollable.context.findRenderObject();
    if (viewport is! RenderBox || !viewport.hasSize) return const {};
    final scrolled = Offset(0, scrollable.position.pixels);
    final rects = <String, Rect>{};
    for (final MapEntry(key: id, value: tile) in _tiles.entries) {
      final box = tile.mounted ? tile.findRenderObject() : null;
      if (box is! RenderBox || !box.hasSize || !box.attached) continue;
      rects[id] =
          (box.localToGlobal(Offset.zero, ancestor: viewport) + scrolled) &
              box.size;
    }
    return rects;
  }

  /// Moves the selection with an arrow key. Returns false when it does nothing,
  /// such as Left in a list.
  bool _moveCursor(
    TraversalDirection direction, {
    required bool extend,
    required double topInset,
  }) {
    if (_files.isEmpty) return false;
    final scrollable = _scrollable;
    if (scrollable == null) return false;
    final rects = _rects(scrollable);
    final down = direction == TraversalDirection.down ||
        direction == TraversalDirection.right;
    final index = _files.indexWhere((file) => file.id == _cursor);
    String target;
    if (index < 0 || _selected.isEmpty) {
      target = down ? _files.first.id : _files.last.id;
    } else {
      final step = index + (down ? 1 : -1);
      final beside = step < 0 || step >= _files.length ? null : _files[step].id;
      final from = rects[_cursor];
      if (direction == TraversalDirection.left ||
          direction == TraversalDirection.right) {
        final tops = {for (final rect in rects.values) rect.top.round()};
        if (tops.length == rects.length && rects.length > 1) return false;
        target = beside ?? _files[index].id;
      } else {
        target = (from == null ? null : _nextRow(rects, from, down: down)) ??
            beside ??
            _files[index].id;
      }
    }
    if (extend && index >= 0) {
      unawaited(_extendTo(target));
    } else {
      selectOnly(target);
    }
    final rect = rects[target];
    if (rect != null) {
      _reveal(scrollable, rect, topInset);
    } else {
      final last = _cursorRect;
      if (last != null) _reveal(scrollable, last, topInset);
      // The row is built after that scroll.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_disposed || _cursor != target || !scrollable.mounted) return;
        final rect = _rects(scrollable)[target];
        if (rect != null) _reveal(scrollable, rect, topInset);
      });
    }
    return true;
  }

  /// The closest item in the row of tiles below or above [from].
  static String? _nextRow(
    Map<String, Rect> rects,
    Rect from, {
    required bool down,
  }) {
    String? best;
    Rect? bestRect;
    for (final MapEntry(key: id, value: rect) in rects.entries) {
      if (down ? rect.top < from.bottom - 1 : rect.bottom > from.top + 1) {
        continue;
      }
      if (bestRect != null) {
        final rows = down ? rect.top - bestRect.top : bestRect.top - rect.top;
        if (rows > 1) continue;
        if (rows.abs() <= 1 &&
            (rect.center.dx - from.center.dx).abs() >=
                (bestRect.center.dx - from.center.dx).abs()) {
          continue;
        }
      }
      best = id;
      bestRect = rect;
    }
    return best;
  }

  void _reveal(ScrollableState scrollable, Rect rect, double topInset) {
    _cursorRect = rect;
    final position = scrollable.position;
    var pixels = position.pixels;
    if (rect.bottom > pixels + position.viewportDimension) {
      pixels = rect.bottom - position.viewportDimension + 8;
    }
    if (rect.top - topInset < pixels) pixels = rect.top - topInset;
    pixels = pixels.clamp(position.minScrollExtent, position.maxScrollExtent);
    if (pixels != position.pixels) position.jumpTo(pixels);
  }

  @override
  void dispose() {
    _disposed = true;
    _doubleClickTimer?.cancel();
    super.dispose();
  }
}

/// One item in a [MacFileArea]. [builder] gets whether it is selected.
class MacFileTile extends ConsumerStatefulWidget {
  const MacFileTile({
    super.key,
    required this.files,
    required this.id,
    required this.builder,
  });

  final MacFileSelection files;
  final String id;
  final Widget Function(bool selected) builder;

  @override
  ConsumerState<MacFileTile> createState() => _MacFileTileState();
}

class _MacFileTileState extends ConsumerState<MacFileTile> {
  @override
  void initState() {
    super.initState();
    widget.files._tiles[widget.id] = context;
  }

  @override
  void didUpdateWidget(MacFileTile old) {
    super.didUpdateWidget(old);
    if (old.id == widget.id && old.files == widget.files) return;
    _leave(old);
    widget.files._tiles[widget.id] = context;
  }

  void _leave(MacFileTile tile) {
    if (tile.files._tiles[tile.id] == context) {
      tile.files._tiles.remove(tile.id);
    }
  }

  @override
  void dispose() {
    _leave(widget);
    super.dispose();
  }

  /// Files can be dragged, and dropped on folders. Items in Trash and Archive
  /// have their own ways out.
  Widget _draggable(Widget child) {
    final files = widget.files;
    if (files.kind != MacFileKind.files) return child;
    final draggable = MacFileDraggable(
      data: MacFileDrag(files),
      // Dragging in the name's text field selects text.
      enabled: files.editing != widget.id,
      child: child,
    );
    if (!(files._file(widget.id)?.folder ?? false)) return draggable;
    return MacDropTarget(
      drop: MacDrop.folder(widget.id),
      onHover: () => files.onOpen(widget.id),
      radius: 12,
      child: draggable,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Listener(
      onPointerDown: (event) =>
          widget.files._press(widget.id, event, ref.read(macCommandsProvider)),
      child: ListenableBuilder(
        listenable: widget.files,
        // Arrow keys move between items, so Tab skips over them.
        builder: (context, _) => ExcludeFocus(
          excluding: widget.files.editing != widget.id,
          child: _draggable(
            widget.builder(widget.files.contains(widget.id)),
          ),
        ),
      ),
    );
  }
}

/// [child] as a [MacFileTile] on macOS, or unchanged on Android.
Widget macFileTile({
  required MacFileSelection? files,
  required String id,
  required bool selected,
  required Widget Function(bool selected) builder,
}) =>
    files == null
        ? builder(selected)
        : MacFileTile(
            key: ValueKey('mac-file-$id'),
            files: files,
            id: id,
            builder: builder,
          );

/// Wraps the scroll view that holds the [MacFileTile]s. Adds the keyboard, the
/// drag box, and the menu for empty space. Does nothing on Android.
class MacFileArea extends ConsumerStatefulWidget {
  const MacFileArea({
    super.key,
    required this.files,
    this.topInset = 0,
    required this.child,
  });

  final MacFileSelection? files;

  /// Height of headers pinned over the top of the list.
  final double topInset;
  final Widget child;

  @override
  ConsumerState<MacFileArea> createState() => _MacFileAreaState();
}

class _MacFileAreaState extends ConsumerState<MacFileArea> {
  final _focus = FocusNode(debugLabel: 'Mac files');
  final _box = ValueNotifier<Rect?>(null);
  late final MacCommandCenter _commands;

  var _active = false;
  var _onTile = false;
  Offset _boxStart = Offset.zero;
  Offset _pointer = Offset.zero;
  Map<String, MacFile> _boxBase = const {};
  final Map<String, Rect> _seen = {};
  Timer? _autoScroll;

  @override
  void initState() {
    super.initState();
    _commands = ref.read(macCommandsProvider);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Places kept alive behind the current one have their tickers off.
    final active = TickerMode.of(context);
    if (active == _active) return;
    _active = active;
    final files = widget.files;
    if (files == null) return;
    scheduleMicrotask(() {
      if (!mounted || _active != active) return;
      if (active) {
        _commands.files.value = files;
        files._focusList = _focus.requestFocus;
        _takeFocus();
      } else if (_commands.files.value == files) {
        _commands.files.value = null;
      }
    });
  }

  @override
  void dispose() {
    final files = widget.files;
    final commands = _commands;
    if (files != null) {
      scheduleMicrotask(() {
        // The provider can be gone too, when the whole app closes.
        if (!commands.disposed && commands.files.value == files) {
          commands.files.value = null;
        }
      });
    }
    _autoScroll?.cancel();
    _focus.dispose();
    _box.dispose();
    super.dispose();
  }

  /// Lets the keyboard work as soon as a place opens, unless someone is typing.
  void _takeFocus() {
    if (!macIsTyping()) _focus.requestFocus();
  }

  void _onPointerDown(PointerDownEvent event) {
    final files = widget.files!;
    // Tiles are deeper in the tree, so they saw this event first.
    _onTile = files._tiles.values.any((tile) {
      final box = tile.mounted ? tile.findRenderObject() : null;
      return box is RenderBox &&
          box.hasSize &&
          (Offset.zero & box.size).contains(box.globalToLocal(event.position));
    });
    if (_onTile && files._pressed != null && files._pressed == files._editing) {
      return;
    }
    _focus.requestFocus();
    if (_onTile) return;
    final keys = HardwareKeyboard.instance;
    if (event.buttons == kSecondaryButton || keys.isControlPressed) {
      files.clear();
      _commands.showContextMenu?.call(event.position, onFile: false);
    } else if (!keys.isMetaPressed && !keys.isShiftPressed) {
      files.clear();
    }
  }

  void _startBox(DragStartDetails details) {
    final files = widget.files!;
    final scrollable = files._scrollable;
    if (scrollable == null) return;
    _seen.clear();
    _boxBase = Map.of(files._selected);
    _pointer = details.localPosition;
    _boxStart = _pointer + Offset(0, scrollable.position.pixels);
    _updateBox();
  }

  void _moveBox(DragUpdateDetails details) {
    if (_box.value == null) return;
    _pointer = details.localPosition;
    _updateBox();
    final outside = _pointer.dy < 0 || _pointer.dy > context.size!.height;
    if (!outside) {
      _autoScroll?.cancel();
      _autoScroll = null;
    } else {
      _autoScroll ??=
          Timer.periodic(const Duration(milliseconds: 16), (_) => _scrollBox());
    }
  }

  void _scrollBox() {
    final position = widget.files!._scrollable?.position;
    if (!mounted || position == null) return;
    final height = context.size!.height;
    final past = _pointer.dy < 0 ? _pointer.dy : _pointer.dy - height;
    final next = (position.pixels + past.clamp(-40, 40) / 2)
        .clamp(position.minScrollExtent, position.maxScrollExtent);
    if (next != position.pixels) position.jumpTo(next);
    _updateBox();
  }

  void _updateBox() {
    final files = widget.files!;
    final scrollable = files._scrollable;
    if (scrollable == null) return;
    // Rows leave the tree as they scroll away, so remember where they were.
    _seen.addAll(files._rects(scrollable));
    final end = _pointer + Offset(0, scrollable.position.pixels);
    final box = Rect.fromPoints(_boxStart, end);
    _box.value = box.shift(Offset(0, -scrollable.position.pixels));
    final inside = {
      for (final MapEntry(key: id, value: rect) in _seen.entries)
        if (rect.overlaps(box)) id,
    };
    files._replace([
      for (final file in _boxBase.values)
        if (!inside.contains(file.id)) file,
      for (final id in inside)
        if (!_boxBase.containsKey(id))
          if (files._file(id) case final file?) file,
    ]);
  }

  void _endBox() {
    _autoScroll?.cancel();
    _autoScroll = null;
    _box.value = null;
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || macIsTyping()) return KeyEventResult.ignored;
    final files = widget.files!;
    final keys = HardwareKeyboard.instance;
    if (!keys.isMetaPressed && !keys.isControlPressed && !keys.isAltPressed) {
      final direction = switch (event.logicalKey) {
        LogicalKeyboardKey.arrowUp => TraversalDirection.up,
        LogicalKeyboardKey.arrowDown => TraversalDirection.down,
        LogicalKeyboardKey.arrowLeft => TraversalDirection.left,
        LogicalKeyboardKey.arrowRight => TraversalDirection.right,
        _ => null,
      };
      if (direction != null) {
        final moved = files._moveCursor(
          direction,
          extend: keys.isShiftPressed,
          topInset: widget.topInset,
        );
        return moved ? KeyEventResult.handled : KeyEventResult.ignored;
      }
      if (event is KeyRepeatEvent) return KeyEventResult.ignored;
      if (event.logicalKey == LogicalKeyboardKey.enter ||
          event.logicalKey == LogicalKeyboardKey.numpadEnter) {
        return _run(MacCommand.rename);
      }
      if (event.logicalKey == LogicalKeyboardKey.escape && !files.isEmpty) {
        files.clear();
        return KeyEventResult.handled;
      }
    }
    if (event is KeyRepeatEvent) return KeyEventResult.ignored;
    for (final MapEntry(key: command, value: shortcut)
        in macShortcuts.entries) {
      if (shortcut.accepts(event, keys)) return _run(command);
    }
    return KeyEventResult.ignored;
  }

  KeyEventResult _run(MacCommand command) {
    if (!(_commands.isEnabled?.call(command) ?? false)) {
      return KeyEventResult.ignored;
    }
    _commands.run?.call(command);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    if (widget.files == null) return widget.child;
    return Focus(
      focusNode: _focus,
      onKeyEvent: _onKey,
      includeSemantics: false,
      child: RawGestureDetector(
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        gestures: {
          _BoxRecognizer: GestureRecognizerFactoryWithHandlers<_BoxRecognizer>(
            () => _BoxRecognizer(this),
            (recognizer) => recognizer
              ..dragStartBehavior = DragStartBehavior.down
              ..onStart = _startBox
              ..onUpdate = _moveBox
              ..onEnd = ((_) => _endBox())
              ..onCancel = _endBox,
          ),
        },
        // Deeper than the recognizer, so it knows what was pressed first.
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: _onPointerDown,
          child: Stack(
            fit: StackFit.expand,
            children: [
              widget.child,
              IgnorePointer(
                child: ValueListenableBuilder<Rect?>(
                  valueListenable: _box,
                  builder: (context, box, _) => box == null
                      ? const SizedBox.shrink()
                      : CustomPaint(
                          key: const ValueKey('mac-selection-box'),
                          painter: _BoxPainter(box, OrbitColors.accent),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Starts only on empty space, so clicks and drags on files are left alone.
class _BoxRecognizer extends PanGestureRecognizer {
  _BoxRecognizer(this.area)
      : super(supportedDevices: {PointerDeviceKind.mouse});

  final _MacFileAreaState area;

  @override
  bool isPointerAllowed(PointerEvent event) =>
      !area._onTile &&
      event.buttons == kPrimaryButton &&
      !HardwareKeyboard.instance.isControlPressed &&
      super.isPointerAllowed(event);
}

class _BoxPainter extends CustomPainter {
  const _BoxPainter(this.box, this.color);

  final Rect box;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..clipRect(Offset.zero & size)
      ..drawRect(box, Paint()..color = color.withOpacity(0.14))
      ..drawRect(
        box,
        Paint()
          ..color = color.withOpacity(0.7)
          ..style = PaintingStyle.stroke,
      );
  }

  @override
  bool shouldRepaint(_BoxPainter old) => old.box != box || old.color != color;
}

/// Whether a text field has the keyboard.
bool macIsTyping() {
  final context = FocusManager.instance.primaryFocus?.context;
  return context != null &&
      (context.widget is EditableText ||
          context.findAncestorWidgetOfExactType<EditableText>() != null);
}
