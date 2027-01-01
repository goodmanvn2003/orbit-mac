import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path/path.dart' as p;

import '../l10n/l10n.dart';
import '../library/save_copy_dialog.dart';
import '../main.dart';
import '../ui/format.dart';
import '../ui/orbit_feedback.dart';
import '../vault/vault_service.dart';
import 'mac_clashes.dart';
import 'mac_files.dart';

/// Decrypts [nodeIds], folders included, into a folder the user picks. Asks
/// about names that are taken there.
Future<void> macExport(
  BuildContext context,
  WidgetRef ref,
  List<String> nodeIds,
) async {
  final l10n = context.l10n;
  final messenger = ScaffoldMessenger.of(context);
  final navigator = Navigator.of(context, rootNavigator: true);
  final service = ref.read(vaultServiceProvider);
  final db = ref.read(databaseProvider);
  void toast(String message) {
    if (messenger.mounted) OrbitToast.showOn(messenger, message);
  }

  final path =
      await MacFinder.chooseExport(l10n.macExportMessage, l10n.macExport);
  if (path == null || !context.mounted) return;
  final target = Directory(path);
  try {
    final clashes = await service.exportClashes(nodeIds, target);
    if (!context.mounted) return;
    final choices = clashes.isEmpty
        ? const <String, ClashChoice>{}
        : await askAboutClashes(
            context,
            clashes,
            p.basename(path),
            exporting: true,
          );
    if (choices == null) return;
    final ids = [
      for (final id in nodeIds)
        if (choices[id] != ClashChoice.skip) id,
    ];
    if (ids.isEmpty) return;
    final total = (await db.subtreeSizes(ids))
        .values
        .fold(0, (int sum, size) => sum + size);
    final free = await MacFinder.freeSpace(path);
    if (free != null && free < total) {
      return toast(
        l10n.macImportNoSpace(formatBytes(total), formatBytes(free)),
      );
    }
    if (!navigator.mounted) return;
    final result = await runWithExportProgress(
      navigator,
      (cancellation, onProgress) => service.exportNodes(
        ids,
        target,
        choices: choices,
        cancellation: cancellation,
        onProgress: (bytes, _) => onProgress(bytes, total),
      ),
    );
    final count = result.exported.length;
    if (result.cancelled) return toast(l10n.macExportStopped(count));
    if (result.failed.isEmpty || !context.mounted) {
      return toast(l10n.macExportDone(count));
    }
    await showMacFileProblems(
      context,
      title: l10n.macExportFailedTitle,
      summary: l10n.macExportDone(count),
      problems: [for (final name in result.failed) (name: name, reason: null)],
    );
  } on VaultServiceException catch (error) {
    toast(localizeMessage(l10n, error.message));
  } on Object {
    toast(l10n.exportVaultFailed);
  }
}
