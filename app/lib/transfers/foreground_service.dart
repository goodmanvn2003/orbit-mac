import 'dart:async';

import 'package:flutter_foreground_task/flutter_foreground_task.dart';

import '../core_models/models.dart';
import '../db/database.dart';
import '../l10n/l10n.dart';
import 'transfer_queue.dart';
import 'transfer_ui.dart';

/// Starts the Android foreground service for one notification snapshot.
typedef ForegroundStarter = Future<bool> Function({
  required String title,
  required String text,
});

/// Rewrites the running notification for one notification snapshot.
typedef ForegroundUpdater = Future<bool> Function({
  required String title,
  required String text,
});

/// Stops the Android foreground service.
typedef ForegroundStopper = Future<void> Function();

const int _foregroundServiceId = 256;

/// Keeps the process alive while the transfer queue has work.
///
/// Starts the service on the first active or queued job, rewrites the
/// notification as progress changes (at most once per [throttle]), and
/// stops the service when no active or queued job remains. Platform
/// failures are swallowed and reported as `false` from [update], so a
/// missing platform channel can never crash the app behind the queue.
class TransferForegroundService {
  TransferForegroundService({
    ForegroundStarter? starter,
    ForegroundUpdater? updater,
    ForegroundStopper? stopper,
    this.throttle = const Duration(seconds: 1),
    DateTime Function()? clock,
    AppLocalizations Function()? strings,
  })  : _strings = strings ?? fallbackLocalizations,
        _starter = starter ??
            (({required title, required text}) => _startWithPlatform(
                  title: title,
                  text: text,
                  strings: (strings ?? fallbackLocalizations)(),
                )),
        _updater = updater ??
            (({required title, required text}) => _updateWithPlatform(
                  title: title,
                  text: text,
                  strings: (strings ?? fallbackLocalizations)(),
                )),
        _stopper = stopper ?? _stopWithPlatform,
        _now = clock ?? DateTime.now;

  final AppLocalizations Function() _strings;
  final ForegroundStarter _starter;
  final ForegroundUpdater _updater;
  final ForegroundStopper _stopper;
  final DateTime Function() _now;

  /// Minimum spacing between notification rewrites while running.
  final Duration throttle;

  StreamSubscription<List<JobRow>>? _subscription;
  Future<void> _tail = Future<void>.value();
  bool _running = false;
  String? _lastText;
  DateTime? _lastSentAt;

  /// Watches [queue] and reconciles the service with every job snapshot.
  Future<bool> start(TransferQueue queue) => watchJobs(queue.watchJobs());

  /// Watches [jobs] and reconciles the service with every snapshot.
  Future<bool> watchJobs(Stream<List<JobRow>> jobs) async {
    try {
      await _subscription?.cancel();
      _subscription = jobs.listen(
        (rows) {
          unawaited(_serialized(() => _reconcile(rows)));
        },
        onError: (_) {},
      );
      return true;
    } on Object {
      return false;
    }
  }

  /// Reconciles the service with one job snapshot.
  ///
  /// Returns false when the platform refused or failed the required
  /// start, update, or stop. A later snapshot retries from the failed
  /// state, so one failure never wedges the watcher.
  Future<bool> update(List<JobRow> jobs) => _serialized(() => _reconcile(jobs));

  /// Stops watching and stops the service if it is running. Idempotent.
  Future<void> stop() async {
    final subscription = _subscription;
    _subscription = null;
    await subscription?.cancel();
    await _serialized(() async {
      if (!_running) return;
      _running = false;
      _lastText = null;
      _lastSentAt = null;
      try {
        await _stopper();
      } on Object {
        // A failed stop must not crash whoever disposed the queue.
      }
    });
  }

  Future<T> _serialized<T>(Future<T> Function() action) async {
    final previous = _tail;
    final gate = Completer<void>();
    _tail = gate.future;
    await previous;
    try {
      return await action();
    } finally {
      gate.complete();
    }
  }

  Future<bool> _reconcile(List<JobRow> rows) async {
    final text = _notificationText(rows);
    if (text == null) {
      if (!_running) return true;
      _running = false;
      _lastText = null;
      _lastSentAt = null;
      try {
        await _stopper();
        return true;
      } on Object {
        _running = true;
        return false;
      }
    }
    if (!_running) {
      final started = await _callSafely(
        () => _starter(title: _strings().transferNotificationTitle, text: text),
      );
      if (!started) return false;
      _running = true;
      _lastText = text;
      _lastSentAt = _now();
      return true;
    }
    if (text == _lastText) return true;
    final sentAt = _now();
    final lastSentAt = _lastSentAt;
    if (lastSentAt != null && sentAt.difference(lastSentAt) < throttle) {
      return true;
    }
    final updated = await _callSafely(
      () => _updater(title: _strings().transferNotificationTitle, text: text),
    );
    if (!updated) {
      _running = false;
      _lastText = null;
      _lastSentAt = null;
      return false;
    }
    _lastText = text;
    _lastSentAt = sentAt;
    return true;
  }

  Future<bool> _callSafely(Future<bool> Function() call) async {
    try {
      return await call();
    } on Object {
      return false;
    }
  }

  /// Notification text for the current job, or null when the queue is idle.
  String? _notificationText(List<JobRow> rows) {
    for (final view in activeTransferJobs(transferJobsFromRows(rows))) {
      if (view.state != JobState.active && view.state != JobState.queued) {
        continue;
      }
      final percent = (view.progress * 100).round().clamp(0, 100);
      return _strings().transferNotificationProgress(percent);
    }
    return null;
  }
}

bool _platformInitialized = false;

void _initPlatformOnce(AppLocalizations strings) {
  if (_platformInitialized) return;
  _platformInitialized = true;
  FlutterForegroundTask.init(
    androidNotificationOptions: AndroidNotificationOptions(
      channelId: 'orbit_transfers',
      channelName: strings.transfersTitle,
      channelDescription: strings.transferNotificationChannel,
      onlyAlertOnce: true,
      visibility: NotificationVisibility.VISIBILITY_PRIVATE,
    ),
    iosNotificationOptions: const IOSNotificationOptions(
      showNotification: false,
      playSound: false,
    ),
    foregroundTaskOptions: ForegroundTaskOptions(
      eventAction: ForegroundTaskEventAction.nothing(),
      allowWakeLock: true,
    ),
  );
  FlutterForegroundTask.initCommunicationPort();
}

Future<bool> _startWithPlatform({
  required String title,
  required String text,
  required AppLocalizations strings,
}) async {
  _initPlatformOnce(strings);
  // Android 13 and newer hide foreground notifications without this grant.
  // Denial must not block transfers, so every failure here is swallowed.
  try {
    await FlutterForegroundTask.requestNotificationPermission();
  } on Object {
    // The service may still run. The pill and Transfers tab stay accurate.
  }
  if (await FlutterForegroundTask.isRunningService) {
    final result = await FlutterForegroundTask.updateService(
      notificationTitle: title,
      notificationText: text,
    );
    return result is ServiceRequestSuccess;
  }
  final result = await FlutterForegroundTask.startService(
    serviceId: _foregroundServiceId,
    notificationTitle: title,
    notificationText: text,
    callback: startCallback,
  );
  return result is ServiceRequestSuccess;
}

Future<bool> _updateWithPlatform({
  required String title,
  required String text,
  required AppLocalizations strings,
}) async {
  _initPlatformOnce(strings);
  final result = await FlutterForegroundTask.updateService(
    notificationTitle: title,
    notificationText: text,
  );
  return result is ServiceRequestSuccess;
}

Future<void> _stopWithPlatform() async {
  await FlutterForegroundTask.stopService();
}

// The task isolate only keeps the engine alive; transfers run in the main isolate.
@pragma('vm:entry-point')
void startCallback() {
  FlutterForegroundTask.setTaskHandler(_KeepAliveTaskHandler());
}

class _KeepAliveTaskHandler extends TaskHandler {
  @override
  Future<void> onStart(DateTime timestamp, TaskStarter starter) async {}

  @override
  void onRepeatEvent(DateTime timestamp) {}

  @override
  Future<void> onDestroy(DateTime timestamp) async {}
}
