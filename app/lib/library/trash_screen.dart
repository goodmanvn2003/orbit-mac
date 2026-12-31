import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core_models/models.dart';
import '../l10n/l10n.dart';
import '../mac/mac_folder_picker.dart';
import '../mac/mac_selection.dart';
import '../main.dart';
import '../ui/clean_surfaces.dart';
import '../ui/components.dart';
import '../ui/format.dart';
import '../ui/orbit_feedback.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../vault/telegram_sync.dart';
import '../vault/vault_service.dart';
import 'library_file_actions.dart' show vaultLocationFor;

class TrashScreen extends ConsumerStatefulWidget {
  const TrashScreen({super.key});

  @override
  ConsumerState<TrashScreen> createState() => _TrashScreenState();
}

class _TrashEntry {
  const _TrashEntry({
    required this.node,
    required this.location,
    required this.deletedMillis,
    this.size,
  });

  final OrbitNode node;
  final String location;
  final int? size;

  /// Items inside a folder went to Trash with it.
  final int deletedMillis;

  String get id => node.id;
  String get name => node.name;
}

enum _TrashSort { name, date, size }

class _TrashScreenState extends ConsumerState<TrashScreen> {
  static const _emptyBusyKey = '__empty__';
  static const _batchConfirmKey = '__batch__';

  List<_TrashEntry>? _entries;
  Object? _loadError;
  var _loading = true;
  var _generation = 0;
  final Set<String> _selected = <String>{};
  final Map<String, String> _busy = <String, String>{};
  final Set<String> _confirming = <String>{};
  String? _batchBusy;

  // Only on the Mac, instead of the selection mode.
  late final MacFileSelection? _files = orbitIsDesktop
      ? MacFileSelection(
          kind: MacFileKind.trash,
          onOpen: _openFolder,
          onChanged: () => unawaited(_reload()),
          onRestore: (ids) => _onSelected(ids, _restoreSelected),
          onPurge: (ids) => _onSelected(ids, _purgeSelected),
        )
      : null;

  Future<void> _onSelected(
    Set<String> ids,
    Future<void> Function() action,
  ) async {
    _commandIds = ids;
    try {
      await action();
    } finally {
      _commandIds = null;
    }
  }

  /// Items a Mac command is working on. The phone uses [_selected].
  Set<String>? _commandIds;

  // Only on the Mac: the open folder inside Trash, search, and sorting.
  List<OrbitNode> _path = const [];
  final _search = TextEditingController();
  var _sort = _TrashSort.name;

  /// The items on screen, after searching and sorting.
  List<_TrashEntry> get _visible {
    final entries = _entries ?? const <_TrashEntry>[];
    if (!orbitIsDesktop) return entries;
    final query = _search.text.trim().toLowerCase();
    int byName(_TrashEntry a, _TrashEntry b) =>
        a.name.toLowerCase().compareTo(b.name.toLowerCase());
    return [
      for (final entry in entries)
        if (entry.name.toLowerCase().contains(query)) entry,
    ]..sort((a, b) {
        // Newest and largest first.
        final order = switch (_sort) {
          _TrashSort.name => 0,
          _TrashSort.date => b.deletedMillis.compareTo(a.deletedMillis),
          _TrashSort.size => (b.size ?? 0).compareTo(a.size ?? 0),
        };
        return order != 0 ? order : byName(a, b);
      });
  }

  void _openFolder(String id) {
    final entry = _entries?.where((entry) => entry.id == id).firstOrNull;
    if (entry == null || entry.node.kind != NodeKind.folder) return;
    _show([..._path, entry.node]);
  }

  void _show(List<OrbitNode> path) {
    if (_batchBusy != null) return;
    _files?.clear();
    _search.clear();
    setState(() {
      _path = path;
      _entries = null;
      _loading = true;
    });
    unawaited(_reload());
  }

  @override
  void dispose() {
    _search.dispose();
    _files?.dispose();
    super.dispose();
  }

  void _toast(String message) {
    OrbitToast.showOn(
      ScaffoldMessenger.of(context),
      message,
      bottomOffset: _selected.isNotEmpty ? OrbitToast.barClearance : 0,
    );
  }

  @override
  void initState() {
    super.initState();
    _reload();
  }

  Future<List<_TrashEntry>> _loadTrash() async {
    final service = ref.read(vaultServiceProvider);
    final db = ref.read(databaseProvider);
    // The open folder may have been restored or deleted meanwhile.
    if (_path.isNotEmpty) {
      final open = await db.nodesByIds([for (final node in _path) node.id]);
      final top = open.where((node) => node.id == _path.first.id).firstOrNull;
      if (open.length != _path.length || !(top?.isDeleted ?? false)) {
        _path = const [];
      }
    }
    final items = _path.isEmpty
        ? await service.trash()
        : await db.childrenWithTrashed(_path.last.id);
    if (items.isEmpty) return const <_TrashEntry>[];
    if (!mounted) return const <_TrashEntry>[];
    final l10n = context.l10n;
    final byId = await db.ancestorNodesFor(
      items.map((node) => node.parentId),
    );
    final fileIds = [
      for (final node in items)
        if (node.kind == NodeKind.fileNode) node.id,
    ];
    final sizes = orbitIsDesktop
        ? await db.subtreeSizes([for (final node in items) node.id])
        : fileIds.isEmpty
            ? const <String, int>{}
            : await db.watchLatestSizesOf(fileIds).first;
    return [
      for (final node in items)
        _TrashEntry(
          node: node,
          location: vaultLocationFor(node.parentId, byId, l10n),
          size: sizes[node.id],
          deletedMillis: (node.deletedClock ?? _path.firstOrNull?.deletedClock)
                  ?.physicalMillis ??
              0,
        ),
    ];
  }

  Future<void> _reload() async {
    final generation = ++_generation;
    try {
      final entries = await _loadTrash();
      if (!mounted || generation != _generation) return;
      setState(() {
        _entries = entries;
        _loading = false;
        _loadError = null;
        final ids = {for (final entry in entries) entry.id};
        _selected.removeWhere((id) => !ids.contains(id));
      });
    } on Object catch (error) {
      if (!mounted || generation != _generation) return;
      setState(() {
        _entries = null;
        _loading = false;
        _loadError = error;
      });
    }
  }

  void _toggleSelected(String id) {
    HapticFeedback.selectionClick();
    setState(() {
      if (!_selected.add(id)) _selected.remove(id);
    });
  }

  void _clearSelection() {
    if (_selected.isEmpty) return;
    setState(_selected.clear);
  }

  bool _allSelected(List<_TrashEntry> entries) =>
      entries.isNotEmpty &&
      entries.every((entry) => _selected.contains(entry.id));

  void _toggleSelectAll(List<_TrashEntry> entries) {
    setState(() {
      if (_allSelected(entries)) {
        _selected.clear();
      } else {
        _selected
          ..clear()
          ..addAll([for (final entry in entries) entry.id]);
      }
    });
  }

  List<_TrashEntry> _selectedEntries() {
    final entries = _entries ?? const <_TrashEntry>[];
    return [
      for (final entry in entries)
        if ((_commandIds ?? _selected).contains(entry.id)) entry,
    ];
  }

  @override
  Widget build(BuildContext context) {
    Theme.of(context);
    final l10n = context.l10n;
    final entries = _entries == null ? null : _visible;
    final selecting = _selected.isNotEmpty;
    if (entries != null) {
      _files?.update([
        for (final entry in entries)
          (
            id: entry.id,
            name: entry.node.name,
            folder: entry.node.kind == NodeKind.folder,
            zip: false
          ),
      ]);
    }
    final embedded = EmbeddedPage.of(context);
    final emptyBusy = _busy.containsKey(_emptyBusyKey);
    final batchBusy = _batchBusy != null;
    return PopScope(
      canPop: !selecting,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _selected.isNotEmpty) _clearSelection();
      },
      child: ColoredBox(
        color: OrbitColors.settingsBackground,
        child: Scaffold(
          key: const ValueKey('trash-screen'),
          backgroundColor: Colors.transparent,
          bottomNavigationBar: selecting ? _batchBar(context) : null,
          body: SafeArea(
            bottom: !selecting,
            child: LayoutBuilder(
              builder: (context, constraints) {
                final inset = fileListInset(constraints.maxWidth);
                return Column(
                  children: [
                    // The Mac window has the title, and the bar has the button.
                    if (!(orbitIsDesktop && embedded))
                      Padding(
                        padding: EdgeInsets.fromLTRB(
                          OrbitSpacing.page + inset,
                          10,
                          OrbitSpacing.page + inset,
                          14,
                        ),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            minHeight: CleanMetrics.headerHeight,
                          ),
                          child: Stack(
                            alignment: Alignment.center,
                            children: [
                              Align(
                                alignment: Alignment.centerLeft,
                                child: selecting
                                    ? CleanCircleButton(
                                        key: const ValueKey('selection-close'),
                                        glyph: OrbitGlyph.close,
                                        tooltip: l10n.actionCloseSelection,
                                        onPressed: _clearSelection,
                                      )
                                    : embedded
                                        ? const SizedBox.shrink()
                                        : CleanCircleButton(
                                            glyph: OrbitGlyph.chevronLeft,
                                            tooltip: l10n.actionBack,
                                            onPressed: () =>
                                                Navigator.of(context)
                                                    .maybePop(),
                                          ),
                              ),
                              if (selecting || !embedded)
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: selecting ? 92 : 56,
                                  ),
                                  child: Semantics(
                                    header: true,
                                    child: Text(
                                      selecting
                                          ? l10n
                                              .selectionCount(_selected.length)
                                          : l10n.settingsTrashTitle,
                                      key: selecting
                                          ? const ValueKey(
                                              'trash-selection-count')
                                          : null,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: selecting
                                          ? orbitTabularStyle(
                                              cleanTitleStyle(context),
                                            )
                                          : cleanTitleStyle(context),
                                    ),
                                  ),
                                ),
                              Align(
                                alignment: Alignment.centerRight,
                                child: selecting
                                    ? TextButton(
                                        key: const ValueKey(
                                          'selection-select-all',
                                        ),
                                        onPressed: entries == null ||
                                                entries.isEmpty
                                            ? null
                                            : () => _toggleSelectAll(entries),
                                        child: Text(
                                          entries != null &&
                                                  _allSelected(entries)
                                              ? l10n.actionClearAll
                                              : l10n.actionSelectAll,
                                          style: TextStyle(
                                            color: OrbitColors.accent,
                                            fontWeight: FontWeight.w600,
                                          ),
                                        ),
                                      )
                                    : (_path.isEmpty &&
                                            (_entries?.isNotEmpty ?? false))
                                        ? _emptyTrashButton(
                                            l10n,
                                            emptyBusy: emptyBusy,
                                            batchBusy: batchBusy,
                                          )
                                        : const SizedBox.shrink(),
                              ),
                            ],
                          ),
                        ),
                      ),
                    // Outside the list, where clicks and drags select items.
                    if (orbitIsDesktop &&
                        entries != null &&
                        (_entries!.isNotEmpty || _path.isNotEmpty))
                      Padding(
                        padding: EdgeInsets.symmetric(
                          horizontal: OrbitSpacing.page + inset,
                        ),
                        child: _macBar(entries),
                      ),
                    Expanded(
                      child: _loading
                          ? const Center(
                              child: OrbitLoadingBlock(
                                key: ValueKey('trash-loading'),
                              ),
                            )
                          : _loadError != null
                              ? _errorBody(context)
                              : entries == null ||
                                      (_entries!.isEmpty && _path.isEmpty)
                                  ? CleanEmptyCard(
                                      key: const ValueKey('trash-empty-state'),
                                      glyph: OrbitGlyph.trash,
                                      title: l10n.trashEmptyTitle,
                                      body: l10n.trashEmptyBody,
                                    )
                                  : MacFileArea(
                                      files: _files,
                                      child: CustomScrollView(
                                        key: const ValueKey('trash-content'),
                                        slivers: [
                                          if (!orbitIsDesktop)
                                            SliverPadding(
                                              padding: EdgeInsets.fromLTRB(
                                                OrbitSpacing.page + inset,
                                                2,
                                                OrbitSpacing.page + inset,
                                                0,
                                              ),
                                              sliver: SliverToBoxAdapter(
                                                child: Padding(
                                                  padding:
                                                      const EdgeInsets.fromLTRB(
                                                          10, 0, 4, 10),
                                                  child: _count(entries),
                                                ),
                                              ),
                                            ),
                                          if (entries.isEmpty)
                                            SliverToBoxAdapter(
                                              child: Padding(
                                                padding: const EdgeInsets.all(
                                                    OrbitSpacing.six),
                                                child: Text(
                                                  _entries!.isEmpty
                                                      ? l10n.trashFolderEmpty
                                                      : l10n
                                                          .searchNoMatchesTitle,
                                                  key: const ValueKey(
                                                      'trash-none'),
                                                  textAlign: TextAlign.center,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .bodyMedium
                                                      ?.copyWith(
                                                          color: OrbitColors
                                                              .textSecondary),
                                                ),
                                              ),
                                            )
                                          else
                                            CleanSliverList(
                                              padding: EdgeInsets.fromLTRB(
                                                OrbitSpacing.page + inset,
                                                0,
                                                OrbitSpacing.page + inset,
                                                36,
                                              ),
                                              dividerIndent: 72,
                                              itemCount: entries.length,
                                              itemBuilder: (context, index) =>
                                                  macFileTile(
                                                files: _files,
                                                id: entries[index].id,
                                                selected: _selected.contains(
                                                    entries[index].id),
                                                builder: (selected) => _row(
                                                  context,
                                                  entries[index],
                                                  selected,
                                                ),
                                              ),
                                            ),
                                        ],
                                      ),
                                    ),
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  Widget _count(List<_TrashEntry> entries) => Text(
        _countLabel(entries),
        key: const ValueKey(
          'trash-count',
        ),
        style: orbitTabularStyle(
          Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: OrbitColors.textSecondary,
              ),
        ),
      );

  String _countLabel(List<_TrashEntry> entries) {
    final count = context.l10n.itemsCount(entries.length);
    return orbitIsDesktop ? '$count · ${formatBytes(_bytes(entries))}' : count;
  }

  int _bytes(List<_TrashEntry> entries) =>
      entries.fold(0, (sum, entry) => sum + (entry.size ?? 0));

  /// The count, search, sorting, and the way back out of a folder.
  Widget _macBar(List<_TrashEntry> entries) {
    final l10n = context.l10n;
    final small = Theme.of(context).textTheme.bodyMedium?.copyWith(
          fontSize: 13,
          color: OrbitColors.textPrimary,
        );
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 0, 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_path.isNotEmpty)
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                TextButton(
                  key: const ValueKey('trash-crumb-top'),
                  onPressed: () => _show(const []),
                  child: Text(l10n.settingsTrashTitle),
                ),
                for (final (index, node) in _path.indexed) ...[
                  OrbitIcon(
                    OrbitGlyph.chevronRight,
                    size: 12,
                    color: OrbitColors.textSecondary,
                  ),
                  TextButton(
                    key: ValueKey('trash-crumb-${node.id}'),
                    onPressed: index == _path.length - 1
                        ? null
                        : () => _show(_path.sublist(0, index + 1)),
                    child: Text(node.name),
                  ),
                ],
              ],
            ),
          Row(
            children: [
              Expanded(child: _count(entries)),
              SizedBox(
                width: 200,
                child: TextField(
                  key: const ValueKey('trash-search'),
                  controller: _search,
                  onChanged: (_) => setState(() {}),
                  style: small,
                  decoration: InputDecoration(
                    isDense: true,
                    hintText: l10n.trashSearchHint,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                  ),
                ),
              ),
              PopupMenuButton<_TrashSort>(
                key: const ValueKey('trash-sort'),
                tooltip: l10n.librarySortTooltip,
                initialValue: _sort,
                onSelected: (sort) => setState(() => _sort = sort),
                icon: OrbitIcon(
                  OrbitGlyph.sort,
                  size: 18,
                  color: OrbitColors.textPrimary,
                ),
                itemBuilder: (_) => [
                  for (final (sort, label) in [
                    (_TrashSort.name, l10n.libraryRenameNameLabel),
                    (_TrashSort.date, l10n.trashDateDeleted),
                    (_TrashSort.size, l10n.detailsSize),
                  ])
                    PopupMenuItem(
                      key: ValueKey('trash-sort-${sort.name}'),
                      value: sort,
                      height: 32,
                      child: Text(label, style: small),
                    ),
                ],
              ),
              if (_path.isEmpty && EmbeddedPage.of(context))
                _emptyTrashButton(
                  l10n,
                  emptyBusy: _busy.containsKey(_emptyBusyKey),
                  batchBusy: _batchBusy != null,
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _emptyTrashButton(
    AppLocalizations l10n, {
    required bool emptyBusy,
    required bool batchBusy,
  }) {
    // Compact controls are for the Mac only.
    final size = orbitIsDesktop ? 34.0 : 48.0;
    return SizedBox(
      width: size,
      height: size,
      child: Material(
        color: OrbitColors.settingsSubtleButton,
        shape: CircleBorder(
          side: BorderSide(color: OrbitColors.settingsCardBorder),
        ),
        clipBehavior: Clip.antiAlias,
        child: IconButton(
          key: const ValueKey('trash-empty'),
          tooltip: l10n.trashEmptyAction,
          constraints: BoxConstraints.tightFor(width: size, height: size),
          padding: EdgeInsets.zero,
          onPressed: emptyBusy || batchBusy ? null : _emptyTrash,
          icon: emptyBusy
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : OrbitIcon(
                  OrbitGlyph.trash,
                  size: 20,
                  color: OrbitColors.textPrimary,
                ),
        ),
      ),
    );
  }

  Widget _errorBody(BuildContext context) {
    final l10n = context.l10n;
    return CleanEmptyCard(
      key: const ValueKey('trash-error-view'),
      glyph: OrbitGlyph.alert,
      iconColor: OrbitColors.danger,
      title: l10n.trashLoadFailed,
      body: l10n.trashEmptyBody,
      primaryKey: const ValueKey('trash-retry'),
      primaryLabel: l10n.actionRetry,
      onPrimary: () {
        setState(() {
          _loading = true;
          _loadError = null;
        });
        _reload();
      },
    );
  }

  Widget _batchBar(BuildContext context) {
    final l10n = context.l10n;
    final busy = _batchBusy != null;
    return Container(
      key: const ValueKey('selection-bar'),
      decoration: BoxDecoration(
        color: OrbitColors.settingsCard,
        border: Border(
          top: BorderSide(color: OrbitColors.settingsCardBorder),
        ),
      ),
      child: SafeArea(
        top: false,
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(
            horizontal: OrbitSpacing.three,
            vertical: OrbitSpacing.two,
          ),
          child: Row(
            children: [
              TextButton.icon(
                key: const ValueKey('trash-batch-restore'),
                onPressed: busy ? null : _restoreSelected,
                icon: _batchBusy == 'restore'
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const OrbitIcon(OrbitGlyph.restore, size: 19),
                label: Text(l10n.actionRestore),
              ),
              TextButton.icon(
                key: const ValueKey('trash-batch-purge'),
                onPressed: busy ? null : _purgeSelected,
                style: TextButton.styleFrom(
                  foregroundColor: OrbitColors.danger,
                ),
                icon: _batchBusy == 'purge'
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const OrbitIcon(OrbitGlyph.trash, size: 19),
                label: Text(l10n.trashPurge),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _row(BuildContext context, _TrashEntry entry, bool selected) {
    final theme = Theme.of(context);
    final l10n = context.l10n;
    final node = entry.node;
    final folder = node.kind == NodeKind.folder;
    final loadThumbnail = ref.read(vaultServiceProvider).thumbnailEntryFor;
    final busyAction = _busy[node.id];
    final emptyBusy = _busy.containsKey(_emptyBusyKey);
    final busy = busyAction != null || _batchBusy != null || emptyBusy;
    final size = entry.size == null ? '—' : formatBytes(entry.size!);
    final sizeLabel = !folder
        ? size
        : orbitIsDesktop
            ? '${l10n.commonFolder} · $size'
            : l10n.commonFolder;
    return Material(
      key: ValueKey('trash-row-${node.id}'),
      type: MaterialType.transparency,
      child: Ink(
        color: selected ? OrbitColors.accentSoft : Colors.transparent,
        child: InkWell(
          onTap: _files == null ? null : () => _files.tap(node.id),
          onLongPress:
              busy || _files != null ? null : () => _toggleSelected(node.id),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              OrbitSpacing.two,
              OrbitSpacing.three,
              OrbitSpacing.three,
              OrbitSpacing.two,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (_files == null)
                      Semantics(
                        label: node.name,
                        child: Checkbox(
                          key: ValueKey('trash-check-${node.id}'),
                          value: selected,
                          onChanged:
                              busy ? null : (_) => _toggleSelected(node.id),
                        ),
                      ),
                    const SizedBox(width: OrbitSpacing.one),
                    if (folder)
                      TypeTile(name: node.name, folder: true, size: 44)
                    else
                      FileTile(
                        nodeId: node.id,
                        name: node.name,
                        size: 44,
                        loadThumbnail: loadThumbnail,
                      ),
                    const SizedBox(width: OrbitSpacing.three),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            node.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: OrbitColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            '$sizeLabel · ${l10n.trashDeletedOn(formatFullDate(entry.deletedMillis, l10n: l10n))}',
                            style: orbitTabularStyle(
                              theme.textTheme.bodySmall?.copyWith(
                                color: OrbitColors.textSecondary,
                              ),
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            entry.location,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: OrbitColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: OrbitSpacing.one),
                Wrap(
                  alignment: WrapAlignment.end,
                  spacing: OrbitSpacing.one,
                  children: [
                    TextButton.icon(
                      key: ValueKey('trash-restore-${node.id}'),
                      onPressed: busy ? null : () => _restore(entry),
                      icon: busyAction == 'restore'
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const OrbitIcon(OrbitGlyph.restore, size: 18),
                      label: Text(l10n.actionRestore),
                    ),
                    TextButton.icon(
                      key: ValueKey('trash-purge-${node.id}'),
                      onPressed: busy ? null : () => _purge(entry),
                      style: TextButton.styleFrom(
                        foregroundColor: OrbitColors.danger,
                      ),
                      icon: busyAction == 'purge'
                          ? const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const OrbitIcon(OrbitGlyph.trash, size: 18),
                      label: Text(l10n.trashPurge),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// How to put items back where they were. When that folder is in Trash or
  /// gone, asks whether to restore it too or to choose another place. Returns
  /// null on cancel.
  Future<Future<void> Function()?> _planRestore(
    List<_TrashEntry> entries,
  ) async {
    final service = ref.read(vaultServiceProvider);
    final db = ref.read(databaseProvider);
    final above = await db.ancestorNodesFor(
      entries.map((entry) => entry.node.parentId),
    );
    final trashed = <String>[];
    var homeless = 0;
    var gone = false;
    for (final entry in entries) {
      final folders = <String>[];
      final seen = <String>{};
      var missing = false;
      for (var id = entry.node.parentId; id != null && seen.add(id);) {
        final folder = above[id];
        if (folder == null) {
          missing = true;
          break;
        }
        if (folder.deletedPhysical != null) folders.add(id);
        id = folder.parentId;
      }
      if (missing || folders.isNotEmpty) homeless++;
      gone = gone || missing;
      trashed.addAll(folders);
    }
    final ids = [for (final entry in entries) entry.id];
    if (homeless == 0) return () => service.restoreMany(ids);
    if (!mounted) return null;
    final l10n = context.l10n;
    final choose = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('trash-restore-where'),
        backgroundColor: OrbitColors.settingsCard,
        surfaceTintColor: Colors.transparent,
        title: Text(l10n.trashRestoreAskTitle),
        content: Text(gone ? l10n.trashRestoreGone : l10n.trashRestoreInTrash),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(l10n.actionCancel),
          ),
          if (!gone)
            TextButton(
              key: const ValueKey('trash-restore-folder'),
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(l10n.trashRestoreFolderToo),
            ),
          FilledButton(
            key: const ValueKey('trash-restore-choose'),
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l10n.trashRestoreChoose),
          ),
        ],
      ),
    );
    if (choose == null || !mounted) return null;
    if (!choose) {
      return () => service.restoreMany([...trashed.reversed, ...ids]);
    }
    final rows = await db.nodeRowsByIds(ids);
    if (!mounted) return null;
    final folder = await pickMacRestoreFolder(context, rows);
    if (folder == null) return null;
    return () async {
      final from = await service.placesOf(ids);
      await service.changePlaces(from, {
        for (final MapEntry(key: id, value: place) in from.entries)
          id: (parentId: folder.id, name: place.name, deleted: false),
      });
    };
  }

  Future<void> _restore(_TrashEntry entry) async {
    if (_busy.containsKey(entry.id) || _batchBusy != null) return;
    final l10n = context.l10n;
    final service = ref.read(vaultServiceProvider);
    final restore = orbitIsDesktop
        ? await _planRestore([entry])
        : () => service.restoreNode(entry.id);
    if (restore == null || !mounted) return;
    setState(() => _busy[entry.id] = 'restore');
    try {
      await restore();
      if (!mounted) return;
      setState(() => _selected.remove(entry.id));
      _toast(l10n.libraryRestored(entry.name));
    } on VaultServiceException catch (error) {
      if (mounted) _toast(localizeMessage(l10n, error.message));
    } on Object {
      if (mounted) _toast(l10n.libraryRestoreFailed);
    } finally {
      if (mounted) {
        setState(() => _busy.remove(entry.id));
        await _reload();
      }
    }
  }

  Future<void> _purgeForGood(List<_TrashEntry> entries) async {
    final service = ref.read(vaultServiceProvider);
    // Items inside a trashed folder have no mark of their own yet.
    await service.deleteMany([
      for (final entry in entries)
        if (!entry.node.isDeleted) entry.id,
    ]);
    await service.purgeMany([for (final entry in entries) entry.id]);
  }

  /// Permanent deletion also covers the copy on Telegram, if there is one.
  String _withRemoteNote(String body, List<_TrashEntry> entries) {
    if (orbitIsDesktop) {
      final size = formatBytes(_bytes(entries));
      body = '$body ${context.l10n.trashTotalSize(size)}';
    }
    // Read here so that it is running whichever vault is open.
    final remote = ref.read(remoteDeletionsProvider) != null ||
        (ref.read(syncStatusProvider).valueOrNull?.phase ?? SyncPhase.off) !=
            SyncPhase.off;
    return remote ? '$body\n\n${context.l10n.trashDeleteRemoteNote}' : body;
  }

  Future<void> _purge(_TrashEntry entry) async {
    if (_busy.containsKey(entry.id) ||
        _confirming.contains(entry.id) ||
        _batchBusy != null) {
      return;
    }
    final l10n = context.l10n;
    _confirming.add(entry.id);
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('trash-purge-dialog'),
      confirmKey: const ValueKey('trash-purge-confirm'),
      cancelKey: const ValueKey('trash-purge-cancel'),
      title: l10n.trashDeleteConfirmTitle,
      body: _withRemoteNote(l10n.trashDeleteConfirmBody(entry.name), [entry]),
      confirmLabel: l10n.actionDelete,
      destructive: true,
    );
    _confirming.remove(entry.id);
    if (!confirmed || !mounted) return;
    setState(() => _busy[entry.id] = 'purge');
    try {
      await _purgeForGood([entry]);
      if (!mounted) return;
      setState(() => _selected.remove(entry.id));
      _toast(l10n.trashDeleted(entry.name));
    } on VaultServiceException catch (error) {
      if (mounted) _toast(localizeMessage(l10n, error.message));
    } on Object {
      if (mounted) _toast(l10n.trashPurgeFailed);
    } finally {
      if (mounted) {
        setState(() => _busy.remove(entry.id));
        await _reload();
      }
    }
  }

  Future<void> _emptyTrash() async {
    if (_busy.containsKey(_emptyBusyKey) ||
        _confirming.contains(_emptyBusyKey)) {
      return;
    }
    final l10n = context.l10n;
    final count = _entries?.length ?? 0;
    _confirming.add(_emptyBusyKey);
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('trash-empty-dialog'),
      confirmKey: const ValueKey('trash-empty-confirm'),
      cancelKey: const ValueKey('trash-empty-cancel'),
      title: l10n.trashEmptyConfirmTitle,
      body: _withRemoteNote(
        l10n.trashEmptyConfirmBody(l10n.itemsCount(count)),
        _entries ?? const [],
      ),
      confirmLabel: l10n.trashEmptyAction,
      destructive: true,
    );
    _confirming.remove(_emptyBusyKey);
    if (!confirmed || !mounted) return;
    setState(() => _busy[_emptyBusyKey] = 'empty');
    try {
      await ref.read(vaultServiceProvider).emptyTrash();
      if (!mounted) return;
      setState(_selected.clear);
      _toast(l10n.trashEmptied);
    } on VaultServiceException catch (error) {
      if (mounted) _toast(localizeMessage(l10n, error.message));
    } on Object {
      if (mounted) _toast(l10n.trashEmptyFailed);
    } finally {
      if (mounted) {
        setState(() => _busy.remove(_emptyBusyKey));
        await _reload();
      }
    }
  }

  Future<void> _restoreSelected() async {
    if (_batchBusy != null) return;
    final entries = _selectedEntries();
    if (entries.isEmpty) return;
    final l10n = context.l10n;
    final service = ref.read(vaultServiceProvider);
    final restore = orbitIsDesktop
        ? await _planRestore(entries)
        : () => service.restoreMany([for (final entry in entries) entry.id]);
    if (restore == null || !mounted) return;
    setState(() => _batchBusy = 'restore');
    try {
      await restore();
      if (!mounted) return;
      _toast(
        entries.length == 1
            ? l10n.libraryRestored(entries.single.name)
            : l10n.restoredCountItems(entries.length),
      );
      setState(_selected.clear);
    } on VaultServiceException catch (error) {
      if (mounted) _toast(localizeMessage(l10n, error.message));
    } on Object {
      if (mounted) _toast(l10n.libraryRestoreFailed);
    } finally {
      if (mounted) {
        setState(() => _batchBusy = null);
        await _reload();
      }
    }
  }

  Future<void> _purgeSelected() async {
    if (_batchBusy != null || _confirming.contains(_batchConfirmKey)) return;
    final entries = _selectedEntries();
    if (entries.isEmpty) return;
    final l10n = context.l10n;
    _confirming.add(_batchConfirmKey);
    final confirmed = await OrbitConfirmDialog.show(
      context,
      key: const ValueKey('trash-batch-purge-dialog'),
      confirmKey: const ValueKey('trash-batch-purge-confirm'),
      cancelKey: const ValueKey('trash-batch-purge-cancel'),
      title: l10n.trashDeleteConfirmTitle,
      body: _withRemoteNote(
        entries.length == 1
            ? l10n.trashDeleteConfirmBody(entries.single.name)
            : l10n.trashPurgeSelectedBody(entries.length),
        entries,
      ),
      confirmLabel: l10n.actionDelete,
      destructive: true,
    );
    _confirming.remove(_batchConfirmKey);
    if (!confirmed || !mounted) return;
    setState(() => _batchBusy = 'purge');
    try {
      await _purgeForGood(entries);
      if (!mounted) return;
      _toast(
        entries.length == 1
            ? l10n.trashDeleted(entries.single.name)
            : l10n.trashDeletedCount(entries.length),
      );
      setState(_selected.clear);
    } on VaultServiceException catch (error) {
      if (mounted) _toast(localizeMessage(l10n, error.message));
    } on Object {
      if (mounted) _toast(l10n.trashPurgeFailed);
    } finally {
      if (mounted) {
        setState(() => _batchBusy = null);
        await _reload();
      }
    }
  }
}
