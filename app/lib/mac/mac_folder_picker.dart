import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database.dart';
import '../l10n/l10n.dart';
import '../library/library_file_actions.dart';
import '../library/move_copy_picker.dart';
import '../library/undo_history.dart';
import '../main.dart';
import '../ui/motion.dart';
import '../ui/orbit_feedback.dart';
import '../ui/orbit_icons.dart';
import '../ui/tokens.dart';
import 'mac_clashes.dart';

/// Asks where to move or copy [rows], then does it. Returns null on cancel.
Future<MoveCopyOutcome?> showMacFolderPicker(
  BuildContext context, {
  required List<NodeRow> rows,
  required bool moving,
}) =>
    showDialog<MoveCopyOutcome>(
      context: context,
      builder: (_) => _FolderPicker(rows: rows, moving: moving),
    );

/// Asks where to put [rows] from Trash and returns the folder, whose id is null
/// for the top of the vault. Returns null on cancel.
Future<({String? id})?> pickMacRestoreFolder(
  BuildContext context,
  List<NodeRow> rows,
) =>
    showDialog<({String? id})>(
      context: context,
      builder: (_) => _FolderPicker(rows: rows, moving: true, restoring: true),
    );

typedef _Line = ({
  String? id,
  String name,
  int depth,
  bool hasChildren,
  String? location,
});

class _FolderPicker extends ConsumerStatefulWidget {
  const _FolderPicker({
    required this.rows,
    required this.moving,
    this.restoring = false,
  });

  final List<NodeRow> rows;
  final bool moving;

  /// Only returns the chosen folder.
  final bool restoring;

  @override
  ConsumerState<_FolderPicker> createState() => _FolderPickerState();
}

class _FolderPickerState extends ConsumerState<_FolderPicker> {
  final _filter = TextEditingController();
  final _filterFocus = FocusNode();
  final _scroll = ScrollController();
  final _open = <String>{};
  StreamSubscription<List<NodeRow>>? _foldersSub;
  StreamSubscription<Set<String>>? _hiddenSub;

  List<NodeRow>? _folders;
  Set<String>? _hidden;
  var _failed = false;
  var _placed = false;
  var _busy = false;
  var _lineHeight = 28.0;

  /// Folders by parent. Skips archived folders and, when moving, the moved
  /// folders themselves, so everything inside those is left out too.
  Map<String?, List<NodeRow>> _children = const {};
  Map<String, NodeRow> _byId = const {};

  /// The chosen folder, or null for the top of the vault.
  String? _target;

  late final Set<String?> _from = {
    for (final row in widget.rows) row.parentId,
  };

  /// Moving to where everything already is would do nothing.
  bool get _canConfirm =>
      !_busy &&
      _folders != null &&
      !(widget.moving &&
          !widget.restoring &&
          _from.length == 1 &&
          _from.single == _target) &&
      _lines.any((line) => line.id == _target);

  @override
  void initState() {
    super.initState();
    final db = ref.read(databaseProvider);
    void onError(Object _) {
      if (mounted) setState(() => _failed = true);
    }

    _foldersSub = db.watchFolders().listen(
      (rows) {
        _folders = rows;
        _rebuildTree();
      },
      onError: onError,
    );
    _hiddenSub = db.watchHiddenIds().listen(
      (ids) {
        _hidden = ids;
        _rebuildTree();
      },
      onError: onError,
    );
    _filter.addListener(_onFilter);
  }

  @override
  void dispose() {
    unawaited(_foldersSub?.cancel());
    unawaited(_hiddenSub?.cancel());
    _filter.dispose();
    _filterFocus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _rebuildTree() {
    final folders = _folders;
    final hidden = _hidden;
    if (!mounted || folders == null || hidden == null) return;
    final moved = {
      if (widget.moving)
        for (final row in widget.rows) row.id,
    };
    final children = <String?, List<NodeRow>>{};
    for (final row in folders) {
      if (hidden.contains(row.id) || moved.contains(row.id)) continue;
      (children[row.parentId] ??= []).add(row);
    }
    for (final rows in children.values) {
      rows.sort(
        (a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()),
      );
    }
    setState(() {
      _children = children;
      _byId = {for (final row in folders) row.id: row};
      if (_placed) return;
      _placed = true;
      // Start where the items are.
      if (_from.length == 1 && !widget.restoring) _show(_from.single);
    });
  }

  /// Chooses [id], opens the folders above it, and scrolls to it.
  void _show(String? id) {
    _target = id;
    final seen = <String>{};
    for (var parent = _byId[id]?.parentId;
        parent != null && seen.add(parent);) {
      _open.add(parent);
      parent = _byId[parent]?.parentId;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    if (!mounted || !_scroll.hasClients) return;
    final index = _lines.indexWhere((line) => line.id == _target);
    if (index < 0) return;
    final top = index * _lineHeight;
    final position = _scroll.position;
    final pixels = position.pixels.clamp(
      top + _lineHeight - position.viewportDimension,
      top,
    );
    _scroll.jumpTo(
      pixels.clamp(position.minScrollExtent, position.maxScrollExtent),
    );
  }

  void _onFilter() {
    setState(() {
      final lines = _lines;
      if (_query.isNotEmpty && !lines.any((line) => line.id == _target)) {
        if (lines.isNotEmpty) _target = lines.first.id;
      }
      _show(_target);
    });
  }

  String get _query => _filter.text.trim().toLowerCase();

  /// The open part of the tree, or matching folders with their location.
  List<_Line> get _lines {
    final l10n = context.l10n;
    final query = _query;
    final lines = <_Line>[
      if (query.isEmpty)
        (
          id: null,
          name: l10n.tabLibrary,
          depth: 0,
          hasChildren: false,
          location: null,
        ),
    ];
    final seen = <String>{};
    void visit(String? parent, int depth, String location) {
      for (final row in _children[parent] ?? const <NodeRow>[]) {
        if (!seen.add(row.id)) continue;
        if (query.isEmpty) {
          lines.add(
            (
              id: row.id,
              name: row.name,
              depth: depth,
              hasChildren: _children.containsKey(row.id),
              location: null,
            ),
          );
          if (_open.contains(row.id)) visit(row.id, depth + 1, '');
        } else {
          if (row.name.toLowerCase().contains(query)) {
            lines.add(
              (
                id: row.id,
                name: row.name,
                depth: 0,
                hasChildren: false,
                location: location,
              ),
            );
          }
          visit(row.id, 0, '$location / ${row.name}');
        }
      }
    }

    visit(null, 1, l10n.tabLibrary);
    return lines;
  }

  void _choose(String? id) {
    if (_busy) return;
    setState(() => _target = id);
    _filterFocus.requestFocus();
  }

  void _toggle(String id) {
    setState(() {
      if (!_open.remove(id)) {
        _open.add(id);
        return;
      }
      // The choice must stay visible.
      final seen = <String>{};
      for (var parent = _byId[_target]?.parentId;
          parent != null && seen.add(parent);) {
        if (parent == id) {
          _target = id;
          break;
        }
        parent = _byId[parent]?.parentId;
      }
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent || _busy) return KeyEventResult.ignored;
    final keys = HardwareKeyboard.instance;
    if (keys.isMetaPressed || keys.isAltPressed || keys.isControlPressed) {
      return KeyEventResult.ignored;
    }
    final lines = _lines;
    final index = lines.indexWhere((line) => line.id == _target);
    final line = index < 0 ? null : lines[index];
    final id = line?.id;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown || LogicalKeyboardKey.arrowUp:
        if (lines.isEmpty) return KeyEventResult.handled;
        final step = event.logicalKey == LogicalKeyboardKey.arrowDown ? 1 : -1;
        final next = (index + step).clamp(0, lines.length - 1);
        setState(() => _target = lines[next].id);
        _reveal();
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowRight
          when _filter.text.isEmpty && id != null:
        if (line!.hasChildren && !_open.contains(id)) _toggle(id);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowLeft when _filter.text.isEmpty:
        if (id != null && _open.contains(id)) {
          _toggle(id);
        } else if (id != null) {
          setState(() => _show(_byId[id]?.parentId));
        }
        return KeyEventResult.handled;
      case LogicalKeyboardKey.enter || LogicalKeyboardKey.numpadEnter
          when _filterFocus.hasFocus && event is KeyDownEvent:
        unawaited(_confirm());
        return KeyEventResult.handled;
      default:
        return KeyEventResult.ignored;
    }
  }

  Future<void> _newFolder() async {
    final parent = _target;
    String? created;
    await showNewFolderDialog(
      context: context,
      onCreate: (name) async {
        created = await createFolderWithUndo(ref, parent, name);
      },
    );
    final id = created;
    if (!mounted || id == null) return;
    // The folder list may not have caught up yet.
    final row = await ref.read(databaseProvider).nodeById(id);
    if (!mounted || row == null) return;
    _filter.clear();
    _byId = {..._byId, id: row};
    setState(() => _show(id));
    _filterFocus.requestFocus();
  }

  Future<void> _confirm() async {
    if (!_canConfirm) return;
    if (widget.restoring) return Navigator.of(context).pop((id: _target));
    final l10n = context.l10n;
    setState(() => _busy = true);
    final outcome = await macMoveOrCopy(
      context,
      ref,
      nodeIds: [for (final row in widget.rows) row.id],
      moving: widget.moving,
      destinationId: _target,
      destinationName: _byId[_target]?.name ?? l10n.tabLibrary,
    );
    if (!mounted) return;
    // Cancelled at a question about names, so another folder can be chosen.
    if (outcome == null) return setState(() => _busy = false);
    Navigator.of(context).pop(outcome);
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme;
    final lines = _lines;
    _lineHeight = MediaQuery.textScalerOf(context).scale(28);
    return PopScope(
      canPop: !_busy,
      child: Dialog(
        backgroundColor: OrbitColors.settingsCard,
        surfaceTintColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(OrbitSpacing.six),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: OrbitColors.settingsCardBorder),
        ),
        child: ConstrainedBox(
          key: const ValueKey('mac-folder-picker'),
          constraints: const BoxConstraints(maxWidth: 440, maxHeight: 480),
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: Padding(
              padding: const EdgeInsets.all(OrbitSpacing.four),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      widget.restoring
                          ? l10n.trashRestoreTo
                          : widget.moving
                              ? l10n.pickerMoveToTitle
                              : l10n.pickerCopyToTitle,
                      style: text.titleMedium?.copyWith(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: OrbitColors.textPrimary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    widget.rows.length == 1
                        ? widget.rows.single.name
                        : l10n.itemsCount(widget.rows.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall
                        ?.copyWith(color: OrbitColors.textSecondary),
                  ),
                  const SizedBox(height: OrbitSpacing.three),
                  TextField(
                    key: const ValueKey('mac-picker-filter'),
                    controller: _filter,
                    focusNode: _filterFocus,
                    autofocus: true,
                    // Clicking a folder must not take the keyboard away.
                    onTapOutside: (_) {},
                    enabled: !_busy,
                    style: text.bodyMedium?.copyWith(fontSize: 13),
                    decoration: InputDecoration(
                      isDense: true,
                      hintText: l10n.macFilterFolders,
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 8,
                      ),
                    ),
                  ),
                  const SizedBox(height: OrbitSpacing.two),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: OrbitColors.settingsBackground,
                        borderRadius: BorderRadius.circular(8),
                        border:
                            Border.all(color: OrbitColors.settingsCardBorder),
                      ),
                      child: _list(l10n, lines, text),
                    ),
                  ),
                  const SizedBox(height: OrbitSpacing.three),
                  OverflowBar(
                    alignment: MainAxisAlignment.end,
                    overflowAlignment: OverflowBarAlignment.end,
                    spacing: OrbitSpacing.two,
                    overflowSpacing: OrbitSpacing.one,
                    children: [
                      TextButton(
                        key: const ValueKey('mac-picker-new-folder'),
                        style: _buttonStyle,
                        onPressed:
                            _busy || _folders == null ? null : _newFolder,
                        child: Text('${l10n.libraryNewFolder}…'),
                      ),
                      TextButton(
                        key: const ValueKey('mac-picker-cancel'),
                        style: _buttonStyle,
                        onPressed:
                            _busy ? null : () => Navigator.of(context).pop(),
                        child: Text(l10n.actionCancel),
                      ),
                      FilledButton(
                        key: const ValueKey('mac-picker-confirm'),
                        style: _buttonStyle,
                        onPressed: _canConfirm ? _confirm : null,
                        child: _busy
                            ? const SizedBox.square(
                                dimension: 16,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : Text(
                                widget.restoring
                                    ? l10n.actionRestore
                                    : widget.moving
                                        ? l10n.actionMove
                                        : l10n.actionCopy,
                              ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  static final _buttonStyle = ButtonStyle(
    minimumSize: const WidgetStatePropertyAll(Size(72, 32)),
    padding: const WidgetStatePropertyAll(
      EdgeInsets.symmetric(horizontal: 14),
    ),
    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
    shape: WidgetStatePropertyAll(
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
    ),
  );

  Widget _list(AppLocalizations l10n, List<_Line> lines, TextTheme text) {
    if (!_failed && (_folders == null || _hidden == null)) {
      return const Center(child: OrbitLoadingBlock());
    }
    if (_failed || lines.isEmpty) {
      return Center(
        child: Text(
          _failed ? l10n.pickerLoadFailed : l10n.searchNoMatchesTitle,
          textAlign: TextAlign.center,
          style: text.bodyMedium?.copyWith(color: OrbitColors.textSecondary),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Scrollbar(
        controller: _scroll,
        child: ListView.builder(
          controller: _scroll,
          itemExtent: _lineHeight,
          itemCount: lines.length,
          itemBuilder: (context, index) => _line(lines[index], text),
        ),
      ),
    );
  }

  Widget _line(_Line line, TextTheme text) {
    final id = line.id;
    final chosen = id == _target;
    final open = id != null && _open.contains(id);
    // The filter field keeps the keyboard, and arrow keys work from there.
    return ExcludeFocus(
      child: Semantics(
        selected: chosen,
        expanded: line.hasChildren ? open : null,
        child: Material(
          color: chosen ? OrbitColors.accentSoft : Colors.transparent,
          child: InkWell(
            key: ValueKey('mac-picker-${id ?? 'top'}'),
            onTap: () => _choose(id),
            child: Row(
              children: [
                SizedBox(width: 4 + line.depth * 16),
                SizedBox(
                  width: 22,
                  child: line.hasChildren
                      ? InkResponse(
                          key: ValueKey('mac-picker-toggle-$id'),
                          radius: 11,
                          onTap: () => _toggle(id!),
                          child: AnimatedRotation(
                            turns: open ? 0.25 : 0,
                            duration: OrbitMotion.duration(
                              context,
                              OrbitMotion.fast,
                            ),
                            child: OrbitIcon(
                              OrbitGlyph.chevronRight,
                              size: 13,
                              color: OrbitColors.textSecondary,
                            ),
                          ),
                        )
                      : null,
                ),
                OrbitIcon(
                  OrbitGlyph.folder,
                  size: 16,
                  color: chosen ? OrbitColors.accent : OrbitColors.textPrimary,
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    line.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodyMedium?.copyWith(
                      fontSize: 13,
                      color: OrbitColors.textPrimary,
                    ),
                  ),
                ),
                if (line.location case final location?) ...[
                  const SizedBox(width: 10),
                  Flexible(
                    child: Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                        color: OrbitColors.textSecondary,
                      ),
                    ),
                  ),
                ],
                const SizedBox(width: 8),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
