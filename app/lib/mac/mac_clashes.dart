import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../library/move_copy_picker.dart';
import '../library/undo_history.dart';
import '../main.dart';
import '../ui/tokens.dart';
import '../vault/vault_service.dart';

/// Moves or copies items like [moveOrCopyNodes], but asks about names that are
/// taken and lets Command-Z undo it. Returns null if nothing was to be done.
Future<MoveCopyOutcome?> macMoveOrCopy(
  BuildContext context,
  WidgetRef ref, {
  required List<String> nodeIds,
  required bool moving,
  required String? destinationId,
  required String destinationName,
}) async {
  final l10n = context.l10n;
  final service = ref.read(vaultServiceProvider);
  final history = ref.read(undoHistoryProvider);
  final clashes = await service.clashesIn(nodeIds, destinationId);
  if (!context.mounted) return null;
  final choices = clashes.isEmpty
      ? const <String, ClashChoice>{}
      : await askAboutClashes(context, clashes, destinationName);
  if (choices == null) return null;
  final ids = [
    for (final id in nodeIds)
      if (choices[id] != ClashChoice.skip) id,
  ];
  if (ids.isEmpty) return null;
  return moveOrCopyNodes(
    service,
    l10n,
    nodeIds: ids,
    moving: moving,
    destinationId: destinationId,
    destinationName: destinationName,
    place: () async {
      final change = await service.placeMany(
        ids,
        destinationId,
        copying: !moving,
        choices: choices,
      );
      history.record(
        moving ? UndoKind.move : UndoKind.copy,
        change.before,
        change.after,
      );
    },
  );
}

/// Asks what to do with each of [clashes]. Returns null on cancel, before
/// anything has changed.
Future<Map<String, ClashChoice>?> askAboutClashes(
  BuildContext context,
  List<NameClash> clashes,
  String folder, {
  bool exporting = false,
}) async {
  final choices = <String, ClashChoice>{};
  for (final (index, clash) in clashes.indexed) {
    if (choices.containsKey(clash.id)) continue;
    if (!context.mounted) return null;
    final answer = await showDialog<(ClashChoice, bool)>(
      context: context,
      builder: (_) => _ClashDialog(
        clash: clash,
        folder: folder,
        left: clashes.length - index,
        exporting: exporting,
      ),
    );
    if (answer == null) return null;
    final (choice, all) = answer;
    choices[clash.id] = choice;
    if (!all) continue;
    for (final other in clashes.skip(index + 1)) {
      // Files cannot be merged, so they still get their own question.
      if (choice == ClashChoice.merge && !other.canMerge) continue;
      if (choice == ClashChoice.replace && !other.canReplace) continue;
      choices[other.id] = choice;
    }
  }
  return choices;
}

class _ClashDialog extends StatefulWidget {
  const _ClashDialog({
    required this.clash,
    required this.folder,
    required this.left,
    required this.exporting,
  });

  final NameClash clash;
  final String folder;
  final int left;

  /// Files outside the vault do not go to Orbit's Trash.
  final bool exporting;

  @override
  State<_ClashDialog> createState() => _ClashDialogState();
}

class _ClashDialogState extends State<_ClashDialog> {
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final note = Theme.of(context)
        .textTheme
        .bodySmall
        ?.copyWith(color: OrbitColors.textSecondary);
    void answer(ClashChoice choice) =>
        Navigator.of(context).pop((choice, _all));
    return AlertDialog(
      key: const ValueKey('mac-clash'),
      backgroundColor: OrbitColors.settingsCard,
      surfaceTintColor: Colors.transparent,
      title: Text(
        l10n.clashTitle(widget.clash.name),
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
      ),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l10n.clashBody(widget.folder)),
              const SizedBox(height: OrbitSpacing.two),
              if (widget.clash.canReplace)
                Text(
                  widget.exporting
                      ? l10n.clashOverwriteNote
                      : l10n.clashReplaceNote,
                  style: note,
                ),
              if (widget.clash.canMerge) Text(l10n.clashMergeNote, style: note),
              if (widget.left > 1)
                CheckboxListTile(
                  key: const ValueKey('mac-clash-all'),
                  contentPadding: EdgeInsets.zero,
                  controlAffinity: ListTileControlAffinity.leading,
                  dense: true,
                  value: _all,
                  title: Text(l10n.clashApplyAll(widget.left)),
                  onChanged: (value) => setState(() => _all = value ?? false),
                ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('mac-clash-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        TextButton(
          key: const ValueKey('mac-clash-skip'),
          onPressed: () => answer(ClashChoice.skip),
          child: Text(l10n.clashSkip),
        ),
        if (widget.clash.canReplace)
          TextButton(
            key: const ValueKey('mac-clash-replace'),
            onPressed: () => answer(ClashChoice.replace),
            child: Text(l10n.clashReplace),
          ),
        if (widget.clash.canMerge)
          TextButton(
            key: const ValueKey('mac-clash-merge'),
            onPressed: () => answer(ClashChoice.merge),
            child: Text(l10n.clashMerge),
          ),
        // Return does the choice that loses nothing.
        FilledButton(
          key: const ValueKey('mac-clash-both'),
          autofocus: true,
          onPressed: () => answer(ClashChoice.keepBoth),
          child: Text(l10n.clashKeepBoth),
        ),
      ],
    );
  }
}
