import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../core_models/models.dart';
import '../db/database.dart';
import '../l10n/l10n.dart';
import '../ui/orbit_feedback.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import 'mac_commands.dart';
import 'mac_selection.dart';

/// The name in a file row or tile. On macOS, Rename turns it into a text field
/// in the same place. Android shows [text] unchanged.
Widget macFileName(Text text) =>
    orbitIsDesktop ? _MacFileName(text: text) : text;

class _MacFileName extends StatefulWidget {
  const _MacFileName({required this.text});

  final Text text;

  @override
  State<_MacFileName> createState() => _MacFileNameState();
}

class _MacFileNameState extends State<_MacFileName> {
  MacFileTile? _tile;

  void _leave() {
    final tile = _tile;
    if (tile != null) tile.files.removeName(tile.id, this);
    _tile = null;
  }

  @override
  void dispose() {
    _leave();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tile = context.findAncestorWidgetOfExactType<MacFileTile>();
    if (tile?.id != _tile?.id || tile?.files != _tile?.files) _leave();
    if (tile == null || tile.files.kind != MacFileKind.files) {
      return widget.text;
    }
    _tile = tile;
    tile.files.addName(tile.id, this);
    return ListenableBuilder(
      listenable: tile.files,
      builder: (context, _) => tile.files.editing == tile.id
          ? _NameEditor(
              files: tile.files,
              id: tile.id,
              name: widget.text.data!,
              style: widget.text.style,
            )
          : widget.text,
    );
  }
}

class _NameEditor extends ConsumerStatefulWidget {
  const _NameEditor({
    required this.files,
    required this.id,
    required this.name,
    this.style,
  });

  final MacFileSelection files;
  final String id;
  final String name;
  final TextStyle? style;

  @override
  ConsumerState<_NameEditor> createState() => _NameEditorState();
}

class _NameEditorState extends ConsumerState<_NameEditor> {
  final _focus = FocusNode(debugLabel: 'Mac file name');
  late final _text = TextEditingController.fromValue(
    TextEditingValue(
      text: widget.name,
      selection: TextSelection(
        baseOffset: 0,
        extentOffset: _folder
            ? widget.name.length
            : p.basenameWithoutExtension(widget.name).length,
      ),
    ),
  );
  var _hadFocus = false;
  var _saving = false;

  bool get _folder => widget.files.isFolder(widget.id);

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focus.requestFocus();
    });
  }

  @override
  void dispose() {
    _focus.dispose();
    _text.dispose();
    super.dispose();
  }

  void _onFocus() {
    if (_focus.hasFocus) {
      _hadFocus = true;
    } else if (_hadFocus && !_saving) {
      // Clicking elsewhere saves, as in Finder.
      _save(leaving: true);
    }
  }

  void _end({required bool leaving}) {
    if (!mounted || widget.files.editing != widget.id) return;
    widget.files.endRename(focusList: !leaving);
  }

  Future<void> _save({bool leaving = false}) async {
    if (_saving) return;
    var name = _text.text.trim();
    if (name.isEmpty || name == widget.name) return _end(leaving: leaving);
    _saving = true;
    final extension = _folder ? '' : p.extension(widget.name);
    if (!_folder && p.extension(name) != extension) {
      final change = await _confirmExtension(name);
      if (!mounted) return;
      if (change == null) {
        _saving = false;
        return _end(leaving: leaving);
      }
      if (!change) name = '${p.basenameWithoutExtension(name)}$extension';
      if (name == widget.name) return _end(leaving: leaving);
    }
    final messenger = ScaffoldMessenger.of(context);
    final error =
        await ref.read(macCommandsProvider).rename?.call(widget.id, name);
    if (!mounted) return;
    if (error == null) return _end(leaving: leaving);
    OrbitToast.showOn(messenger, error);
    if (leaving) return _end(leaving: true);
    // Another name can be tried right away.
    _saving = false;
    _focus.requestFocus();
  }

  /// True to change it, false to keep the old one, null to stop renaming.
  Future<bool?> _confirmExtension(String name) {
    final l10n = context.l10n;
    return showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('mac-rename-extension'),
        backgroundColor: OrbitColors.settingsCard,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.renameExtensionTitle),
        content: Text(l10n.renameExtensionBody(name)),
        actions: [
          TextButton(
            key: const ValueKey('mac-rename-extension-change'),
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.renameExtensionChange),
          ),
          FilledButton(
            key: const ValueKey('mac-rename-extension-keep'),
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l10n.renameExtensionKeep),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.escape): () {
          _saving = true;
          _end(leaving: false);
        },
      },
      child: TextField(
        key: const ValueKey('mac-rename-field'),
        controller: _text,
        focusNode: _focus,
        style: widget.style,
        maxLines: 1,
        textInputAction: TextInputAction.done,
        // The default would give up the keyboard before the name is saved.
        onEditingComplete: _save,
        decoration: InputDecoration(
          isDense: true,
          filled: true,
          fillColor: OrbitColors.settingsBackground,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 5,
            vertical: 3,
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: OrbitColors.accent),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: OrbitColors.accent),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(5),
            borderSide: BorderSide(color: OrbitColors.accent, width: 1.5),
          ),
        ),
      ),
    );
  }
}

enum _RenameMode { replace, add, number }

/// Asks how to rename [rows] and shows the result first. [taken] has the names
/// of the other items in each folder. Returns new names by id, or null.
Future<Map<String, String>?> showMacBatchRename(
  BuildContext context, {
  required List<NodeRow> rows,
  required Map<String?, Set<String>> taken,
}) =>
    showDialog<Map<String, String>>(
      context: context,
      builder: (_) => _BatchRename(rows: rows, taken: taken),
    );

class _BatchRename extends StatefulWidget {
  const _BatchRename({required this.rows, required this.taken});

  final List<NodeRow> rows;
  final Map<String?, Set<String>> taken;

  @override
  State<_BatchRename> createState() => _BatchRenameState();
}

class _BatchRenameState extends State<_BatchRename> {
  // Find and replace, before and after, or name and first number.
  final _first = TextEditingController();
  final _second = TextEditingController();
  var _mode = _RenameMode.replace;

  @override
  void initState() {
    super.initState();
    _first.addListener(_changed);
    _second.addListener(_changed);
  }

  void _changed() => setState(() {});

  @override
  void dispose() {
    _first.dispose();
    _second.dispose();
    super.dispose();
  }

  /// Extensions stay as they are.
  String _newName(NodeRow row, int index) {
    final folder = row.kind == NodeKind.folder.index;
    final extension = folder ? '' : p.extension(row.name);
    final stem = row.name.substring(0, row.name.length - extension.length);
    final first = _first.text;
    final second = _second.text;
    final name = switch (_mode) {
      _RenameMode.replace =>
        first.isEmpty ? stem : stem.replaceAll(first, second),
      _RenameMode.add => '$first$stem$second',
      _RenameMode.number =>
        '${first.trim()} ${(int.tryParse(second.trim()) ?? 1) + index}'.trim(),
    };
    return name.trim().isEmpty ? '' : '${name.trimLeft()}$extension'.trim();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final text = Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 13);
    final names = [
      for (final (index, row) in widget.rows.indexed) _newName(row, index),
    ];
    final seen = <(String?, String)>{};
    final twice = {
      for (final (index, row) in widget.rows.indexed)
        if (!seen.add((row.parentId, names[index])))
          (row.parentId, names[index]),
    };
    bool bad(int index) {
      final row = widget.rows[index];
      final name = names[index];
      return name.isEmpty ||
          (name != row.name &&
              (twice.contains((row.parentId, name)) ||
                  (widget.taken[row.parentId]?.contains(name) ?? false)));
    }

    final problem = [
      for (var i = 0; i < names.length; i++) bad(i),
    ].contains(true);
    final changed = {
      for (final (index, row) in widget.rows.indexed)
        if (names[index] != row.name) row.id: names[index],
    };
    final canSave = changed.isNotEmpty && !problem;
    void save() {
      if (canSave) Navigator.of(context).pop(changed);
    }

    final (firstLabel, secondLabel) = switch (_mode) {
      _RenameMode.replace => (l10n.macRenameFind, l10n.macRenameWith),
      _RenameMode.add => (l10n.macRenameBefore, l10n.macRenameAfter),
      _RenameMode.number => (l10n.macRenameBase, l10n.batchStartAtLabel),
    };
    Widget field(TextEditingController controller, String label, String key) =>
        TextField(
          key: ValueKey(key),
          controller: controller,
          autofocus: controller == _first,
          style: text,
          decoration: InputDecoration(isDense: true, labelText: label),
          onSubmitted: (_) => save(),
        );
    return AlertDialog(
      key: const ValueKey('mac-batch-rename'),
      backgroundColor: OrbitColors.settingsCard,
      surfaceTintColor: Colors.transparent,
      title: Text(l10n.macRenameTitle(widget.rows.length)),
      content: SizedBox(
        width: 520,
        height: 380,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SegmentedButton<_RenameMode>(
              showSelectedIcon: false,
              segments: [
                for (final (mode, label) in [
                  (_RenameMode.replace, l10n.macRenameReplaceMode),
                  (_RenameMode.add, l10n.macRenameAddMode),
                  (_RenameMode.number, l10n.macRenameNumberMode),
                ])
                  ButtonSegment(
                    value: mode,
                    label: Text(
                      label,
                      key: ValueKey('mac-batch-${mode.name}'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
              ],
              selected: {_mode},
              onSelectionChanged: (modes) {
                _first.clear();
                _second.text = modes.single == _RenameMode.number ? '1' : '';
                setState(() => _mode = modes.single);
              },
            ),
            const SizedBox(height: OrbitSpacing.three),
            Row(
              children: [
                Expanded(child: field(_first, firstLabel, 'mac-batch-first')),
                const SizedBox(width: OrbitSpacing.three),
                Expanded(
                  child: field(_second, secondLabel, 'mac-batch-second'),
                ),
              ],
            ),
            const SizedBox(height: OrbitSpacing.three),
            Expanded(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: OrbitColors.settingsBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: OrbitColors.settingsCardBorder),
                ),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  itemCount: names.length,
                  itemBuilder: (context, index) => Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            widget.rows[index].name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text?.copyWith(
                              color: OrbitColors.textSecondary,
                            ),
                          ),
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8),
                          child: Text('→'),
                        ),
                        Expanded(
                          child: Text(
                            names[index].isEmpty ? '—' : names[index],
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: text?.copyWith(
                              color: bad(index)
                                  ? OrbitColors.danger
                                  : OrbitColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            if (problem)
              Padding(
                padding: const EdgeInsets.only(top: OrbitSpacing.two),
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    l10n.macRenameProblem,
                    style: text?.copyWith(color: OrbitColors.danger),
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('mac-batch-save'),
          onPressed: canSave ? save : null,
          child: Text(l10n.actionRename),
        ),
      ],
    );
  }
}
