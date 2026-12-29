import 'dart:async';

import '../telegram_gateway/gateway.dart';
import 'vault_service.dart';

enum RemoteDeletionPhase {
  deleting,

  /// Retries on its own, for example after losing the connection.
  waiting,

  /// Another device may still need the files, so they stay on Telegram.
  kept,
}

class RemoteDeletionStatus {
  const RemoteDeletionStatus(this.phase, {this.done = 0, this.total = 0});

  final RemoteDeletionPhase phase;
  final int done;
  final int total;
}

/// Removes permanently deleted files from Telegram in the background, and
/// finishes what an earlier run could not.
class RemoteDeletions {
  RemoteDeletions(
    this._vault, {
    this.retryDelay = const Duration(seconds: 30),
  });

  static const Duration _maxRetryDelay = Duration(minutes: 15);

  final VaultService _vault;
  final Duration retryDelay;
  final StreamController<RemoteDeletionStatus?> _statuses =
      StreamController.broadcast();
  RemoteDeletionStatus? _status;
  StreamSubscription<void>? _queued;
  Timer? _timer;
  Future<void>? _pass;
  var _again = false;
  var _failures = 0;
  var _disposed = false;

  /// Null when there is nothing to report.
  RemoteDeletionStatus? get status => _status;

  Stream<RemoteDeletionStatus?> watch() => Stream.multi((listener) {
        listener.add(_status);
        final changes =
            _statuses.stream.listen(listener.add, onDone: listener.close);
        listener.onCancel = changes.cancel;
      });

  Future<void> start() {
    _queued ??= _vault.remoteDeletionsQueued.listen((_) => unawaited(run()));
    return run();
  }

  Future<void> run() {
    if (_disposed) return Future.value();
    _timer?.cancel();
    final running = _pass;
    if (running != null) {
      _again = true;
      return running;
    }
    return _pass = _run().whenComplete(() => _pass = null);
  }

  Future<void> _run() async {
    try {
      do {
        _again = false;
        final result = await _vault.deletePurgedRemoteParts(
          onProgress: (done, total) => _emit(
            RemoteDeletionStatus(
              RemoteDeletionPhase.deleting,
              done: done,
              total: total,
            ),
          ),
          shouldStop: () => _disposed,
        );
        _failures = 0;
        switch (result) {
          case RemoteDeletionResult.nothing:
            // Keeps an earlier notice about kept files.
            if (_status?.phase != RemoteDeletionPhase.kept) _emit(null);
          case RemoteDeletionResult.deleted:
            _emit(null);
          case RemoteDeletionResult.kept:
            _emit(const RemoteDeletionStatus(RemoteDeletionPhase.kept));
        }
      } while (_again && !_disposed);
    } on Object catch (error) {
      if (_disposed) return;
      _emit(const RemoteDeletionStatus(RemoteDeletionPhase.waiting));
      final factor = 1 << _failures.clamp(0, 5);
      _failures++;
      var delay = retryDelay * factor;
      if (delay > _maxRetryDelay) delay = _maxRetryDelay;
      if (error is FloodWaitException) {
        delay = Duration(seconds: error.waitSeconds + 1);
      }
      _timer = Timer(delay, () => unawaited(run()));
    }
  }

  void _emit(RemoteDeletionStatus? status) {
    if (_disposed) return;
    _status = status;
    _statuses.add(status);
  }

  Future<void> dispose() async {
    _disposed = true;
    _timer?.cancel();
    await _queued?.cancel();
    await _statuses.close();
  }
}
