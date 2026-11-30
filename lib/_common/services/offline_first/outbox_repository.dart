part of '../../common.dart';

/// Thin outbox: enqueue / read / mark done. Domain coalescing belongs in the app
/// via [coalesceBeforeWrite].
class OutboxRepository {
  OutboxRepository(this._storage);

  final OutboxHiveStorage _storage;

  /// Optional hook to cancel/merge conflicting pending ops before write.
  Future<void> Function(PendingOperation operation)? coalesceBeforeWrite;

  /// Return true to skip writing [operation] (e.g. cancelled by coalesce).
  Future<bool> Function(PendingOperation operation)? shouldSkipWrite;

  Future<void> enqueue(PendingOperation operation) async {
    LoggerService.logTrace(
      'OutboxRepository -> enqueue(${operation.domain}/${operation.type})',
    );
    await coalesceBeforeWrite?.call(operation);
    if (await shouldSkipWrite?.call(operation) ?? false) {
      return;
    }
    await _storage.writeOperation(operation);
  }

  Future<void> updateOperation(PendingOperation operation) async {
    LoggerService.logTrace(
      'OutboxRepository -> updateOperation(${operation.domain}/${operation.type})',
    );
    await _storage.updateOperation(operation);
  }

  Future<List<PendingOperation>> getPending() => _storage.readAllOperations();

  Future<void> markDone(String id) => _storage.deleteOperation(id);

  Future<void> incrementRetry(PendingOperation operation) async {
    await _storage.updateOperation(
      operation.copyWith(retryCount: operation.retryCount + 1),
    );
  }

  Future<int> pendingCount() => _storage.pendingCount();

  Future<void> clearAll() async {
    LoggerService.logTrace('OutboxRepository -> clearAll()');
    await _storage.clearAll();
  }

  Future<void> migrateGuestOperations(String newUserKey) {
    return _storage.migrateGuestOperations(newUserKey);
  }

  Future<void> cancelMatching({
    required String operationType,
    required bool Function(PendingOperation pending) matches,
  }) async {
    final pending = await getPending();
    for (final operation in pending) {
      if (operation.type == operationType && matches(operation)) {
        await markDone(operation.id);
      }
    }
  }
}
