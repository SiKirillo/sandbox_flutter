part of '../../common.dart';

abstract class SyncFlushDelegate {
  Future<void> flush();
}

class OfflineMutationRunner {
  static SyncFlushDelegate? flushDelegate;

  static Future<void> run({
    required Future<void> Function() applyLocal,
    PendingOperation? operation,
    PendingOperation Function()? createOperation,
    bool tryFlush = true,
    bool awaitFlush = false,
  }) async {
    await applyLocal();

    final resolvedOperation = operation ?? createOperation?.call();
    if (resolvedOperation == null) {
      return;
    }

    await locator<OutboxRepository>().enqueue(resolvedOperation);

    if (!await OfflineSyncPolicy.canEnqueueRemoteSync()) {
      LoggerService.logTrace(
        'OfflineMutationRunner -> queued for post-login sync (no auth token)',
      );
      return;
    }

    if (tryFlush && await OfflineSyncPolicy.shouldSyncNow() && flushDelegate != null) {
      if (awaitFlush) {
        await flushDelegate!.flush();
      } else {
        unawaited(flushDelegate!.flush());
      }
    }
  }
}
