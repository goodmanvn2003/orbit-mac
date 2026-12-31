import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/l10n.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import 'mac_commands.dart';
import 'mac_selection.dart';
import 'mac_shortcuts.dart';

String macCommandLabel(
  AppLocalizations l10n,
  MacCommand command,
  MacMenuState state,
) =>
    switch (command) {
      MacCommand.importFiles => '${l10n.libraryImport}…',
      MacCommand.newFolder => l10n.libraryNewFolder,
      MacCommand.open => l10n.actionOpen,
      MacCommand.openWith => '${l10n.actionOpenWith}…',
      MacCommand.browseArchive => l10n.libraryBrowseArchive,
      MacCommand.share => '${l10n.actionShare}…',
      MacCommand.export => '${l10n.librarySaveCopy}…',
      MacCommand.rename => '${l10n.actionRename}…',
      MacCommand.move => l10n.macMoveTo,
      MacCommand.copyTo => l10n.macCopyTo,
      MacCommand.compress => l10n.actionCompress,
      MacCommand.favorite =>
        state.allFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
      MacCommand.archive => l10n.libraryHideFromLibrary,
      MacCommand.unarchive => l10n.hiddenUnhideButton,
      MacCommand.details => l10n.actionDetails,
      MacCommand.history => l10n.actionHistory,
      MacCommand.trash => l10n.macMoveToTrash,
      MacCommand.restore => l10n.actionRestore,
      MacCommand.purge => '${l10n.trashPurge}…',
      MacCommand.undo => l10n.macUndoNamed(state.undo?.name ?? ''),
      MacCommand.redo => l10n.macRedoNamed(state.redo?.name ?? ''),
      MacCommand.copy => l10n.actionCopy,
      MacCommand.paste => l10n.macPaste,
      MacCommand.moveHere => l10n.macMoveHere,
      MacCommand.duplicate => l10n.macDuplicate,
      MacCommand.selectAll => l10n.actionSelectAll,
      MacCommand.deselectAll => l10n.macDeselectAll,
      MacCommand.search => l10n.librarySearchTooltip,
      MacCommand.grid => l10n.libraryShowGridTooltip,
      MacCommand.list => l10n.libraryShowListTooltip,
      MacCommand.toggleSidebar => l10n.macToggleSidebar,
      MacCommand.back => l10n.actionBack,
      MacCommand.forward => l10n.macForward,
      MacCommand.enclosingFolder => l10n.macEnclosingFolder,
      MacCommand.home => l10n.macHome,
      MacCommand.recent => l10n.tabRecent,
      MacCommand.favorites => l10n.favoritesTitle,
      MacCommand.openTrash => l10n.settingsTrashTitle,
      MacCommand.settings => '${l10n.tabSettings}…',
      MacCommand.shortcuts => l10n.macShortcutsTitle,
    };

/// Commands for the selection, in groups. The File menu and the right-click
/// menu show the same ones in the same order.
List<List<MacCommand>> macFileCommands(MacFileKind kind) => switch (kind) {
      MacFileKind.files => const [
          [MacCommand.open, MacCommand.openWith, MacCommand.browseArchive],
          [
            MacCommand.rename,
            MacCommand.duplicate,
            MacCommand.move,
            MacCommand.copyTo,
            MacCommand.compress,
          ],
          [MacCommand.share, MacCommand.export],
          [
            MacCommand.favorite,
            MacCommand.archive,
            MacCommand.history,
            MacCommand.details,
          ],
          [MacCommand.trash],
        ],
      MacFileKind.archive => const [
          [MacCommand.open],
          [MacCommand.unarchive],
        ],
      MacFileKind.trash => const [
          [MacCommand.restore],
          [MacCommand.purge],
        ],
    };

/// The Mac menu bar. Without an open vault only the text and window menus work.
class MacMenuBar extends ConsumerStatefulWidget {
  const MacMenuBar({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<MacMenuBar> createState() => _MacMenuBarState();
}

class _MacMenuBarState extends ConsumerState<MacMenuBar> {
  var _typing = false;
  List<PlatformMenuItem>? _menus;
  (MacMenuState, bool, String)? _menusFor;

  @override
  void initState() {
    super.initState();
    if (orbitIsDesktop) FocusManager.instance.addListener(_onFocus);
  }

  @override
  void dispose() {
    FocusManager.instance.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() {
    final typing = macIsTyping();
    if (mounted && typing != _typing) setState(() => _typing = typing);
  }

  void _run(MacCommand command) {
    final textIntent = _textIntents[command];
    if (textIntent != null && macIsTyping()) return _edit(textIntent);
    final commands = ref.read(macCommandsProvider);
    if (commands.isEnabled?.call(command) ?? false) commands.run?.call(command);
  }

  /// Commands that act on text while a text field has the keyboard.
  static const _textIntents = <MacCommand, Intent>{
    MacCommand.undo: UndoTextIntent(SelectionChangedCause.keyboard),
    MacCommand.redo: RedoTextIntent(SelectionChangedCause.keyboard),
    MacCommand.copy: CopySelectionTextIntent.copy,
    MacCommand.paste: PasteTextIntent(SelectionChangedCause.keyboard),
    MacCommand.selectAll: SelectAllTextIntent(SelectionChangedCause.keyboard),
  };

  void _edit(Intent intent) {
    final context = FocusManager.instance.primaryFocus?.context;
    if (context != null) Actions.maybeInvoke(context, intent);
  }

  List<PlatformMenuItem> _build(AppLocalizations l10n, MacMenuState menu) {
    // While typing, Undo is about the text and not the last file action.
    final state = _typing
        ? MacMenuState(
            enabled: {...menu.enabled, ..._textIntents.keys}
              ..remove(MacCommand.moveHere)
              ..remove(MacCommand.duplicate),
            allFavorite: menu.allFavorite,
            kind: menu.kind,
          )
        : menu;
    PlatformMenuItem item(MacCommand command) => PlatformMenuItem(
          label: macCommandLabel(l10n, command, state),
          shortcut: macShortcuts[command],
          onSelected:
              state.enabled.contains(command) ? () => _run(command) : null,
        );
    PlatformMenuItemGroup group(List<MacCommand> commands) =>
        PlatformMenuItemGroup(
          members: [for (final command in commands) item(command)],
        );
    PlatformMenuItemGroup system(List<PlatformProvidedMenuItemType> types) =>
        PlatformMenuItemGroup(
          members: [
            for (final type in types) PlatformProvidedMenuItem(type: type),
          ],
        );
    const keyboard = SelectionChangedCause.keyboard;
    return [
      PlatformMenu(
        label: 'Orbit',
        menus: [
          system(const [PlatformProvidedMenuItemType.about]),
          group(const [MacCommand.settings]),
          system(const [PlatformProvidedMenuItemType.servicesSubmenu]),
          system(const [
            PlatformProvidedMenuItemType.hide,
            PlatformProvidedMenuItemType.hideOtherApplications,
            PlatformProvidedMenuItemType.showAllApplications,
          ]),
          system(const [PlatformProvidedMenuItemType.quit]),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuFile,
        menus: [
          group(const [MacCommand.newFolder, MacCommand.importFiles]),
          for (final commands in macFileCommands(state.kind)) group(commands),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuEdit,
        menus: [
          group(const [MacCommand.undo, MacCommand.redo]),
          PlatformMenuItemGroup(
            members: [
              // Text only. Files are copied, then pasted or moved.
              PlatformMenuItem(
                label: l10n.macCut,
                shortcut: const SingleActivator(
                  LogicalKeyboardKey.keyX,
                  meta: true,
                ),
                onSelected: _typing
                    ? () => _edit(const CopySelectionTextIntent.cut(keyboard))
                    : null,
              ),
              item(MacCommand.copy),
              item(MacCommand.paste),
              item(MacCommand.moveHere),
            ],
          ),
          group(const [MacCommand.selectAll, MacCommand.deselectAll]),
          group(const [MacCommand.search]),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuView,
        menus: [
          group(const [MacCommand.grid, MacCommand.list]),
          group(const [MacCommand.toggleSidebar]),
          system(const [PlatformProvidedMenuItemType.toggleFullScreen]),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuGo,
        menus: [
          group(const [
            MacCommand.back,
            MacCommand.forward,
            MacCommand.enclosingFolder,
          ]),
          group(const [
            MacCommand.home,
            MacCommand.recent,
            MacCommand.favorites,
            MacCommand.openTrash,
          ]),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuWindow,
        menus: [
          system(const [
            PlatformProvidedMenuItemType.minimizeWindow,
            PlatformProvidedMenuItemType.zoomWindow,
          ]),
          system(const [PlatformProvidedMenuItemType.arrangeWindowsInFront]),
        ],
      ),
      PlatformMenu(
        label: l10n.macMenuHelp,
        menus: [
          group(const [MacCommand.shortcuts]),
        ],
      ),
    ];
  }

  @override
  Widget build(BuildContext context) {
    if (!orbitIsDesktop) return widget.child;
    final l10n = context.l10n;
    final state = ref.watch(macMenuStateProvider);
    // New items are sent to macOS, so only make them when something changed.
    final key = (state, _typing, l10n.localeName);
    if (_menusFor != key) {
      _menusFor = key;
      _menus = _build(l10n, state);
    }
    return PlatformMenuBar(menus: _menus!, child: widget.child);
  }
}

/// Shows [groups] as a compact menu at a window position. Commands that are not
/// available are left out.
Future<MacCommand?> showMacContextMenu(
  BuildContext context,
  Offset position, {
  required List<List<MacCommand>> groups,
  required MacMenuState state,
}) {
  final l10n = context.l10n;
  final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
        fontSize: 13,
        color: OrbitColors.textPrimary,
      );
  final items = <PopupMenuEntry<MacCommand>>[];
  for (final group in groups) {
    final commands = [
      for (final command in group)
        if (state.enabled.contains(command)) command,
    ];
    if (commands.isEmpty) continue;
    if (items.isNotEmpty) items.add(const PopupMenuDivider(height: 9));
    for (final command in commands) {
      final danger = command == MacCommand.trash || command == MacCommand.purge;
      items.add(
        PopupMenuItem(
          key: ValueKey('mac-menu-${command.name}'),
          value: command,
          height: 28,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  macCommandLabel(l10n, command, state),
                  style: danger
                      ? style?.copyWith(color: OrbitColors.danger)
                      : style,
                ),
              ),
              if (macShortcutText(command) case final shortcut?)
                Padding(
                  padding: const EdgeInsets.only(left: 24),
                  child: Text(
                    shortcut,
                    style: style?.copyWith(color: OrbitColors.textSecondary),
                  ),
                ),
            ],
          ),
        ),
      );
    }
  }
  if (items.isEmpty) return Future.value();
  final size = MediaQuery.sizeOf(context);
  return showMenu<MacCommand>(
    context: context,
    useRootNavigator: true,
    position: RelativeRect.fromLTRB(
      position.dx,
      position.dy,
      size.width - position.dx,
      size.height - position.dy,
    ),
    shape: RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(10),
      side: BorderSide(color: OrbitColors.settingsCardBorder),
    ),
    constraints: const BoxConstraints(minWidth: 190, maxWidth: 360),
    items: items,
  );
}
