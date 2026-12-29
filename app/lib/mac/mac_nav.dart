import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../db/database.dart';
import '../main.dart';
import '../settings/backup_rules.dart';
import '../ui/format.dart';
import '../ui/theme.dart';

/// Everywhere the Mac window can go. Android keeps its tabs and pushed pages.
enum MacPlace {
  home,
  folders,
  folder,
  recent,
  favorites,
  archive,
  tags,
  category,
  trash,
  storage,
  health,
  transfers,
  search,
  settings,
}

@immutable
class MacLocation {
  const MacLocation(this.place)
      : path = const [],
        filter = null,
        query = '';

  const MacLocation.folder(this.path)
      : place = MacPlace.folder,
        filter = null,
        query = '';

  const MacLocation.category(FileFilter this.filter)
      : place = MacPlace.category,
        path = const [],
        query = '';

  const MacLocation.search(this.query)
      : place = MacPlace.search,
        path = const [],
        filter = null;

  final MacPlace place;

  /// Breadcrumbs from the top-level folder down, only for [MacPlace.folder].
  final List<FolderCrumb> path;
  final FileFilter? filter;
  final String query;

  String? get folderId => path.isEmpty ? null : path.last.id;

  bool samePlaceAs(MacLocation other) =>
      place == other.place &&
      filter == other.filter &&
      folderId == other.folderId;
}

class MacHistoryEntry {
  const MacHistoryEntry(this.id, this.location);

  final int id;
  final MacLocation location;
}

class MacHistory {
  const MacHistory(this.entries, this.index);

  final List<MacHistoryEntry> entries;
  final int index;

  MacHistoryEntry get entry => entries[index];
  MacLocation get current => entry.location;
  bool get canGoBack => index > 0;
  bool get canGoForward => index < entries.length - 1;
}

/// Back and forward history for the Mac window.
class MacNav extends StateNotifier<MacHistory> {
  MacNav(MacLocation start) : super(MacHistory([MacHistoryEntry(0, start)], 0));

  static const _maxEntries = 100;
  var _nextId = 1;

  MacLocation get current => state.current;
  int get currentId => state.entry.id;

  void go(MacLocation location) {
    if (location.samePlaceAs(state.current)) {
      // Still notifies, so pages opened on top of this place close.
      replace(location);
      return;
    }
    final entries = [
      ...state.entries.take(state.index + 1),
      MacHistoryEntry(_nextId++, location),
    ];
    if (entries.length > _maxEntries) entries.removeAt(0);
    state = MacHistory(entries, entries.length - 1);
  }

  void replace(MacLocation location) {
    state = MacHistory(
      [...state.entries]..[state.index] =
          MacHistoryEntry(state.entry.id, location),
      state.index,
    );
  }

  void back() {
    if (state.canGoBack) state = MacHistory(state.entries, state.index - 1);
  }

  void forward() {
    if (state.canGoForward) state = MacHistory(state.entries, state.index + 1);
  }
}

final macNavProvider = StateNotifierProvider<MacNav, MacHistory>((ref) {
  final path = ref.read(libraryPathProvider);
  return MacNav(
    ref.read(transfersOpenProvider)
        ? const MacLocation(MacPlace.transfers)
        : switch (ref.read(selectedTabProvider)) {
            1 => const MacLocation(MacPlace.recent),
            2 => const MacLocation(MacPlace.settings),
            _ when path.isNotEmpty => MacLocation.folder(path),
            _ => const MacLocation(MacPlace.home),
          },
  );
});

/// Goes to [location] in the Mac window. Returns false on Android, where the
/// caller opens its own page instead.
bool openMacPlace(WidgetRef ref, MacLocation location) {
  if (!orbitIsDesktop) return false;
  ref.read(macNavProvider.notifier).go(location);
  return true;
}

/// Library commands the toolbar runs. The library screen owns the work.
class MacLibraryCommands {
  VoidCallback? importFiles;
  VoidCallback? newFolder;
}

final macLibraryCommandsProvider = Provider((ref) => MacLibraryCommands());

/// Grid or list for Recent and Categories. Folders keep their own saved choice.
final macTimelineGridProvider = StateProvider<bool>((ref) => true);

@immutable
class MacSidebarPrefs {
  const MacSidebarPrefs({this.width = defaultWidth, this.hidden = false});

  static const double defaultWidth = 220;
  static const double minWidth = 180;
  static const double maxWidth = 320;
  static const settingsKey = 'mac_sidebar_v1';

  final double width;
  final bool hidden;

  static Future<MacSidebarPrefs> load(OrbitDatabase db) async {
    try {
      final json = jsonDecode(await readSetting(db, settingsKey) ?? '{}');
      if (json is Map) {
        final width = json['width'];
        return MacSidebarPrefs(
          width: width is num
              ? width.toDouble().clamp(minWidth, maxWidth)
              : defaultWidth,
          hidden: json['hidden'] == true,
        );
      }
    } on FormatException {
      // Unreadable preferences fall back to the defaults.
    }
    return const MacSidebarPrefs();
  }

  Future<void> save(OrbitDatabase db) => writeSetting(
        db,
        settingsKey,
        jsonEncode({'width': width, 'hidden': hidden}),
      );
}
