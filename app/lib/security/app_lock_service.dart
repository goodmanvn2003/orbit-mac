import 'dart:io';

import 'package:flutter/services.dart';

/// Native device credential and window flag bridge for the in-app lock.
abstract class AppLockService {
  Future<bool> isDeviceSecure();

  Future<bool> authenticate({
    required String title,
    String subtitle = '',
    String description = '',
  });

  /// Confirms the owner of a Mac before a secret is shown. Only Macs ask.
  Future<bool> confirmOwner(String reason);

  Future<bool> setSecureFlag(bool enabled);

  Future<bool> copySensitiveText(String text);
}

class MethodChannelAppLockService implements AppLockService {
  const MethodChannelAppLockService();

  static const _channel = MethodChannel('orbit/app_lock');

  @override
  Future<bool> isDeviceSecure() async {
    try {
      return await _channel.invokeMethod<bool>('isDeviceSecure') ?? false;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> authenticate({
    required String title,
    String subtitle = '',
    String description = '',
  }) async {
    try {
      return await _channel.invokeMethod<bool>('authenticate', {
            'title': title,
            'subtitle': subtitle,
            'description': description,
          }) ??
          false;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> confirmOwner(String reason) async => false;

  @override
  Future<bool> setSecureFlag(bool enabled) async {
    try {
      return await _channel.invokeMethod<bool>('setSecureFlag', {
            'enabled': enabled,
          }) ??
          false;
    } on Object {
      return false;
    }
  }

  @override
  Future<bool> copySensitiveText(String text) async {
    if (!Platform.isAndroid) {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    }
    try {
      return await _channel.invokeMethod<bool>('copySensitive', {
            'text': text,
          }) ??
          false;
    } on MissingPluginException {
      await Clipboard.setData(ClipboardData(text: text));
      return true;
    } on Object {
      return false;
    }
  }
}

/// Non-Android fallback and default safe service: no lock and no channel calls.
class UnavailableAppLockService implements AppLockService {
  const UnavailableAppLockService();

  @override
  Future<bool> isDeviceSecure() async => false;

  @override
  Future<bool> authenticate({
    required String title,
    String subtitle = '',
    String description = '',
  }) async =>
      false;

  @override
  Future<bool> confirmOwner(String reason) async => false;

  @override
  Future<bool> setSecureFlag(bool enabled) async => false;

  @override
  Future<bool> copySensitiveText(String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    return true;
  }
}

/// App lock is not available on a Mac yet, but secrets still need the owner.
class MacAppLockService extends UnavailableAppLockService {
  const MacAppLockService();

  static const _channel = MethodChannel('orbit/app_lock');

  /// Asks for Touch ID or the login password. macOS shows "Orbit is trying to
  /// [reason]". True without asking when the account has no password, because
  /// there is nothing to check.
  @override
  Future<bool> confirmOwner(String reason) async {
    try {
      return await _channel.invokeMethod<bool>('confirmOwner', {
            'reason': reason,
          }) ??
          false;
    } on Object {
      return false;
    }
  }
}
