part of '../../common.dart';

/// Optional push of the outbox.
///
/// [OfflineMutationRunner] calls [flush] when [OfflineSyncPolicy.shouldSyncNow]
/// is true. The app sets one delegate. Do not add a second outbox.
abstract class SyncFlushDelegate {
  Future<void> flush();
}

/// Applies a local change, then enqueues one [PendingOperation].
///
/// Local state is written before the queue. With no operation the method
/// returns. When [OfflineSyncPolicy.canEnqueueRemoteSync] is false the
/// operation stays queued. A flush runs only when [tryFlush] is set, the
/// policy allows sync, and [flushDelegate] is installed.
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
