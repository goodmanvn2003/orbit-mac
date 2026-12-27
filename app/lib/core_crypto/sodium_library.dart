import 'dart:io';

import 'package:path/path.dart' as p;

/// Where the native libsodium library is loaded from.
///
/// The Mac app only loads the copy inside its own bundle, never one from a
/// system search path. Host tests on a Mac load the same file from the repo.
final String sodiumLibraryPath = _sodiumLibraryPath();

String _sodiumLibraryPath() {
  if (!Platform.isMacOS) return 'libsodium.so';
  if (Platform.environment.containsKey('FLUTTER_TEST')) {
    return p.absolute('macos', 'Libraries', 'libsodium.dylib');
  }
  final contents = p.dirname(p.dirname(Platform.resolvedExecutable));
  return p.join(contents, 'Frameworks', 'libsodium.dylib');
}
