import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../library/undo_history.dart' show UndoKind;
import 'mac_drag.dart';
import 'mac_selection.dart';

/// Everything the menu bar, right-click menus, and shortcuts can do.
enum MacCommand {
  importFiles,
  newFolder,
  open,
  openWith,
  browseArchive,
  share,
  export,
  rename,
  move,
  copyTo,
  compress,
  favorite,
  archive,
  unarchive,
  details,
  history,
  trash,
  restore,
  purge,
  undo,
  redo,
  copy,
  paste,
  moveHere,
  duplicate,
  selectAll,
  deselectAll,
  search,
  grid,
  list,
  toggleSidebar,
  back,
  forward,
  enclosingFolder,
  home,
  recent,
  favorites,
  openTrash,
  settings,
  shortcuts,
}

/// Shortcuts shown in the menu bar. The file list also handles them itself, so
/// they work the same whether or not the menu bar sees the key first.
const macShortcuts = <MacCommand, SingleActivator>{
  MacCommand.importFiles: SingleActivator(LogicalKeyboardKey.keyO, meta: true),
  MacCommand.newFolder: SingleActivator(
    LogicalKeyboardKey.keyN,
    meta: true,
    shift: true,
  ),
  MacCommand.open: SingleActivator(LogicalKeyboardKey.arrowDown, meta: true),
  MacCommand.export: SingleActivator(LogicalKeyboardKey.keyE, meta: true),
  MacCommand.details: SingleActivator(LogicalKeyboardKey.keyI, meta: true),
  MacCommand.trash: SingleActivator(LogicalKeyboardKey.backspace, meta: true),
  MacCommand.undo: SingleActivator(LogicalKeyboardKey.keyZ, meta: true),
  MacCommand.redo: SingleActivator(
    LogicalKeyboardKey.keyZ,
    meta: true,
    shift: true,
  ),
  MacCommand.copy: SingleActivator(LogicalKeyboardKey.keyC, meta: true),
  MacCommand.paste: SingleActivator(LogicalKeyboardKey.keyV, meta: true),
  MacCommand.moveHere: SingleActivator(
    LogicalKeyboardKey.keyV,
    meta: true,
    alt: true,
  ),
  MacCommand.duplicate: SingleActivator(LogicalKeyboardKey.keyD, meta: true),
  MacCommand.selectAll: SingleActivator(LogicalKeyboardKey.keyA, meta: true),
  MacCommand.search: SingleActivator(LogicalKeyboardKey.keyF, meta: true),
  MacCommand.grid: SingleActivator(LogicalKeyboardKey.digit1, meta: true),
  MacCommand.list: SingleActivator(LogicalKeyboardKey.digit2, meta: true),
  MacCommand.toggleSidebar: SingleActivator(
    LogicalKeyboardKey.keyS,
    meta: true,
    control: true,
  ),
  MacCommand.back: SingleActivator(LogicalKeyboardKey.bracketLeft, meta: true),
  MacCommand.forward:
      SingleActivator(LogicalKeyboardKey.bracketRight, meta: true),
  MacCommand.enclosingFolder:
      SingleActivator(LogicalKeyboardKey.arrowUp, meta: true),
  MacCommand.settings: SingleActivator(LogicalKeyboardKey.comma, meta: true),
  MacCommand.shortcuts: SingleActivator(LogicalKeyboardKey.slash, meta: true),
};

/// What the menus show. The shell replaces it whenever something changes.
@immutable
class MacMenuState {
  const MacMenuState({
    this.enabled = const {},
    this.allFavorite = false,
    this.kind = MacFileKind.files,
    this.undo,
    this.redo,
  });

  final Set<MacCommand> enabled;

  /// Every selected item is a favorite, so the command removes them.
  final bool allFavorite;
  final MacFileKind kind;

  /// What Undo and Redo would act on, for their labels.
  final UndoKind? undo;
  final UndoKind? redo;

  @override
  bool operator ==(Object other) =>
      other is MacMenuState &&
      setEquals(enabled, other.enabled) &&
      allFavorite == other.allFavorite &&
      kind == other.kind &&
      undo == other.undo &&
      redo == other.redo;

  @override
  int get hashCode => Object.hash(
        Object.hashAllUnordered(enabled),
        allFavorite,
        kind,
        undo,
        redo,
      );
}

final macMenuStateProvider = StateProvider((ref) => const MacMenuState());

/// Connects menus and file lists to the window, which does the work.
class MacCommandCenter {
  /// The file list on screen, if there is one.
  final files = ValueNotifier<MacFileSelection?>(null);

  var disposed = false;

  void Function(MacCommand command)? run;
  bool Function(MacCommand command)? isEnabled;

  /// Moves or copies dragged items to where they were dropped.
  void Function(Set<String> ids, MacDrop drop, {required bool copying})? drop;

  /// Imports files from the Mac. Without [paths], asks for them.
  void Function({List<String>? paths, required String? folderId})? importFiles;

  /// Renames one item. Returns what went wrong, or null.
  Future<String?> Function(String id, String name)? rename;

  /// Opens the right-click menu at a window position.
  void Function(Offset position, {required bool onFile})? showContextMenu;
}

final macCommandsProvider = Provider((ref) {
  final center = MacCommandCenter();
  ref.onDispose(() {
    center.disposed = true;
    center.files.dispose();
  });
  return center;
});
