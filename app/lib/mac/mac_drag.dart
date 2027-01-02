import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../ui/orbit_icons.dart';
import '../ui/tokens.dart';
import 'mac_commands.dart';
import 'mac_selection.dart';

/// The selected items while they are dragged.
class MacFileDrag {
  MacFileDrag(this._files);

  final MacFileSelection _files;

  /// Kept from the start of the drag, because opening a folder on the way
  /// clears the selection.
  late final List<MacFile> items = _files.selectedFiles;

  /// Escape was pressed, so letting go does nothing.
  final cancelled = ValueNotifier(false);
}

/// Where files can be dropped: a folder, the vault's top level, or Trash.
@immutable
class MacDrop {
  const MacDrop.folder(this.folderId) : trash = false;
  const MacDrop.trash()
      : folderId = null,
        trash = true;

  final String? folderId;
  final bool trash;
}

/// Lets the mouse drag [data] from [child].
class MacFileDraggable extends Draggable<MacFileDrag> {
  MacFileDraggable({
    super.key,
    required MacFileDrag data,
    bool enabled = true,
    required super.child,
  }) : super(
          maxSimultaneousDrags: enabled ? null : 0,
          data: data,
          rootOverlay: true,
          dragAnchorStrategy: pointerDragAnchorStrategy,
          feedback: _DragLabel(data),
        );

  @override
  MultiDragGestureRecognizer createRecognizer(
    GestureMultiDragStartCallback onStart,
  ) =>
      _FileDragRecognizer()..onStart = onStart;
}

/// Starts after a clear movement. Flutter's own starts after one pixel with a
/// mouse, which would turn slightly shaky double-clicks into drags.
class _FileDragRecognizer extends MultiDragGestureRecognizer {
  _FileDragRecognizer()
      : super(debugOwner: null, supportedDevices: {PointerDeviceKind.mouse});

  @override
  bool isPointerAllowed(PointerDownEvent event) =>
      !HardwareKeyboard.instance.isControlPressed &&
      super.isPointerAllowed(event);

  @override
  MultiDragPointerState createNewPointerState(PointerDownEvent event) =>
      _FileDragState(event.position, event.kind, gestureSettings);

  @override
  String get debugDescription => 'file drag';
}

class _FileDragState extends MultiDragPointerState {
  _FileDragState(super.initialPosition, super.kind, super.gestureSettings);

  @override
  void checkForResolutionAfterMove() {
    if (pendingDelta!.distance > 5) resolve(GestureDisposition.accepted);
  }

  @override
  void accepted(GestureMultiDragStartCallback starter) =>
      starter(initialPosition);
}

/// What is being dragged, beside the pointer. Shows a plus sign while Option
/// is held, because letting go then copies.
class _DragLabel extends StatefulWidget {
  const _DragLabel(this.drag);

  final MacFileDrag drag;

  @override
  State<_DragLabel> createState() => _DragLabelState();
}

class _DragLabelState extends State<_DragLabel> {
  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event.logicalKey == LogicalKeyboardKey.escape) {
      widget.drag.cancelled.value = true;
    }
    setState(() {});
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final drag = widget.drag;
    if (drag.cancelled.value) return const SizedBox.shrink();
    final items = drag.items;
    return Transform.translate(
      offset: const Offset(12, 8),
      child: Material(
        key: const ValueKey('mac-drag-label'),
        color: OrbitColors.surfaceRaised,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(OrbitRadii.small),
          side: BorderSide(color: OrbitColors.accent),
        ),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 240),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (HardwareKeyboard.instance.isAltPressed) ...[
                  OrbitIcon(
                    OrbitGlyph.add,
                    key: const ValueKey('mac-drag-copy'),
                    size: 14,
                    color: OrbitColors.accent,
                  ),
                  const SizedBox(width: 6),
                ],
                Flexible(
                  child: Text(
                    items.length == 1
                        ? items.single.name
                        : context.l10n.itemsCount(items.length),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          fontSize: 13,
                          color: OrbitColors.textPrimary,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Accepts dragged files on macOS. Does nothing on Android, where nothing
/// starts a [MacFileDrag].
class MacDropTarget extends ConsumerStatefulWidget {
  const MacDropTarget({
    super.key,
    required this.drop,
    this.onHover,
    this.enabled = true,
    this.finderEnabled,
    this.highlight = true,
    this.radius = 8,
    required this.child,
  });

  final MacDrop drop;

  /// Opens this place after the pointer rested on it.
  final VoidCallback? onHover;
  final bool enabled;

  /// Whether files from Finder can be dropped here. [enabled] unless set.
  final bool? finderEnabled;
  final bool highlight;
  final double radius;
  final Widget child;

  @override
  ConsumerState<MacDropTarget> createState() => _MacDropTargetState();
}

class _MacDropTargetState extends ConsumerState<MacDropTarget> {
  static const _hoverTime = Duration(milliseconds: 900);

  Timer? _hover;

  /// Files from Finder are over this.
  var _finder = false;

  bool get _acceptsFinder =>
      !widget.drop.trash && (widget.finderEnabled ?? widget.enabled);

  void _setFinder(bool over) {
    if (!mounted || _finder == over) return;
    setState(() => _finder = over);
    _stop();
    if (over && widget.onHover != null) {
      _hover = Timer(_hoverTime, () {
        if (mounted && _finder) widget.onHover!();
      });
    }
  }

  /// A folder cannot go into itself.
  bool _accepts(MacFileDrag drag) =>
      !drag.cancelled.value &&
      (widget.drop.folderId == null ||
          drag.items.every((item) => item.id != widget.drop.folderId));

  void _stop() {
    _hover?.cancel();
    _hover = null;
  }

  @override
  void dispose() {
    _stop();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DragTarget<MacFileDrag>(
      onWillAcceptWithDetails: (details) {
        if (!widget.enabled) return false;
        if (widget.onHover != null && _accepts(details.data)) {
          _hover = Timer(_hoverTime, () {
            if (mounted && _accepts(details.data)) widget.onHover!();
          });
        }
        // Also takes drops it ignores, so the folder behind does not get them.
        return true;
      },
      onLeave: (_) => _stop(),
      onAcceptWithDetails: (details) {
        _stop();
        if (!_accepts(details.data)) return;
        ref.read(macCommandsProvider).drop?.call(
          {for (final item in details.data.items) item.id},
          widget.drop,
          copying: HardwareKeyboard.instance.isAltPressed,
        );
      },
      builder: (context, candidates, _) {
        final over = _finder ||
            widget.highlight &&
                candidates.any((drag) => drag != null && _accepts(drag));
        return MetaData(
          metaData: this,
          behavior: HitTestBehavior.translucent,
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.radius),
              border: over
                  ? Border.all(color: OrbitColors.accent, width: 1.5)
                  : null,
            ),
            child: widget.child,
          ),
        );
      },
    );
  }
}

/// Follows a drag from Finder, which Flutter itself does not see, to the
/// [MacDropTarget] under the pointer.
class MacFinderDrag {
  _MacDropTargetState? _target;

  /// Returns whether the files can be dropped at [position].
  bool move(Offset position) {
    final result = HitTestResult();
    final binding = WidgetsBinding.instance;
    binding.hitTestInView(
      result,
      position,
      binding.platformDispatcher.implicitView!.viewId,
    );
    _MacDropTargetState? target;
    for (final entry in result.path) {
      final hit = entry.target;
      if (hit is RenderMetaData && hit.metaData is _MacDropTargetState) {
        target = hit.metaData as _MacDropTargetState;
        break;
      }
    }
    if (target != null && !target._acceptsFinder) target = null;
    if (target != _target) {
      _target?._setFinder(false);
      _target = target;
      target?._setFinder(true);
    }
    return target != null;
  }

  void end() {
    _target?._setFinder(false);
    _target = null;
  }

  /// Ends the drag and returns where the files go, or null.
  MacDrop? drop(Offset position) {
    final drop = move(position) ? _target!.widget.drop : null;
    end();
    return drop;
  }
}
