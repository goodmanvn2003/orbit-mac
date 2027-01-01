import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../ui/format.dart';
import '../ui/theme.dart';
import '../ui/tokens.dart';
import '../vault/vault_service.dart';

/// Decrypts one file into [destination] behind a progress window with Cancel.
///
/// Returns false when the user cancels, which leaves no partial file. Other
/// failures are rethrown for the caller to report. Takes the [navigator]
/// because the calling menu may be gone once a folder has been picked.
Future<bool> exportWithProgress(
  NavigatorState navigator,
  VaultService service,
  String nodeId,
  File destination,
) async {
  try {
    await runWithExportProgress(
      navigator,
      (cancellation, onProgress) => service.exportNodeToFile(
        nodeId,
        destination,
        cancellation: cancellation,
        onProgress: onProgress,
      ),
    );
    return true;
  } on ExportCancelledException {
    return false;
  }
}

/// Runs [work] behind a progress window with Cancel.
Future<T> runWithExportProgress<T>(
  NavigatorState navigator,
  Future<T> Function(
    ExportCancellation cancellation,
    void Function(int done, int total) onProgress,
  ) work,
) async {
  final cancellation = ExportCancellation();
  final progress = ValueNotifier<({int done, int total})>((done: 0, total: 0));
  final route = DialogRoute<void>(
    context: navigator.context,
    barrierDismissible: false,
    builder: (_) => _SaveCopyDialog(
      progress: progress,
      onCancel: cancellation.cancel,
    ),
  );
  unawaited(navigator.push(route));
  try {
    return await work(
      cancellation,
      (done, total) => progress.value = (done: done, total: total),
    );
  } finally {
    if (route.isActive) navigator.removeRoute(route);
  }
}

class _SaveCopyDialog extends StatelessWidget {
  const _SaveCopyDialog({required this.progress, required this.onCancel});

  final ValueNotifier<({int done, int total})> progress;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return PopScope(
      canPop: false,
      child: AlertDialog(
        key: const ValueKey('save-copy-dialog'),
        title: Text(orbitIsDesktop ? l10n.macExport : l10n.librarySaveCopy),
        content: SizedBox(
          width: 320,
          child: ValueListenableBuilder<({int done, int total})>(
            valueListenable: progress,
            builder: (context, value, _) => Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: value.total > 0 ? value.done / value.total : 0,
                ),
                const SizedBox(height: OrbitSpacing.two),
                Text(
                  l10n.transfersBytesProgress(
                    formatBytes(value.done),
                    formatBytes(value.total),
                  ),
                  key: const ValueKey('save-copy-progress'),
                  style: orbitTabularStyle(
                    Theme.of(context).textTheme.bodySmall,
                  ),
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            key: const ValueKey('save-copy-cancel'),
            onPressed: onCancel,
            child: Text(l10n.actionCancel),
          ),
        ],
      ),
    );
  }
}
