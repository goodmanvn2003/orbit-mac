import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database.dart';
import '../core_models/models.dart';
import '../l10n/l10n.dart';
import '../library/library_file_actions.dart';
import '../library/recent_screen.dart';
import '../library/rewind_screen.dart';
import '../main.dart';
import '../telegram_gateway/local_gateway.dart';
import '../transfers/transfer_ui.dart';
import '../ui/format.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../vault/remote_deletions.dart';
import '../vault/telegram_sync.dart';
import 'mac_drag.dart';
import 'mac_import.dart';
import 'mac_nav.dart';
import 'mac_window.dart';

const _maxSidebarFolders = 200;

final _topFoldersProvider = StreamProvider.autoDispose<List<NodeRow>>(
  // Folders sort before files, so the first page holds them all.
  (ref) => ref
      .watch(databaseProvider)
      .watchChildrenPageWithMeta(null, limit: _maxSidebarFolders)
      .map(
        (page) => [
          for (final entry in page)
            if (entry.row.kind == NodeKind.folder.index) entry.row,
        ],
      ),
);

final _trashCountProvider = StreamProvider.autoDispose<int>((ref) {
  final db = ref.watch(databaseProvider);
  final vault = ref.watch(vaultServiceProvider);
  return db
      .customSelect(
        'SELECT COUNT(*) AS n, MAX(deleted_physical) AS at FROM nodes '
        'WHERE deleted_physical IS NOT NULL',
        readsFrom: {db.nodes},
      )
      .watchSingle()
      // Same rule as the Trash page: a folder counts once.
      .asyncMap((_) async => (await vault.trash()).length)
      .distinct();
});

const _categories = [
  FileFilter.images,
  FileFilter.videos,
  FileFilter.audio,
  FileFilter.documents,
  FileFilter.other,
];

/// The Mac window's one sidebar.
class MacSidebar extends ConsumerWidget {
  const MacSidebar({
    super.key,
    required this.onOpen,
    required this.onRewind,
    this.belowToolbar = false,
  });

  final ValueChanged<MacLocation> onOpen;
  final ValueChanged<RewindScreen> onRewind;

  /// Opened over the files, so the window buttons are not above it.
  final bool belowToolbar;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Theme.of(context);
    final l10n = context.l10n;
    final current = ref.watch(macNavProvider.select((nav) => nav.current));
    final hidden =
        ref.watch(nodeHiddenIdsProvider).valueOrNull ?? const <String>{};
    final folders =
        ref.watch(_topFoldersProvider).valueOrNull ?? const <NodeRow>[];
    final trash = ref.watch(_trashCountProvider).valueOrNull ?? 0;

    Widget place(MacPlace place, OrbitGlyph glyph, String label, {int? count}) {
      return _SidebarRow(
        key: ValueKey('mac-sidebar-${place.name}'),
        glyph: glyph,
        label: label,
        count: count,
        selected: current.place == place,
        onTap: () => onOpen(MacLocation(place)),
      );
    }

    return ColoredBox(
      key: const ValueKey('mac-sidebar'),
      color: OrbitColors.settingsCard,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (!belowToolbar)
              const MacTitleBarSpace(height: MacWindow.toolbarHeight),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
                children: [
                  _SectionLabel(l10n.tabLibrary),
                  place(MacPlace.home, OrbitGlyph.library, l10n.macHome),
                  place(MacPlace.recent, OrbitGlyph.recent, l10n.tabRecent),
                  place(
                    MacPlace.favorites,
                    OrbitGlyph.star,
                    l10n.favoritesTitle,
                  ),
                  place(MacPlace.tags, OrbitGlyph.tag, l10n.ocrTagsLabel),
                  place(
                    MacPlace.archive,
                    OrbitGlyph.archive,
                    l10n.hiddenItemsTitle,
                  ),
                  _SectionLabel(l10n.homeCategoriesTitle),
                  for (final filter in _categories)
                    _SidebarRow(
                      key: ValueKey('mac-sidebar-category-${filter.name}'),
                      glyph: pinnedCategoryGlyph(filter),
                      label: localizedFilterLabel(filter, l10n),
                      selected: current.filter == filter,
                      onTap: () => onOpen(MacLocation.category(filter)),
                    ),
                  _SectionLabel(l10n.homeFoldersTitle),
                  MacDropTarget(
                    drop: const MacDrop.folder(null),
                    onHover: () => onOpen(const MacLocation(MacPlace.folders)),
                    child: place(
                      MacPlace.folders,
                      OrbitGlyph.folder,
                      l10n.filterAll,
                    ),
                  ),
                  for (final folder in folders)
                    if (!hidden.contains(folder.id))
                      MacDropTarget(
                        drop: MacDrop.folder(folder.id),
                        onHover: () => onOpen(
                          MacLocation.folder(
                            [FolderCrumb(id: folder.id, name: folder.name)],
                          ),
                        ),
                        child: _SidebarRow(
                          key: ValueKey('mac-sidebar-folder-${folder.id}'),
                          glyph: OrbitGlyph.folder,
                          label: folder.name,
                          selected: current.path.isNotEmpty &&
                              current.path.first.id == folder.id,
                          onTap: () => onOpen(
                            MacLocation.folder(
                              [FolderCrumb(id: folder.id, name: folder.name)],
                            ),
                          ),
                        ),
                      ),
                  _SectionLabel(l10n.utilitiesTitle),
                  MacDropTarget(
                    drop: const MacDrop.trash(),
                    child: place(
                      MacPlace.trash,
                      OrbitGlyph.trash,
                      l10n.settingsTrashTitle,
                      count: trash,
                    ),
                  ),
                  place(
                    MacPlace.storage,
                    OrbitGlyph.storage,
                    l10n.storageTitle,
                  ),
                  place(
                    MacPlace.health,
                    OrbitGlyph.shieldCheck,
                    l10n.settingsHealthTitle,
                  ),
                  if (current.place == MacPlace.folder)
                    _SidebarRow(
                      key: const ValueKey('mac-sidebar-rewind'),
                      glyph: OrbitGlyph.history,
                      label: l10n.libraryRewindThisFolder,
                      onTap: () => onRewind(
                        RewindScreen(
                          folderId: current.folderId,
                          folderName: current.path.last.name,
                        ),
                      ),
                    ),
                  place(
                    MacPlace.settings,
                    OrbitGlyph.settings,
                    l10n.tabSettings,
                  ),
                ],
              ),
            ),
            const MacImportBar(),
            _SyncStatusRow(
              selected: current.place == MacPlace.transfers,
              onTap: () => onOpen(const MacLocation(MacPlace.transfers)),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty title bar area. Double-clicking it zooms the window, as on any Mac
/// window; [MacWindowFrame] handles dragging.
class MacTitleBarSpace extends StatelessWidget {
  const MacTitleBarSpace({super.key, this.height});

  final double? height;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      excludeFromSemantics: true,
      onDoubleTap: MacWindow.titleBarDoubleClick,
      child: SizedBox(height: height),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(8, 14, 8, 4),
      child: Semantics(
        header: true,
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: OrbitColors.textSecondary,
              ),
        ),
      ),
    );
  }
}

class _SidebarRow extends StatelessWidget {
  const _SidebarRow({
    super.key,
    required this.glyph,
    required this.label,
    required this.onTap,
    this.selected = false,
    this.count,
  });

  final OrbitGlyph glyph;
  final String label;
  final VoidCallback onTap;
  final bool selected;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final color = selected ? OrbitColors.accent : OrbitColors.textPrimary;
    final radius = BorderRadius.circular(8);
    final count = this.count ?? 0;
    return MergeSemantics(
      child: Semantics(
        button: true,
        selected: selected,
        child: Material(
          color: selected ? OrbitColors.accentSoft : Colors.transparent,
          borderRadius: radius,
          child: InkWell(
            borderRadius: radius,
            onTap: onTap,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 32),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  children: [
                    OrbitIcon(glyph, size: 17, color: color),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              fontSize: 13,
                              fontWeight:
                                  selected ? FontWeight.w600 : FontWeight.w500,
                              color: color,
                            ),
                      ),
                    ),
                    if (count > 0)
                      Text(
                        '$count',
                        style: orbitTabularStyle(
                          Theme.of(context).textTheme.bodySmall?.copyWith(
                                fontSize: 12,
                                color: OrbitColors.textSecondary,
                              ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Always at the bottom: a ZIP being built, then imports and uploads, then
/// anything that failed, then sync.
class _SyncStatusRow extends ConsumerWidget {
  const _SyncStatusRow({required this.selected, required this.onTap});

  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = context.l10n;
    final zip = ref.watch(zipProgressProvider);
    final jobs = ref.watch(transferJobsProvider).valueOrNull ?? const [];
    // A vault that lives on Telegram has no separate sync to be off.
    final onTelegram = ref.watch(telegramGatewayProvider) is! LocalGateway;
    final importing = ref.watch(macImportProvider.select((i) => i != null));
    // In a local vault, the import's own bar shows the same work.
    final pill = zip == null && (onTelegram || !importing)
        ? transferPillInfo(jobs)
        : null;
    final failed = jobs.any((job) => job.state == JobState.failed.index);
    final sync = ref.watch(syncStatusProvider).valueOrNull ??
        const SyncStatus(SyncPhase.off);
    final syncing = sync.phase == SyncPhase.syncing;
    final attention = failed || sync.phase == SyncPhase.needsAttention;
    final deletion = ref.watch(remoteDeletionStatusProvider).valueOrNull;
    final deleting = deletion?.phase == RemoteDeletionPhase.deleting;
    final busy = zip != null || pill != null;
    final label = zip != null
        ? l10n.macCompressing
        : pill != null
            ? onTelegram
                ? l10n.transfersPillLabel(pill.count, pill.percent)
                // Only into the vault on this Mac. Sync comes after.
                : l10n.macAddingFiles(pill.count, pill.percent)
            : failed
                ? l10n.syncStatusAttention
                : deletion != null
                    ? switch (deletion.phase) {
                        RemoteDeletionPhase.deleting => l10n.macDeletingRemote,
                        RemoteDeletionPhase.waiting => l10n.macDeleteWaiting,
                        RemoteDeletionPhase.kept => l10n.macDeleteKept,
                      }
                    : switch (sync.phase) {
                        SyncPhase.off when onTelegram =>
                          l10n.settingsTelegramConnectedTitle,
                        SyncPhase.off => l10n.macSyncOff,
                        SyncPhase.notConnected => l10n.syncStatusNotConnected,
                        SyncPhase.paused => l10n.syncStatusPaused,
                        SyncPhase.syncing when sync.total > 0 =>
                          l10n.macSyncProgress(sync.done, sync.total),
                        SyncPhase.syncing => l10n.syncStatusSyncing,
                        SyncPhase.waiting => l10n.syncStatusWaiting,
                        SyncPhase.needsAttention => l10n.syncStatusAttention,
                        SyncPhase.upToDate => l10n.syncStatusUpToDate,
                      };
    final progress = zip ??
        pill?.progress ??
        (deleting ? deletion!.done / deletion.total : null) ??
        (syncing && sync.total > 0 ? sync.done / sync.total : null);
    final glyph = zip != null
        ? OrbitGlyph.archive
        : pill != null
            ? OrbitGlyph.upload
            : failed
                ? OrbitGlyph.alert
                : deletion != null
                    ? switch (deletion.phase) {
                        RemoteDeletionPhase.kept => OrbitGlyph.info,
                        _ => OrbitGlyph.trash,
                      }
                    : switch (sync.phase) {
                        SyncPhase.off when onTelegram => OrbitGlyph.cloudCheck,
                        SyncPhase.off ||
                        SyncPhase.notConnected =>
                          OrbitGlyph.lock,
                        SyncPhase.paused => OrbitGlyph.pause,
                        SyncPhase.needsAttention => OrbitGlyph.alert,
                        SyncPhase.upToDate => OrbitGlyph.cloudCheck,
                        _ => OrbitGlyph.cloud,
                      };
    final color = attention && !busy
        ? Theme.of(context).colorScheme.error
        : selected
            ? OrbitColors.accent
            : OrbitColors.textSecondary;
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: OrbitColors.settingsDivider)),
      ),
      child: MergeSemantics(
        child: Semantics(
          button: true,
          selected: selected,
          hint: l10n.transfersPillHint,
          child: InkWell(
            key: const ValueKey('mac-sidebar-sync'),
            onTap: onTap,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      OrbitIcon(glyph, size: 16, color: color),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          label,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: orbitTabularStyle(
                            Theme.of(context)
                                .textTheme
                                .bodySmall
                                ?.copyWith(fontSize: 12, color: color),
                          ),
                        ),
                      ),
                    ],
                  ),
                  if (progress != null) ...[
                    const SizedBox(height: 6),
                    ExcludeSemantics(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(OrbitRadii.full),
                        child: LinearProgressIndicator(
                          // Small files go in one piece, so there is no
                          // number between the start and the end.
                          value: progress > 0 && progress < 1 ? progress : null,
                          minHeight: 3,
                          backgroundColor: OrbitColors.hairline,
                          color: OrbitColors.accent,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
