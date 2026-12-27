import 'dart:io';

import 'package:path/path.dart' as p;

final String sodiumLibraryPath = _nativeLibraryPath('libsodium');
final String tdjsonLibraryPath = _nativeLibraryPath('libtdjson');

/// Where a bundled native library is loaded from.
///
/// The Mac app only loads the copy inside its own bundle, never one from a
/// system search path. Host tests on a Mac load the same file from the repo.
String _nativeLibraryPath(String name) {
  if (!Platform.isMacOS) return '$name.so';
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return p.absolute('macos', 'Libraries', '$name.dylib');
  }
  final contents = p.dirname(p.dirname(Platform.resolvedExecutable));
  return p.join(contents, 'Frameworks', '$name.dylib');
}
