import 'dart:io';

import 'package:flutter/services.dart';

const String vaultLocationChannelName = 'orbit/vault_location';

/// The folder the user picked for vault files can no longer be opened, for
/// example because it was deleted or its drive is not connected.
class VaultFolderMissingException implements Exception {
  const VaultFolderMissingException();

  @override
  String toString() => 'VaultFolderMissingException';
}

/// Where the user keeps encrypted vault files on platforms that let them pick.
abstract class VaultLocation {
  /// Asks the user for a folder and remembers it. Null means they cancelled.
  Future<Directory?> choose({required String message, required String button});

  /// The remembered folder, or null when none was ever picked. Throws
  /// [VaultFolderMissingException] when it cannot be opened, so the caller
  /// never falls back to a new empty vault.
  Future<Directory?> resolve();

  /// Forgets the folder without touching its contents.
  Future<void> clear();
}

/// Keeps a security-scoped bookmark, which is what lets the sandboxed Mac app
/// reach the folder again after a restart.
class MacVaultLocation implements VaultLocation {
  const MacVaultLocation({
    MethodChannel channel = const MethodChannel(vaultLocationChannelName),
  }) : _channel = channel;

  final MethodChannel _channel;

  @override
  Future<Directory?> choose({
    required String message,
    required String button,
  }) async {
    final path = await _channel.invokeMethod<String>(
      'choose',
      {'message': message, 'button': button},
    );
    return path == null ? null : Directory(path);
  }

  @override
  Future<Directory?> resolve() async {
    try {
      final path = await _channel.invokeMethod<String>('resolve');
      return path == null ? null : Directory(path);
    } on PlatformException {
      throw const VaultFolderMissingException();
    }
  }

  @override
  Future<void> clear() => _channel.invokeMethod<void>('clear');
}
