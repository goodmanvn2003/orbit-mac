import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../ui/tokens.dart';
import 'mac_commands.dart';
import 'mac_menu.dart';

/// [command]'s shortcut the way macOS writes it, such as ⇧⌘N.
String? macShortcutText(MacCommand command) {
  // The file list handles Return, so the menu bar has no shortcut for it.
  if (command == MacCommand.rename) return '↩';
  final shortcut = macShortcuts[command];
  if (shortcut == null) return null;
  final key = switch (shortcut.trigger) {
    LogicalKeyboardKey.arrowUp => '↑',
    LogicalKeyboardKey.arrowDown => '↓',
    LogicalKeyboardKey.backspace => '⌫',
    final key => key.keyLabel.toUpperCase(),
  };
  return [
    if (shortcut.control) '⌃',
    if (shortcut.alt) '⌥',
    if (shortcut.shift) '⇧',
    if (shortcut.meta) '⌘',
    key,
  ].join();
}

/// Lists every shortcut and mouse action.
Future<void> showMacShortcuts(BuildContext context) => showDialog<void>(
      context: context,
      builder: (_) => const _ShortcutsDialog(),
    );

class _ShortcutsDialog extends StatelessWidget {
  const _ShortcutsDialog();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    (String, String) command(MacCommand command) => (
          macCommandLabel(l10n, command, const MacMenuState())
              .replaceAll('…', ''),
          macShortcutText(command)!,
        );
    final sections = [
      (
        l10n.macHelpSelecting,
        [
          (l10n.macHelpSelectOne, l10n.macHelpClick),
          (l10n.macHelpSelectRange, l10n.macHelpShiftClick),
          (l10n.macHelpSelectMore, l10n.macHelpCommandClick),
          (l10n.macHelpSelectBox, l10n.macHelpDrag),
          (l10n.macHelpMoveSelection, '↑ ↓ ← →'),
          (l10n.macHelpExtendSelection, '⇧↑ ⇧↓'),
          command(MacCommand.selectAll),
          (l10n.macDeselectAll, 'esc'),
        ],
      ),
      (
        l10n.macHelpFiles,
        [
          (
            l10n.actionOpen,
            '${l10n.macHelpDoubleClick} / ${macShortcutText(MacCommand.open)}',
          ),
          (l10n.macHelpMoreActions, l10n.macHelpRightClick),
          (l10n.actionMove, l10n.macHelpDragMove),
          (l10n.actionCopy, l10n.macHelpDragCopy),
          for (final item in const [
            MacCommand.undo,
            MacCommand.redo,
            MacCommand.copy,
            MacCommand.paste,
            MacCommand.moveHere,
            MacCommand.duplicate,
            MacCommand.rename,
            MacCommand.trash,
            MacCommand.export,
            MacCommand.details,
            MacCommand.importFiles,
            MacCommand.newFolder,
          ])
            command(item),
        ],
      ),
      (
        l10n.macHelpWindow,
        [
          for (final item in const [
            MacCommand.search,
            MacCommand.back,
            MacCommand.forward,
            MacCommand.enclosingFolder,
            MacCommand.grid,
            MacCommand.list,
            MacCommand.toggleSidebar,
            MacCommand.settings,
            MacCommand.shortcuts,
          ])
            command(item),
        ],
      ),
    ];
    final text = Theme.of(context).textTheme;
    return AlertDialog(
      key: const ValueKey('mac-shortcuts'),
      backgroundColor: OrbitColors.settingsCard,
      surfaceTintColor: Colors.transparent,
      title: Text(l10n.macShortcutsTitle),
      content: SizedBox(
        width: 460,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (index, (title, rows)) in sections.indexed) ...[
                if (index > 0) const SizedBox(height: OrbitSpacing.four),
                Semantics(
                  header: true,
                  child: Text(
                    title,
                    style: text.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: OrbitColors.textSecondary,
                    ),
                  ),
                ),
                for (final (label, keys) in rows)
                  MergeSemantics(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 5),
                      child: Row(
                        children: [
                          Expanded(child: Text(label, style: text.bodyMedium)),
                          const SizedBox(width: OrbitSpacing.three),
                          Flexible(
                            child: Text(
                              keys,
                              textAlign: TextAlign.end,
                              style: text.bodyMedium?.copyWith(
                                color: OrbitColors.textSecondary,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('mac-shortcuts-close'),
          autofocus: true,
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionClose),
        ),
      ],
    );
  }
}
