import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../app_shell.dart';
import '../db/database.dart';
import '../health/health_screen.dart';
import '../l10n/l10n.dart';
import '../library/category_screen.dart';
import '../library/favorites_screen.dart';
import '../library/hidden_items_screen.dart';
import '../library/library_screen.dart';
import '../library/library_view_controls.dart';
import '../library/library_view_store.dart';
import '../library/recent_screen.dart';
import '../library/search_screen.dart';
import '../library/storage_screen.dart';
import '../library/tags_screen.dart';
import '../library/transfers_screen.dart';
import '../library/trash_screen.dart';
import '../main.dart';
import '../settings/settings_screen.dart';
import '../ui/clean_surfaces.dart';
import '../ui/format.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../updates/update_controller.dart';
import 'mac_nav.dart';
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

  @override
  void initState() {
    super.initState();
    _search
      ..text = ref.read(macNavProvider).current.query
      ..addListener(_onSearchText);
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
          onToggleSidebar: () {
            if (wide) {
              _setPrefs(
                MacSidebarPrefs(width: _prefs.width, hidden: !_prefs.hidden),
              );
            } else {
              setState(() => _overlaySidebar = !_overlaySidebar);
            }
          },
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
                          child: _BasePlaces(
                            location: entry.location,
                            active: page == null,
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
