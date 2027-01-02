import 'dart:async';
import 'dart:collection';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../core_models/models.dart';
import '../l10n/l10n.dart';
import '../main.dart';
import '../transfers/transfer_queue.dart';
import '../ui/format.dart';
import '../ui/orbit_feedback.dart';
import '../ui/orbit_icons.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../vault/vault_service.dart';
import 'mac_clashes.dart';
import 'mac_files.dart';

/// Asks before imports of at least this size.
const _askFiles = 100;
const _askBytes = 1024 * 1024 * 1024;

/// Files that systems leave in folders and nobody means to keep.
bool isSystemFile(String name) =>
    name.startsWith('._') ||
    const {
      '.DS_Store',
      '.localized',
      'Icon\r',
      'Thumbs.db',
      'desktop.ini',
      '.Spotlight-V100',
      '.Trashes',
      '.fseventsd',
      '.TemporaryItems',
    }.contains(name);

class ImportFile {
  const ImportFile(this.path, this.top, this.size);

  final String path;

  /// The dropped or picked item this belongs to.
  final String top;
  final int size;

  /// The path from the dropped item on, for messages.
  String get relative => p.relative(path, from: p.dirname(top));
}

/// What an import would add. Reading it changes nothing.
class ImportPlan {
  /// Dropped or picked items, and whether each is a folder.
  final tops = <String, bool>{};

  /// Parents before what is in them.
  final folders = <String>[];
  final files = <ImportFile>[];
  final tooLarge = <String>[];
  final links = <String>[];
  final unreadable = <String>[];

  bool get isEmpty =>
      tops.isEmpty && tooLarge.isEmpty && links.isEmpty && unreadable.isEmpty;

  int get bytes => files.fold(0, (sum, file) => sum + file.size);

  static Future<ImportPlan> read(
    Iterable<String> paths, {
    required bool Function(String path) isOwn,
    bool Function()? cancelled,
  }) async {
    final plan = ImportPlan();

    Future<void> visit(String path, String top) async {
      if (cancelled?.call() ?? false) return;
      if (isSystemFile(p.basename(path))) return;
      final relative = p.relative(path, from: p.dirname(top));
      try {
        switch (await FileSystemEntity.type(path, followLinks: false)) {
          case FileSystemEntityType.file:
            final size = await File(path).length();
            if (size > maxUploadBytes) {
              plan.tooLarge.add(relative);
              return;
            }
            if (path == top) plan.tops[top] = false;
            plan.files.add(ImportFile(path, top, size));
          case FileSystemEntityType.directory:
            // Orbit's own data changes while it is read.
            if (isOwn(path)) return;
            final entries = [
              await for (final entry
                  in Directory(path).list(followLinks: false))
                entry.path,
            ]..sort();
            if (path == top) plan.tops[top] = true;
            plan.folders.add(path);
            for (final entry in entries) {
              await visit(entry, top);
            }
          case FileSystemEntityType.link:
            plan.links.add(relative);
          default:
            plan.unreadable.add(relative);
        }
      } on FileSystemException {
        plan.unreadable.add(relative);
      }
    }

    for (final path in {for (final path in paths) p.normalize(path)}) {
      await visit(path, path);
    }
    return plan;
  }
}

@immutable
class MacImportState {
  const MacImportState({
    this.preparing = false,
    this.paused = false,
    this.done = 0,
    this.total = 0,
    this.bytes = 0,
    this.totalBytes = 0,
  });

  final bool preparing;
  final bool paused;
  final int done;
  final int total;
  final int bytes;
  final int totalBytes;

  double? get progress => preparing || totalBytes == 0
      ? null
      : (bytes / totalBytes).clamp(0.0, 1.0);
}

typedef ImportResult = ({
  int added,
  List<({String name, String? reason})> problems,
  bool cancelled,
  bool diskFull,
});

class _ImportJob {
  _ImportJob(
    this.plan, {
    required this.folderId,
    required this.choices,
    required this.replaced,
    required this.skip,
  });

  final ImportPlan plan;
  final String? folderId;

  /// By dropped item.
  final Map<String, ClashChoice> choices;

  /// The items to replace, by dropped item.
  final Map<String, String> replaced;

  /// Files that are in the vault already.
  final Set<String> skip;
  final result = Completer<ImportResult>();

  late final files = [
    for (final file in plan.files)
      if (choices[file.top] != ClashChoice.skip && !skip.contains(file.path))
        file,
  ];
  late final totalBytes = files.fold(0, (sum, file) => sum + file.size);
}

/// The import that is running, or null.
final macImportProvider =
    NotifierProvider<MacImporter, MacImportState?>(MacImporter.new);

/// Copies files into the vault a few at a time, so that a large folder does
/// not first fill the disk with copies. Originals are only read.
class MacImporter extends Notifier<MacImportState?> {
  static const _atOnce = 3;

  final _jobs = Queue<_ImportJob>();
  final _copying = <String, int>{};
  final _running = <String>{};
  final _cancels = <Future<void>>[];
  Completer<void>? _pause;
  var _cancelled = false;
  var _preparing = 0;
  var _working = false;
  var _done = 0;
  var _bytes = 0;
  var _total = 0;
  var _totalBytes = 0;

  /// Changes when the vault locks, which ends the work.
  Object _vault = Object();

  @override
  MacImportState? build() {
    ref.watch(vaultSessionProvider);
    final vault = _vault = Object();
    ref.onDispose(() {
      if (_vault == vault) _vault = Object();
      _cancelled = true;
      _resume();
    });
    return null;
  }

  bool get cancelled => _cancelled;

  /// Runs [work] while the import is shown as being prepared.
  Future<T> prepare<T>(Future<T> Function() work) async {
    final vault = _vault;
    if (!_working && _preparing == 0) _cancelled = false;
    _preparing++;
    _show();
    try {
      return await work();
    } finally {
      _preparing--;
      if (_vault == vault) _show();
    }
  }

  Future<ImportResult> _add(_ImportJob job) {
    if (!_working) _cancelled = false;
    _jobs.add(job);
    _total += job.files.length;
    _totalBytes += job.totalBytes;
    _show();
    if (!_working) unawaited(_work());
    return job.result.future;
  }

  void pause() {
    _pause ??= Completer<void>();
    _show();
  }

  void resume() {
    _resume();
    _show();
  }

  void _resume() {
    _pause?.complete();
    _pause = null;
  }

  /// Files that are in the vault already stay there.
  void cancel() {
    _cancelled = true;
    _resume();
    final queue = _working ? ref.read(transferQueueProvider) : null;
    for (final id in _running) {
      _cancels.add(queue!.cancel(id).then((_) {}, onError: (Object _) {}));
    }
    _show();
  }

  void _show() {
    state = _preparing == 0 && !_working && _jobs.isEmpty
        ? null
        : MacImportState(
            preparing: !_working,
            paused: _pause != null,
            done: _done,
            total: _total,
            bytes: _bytes + _copying.values.fold(0, (sum, size) => sum + size),
            totalBytes: _totalBytes,
          );
  }

  Future<void> _work() async {
    final vault = _vault;
    _working = true;
    while (_jobs.isNotEmpty) {
      final job = _jobs.removeFirst();
      job.result.complete(await _run(job, vault));
    }
    _working = false;
    _done = _bytes = _total = _totalBytes = 0;
    _copying.clear();
    if (_vault == vault) _show();
  }

  Future<ImportResult> _run(_ImportJob job, Object vault) async {
    final problems = <({String name, String? reason})>[];
    var added = 0;
    var full = false;
    bool stopped() => _cancelled || full || _vault != vault;
    ImportResult result() => (
          added: added,
          problems: problems,
          cancelled: _cancelled,
          diskFull: full,
        );
    if (stopped()) return result();

    final service = ref.read(vaultServiceProvider);
    final db = ref.read(databaseProvider);
    final plan = job.plan;
    final Map<String, String> folders;
    final used = <String?, Set<String>>{};
    try {
      folders = await service.makeFolders(job.folderId, [
        for (final path in plan.folders)
          if (_topOf(plan, path) case final top?
              when job.choices[top] != ClashChoice.skip)
            (
              key: path,
              parentKey: path == top ? null : p.dirname(path),
              name: p.basename(path),
              merge: job.choices[top] == ClashChoice.merge,
            ),
      ]);
      for (final id in {job.folderId, ...folders.values}) {
        used[id] = {for (final row in await db.childrenOf(id)) row.name};
      }
    } on Object catch (error) {
      full = isDiskFull(error);
      problems.add(
        (
          name: [for (final top in plan.tops.keys) p.basename(top)].join(', '),
          reason: error is VaultServiceException ? error.message : null,
        ),
      );
      return result();
    }

    final left = <String, int>{for (final top in plan.tops.keys) top: 0};
    for (final file in job.files) {
      left[file.top] = left[file.top]! + 1;
    }
    final names = <String, String>{};

    Future<void> importFile(ImportFile file) async {
      final parent =
          file.path == file.top ? job.folderId : folders[p.dirname(file.path)];
      final name = service.uniqueName(p.basename(file.path), used[parent]!);
      if (file.path == file.top) names[file.top] = name;
      String? id;
      try {
        final queue = ref.read(transferQueueProvider);
        await queue.enqueueUpload(
          parentId: parent,
          name: name,
          source: File(file.path),
          onQueued: (jobId) {
            id = jobId;
            _running.add(jobId);
            if (_cancelled) {
              _cancels.add(
                queue.cancel(jobId).then((_) {}, onError: (Object _) {}),
              );
            }
          },
          onCopied: (bytes) {
            if (_vault != vault) return;
            _copying[file.path] = bytes;
            _show();
          },
        );
        if (_vault != vault) return;
        if (_cancelled) {
          await Future.wait(_cancels);
          final row = await db.jobById(id!);
          if (row?.state == JobState.cancelled.index) return;
        }
        added++;
        left[file.top] = left[file.top]! - 1;
      } on Object catch (error) {
        if (_vault != vault || _cancelled) return;
        if (isDiskFull(error)) full = true;
        problems.add(
          (
            name: file.relative,
            reason: error is VaultServiceException ? error.message : null,
          ),
        );
      } finally {
        _running.remove(id);
        _copying.remove(file.path);
        if (_vault == vault) {
          _done++;
          _bytes += file.size;
          _show();
        }
      }
    }

    final waiting = Queue.of(job.files);
    await Future.wait([
      for (var i = 0; i < _atOnce; i++)
        () async {
          while (true) {
            while (_pause != null) {
              await _pause!.future;
            }
            if (stopped() || waiting.isEmpty) return;
            await importFile(waiting.removeFirst());
          }
        }(),
    ]);
    if (_vault != vault) return result();
    // Only once everything new is safely in the vault.
    for (final MapEntry(key: top, value: oldId) in job.replaced.entries) {
      if (left[top] != 0 ||
          plan.incomplete(top) ||
          job.skip.any((path) => p.isWithin(top, path) || path == top)) {
        continue;
      }
      final folder = folders[top];
      final newName =
          folder == null ? names[top] : (await db.nodeById(folder))?.name;
      if (newName == null) continue;
      try {
        await service.replaceImported(
          job.folderId,
          oldId: oldId,
          oldName: p.basename(top),
          newName: newName,
        );
      } on Object {
        // Both stay, which loses nothing.
      }
    }
    if (_cancelled) _cancels.clear();
    return result();
  }

  static String? _topOf(ImportPlan plan, String path) {
    for (var at = path;; at = p.dirname(at)) {
      if (plan.tops.containsKey(at)) return at;
      if (at == p.dirname(at)) return null;
    }
  }
}

extension on ImportPlan {
  /// Something in [top] is left out, so it must not replace anything.
  bool incomplete(String top) => [...tooLarge, ...links, ...unreadable]
      .any((path) => p.split(path).first == p.basename(top));
}

/// Imports files and folders from the Mac into [folderId]. Asks first about
/// large imports, files that are in the vault already, and taken names.
Future<void> macImport(
  BuildContext context,
  WidgetRef ref,
  List<String> paths, {
  required String? folderId,
  required String folderName,
}) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final importer = ref.read(macImportProvider.notifier);
  final service = ref.read(vaultServiceProvider);
  final db = ref.read(databaseProvider);
  void toast(String message) {
    if (messenger.mounted) OrbitToast.showOn(messenger, message);
  }

  final (plan, same, needed, free) = await importer.prepare(() async {
    final plan = await ImportPlan.read(
      paths,
      isOwn: service.ownsPath,
      cancelled: () => importer.cancelled,
    );
    final same = await service.alreadyStored(
      {for (final file in plan.files) file.path: file.size},
      cancelled: () => importer.cancelled,
    );
    final largest = plan.files.fold(
      0,
      (most, file) => file.size > most ? file.size : most,
    );
    final free = await MacFinder.freeSpace(
      (service.vaultRoot ?? Directory.systemTemp).path,
    );
    // A file is there twice for a moment, before and after encryption.
    return (plan, same, plan.bytes + 2 * largest, free);
  });
  if (!context.mounted || importer.cancelled) return;
  if (plan.isEmpty) return toast(l10n.macImportNothing);

  var skipSame = false;
  final noSpace = free != null && free < needed;
  if (noSpace ||
      plan.files.length >= _askFiles ||
      plan.bytes >= _askBytes ||
      plan.tooLarge.isNotEmpty ||
      same.isNotEmpty) {
    final answer = await showDialog<bool>(
      context: context,
      builder: (_) => _ImportDialog(
        plan: plan,
        same: same.length,
        noSpace: noSpace
            ? l10n.macImportNoSpace(formatBytes(needed), formatBytes(free))
            : null,
      ),
    );
    if (answer == null || !context.mounted) return;
    skipSame = answer;
  }

  final existing = {
    for (final row in await db.childrenOf(folderId)) row.name: row,
  };
  final clashes = <NameClash>[];
  final replaced = <String, String>{};
  for (final MapEntry(key: top, value: folder) in plan.tops.entries) {
    if (skipSame && same.contains(top)) continue;
    final other = existing.remove(p.basename(top));
    if (other == null) continue;
    replaced[top] = other.id;
    clashes.add(
      NameClash(
        id: top,
        name: p.basename(top),
        canMerge: folder && other.kind == NodeKind.folder.index,
      ),
    );
  }
  if (!context.mounted) return;
  final choices = clashes.isEmpty
      ? const <String, ClashChoice>{}
      : await askAboutClashes(context, clashes, folderName);
  if (choices == null) return;
  replaced.removeWhere((top, _) => choices[top] != ClashChoice.replace);

  final result = await importer._add(
    _ImportJob(
      plan,
      folderId: folderId,
      choices: choices,
      replaced: replaced,
      skip: skipSame ? same : const {},
    ),
  );
  String text(String? reason) => reason == null
      ? l10n.libraryCouldNotReadFile
      : localizeMessage(l10n, reason);
  final problems = [
    for (final (:name, :reason) in result.problems)
      (name: name, reason: text(reason)),
    for (final name in plan.unreadable) (name: name, reason: text(null)),
    for (final name in plan.links) (name: name, reason: l10n.macImportLink),
    for (final name in plan.tooLarge)
      (name: name, reason: text('That file is larger than the 4 GiB limit.')),
  ];
  final summary = result.diskFull
      ? '${l10n.errorDiskFull} ${l10n.macImportStopped(result.added)}'
      : result.cancelled
          ? l10n.macImportStopped(result.added)
          : l10n.macImportDone(result.added);
  if (problems.isEmpty || result.cancelled || !context.mounted) {
    return toast(summary);
  }
  await showMacFileProblems(
    context,
    title: l10n.macImportFailedTitle,
    summary: summary,
    problems: problems,
  );
}

/// Shows what an import would add. Returns whether to skip files that are in
/// the vault already, or null on cancel.
class _ImportDialog extends StatefulWidget {
  const _ImportDialog({
    required this.plan,
    required this.same,
    required this.noSpace,
  });

  final ImportPlan plan;
  final int same;
  final String? noSpace;

  @override
  State<_ImportDialog> createState() => _ImportDialogState();
}

class _ImportDialogState extends State<_ImportDialog> {
  var _skip = false;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final plan = widget.plan;
    final noSpace = widget.noSpace;
    return AlertDialog(
      key: const ValueKey('mac-import'),
      backgroundColor: OrbitColors.settingsCard,
      surfaceTintColor: Colors.transparent,
      title: Text(l10n.macImportTitle),
      content: SizedBox(
        width: 420,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${l10n.itemsCount(plan.files.length)} · '
              '${formatBytes(plan.bytes)}',
            ),
            if (plan.tooLarge.isNotEmpty) ...[
              const SizedBox(height: OrbitSpacing.two),
              Text(l10n.macImportTooLarge(plan.tooLarge.length)),
            ],
            if (noSpace != null) ...[
              const SizedBox(height: OrbitSpacing.two),
              Text(noSpace, style: TextStyle(color: OrbitColors.danger)),
            ],
            if (widget.same > 0)
              CheckboxListTile(
                key: const ValueKey('mac-import-skip'),
                contentPadding: EdgeInsets.zero,
                controlAffinity: ListTileControlAffinity.leading,
                dense: true,
                value: _skip,
                title: Text(l10n.macImportDuplicates(widget.same)),
                onChanged: (value) => setState(() => _skip = value ?? false),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          key: const ValueKey('mac-import-cancel'),
          onPressed: () => Navigator.of(context).pop(),
          child: Text(l10n.actionCancel),
        ),
        FilledButton(
          key: const ValueKey('mac-import-confirm'),
          autofocus: true,
          onPressed:
              noSpace == null ? () => Navigator.of(context).pop(_skip) : null,
          child: Text(l10n.libraryImport),
        ),
      ],
    );
  }
}

/// The running import with Pause and Cancel. Empty when there is none.
class MacImportBar extends ConsumerWidget {
  const MacImportBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final import = ref.watch(macImportProvider);
    if (import == null) return const SizedBox.shrink();
    final l10n = context.l10n;
    final importer = ref.read(macImportProvider.notifier);
    Widget button(
            String key, OrbitGlyph glyph, String label, VoidCallback run) =>
        IconButton(
          key: ValueKey(key),
          tooltip: label,
          onPressed: run,
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints.tightFor(width: 28, height: 28),
          icon: OrbitIcon(glyph, size: 15, color: OrbitColors.textSecondary),
        );
    return DecoratedBox(
      key: const ValueKey('mac-import-bar'),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: OrbitColors.settingsDivider)),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(18, 6, 8, 10),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    import.preparing
                        ? l10n.macImportPreparing
                        : import.paused
                            ? l10n.macImportPaused(import.done, import.total)
                            : l10n.macImportProgress(import.done, import.total),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: orbitTabularStyle(
                      Theme.of(context).textTheme.bodySmall?.copyWith(
                            fontSize: 12,
                            color: OrbitColors.textSecondary,
                          ),
                    ),
                  ),
                ),
                if (!import.preparing)
                  import.paused
                      ? button(
                          'mac-import-resume',
                          OrbitGlyph.play,
                          l10n.transferResume,
                          importer.resume,
                        )
                      : button(
                          'mac-import-pause',
                          OrbitGlyph.pause,
                          l10n.transferPause,
                          importer.pause,
                        ),
                button(
                  'mac-import-stop',
                  OrbitGlyph.close,
                  l10n.macImportCancel,
                  importer.cancel,
                ),
              ],
            ),
            const SizedBox(height: 4),
            ClipRRect(
              borderRadius: BorderRadius.circular(OrbitRadii.full),
              child: LinearProgressIndicator(
                value: import.paused ? import.progress ?? 0 : import.progress,
                minHeight: 3,
                backgroundColor: OrbitColors.hairline,
                color: OrbitColors.accent,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
