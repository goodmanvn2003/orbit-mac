import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_shell.dart';
import '../core_models/models.dart';
import '../db/database.dart';
import '../health/health_screen.dart';
import '../l10n/l10n.dart';
import '../library/archive_screen.dart';
import '../library/category_screen.dart';
import '../library/favorites_screen.dart';
import '../library/favorites_store.dart';
import '../library/hidden_items_screen.dart';
import '../library/library_screen.dart';
import '../library/library_file_actions.dart';
import '../library/library_view_controls.dart';
import '../library/library_view_store.dart';
import '../library/move_copy_picker.dart';
import '../library/node_history_screen.dart';
import '../library/recent_screen.dart';
import '../library/search_screen.dart';
import '../library/storage_screen.dart';
import '../library/tags_screen.dart';
import '../library/transfers_screen.dart';
import '../library/trash_screen.dart';
import '../library/undo_history.dart';
import '../main.dart';
import '../settings/settings_screen.dart';
import '../ui/clean_surfaces.dart';
import '../ui/format.dart';
import '../ui/orbit_feedback.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../updates/update_controller.dart';
import '../vault/vault_service.dart';
import 'mac_clashes.dart';
import 'mac_commands.dart';
import 'mac_drag.dart';
import 'mac_export.dart';
import 'mac_files.dart';
import 'mac_folder_picker.dart';
import 'mac_import.dart';
import 'mac_menu.dart';
import 'mac_nav.dart';
import 'mac_rename.dart';
import 'mac_selection.dart';
import 'mac_shortcuts.dart';
import 'mac_sidebar.dart';
import 'mac_window.dart';

/// Below this width the sidebar opens over the files instead of beside them.
const double macSidebarBreakpoint = 800;

/// The Mac window: one sidebar, a toolbar in the title bar, and the current
/// place filling the rest.
///
/// [macNavProvider] decides where the window is. The phone's tab, folder, and
/// transfers providers follow it, and changes made to them by shared screens
/// are turned into history entries.
class MacShell extends ConsumerStatefulWidget {
  const MacShell({super.key});

  @override
  ConsumerState<MacShell> createState() => _MacShellState();
}

class _MacShellState extends ConsumerState<MacShell> {
  final _navigatorKey = GlobalKey<NavigatorState>();
  final _search = TextEditingController();
  final _searchFocus = FocusNode();
  var _prefs = const MacSidebarPrefs();
  var _overlaySidebar = false;
  var _applying = false;
  late final MacCommandCenter _commands;
  late final StateController<MacMenuState> _menu;
  MacFileSelection? _files;
  StreamSubscription<Set<String>>? _favoritesSub;
  Set<String> _favoriteIds = const {};
  var _running = false;
  FileUndoHistory? _history;

  /// Items to paste, and the clipboard's mark when they were copied. The
  /// clipboard itself gets nothing from the vault.
  Set<String> _copied = const {};
  int? _copiedMark;
  var _menuSyncScheduled = false;
  final _finderDrag = MacFinderDrag();

  @override
  void initState() {
    super.initState();
    _menu = ref.read(macMenuStateProvider.notifier);
    _commands = ref.read(macCommandsProvider)
      ..run = _run
      ..isEnabled = _isEnabled
      ..showContextMenu = _showContextMenu
      ..drop = _drop
      ..rename = _rename
      ..importFiles = _import
      ..files.addListener(_onFiles);
    MacFinder.listen(
      onDrag: _finderDrag.move,
      onDragEnd: _finderDrag.end,
      onDrop: (position, paths) {
        final drop = _finderDrag.drop(position);
        if (drop != null) _import(paths: paths, folderId: drop.folderId);
      },
    );
    _onFiles();
    _favoritesSub = ref.read(databaseProvider).watchFavoriteIds().listen((ids) {
      _favoriteIds = ids;
      _syncMenu();
    });
    _search
      ..text = ref.read(macNavProvider).current.query
      ..addListener(_onSearchText);
    ref.listenManual(
      undoHistoryProvider,
      (_, history) {
        _history = history;
        _syncMenu();
      },
      fireImmediately: true,
    );
    ref.listenManual(macNavProvider, _onNav);
    ref.listenManual(libraryPathProvider, (_, path) {
      if (_applying) return;
      final nav = ref.read(macNavProvider.notifier);
      if (path.isNotEmpty) {
        nav.go(MacLocation.folder(path));
      } else if (nav.current.place == MacPlace.folder) {
        nav.go(const MacLocation(MacPlace.folders));
      }
    });
    ref.listenManual(selectedTabProvider, (_, tab) {
      if (_applying) return;
      final path = ref.read(libraryPathProvider);
      ref.read(macNavProvider.notifier).go(
            switch (tab) {
              1 => const MacLocation(MacPlace.recent),
              2 => const MacLocation(MacPlace.settings),
              _ when path.isNotEmpty => MacLocation.folder(path),
              _ => const MacLocation(MacPlace.home),
            },
          );
    });
    ref.listenManual(transfersOpenProvider, (_, open) {
      if (_applying) return;
      if (open) {
        _go(const MacLocation(MacPlace.transfers));
      } else if (ref.read(macNavProvider).current.place == MacPlace.transfers) {
        _back();
      }
    });
    unawaited(_loadPrefs());
  }

  @override
  void dispose() {
    _commands
      ..run = null
      ..isEnabled = null
      ..showContextMenu = null
      ..drop = null
      ..rename = null
      ..importFiles = null
      ..files.removeListener(_onFiles);
    MacFinder.stop();
    _files?.removeListener(_syncMenu);
    unawaited(_favoritesSub?.cancel());
    scheduleMicrotask(() {
      if (_menu.mounted && _commands.run == null) {
        _menu.state = const MacMenuState();
      }
    });
    _search.dispose();
    _searchFocus.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await MacSidebarPrefs.load(ref.read(databaseProvider));
    if (mounted) setState(() => _prefs = prefs);
  }

  void _setPrefs(MacSidebarPrefs prefs, {bool save = true}) {
    setState(() => _prefs = prefs);
    if (save) unawaited(prefs.save(ref.read(databaseProvider)));
  }

  void _go(MacLocation location) =>
      ref.read(macNavProvider.notifier).go(location);

  void _onNav(MacHistory? previous, MacHistory next) {
    _syncMenu();
    final location = next.current;
    // Pages opened on top of a place, such as version history, close with it.
    _navigatorKey.currentState
        ?.popUntil((route) => route.settings is Page<Object?>);
    _applying = true;
    try {
      ref.read(libraryPathProvider.notifier).state = location.path;
      ref.read(selectedTabProvider.notifier).state = switch (location.place) {
        MacPlace.recent => 1,
        MacPlace.settings => 2,
        _ => 0,
      };
      ref.read(transfersOpenProvider.notifier).state =
          location.place == MacPlace.transfers;
      if (_search.text != location.query) {
        _search.text = location.query;
      }
    } finally {
      _applying = false;
    }
    if (location.place != MacPlace.search) _searchFocus.unfocus();
  }

  void _onSearchText() {
    if (_applying) return;
    final nav = ref.read(macNavProvider.notifier);
    final text = _search.text;
    if (nav.current.place == MacPlace.search) {
      if (nav.current.query != text) nav.replace(MacLocation.search(text));
    } else if (text.isNotEmpty) {
      nav.go(MacLocation.search(text));
    }
  }

  void _clearSearch() {
    if (_search.text.isNotEmpty) {
      _search.clear();
      return;
    }
    _searchFocus.unfocus();
    if (ref.read(macNavProvider).current.place == MacPlace.search) _back();
  }

  void _back() {
    final navigator = _navigatorKey.currentState;
    var onTop = false;
    navigator?.popUntil((route) {
      onTop = route.settings is! Page<Object?>;
      return true;
    });
    if (onTop) {
      unawaited(navigator!.maybePop());
      return;
    }
    ref.read(macNavProvider.notifier).back();
    unawaited(_refreshFolder());
  }

  void _forward() {
    ref.read(macNavProvider.notifier).forward();
    unawaited(_refreshFolder());
  }

  /// History can point at a folder that was renamed, moved, or deleted since.
  Future<void> _refreshFolder() async {
    final nav = ref.read(macNavProvider.notifier);
    final id = nav.currentId;
    final folderId = nav.current.folderId;
    if (folderId == null) return;
    final path = await _livePath(folderId);
    if (!mounted || nav.currentId != id) return;
    nav.replace(
      path.isEmpty
          ? const MacLocation(MacPlace.folders)
          : MacLocation.folder(path),
    );
  }

  Future<List<FolderCrumb>> _livePath(String folderId) async => [
        for (final entry
            in await liveFolderPath(ref.read(databaseProvider), folderId))
          FolderCrumb(id: entry.id, name: entry.name),
      ];

  /// A place closed itself: with a folder to open, or just to go back.
  Future<void> _onPagePopped(int entryId, Object? result) async {
    final nav = ref.read(macNavProvider.notifier);
    if (nav.currentId != entryId) return;
    final folderId = switch (result) {
      final String id => id,
      final NodeRow row => row.id,
      _ => null,
    };
    if (folderId == null) return _back();
    final path = await _livePath(folderId);
    if (!mounted || nav.currentId != entryId) return;
    nav.go(
      path.isEmpty
          ? const MacLocation(MacPlace.folders)
          : MacLocation.folder(path),
    );
  }

  void _onFiles() {
    _files?.removeListener(_syncMenu);
    _files = _commands.files.value?..addListener(_syncMenu);
    _syncMenu();
  }

  /// Nothing is on top of the window, such as a dialog or the viewer.
  bool get _isFront => mounted && (ModalRoute.of(context)?.isCurrent ?? true);

  void _syncMenu() {
    if (_menuSyncScheduled) return;
    _menuSyncScheduled = true;
    scheduleMicrotask(() {
      _menuSyncScheduled = false;
      if (!mounted) return;
      final state = _menuState();
      if (_menu.state != state) _menu.state = state;
    });
  }

  MacMenuState _menuState() {
    final selected = _files?.selected ?? const <String>{};
    return MacMenuState(
      enabled: {
        for (final command in MacCommand.values)
          if (_isEnabled(command)) command,
      },
      allFavorite: selected.isNotEmpty && selected.every(_favoriteIds.contains),
      kind: _files?.kind ?? MacFileKind.files,
      undo: _history?.nextUndo?.kind,
      redo: _history?.nextRedo?.kind,
    );
  }

  bool _isEnabled(MacCommand command) {
    if (!_isFront) return false;
    final nav = ref.read(macNavProvider);
    final place = nav.current.place;
    final files = _files;
    final kind = files?.kind;
    final any = files != null && !files.isEmpty && !_running;
    final normal = any && kind == MacFileKind.files;
    final singleFile = normal && files.single?.folder == false;
    return switch (command) {
      MacCommand.importFiles ||
      MacCommand.newFolder ||
      MacCommand.search ||
      MacCommand.toggleSidebar ||
      MacCommand.home ||
      MacCommand.recent ||
      MacCommand.favorites ||
      MacCommand.openTrash ||
      MacCommand.settings ||
      MacCommand.shortcuts =>
        true,
      MacCommand.back => nav.canGoBack,
      MacCommand.forward => nav.canGoForward,
      MacCommand.enclosingFolder => place == MacPlace.folder,
      MacCommand.grid || MacCommand.list => place == MacPlace.folder ||
          place == MacPlace.folders ||
          place == MacPlace.recent ||
          place == MacPlace.category,
      MacCommand.undo => !_running && _history?.nextUndo != null,
      MacCommand.redo => !_running && _history?.nextRedo != null,
      // Files copied in Finder can be pasted too, which only shows on asking.
      MacCommand.paste || MacCommand.moveHere => !_running &&
          (command == MacCommand.paste || _copied.isNotEmpty) &&
          (place == MacPlace.home ||
              place == MacPlace.folder ||
              place == MacPlace.folders),
      MacCommand.selectAll => files != null && files.hasFiles,
      MacCommand.deselectAll => files != null && !files.isEmpty,
      MacCommand.open => any && files.count == 1 && kind != MacFileKind.trash,
      MacCommand.openWith => singleFile,
      MacCommand.browseArchive => singleFile && files.single!.zip,
      MacCommand.share => normal && files.hasSelectedFile,
      MacCommand.details || MacCommand.history => normal && files.count == 1,
      MacCommand.copy ||
      MacCommand.export ||
      MacCommand.duplicate ||
      MacCommand.rename ||
      MacCommand.move ||
      MacCommand.copyTo ||
      MacCommand.compress ||
      MacCommand.favorite ||
      MacCommand.archive ||
      MacCommand.trash =>
        normal,
      MacCommand.unarchive => any && kind == MacFileKind.archive,
      MacCommand.restore ||
      MacCommand.purge =>
        any && kind == MacFileKind.trash,
    };
  }

  Future<void> _showContextMenu(
    Offset position, {
    required bool onFile,
  }) async {
    if (!_isFront) return;
    final state = _menuState();
    final command = await showMacContextMenu(
      context,
      position,
      groups: onFile
          ? macFileCommands(state.kind)
          : [
              if (state.kind == MacFileKind.files)
                const [MacCommand.newFolder, MacCommand.importFiles],
              const [MacCommand.paste, MacCommand.moveHere],
              const [MacCommand.selectAll],
            ],
      state: state,
    );
    if (command != null && mounted) _run(command);
  }

  void _run(MacCommand command) {
    if (!_isEnabled(command)) return;
    final library = ref.read(macLibraryCommandsProvider);
    if (command == MacCommand.rename) {
      final file = _files!.single;
      if (file != null && _files!.startRename(file.id)) return;
    }
    switch (command) {
      case MacCommand.importFiles:
        library.importFiles?.call();
      case MacCommand.newFolder:
        library.newFolder?.call();
      case MacCommand.search:
        _go(MacLocation.search(_search.text));
        _searchFocus.requestFocus();
      case MacCommand.grid || MacCommand.list:
        _showGrid(command == MacCommand.grid);
      case MacCommand.toggleSidebar:
        _toggleSidebar();
      case MacCommand.back:
        _back();
      case MacCommand.forward:
        _forward();
      case MacCommand.enclosingFolder:
        final path = ref.read(macNavProvider).current.path;
        _go(
          path.length > 1
              ? MacLocation.folder(path.sublist(0, path.length - 1))
              : const MacLocation(MacPlace.folders),
        );
      case MacCommand.home:
        _go(const MacLocation(MacPlace.home));
      case MacCommand.recent:
        _go(const MacLocation(MacPlace.recent));
      case MacCommand.favorites:
        _go(const MacLocation(MacPlace.favorites));
      case MacCommand.openTrash:
        _go(const MacLocation(MacPlace.trash));
      case MacCommand.settings:
        _go(const MacLocation(MacPlace.settings));
      case MacCommand.shortcuts:
        unawaited(showMacShortcuts(context));
      case MacCommand.undo || MacCommand.redo:
        unawaited(_undoOrRedo(command == MacCommand.undo));
      case MacCommand.copy:
        unawaited(_copy(_files!.selected));
      case MacCommand.paste || MacCommand.moveHere:
        unawaited(_paste(moving: command == MacCommand.moveHere));
      case MacCommand.selectAll:
        unawaited(_files!.selectAll());
      case MacCommand.deselectAll:
        _files!.clear();
      case MacCommand.open:
        _files!.onOpen(_files!.selected.single);
      case MacCommand.restore:
        _files!.onRestore?.call(_files!.selected);
      case MacCommand.purge:
        _files!.onPurge?.call(_files!.selected);
      case MacCommand.openWith ||
            MacCommand.browseArchive ||
            MacCommand.share ||
            MacCommand.export ||
            MacCommand.duplicate ||
            MacCommand.rename ||
            MacCommand.move ||
            MacCommand.copyTo ||
            MacCommand.compress ||
            MacCommand.favorite ||
            MacCommand.archive ||
            MacCommand.unarchive ||
            MacCommand.details ||
            MacCommand.history ||
            MacCommand.trash:
        unawaited(_runOnFiles(command, _files!));
    }
  }

  Future<void> _runOnFiles(MacCommand command, MacFileSelection files) =>
      _change(() async {
        final (rows, top) = await _liveRows(files.selected);
        if (!mounted) return;
        if (rows.isEmpty) return files.clear();
        await _runOnRows(command, files, rows, top);
      });

  /// The rows that still exist, and those of them that are not inside another.
  /// Search can select a folder and something inside it, and the folder already
  /// brings its contents along.
  Future<(List<NodeRow>, List<NodeRow>)> _liveRows(Set<String> ids) async {
    final db = ref.read(databaseProvider);
    final byId = {
      for (final row in await db.nodeRowsByIds(ids))
        if (row.deletedPhysical == null) row.id: row,
    };
    final rows = [
      for (final id in ids)
        if (byId[id] case final row?) row,
    ];
    final parents = await db.ancestorNodesFor(rows.map((row) => row.parentId));
    bool inside(NodeRow row) {
      final seen = <String>{};
      for (var id = row.parentId; id != null && seen.add(id);) {
        if (byId.containsKey(id)) return true;
        id = parents[id]?.parentId;
      }
      return false;
    }

    return (
      rows,
      [
        for (final row in rows)
          if (!inside(row)) row,
      ],
    );
  }

  /// Runs one change at a time. The commands that need files wait meanwhile.
  Future<void> _change(Future<void> Function() action) async {
    if (_running) return;
    _running = true;
    _syncMenu();
    try {
      await action();
    } finally {
      _running = false;
      _syncMenu();
    }
  }

  Future<void> _undoOrRedo(bool undoing, [UndoEntry? entry]) =>
      _change(() async {
        final l10n = context.l10n;
        final messenger = ScaffoldMessenger.of(context);
        String message;
        try {
          final changed =
              undoing ? await _history!.undo(entry) : await _history!.redo();
          if (changed.isEmpty) return;
          message = undoing ? l10n.macUndone : l10n.macRedone;
          if (mounted) _files?.onChanged?.call();
        } on VaultServiceException catch (error) {
          message = localizeMessage(l10n, error.message);
        } on Object {
          message = l10n.macUndoFailed;
        }
        if (messenger.mounted) OrbitToast.showOn(messenger, message);
      });

  Future<String?> _rename(String id, String name) async {
    final l10n = context.l10n;
    final service = ref.read(vaultServiceProvider);
    String? error = l10n.libraryRenameFailed;
    await _change(() async {
      try {
        await _history!.track(
          UndoKind.rename,
          ids: [id],
          () => service.rename(id, name),
        );
        error = null;
        if (mounted) _files?.onChanged?.call();
      } on VaultServiceException catch (failure) {
        error = localizeMessage(l10n, failure.message);
      } on Object {
        // Keeps the general message.
      }
    });
    return error;
  }

  Future<bool> _renameSeveral(
    ScaffoldMessengerState messenger,
    MacFileSelection files,
    List<NodeRow> rows,
  ) async {
    final l10n = context.l10n;
    final db = ref.read(databaseProvider);
    final service = ref.read(vaultServiceProvider);
    final byId = {for (final row in rows) row.id: row};
    final taken = <String?, Set<String>>{};
    for (final parent in {for (final row in rows) row.parentId}) {
      taken[parent] = {
        for (final row in await db.childrenOf(parent))
          if (!byId.containsKey(row.id)) row.name,
      };
    }
    if (!mounted) return false;
    final names = await showMacBatchRename(
      context,
      // Numbers follow the order on screen.
      rows: [
        for (final file in files.selectedFiles)
          if (byId[file.id] case final row?) row,
      ],
      taken: taken,
    );
    if (names == null || !mounted) return false;
    try {
      await _history!.track(
        UndoKind.rename,
        ids: names.keys,
        () => service.renameMany(names),
      );
      if (messenger.mounted) {
        OrbitToast.showOn(
          messenger,
          names.length == 1
              ? l10n.libraryRenamed
              : l10n.batchRenamedMany(names.length),
        );
      }
      return true;
    } on VaultServiceException catch (error) {
      if (messenger.mounted) {
        OrbitToast.showOn(messenger, localizeMessage(l10n, error.message));
      }
    } on Object {
      if (messenger.mounted) {
        OrbitToast.showOn(messenger, l10n.batchRenameFailed);
      }
    }
    return false;
  }

  Future<void> _copy(Set<String> ids) async {
    final mark = await MacWindow.takeClipboard();
    if (!mounted) return;
    _copied = ids;
    _copiedMark = mark;
    _syncMenu();
  }

  Future<void> _paste({required bool moving}) => _change(() async {
        final folderId = ref.read(macNavProvider).current.folderId;
        // Something copied in another app since then is what the user means.
        if (await MacWindow.clipboardMark() != _copiedMark) _copied = const {};
        if (!mounted) return;
        final (_, top) = await _liveRows(_copied);
        if (!mounted) return;
        if (top.isEmpty) {
          _copied = const {};
          final paths = await MacFinder.clipboard();
          if (!mounted) return;
          if (paths.isNotEmpty) {
            return _import(paths: paths, folderId: folderId);
          }
          OrbitToast.show(context, context.l10n.macNothingToPaste);
          return;
        }
        await _transfer(top, folderId, moving: moving);
      });

  /// Runs beside other changes, because it can take long.
  void _import({List<String>? paths, required String? folderId}) =>
      unawaited(_importInto(paths, folderId));

  Future<void> _importInto(List<String>? paths, String? folderId) async {
    final l10n = context.l10n;
    final chosen = paths ??
        await MacFinder.chooseImport(l10n.macImportChoose, l10n.libraryImport);
    if (chosen.isEmpty || !mounted) return;
    final folder = folderId == null
        ? null
        : await ref.read(databaseProvider).nodeById(folderId);
    if (!mounted) return;
    await macImport(
      context,
      ref,
      chosen,
      folderId: folderId,
      folderName: folder?.name ?? l10n.tabLibrary,
    );
    if (mounted) _files?.onChanged?.call();
  }

  void _drop(Set<String> ids, MacDrop drop, {required bool copying}) =>
      unawaited(
        _change(() async {
          final (_, top) = await _liveRows(ids);
          if (!mounted || top.isEmpty) return;
          if (!drop.trash) {
            return _transfer(top, drop.folderId, moving: !copying);
          }
          final files = _files;
          final gone = await deleteNodes(
            context,
            ref,
            ScaffoldMessenger.of(context),
            top,
            onRestored: files?.onChanged,
          );
          if (gone && mounted) files?.onChanged?.call();
        }),
      );

  Future<void> _transfer(
    List<NodeRow> rows,
    String? folderId, {
    required bool moving,
  }) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ids = [
      for (final row in rows)
        if (!moving || row.parentId != folderId) row.id,
    ];
    if (ids.isEmpty) return;
    final folder = folderId == null
        ? null
        : await ref.read(databaseProvider).nodeById(folderId);
    if (!mounted) return;
    final last = _history?.latest;
    final outcome = await macMoveOrCopy(
      context,
      ref,
      nodeIds: ids,
      moving: moving,
      destinationId: folderId,
      destinationName: folder?.name ?? l10n.tabLibrary,
    );
    if (outcome == null) return;
    if (mounted) _showOutcome(messenger, outcome, last);
    if (mounted && outcome.success) _files?.onChanged?.call();
  }

  /// Offers Undo when something was recorded after [last].
  void _showOutcome(
    ScaffoldMessengerState messenger,
    MoveCopyOutcome outcome,
    UndoEntry? last,
  ) {
    final latest = _history?.latest;
    final entry = latest == last ? null : latest;
    OrbitToast.showOn(
      messenger,
      outcome.message,
      actionLabel: entry == null ? null : context.l10n.actionUndo,
      onAction: entry == null
          ? null
          : () {
              if (mounted) unawaited(_undoOrRedo(true, entry));
            },
    );
  }

  /// [top] leaves out rows inside another selected folder.
  Future<void> _runOnRows(
    MacCommand command,
    MacFileSelection files,
    List<NodeRow> rows,
    List<NodeRow> top,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    // Pages open beside the sidebar, under the toolbar.
    final navigator = _navigatorKey.currentState!;
    var gone = false;
    var changed = false;
    switch (command) {
      case MacCommand.openWith:
        await openWithNode(context, ref, messenger, rows.single);
      case MacCommand.browseArchive:
        await navigator.push(
          OrbitPageRoute<void>(
            builder: (_) => ArchiveScreen(
              nodeId: rows.single.id,
              name: rows.single.name,
              parentId: rows.single.parentId,
            ),
          ),
        );
      case MacCommand.share:
        await shareNodes(context, ref, messenger, rows);
      case MacCommand.export:
        await macExport(context, ref, [for (final row in top) row.id]);
      case MacCommand.rename:
        if (rows.length == 1) {
          await renameNodeWithDialog(
            context,
            ref,
            messenger,
            rows.single,
            onRenamed: () => changed = true,
          );
        } else {
          changed = await _renameSeveral(messenger, files, rows);
        }
      case MacCommand.move || MacCommand.copyTo:
        final last = _history?.latest;
        final outcome = await showMacFolderPicker(
          context,
          rows: top,
          moving: command == MacCommand.move,
        );
        if (outcome != null && messenger.mounted) {
          _showOutcome(messenger, outcome, last);
          changed = outcome.success;
        }
      case MacCommand.duplicate:
        final service = ref.read(vaultServiceProvider);
        final ids = [for (final row in top) row.id];
        try {
          final made = await _history!.track(
            UndoKind.copy,
            () => service.duplicateMany(ids),
            created: (ids) => ids,
          );
          changed = true;
          if (messenger.mounted) {
            OrbitToast.showOn(messenger, l10n.macDuplicated(made.length));
          }
        } on Object {
          if (messenger.mounted) {
            OrbitToast.showOn(messenger, l10n.pickerCopyFailed);
          }
        }
      case MacCommand.compress:
        final parents = {for (final row in top) row.parentId};
        changed = await compressNodes(
          ref,
          messenger,
          top,
          l10n,
          parentId: parents.length == 1 ? parents.single : null,
        );
      case MacCommand.favorite:
        final favorites =
            await FavoritesStore(ref.read(databaseProvider)).favoriteIds();
        if (!mounted) return;
        changed = await setFavoriteNodes(
          ref,
          messenger,
          [for (final row in rows) row.id],
          !rows.every((row) => favorites.contains(row.id)),
          l10n,
        );
      case MacCommand.archive:
        gone = await hideNodes(
          ref,
          messenger,
          rows,
          l10n,
          onUndone: files.onChanged,
        );
      case MacCommand.unarchive:
        final store = HiddenStore(ref.read(databaseProvider));
        try {
          for (final row in rows) {
            await store.show(row.id);
          }
          gone = true;
          if (rows.length == 1 && messenger.mounted) {
            OrbitToast.showOn(
              messenger,
              l10n.hiddenItemShown(rows.single.name),
            );
          }
        } on Object {
          if (messenger.mounted) {
            OrbitToast.showOn(messenger, l10n.hiddenUnhideFailed);
          }
        }
      case MacCommand.details:
        await _showDetails(rows.single);
      case MacCommand.history:
        await navigator.push(
          OrbitPageRoute<void>(
            builder: (_) => NodeHistoryScreen(
              nodeId: rows.single.id,
              name: rows.single.name,
            ),
          ),
        );
      case MacCommand.trash:
        gone = await deleteNodes(
          context,
          ref,
          messenger,
          top,
          onRestored: files.onChanged,
        );
      default:
        break;
    }
    if (!mounted) return;
    // The screen that owned the selection may have closed meanwhile.
    if (_files != files && !navigator.mounted) return;
    if (gone) files.clear();
    if (gone || changed) files.onChanged?.call();
  }

  Future<void> _showDetails(NodeRow row) async {
    final db = ref.read(databaseProvider);
    final folder = row.kind == NodeKind.folder.index;
    final size =
        folder ? null : (await db.watchLatestSizesOf([row.id]).first)[row.id];
    final itemCount = folder ? (await db.childrenOf(row.id)).length : null;
    if (!mounted) return;
    final location = await locationForParent(ref, row.parentId, context.l10n);
    if (!mounted) return;
    showDetailsSheet(
      context,
      row: row,
      size: size,
      itemCount: itemCount,
      location: location,
      loadThumbnail: ref.read(vaultServiceProvider).thumbnailEntryFor,
    );
  }

  void _showGrid(bool grid) {
    final place = ref.read(macNavProvider).current.place;
    if (place == MacPlace.recent || place == MacPlace.category) {
      ref.read(macTimelineGridProvider.notifier).state = grid;
    } else {
      final settings = ref.read(libraryViewProvider).copyWith(grid: grid);
      ref.read(libraryViewProvider.notifier).state = settings;
      unawaited(LibraryViewStore(ref.read(databaseProvider)).save(settings));
    }
  }

  void _toggleSidebar() {
    if (MediaQuery.sizeOf(context).width >= macSidebarBreakpoint) {
      _setPrefs(MacSidebarPrefs(width: _prefs.width, hidden: !_prefs.hidden));
    } else {
      setState(() => _overlaySidebar = !_overlaySidebar);
    }
  }

  Widget? _page(MacLocation location) => switch (location.place) {
        MacPlace.home ||
        MacPlace.folders ||
        MacPlace.folder ||
        MacPlace.recent ||
        MacPlace.settings =>
          null,
        MacPlace.favorites => const FavoritesScreen(),
        MacPlace.archive => const HiddenItemsScreen(),
        MacPlace.tags => const TagsScreen(),
        MacPlace.category => CategoryScreen(filter: location.filter!),
        MacPlace.trash => const TrashScreen(),
        MacPlace.storage => const StorageScreen(),
        MacPlace.health => const HealthScreen(),
        MacPlace.transfers => const TransfersScreen(),
        MacPlace.search => SearchScreen(toolbarController: _search),
      };

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final entry = ref.watch(macNavProvider.select((nav) => nav.entry));
    // Also rebuilds when a dialog or the viewer covers the window.
    ModalRoute.isCurrentOf(context);
    _syncMenu();
    final updateBanner = ref.watch(
      updateControllerProvider.select((state) => state.showBanner),
    );
    final page = _page(entry.location);
    final windowWidth = MediaQuery.sizeOf(context).width;
    final wide = windowWidth >= macSidebarBreakpoint;
    final inline = wide && !_prefs.hidden;
    final overlay = !wide && _overlaySidebar;

    final content = Column(
      children: [
        _MacToolbar(
          search: _search,
          searchFocus: _searchFocus,
          sidebarVisible: inline || overlay,
          besideWindowButtons: !inline,
          onToggleSidebar: _toggleSidebar,
          onBack: _back,
          onForward: _forward,
          onClearSearch: _clearSearch,
        ),
        Expanded(
          // Screens lay themselves out for the space they get, not the window.
          child: LayoutBuilder(
            builder: (context, constraints) => MediaQuery(
              data: MediaQuery.of(context)
                  .removePadding(removeTop: true)
                  .removeViewPadding(removeTop: true)
                  .copyWith(size: constraints.biggest),
              child: Column(
                children: [
                  if (updateBanner) const UpdateBanner(),
                  Expanded(
                    child: Navigator(
                      key: _navigatorKey,
                      // Typing in the toolbar must keep the focus.
                      requestFocus: false,
                      onDidRemovePage: (_) {},
                      pages: [
                        _PlacePage(
                          key: const ValueKey('mac-base'),
                          // The folder on screen takes drops beside its files.
                          child: MacDropTarget(
                            drop: MacDrop.folder(entry.location.folderId),
                            enabled: entry.location.place == MacPlace.folder ||
                                entry.location.place == MacPlace.folders,
                            finderEnabled:
                                entry.location.place == MacPlace.home ||
                                    entry.location.place == MacPlace.folder ||
                                    entry.location.place == MacPlace.folders,
                            highlight: false,
                            child: _BasePlaces(
                              location: entry.location,
                              active: page == null,
                            ),
                          ),
                        ),
                        if (page != null)
                          _PlacePage(
                            key: ValueKey(entry.id),
                            onPopInvoked: (didPop, result) {
                              if (!didPop) return;
                              // The navigator is still locked here.
                              scheduleMicrotask(() {
                                if (mounted) {
                                  unawaited(_onPagePopped(entry.id, result));
                                }
                              });
                            },
                            child: page,
                          ),
                      ],
                    ),
                  ),
                  if (!inline) const MacImportBar(),
                  if (!inline && entry.location.place != MacPlace.transfers)
                    const TransferPill(),
                ],
              ),
            ),
          ),
        ),
      ],
    );

    // With top padding, Scaffold adds a tap-to-scroll strip that would swallow
    // clicks on the toolbar.
    return MediaQuery.removePadding(
      context: context,
      removeTop: true,
      child: Scaffold(
        backgroundColor: OrbitColors.settingsBackground,
        resizeToAvoidBottomInset: false,
        body: Stack(
          children: [
            Positioned.fill(
              left: inline ? _prefs.width : 0,
              child: content,
            ),
            if (overlay)
              Positioned.fill(
                top: MacWindow.toolbarHeight,
                child: GestureDetector(
                  key: const ValueKey('mac-sidebar-scrim'),
                  behavior: HitTestBehavior.opaque,
                  excludeFromSemantics: true,
                  onTap: () => setState(() => _overlaySidebar = false),
                  child: ColoredBox(color: Colors.black.withOpacity(0.28)),
                ),
              ),
            if (inline || overlay)
              Positioned(
                left: 0,
                top: overlay ? MacWindow.toolbarHeight : 0,
                bottom: 0,
                width: _prefs.width,
                child: DecoratedBox(
                  position: DecorationPosition.foreground,
                  decoration: BoxDecoration(
                    border: Border(
                      right: BorderSide(color: OrbitColors.settingsCardBorder),
                    ),
                  ),
                  child: MacSidebar(
                    belowToolbar: overlay,
                    onOpen: (location) {
                      if (_overlaySidebar) {
                        setState(() => _overlaySidebar = false);
                      }
                      _go(location);
                    },
                    onRewind: (screen) => _navigatorKey.currentState?.push(
                      OrbitPageRoute<void>(builder: (_) => screen),
                    ),
                  ),
                ),
              ),
            if (inline)
              Positioned(
                left: _prefs.width - 4,
                top: MacWindow.toolbarHeight,
                bottom: 0,
                width: 8,
                child: _ResizeHandle(
                  onDrag: (x) => _setPrefs(
                    MacSidebarPrefs(
                      width: x.clamp(
                        MacSidebarPrefs.minWidth,
                        MacSidebarPrefs.maxWidth,
                      ),
                    ),
                    save: false,
                  ),
                  onEnd: () => _setPrefs(_prefs),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _ResizeHandle extends StatelessWidget {
  const _ResizeHandle({required this.onDrag, required this.onEnd});

  /// Called with the pointer's distance from the window's left edge.
  final ValueChanged<double> onDrag;
  final VoidCallback onEnd;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      cursor: SystemMouseCursors.resizeColumn,
      child: GestureDetector(
        key: const ValueKey('mac-sidebar-resize'),
        behavior: HitTestBehavior.translucent,
        excludeFromSemantics: true,
        onHorizontalDragUpdate: (details) => onDrag(details.globalPosition.dx),
        onHorizontalDragEnd: (_) => onEnd(),
      ),
    );
  }
}

/// A place in the window. Switching is instant, like other Mac sidebars.
class _PlacePage extends Page<Object?> {
  const _PlacePage({super.key, super.onPopInvoked, required this.child});

  final Widget child;

  @override
  Route<Object?> createRoute(BuildContext context) => PageRouteBuilder<Object?>(
        settings: this,
        transitionDuration: Duration.zero,
        reverseTransitionDuration: Duration.zero,
        pageBuilder: (context, _, __) => Builder(
          builder: (context) => EmbeddedPage(
            child: (ModalRoute.of(context)!.settings as _PlacePage).child,
          ),
        ),
      );
}

/// Library, Recent, and Settings stay alive, so returning to them keeps the
/// scroll position. Recent and Settings are built on the first visit.
class _BasePlaces extends StatefulWidget {
  const _BasePlaces({required this.location, required this.active});

  final MacLocation location;
  final bool active;

  @override
  State<_BasePlaces> createState() => _BasePlacesState();
}

class _BasePlacesState extends State<_BasePlaces> {
  final _visited = <int>{0};
  var _index = 0;

  @override
  Widget build(BuildContext context) {
    if (widget.active) {
      _index = switch (widget.location.place) {
        MacPlace.recent => 1,
        MacPlace.settings => 2,
        _ => 0,
      };
      _visited.add(_index);
    }
    return ColoredBox(
      color: OrbitColors.settingsBackground,
      child: Stack(
        fit: StackFit.expand,
        children: [
          for (final (index, screen) in const [
            LibraryScreen(),
            RecentScreen(),
            SettingsScreen(),
          ].indexed)
            if (_visited.contains(index))
              Offstage(
                key: ValueKey(index),
                offstage: index != _index,
                child: TickerMode(
                  enabled: widget.active && index == _index,
                  child: ExcludeFocus(
                    excluding: !widget.active || index != _index,
                    child: screen,
                  ),
                ),
              ),
        ],
      ),
    );
  }
}

class _MacToolbar extends ConsumerWidget {
  const _MacToolbar({
    required this.search,
    required this.searchFocus,
    required this.sidebarVisible,
    required this.besideWindowButtons,
    required this.onToggleSidebar,
    required this.onBack,
    required this.onForward,
    required this.onClearSearch,
  });

  final TextEditingController search;
  final FocusNode searchFocus;
  final bool sidebarVisible;
  final bool besideWindowButtons;
  final VoidCallback onToggleSidebar;
  final VoidCallback onBack;
  final VoidCallback onForward;
  final VoidCallback onClearSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final nav = ref.watch(macNavProvider);
    final location = nav.current;
    final inFolder =
        location.place == MacPlace.folder || location.place == MacPlace.folders;
    final timeline = location.place == MacPlace.recent ||
        location.place == MacPlace.category;
    final view = ref.watch(libraryViewProvider);
    final grid = inFolder ? view.grid : ref.watch(macTimelineGridProvider);

    void changeView(LibraryViewSettings settings) {
      ref.read(libraryViewProvider.notifier).state = settings;
      unawaited(LibraryViewStore(ref.read(databaseProvider)).save(settings));
    }

    // Mac toolbars keep their height, so very large text stops growing here.
    return MediaQuery.withClampedTextScaling(
      maxScaleFactor: 1.35,
      child: SizedBox(
        key: const ValueKey('mac-toolbar'),
        height: MacWindow.toolbarHeight,
        child: Stack(
          children: [
            const Positioned.fill(child: MacTitleBarSpace()),
            Positioned.fill(
              child: ValueListenableBuilder<bool>(
                valueListenable: MacWindow.fullScreen,
                builder: (context, fullScreen, child) => Padding(
                  padding: EdgeInsets.only(
                    left: besideWindowButtons && !fullScreen
                        ? MacWindow.buttonsWidth
                        : 12,
                    right: 12,
                  ),
                  child: child,
                ),
                child: Row(
                  children: [
                    _ToolbarButton(
                      key: const ValueKey('mac-toggle-sidebar'),
                      glyph: OrbitGlyph.menu,
                      tooltip: sidebarVisible
                          ? l10n.macHideSidebar
                          : l10n.macShowSidebar,
                      onPressed: onToggleSidebar,
                    ),
                    _ToolbarButton(
                      key: const ValueKey('mac-back'),
                      glyph: OrbitGlyph.chevronLeft,
                      tooltip: l10n.actionBack,
                      onPressed: nav.canGoBack ? onBack : null,
                    ),
                    _ToolbarButton(
                      key: const ValueKey('mac-forward'),
                      glyph: OrbitGlyph.chevronRight,
                      tooltip: l10n.macForward,
                      onPressed: nav.canGoForward ? onForward : null,
                    ),
                    const SizedBox(width: OrbitSpacing.two),
                    Expanded(
                      child: IgnorePointer(
                        child: Row(
                          children: [
                            Flexible(
                              child: Semantics(
                                header: true,
                                child: Text(
                                  _title(l10n, location),
                                  key: const ValueKey('mac-title'),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: cleanTitleStyle(context)
                                      ?.copyWith(fontSize: 15),
                                ),
                              ),
                            ),
                            const _SelectionCount(),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(width: OrbitSpacing.two),
                    if (inFolder || timeline)
                      _ToolbarButton(
                        key: const ValueKey('mac-view-toggle'),
                        glyph: grid ? OrbitGlyph.list : OrbitGlyph.grid,
                        tooltip: grid
                            ? l10n.libraryShowListTooltip
                            : l10n.libraryShowGridTooltip,
                        onPressed: () => inFolder
                            ? changeView(view.copyWith(grid: !grid))
                            : ref.read(macTimelineGridProvider.notifier).state =
                                !grid,
                      ),
                    if (inFolder || location.place == MacPlace.category)
                      LibrarySortButton(
                        settings: view,
                        onChanged: changeView,
                        size: _ToolbarButton.size,
                      ),
                    if (inFolder)
                      LibraryFilterButton(
                        settings: view,
                        onChanged: changeView,
                        size: _ToolbarButton.size,
                      ),
                    _AddButton(ref.read(macLibraryCommandsProvider)),
                    const SizedBox(width: OrbitSpacing.two),
                    _ToolbarSearch(
                      controller: search,
                      focusNode: searchFocus,
                      onOpen: () {
                        if (location.place == MacPlace.search) return;
                        ref
                            .read(macNavProvider.notifier)
                            .go(const MacLocation(MacPlace.search));
                      },
                      onClear: onClearSearch,
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _title(AppLocalizations l10n, MacLocation location) =>
      switch (location.place) {
        MacPlace.home => l10n.macHome,
        MacPlace.folders => l10n.homeFoldersTitle,
        MacPlace.folder => location.path.last.name,
        MacPlace.recent => l10n.tabRecent,
        MacPlace.favorites => l10n.favoritesTitle,
        MacPlace.archive => l10n.hiddenItemsTitle,
        MacPlace.tags => l10n.ocrTagsLabel,
        MacPlace.category => localizedFilterLabel(location.filter!, l10n),
        MacPlace.trash => l10n.settingsTrashTitle,
        MacPlace.storage => l10n.storageTitle,
        MacPlace.health => l10n.settingsHealthTitle,
        MacPlace.transfers => l10n.transfersTitle,
        MacPlace.search => l10n.librarySearchTooltip,
        MacPlace.settings => l10n.tabSettings,
      };
}

/// How many items are selected, once there are several.
class _SelectionCount extends ConsumerWidget {
  const _SelectionCount();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ValueListenableBuilder<MacFileSelection?>(
      valueListenable: ref.read(macCommandsProvider).files,
      builder: (context, files, _) => files == null
          ? const SizedBox.shrink()
          : ListenableBuilder(
              listenable: files,
              builder: (context, _) => files.count < 2
                  ? const SizedBox.shrink()
                  : Flexible(
                      child: Padding(
                        padding: const EdgeInsets.only(left: 10),
                        child: Text(
                          context.l10n.selectionCount(files.count),
                          key: const ValueKey('mac-selection-count'),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .bodySmall
                              ?.copyWith(color: OrbitColors.textSecondary),
                        ),
                      ),
                    ),
            ),
    );
  }
}

class _ToolbarButton extends StatelessWidget {
  const _ToolbarButton({
    super.key,
    required this.glyph,
    required this.tooltip,
    required this.onPressed,
  });

  static const double size = 32;

  final OrbitGlyph glyph;
  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(size),
        minimumSize: const Size.square(size),
        padding: EdgeInsets.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
      onPressed: onPressed,
      icon: OrbitIcon(
        glyph,
        size: 19,
        color: onPressed == null
            ? OrbitColors.textSecondary.withOpacity(0.4)
            : OrbitColors.textPrimary,
      ),
    );
  }
}

class _AddButton extends StatelessWidget {
  const _AddButton(this.commands);

  final MacLibraryCommands commands;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    PopupMenuItem<VoidCallback?> item(
      String key,
      OrbitGlyph glyph,
      String label,
      VoidCallback? action,
    ) =>
        PopupMenuItem(
          key: ValueKey(key),
          value: action,
          child: Row(
            children: [
              OrbitIcon(glyph, size: 20, color: OrbitColors.textSecondary),
              const SizedBox(width: OrbitSpacing.three),
              Text(label),
            ],
          ),
        );
    return SizedBox.square(
      dimension: _ToolbarButton.size,
      child: PopupMenuButton<VoidCallback?>(
        key: const ValueKey('mac-add'),
        tooltip: l10n.macAdd,
        padding: EdgeInsets.zero,
        icon: OrbitIcon(
          OrbitGlyph.add,
          size: 20,
          color: OrbitColors.textPrimary,
        ),
        onSelected: (action) => action?.call(),
        itemBuilder: (_) => [
          item(
            'mac-add-import',
            OrbitGlyph.file,
            l10n.libraryImport,
            commands.importFiles,
          ),
          item(
            'mac-add-folder',
            OrbitGlyph.folderPlus,
            l10n.libraryNewFolder,
            commands.newFolder,
          ),
        ],
      ),
    );
  }
}

class _ToolbarSearch extends StatelessWidget {
  const _ToolbarSearch({
    required this.controller,
    required this.focusNode,
    required this.onOpen,
    required this.onClear,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final VoidCallback onOpen;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final width = MediaQuery.sizeOf(context).width;
    final style = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          color: OrbitColors.textPrimary,
        );
    return CallbackShortcuts(
      bindings: {const SingleActivator(LogicalKeyboardKey.escape): onClear},
      child: ListenableBuilder(
        listenable: Listenable.merge([controller, focusNode]),
        builder: (context, _) => Container(
          width: width >= macSidebarBreakpoint ? 220 : 160,
          height: 30,
          padding: const EdgeInsets.only(left: 9),
          decoration: BoxDecoration(
            color: OrbitColors.settingsCard,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: focusNode.hasFocus
                  ? OrbitColors.accent
                  : OrbitColors.settingsCardBorder,
            ),
          ),
          child: Row(
            children: [
              OrbitIcon(
                OrbitGlyph.search,
                size: 15,
                color: OrbitColors.textSecondary,
              ),
              const SizedBox(width: 7),
              Expanded(
                child: TextField(
                  key: const ValueKey('mac-search'),
                  controller: controller,
                  focusNode: focusNode,
                  style: style,
                  textInputAction: TextInputAction.search,
                  decoration: InputDecoration(
                    hintText: l10n.searchHint,
                    hintStyle: style?.copyWith(
                      color: OrbitColors.textSecondary,
                    ),
                    isDense: true,
                    filled: false,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.zero,
                  ),
                  onTap: onOpen,
                ),
              ),
              if (controller.text.isNotEmpty)
                IconButton(
                  key: const ValueKey('mac-search-clear'),
                  tooltip: l10n.searchClearTooltip,
                  style: IconButton.styleFrom(
                    fixedSize: const Size.square(28),
                    minimumSize: const Size.square(28),
                    padding: EdgeInsets.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  onPressed: controller.clear,
                  icon: OrbitIcon(
                    OrbitGlyph.close,
                    size: 14,
                    color: OrbitColors.textSecondary,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
