import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database.dart';
import '../main.dart';
import '../ui/theme.dart';
import '../vault/vault_service.dart';

enum UndoKind { move, copy, rename, trash, newFolder }

/// One action, as where its items were before and after it.
class UndoEntry {
  const UndoEntry(this.kind, this.before, this.after);

  final UndoKind kind;
  final Map<String, NodePlace> before;
  final Map<String, NodePlace> after;
}

/// What Command-Z can undo. Android keeps its Undo messages and records nothing.
class FileUndoHistory extends ChangeNotifier {
  FileUndoHistory(this._vault, this._db);

  static const _limit = 100;

  final VaultService _vault;
  final OrbitDatabase _db;
  final _undo = <UndoEntry>[];
  final _redo = <UndoEntry>[];
  var _busy = false;
  var _disposed = false;

  UndoEntry? get nextUndo => _busy ? null : _undo.lastOrNull;
  UndoEntry? get nextRedo => _busy ? null : _redo.lastOrNull;

  /// The newest recorded action.
  UndoEntry? get latest => _undo.lastOrNull;

  /// Runs [action] and records what it did to [ids] and to the items it made,
  /// which [created] picks from its result.
  Future<T> track<T>(
    UndoKind kind,
    Future<T> Function() action, {
    Iterable<String> ids = const [],
    Iterable<String> Function(T result)? created,
  }) async {
    if (!orbitIsDesktop) return action();
    final before = await _vault.placesOf(ids);
    final result = await action();
    final made = created?.call(result).toSet() ?? const <String>{};
    final after = await _vault.placesOf({...before.keys, ...made});
    after.removeWhere((id, place) => before[id] == place);
    record(
      kind,
      {
        for (final MapEntry(key: id, value: place) in after.entries)
          // Undoing something new moves it to Trash.
          id: before[id] ??
              (parentId: place.parentId, name: place.name, deleted: true),
      },
      after,
    );
    return result;
  }

  void record(
    UndoKind kind,
    Map<String, NodePlace> before,
    Map<String, NodePlace> after,
  ) {
    if (after.isEmpty) return;
    _undo.add(UndoEntry(kind, before, after));
    if (_undo.length > _limit) _undo.removeAt(0);
    _redo.clear();
    _changed();
  }

  /// Undoes [entry], or the newest action. Returns the items it changed, none
  /// if [entry] was already undone.
  Future<List<String>> undo([UndoEntry? entry]) =>
      _step(entry ?? _undo.lastOrNull, undoing: true);

  Future<List<String>> redo() => _step(_redo.lastOrNull, undoing: false);

  Future<List<String>> _step(UndoEntry? entry, {required bool undoing}) async {
    final from = undoing ? _undo : _redo;
    if (_busy || entry == null || !from.contains(entry)) return const [];
    _busy = true;
    _changed();
    try {
      if (undoing && entry.kind == UndoKind.newFolder) {
        for (final id in entry.after.keys) {
          if ((await _db.childrenOf(id)).isEmpty) continue;
          throw const VaultServiceException(
            'This folder has items in it now, so it was kept.',
          );
        }
      }
      final result = await _vault.changePlaces(
        undoing ? entry.after : entry.before,
        undoing ? entry.before : entry.after,
      );
      (undoing ? _redo : _undo).add(
        undoing
            ? UndoEntry(entry.kind, result, entry.after)
            : UndoEntry(entry.kind, entry.before, result),
      );
      return result.keys.toList();
    } finally {
      // A step that failed would fail again, and block the ones below it.
      from.remove(entry);
      _busy = false;
      _changed();
    }
  }

  void _changed() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

/// Starts empty for each opened vault.
final undoHistoryProvider = ChangeNotifierProvider<FileUndoHistory>(
  (ref) => FileUndoHistory(
    ref.watch(vaultServiceProvider),
    ref.watch(databaseProvider),
  ),
);

/// Creates a folder that Command-Z can take back. Returns its id.
Future<String> createFolderWithUndo(
  WidgetRef ref,
  String? parentId,
  String name,
) {
  final service = ref.read(vaultServiceProvider);
  return ref.read(undoHistoryProvider).track(
        UndoKind.newFolder,
        () => service.createFolder(parentId, name),
        created: (id) => [id],
      );
}
