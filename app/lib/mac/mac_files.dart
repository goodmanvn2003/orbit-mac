import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Files outside the vault: Finder drags, files copied in Finder, and the
/// standard panels.
abstract final class MacFinder {
  static const _channel = MethodChannel('orbit/files');

  /// Paths dragged or picked stay readable until the app quits.
  static void listen({
    required bool Function(Offset position) onDrag,
    required VoidCallback onDragEnd,
    required void Function(Offset position, List<String> paths) onDrop,
  }) {
    _channel.setMethodCallHandler((call) async {
      final arguments = call.arguments;
      Offset position() => Offset(
            (arguments as Map)['x'] as double,
            arguments['y'] as double,
          );
      switch (call.method) {
        case 'drag':
          return onDrag(position());
        case 'dragEnd':
          onDragEnd();
        case 'drop':
          onDrop(
            position(),
            ((arguments as Map)['paths'] as List).cast<String>(),
          );
      }
      return null;
    });
  }

  static void stop() => _channel.setMethodCallHandler(null);

  /// Files copied in Finder, or an empty list.
  static Future<List<String>> clipboard() => _paths('clipboard');

  /// Files and folders to import. Empty when cancelled.
  static Future<List<String>> chooseImport(String message, String button) =>
      _paths('chooseImport', {'message': message, 'button': button});

  /// A folder to export to, or null when cancelled.
  static Future<String?> chooseExport(String message, String button) async =>
      (await _paths('chooseExport', {'message': message, 'button': button}))
          .firstOrNull;

  /// Free bytes on the disk that has [path], or null if unknown.
  static Future<int?> freeSpace(String path) async {
    try {
      return await _channel.invokeMethod<int>('freeSpace', path);
    } on MissingPluginException {
      return null;
    }
  }

  static Future<List<String>> _paths(
    String method, [
    Map<String, String>? arguments,
  ]) async {
    try {
      return await _channel.invokeListMethod<String>(method, arguments) ??
          const [];
    } on MissingPluginException {
      return const [];
    }
  }
}

/// Lists names with a reason, for what an import or export left out.
Future<void> showMacFileProblems(
  BuildContext context, {
  required String title,
  required String summary,
  required List<({String name, String? reason})> problems,
}) =>
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        key: const ValueKey('mac-file-problems'),
        title: Text(title),
        content: SizedBox(
          width: 460,
          height: 280,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(summary),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  itemCount: problems.length,
                  itemBuilder: (context, index) {
                    final (:name, :reason) = problems[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Text(reason == null ? name : '$name\n$reason'),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const ValueKey('mac-file-problems-ok'),
            autofocus: true,
            onPressed: () => Navigator.of(context).pop(),
            child: Text(MaterialLocalizations.of(context).okButtonLabel),
          ),
        ],
      ),
    );
