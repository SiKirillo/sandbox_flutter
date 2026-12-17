part of '../../common.dart';

/// Hive box `pending_operations` for the outbox, storage id `sync_outbox`.
///
/// Set [resolveCurrentUserKey] to filter reads to one user. Leave it null
/// and every stored operation is returned.
class OutboxHiveStorage extends CustomHiveStorage {
  OutboxHiveStorage() : super(id: 'sync_outbox');

  static const String _boxName = 'pending_operations';

  /// Optional filter; when null, all operations are returned.
  String Function()? resolveCurrentUserKey;

  Future<void> writeOperation(PendingOperation operation) async {
    try {
      final box = await openStorage(_boxName);
      await box.put(operation.id, operation.toMap());
    } catch (e) {
      LoggerService.logError(
        'OutboxHiveStorage -> writeOperation(${operation.id})',
        exception: e,
      );
    }
  }

  Future<void> deleteOperation(String id) async {
    try {
      final box = await openStorage(_boxName);
      await box.delete(id);
    } catch (e) {
      LoggerService.logError(
        'OutboxHiveStorage -> deleteOperation($id)',
        exception: e,
      );
    }
  }

  Future<List<PendingOperation>> readAllOperations() async {
    try {
      final box = await openStorage(_boxName);
      final currentUserKey = resolveCurrentUserKey?.call();
      final operations = <PendingOperation>[];
      for (final value in box.values) {
        if (value is Map) {
          final operation = PendingOperation.fromMap(
            CustomHiveStorage.castStoredMap(value),
          );
          if (currentUserKey == null ||
              operation.userKey == null ||
              operation.userKey == currentUserKey) {
            operations.add(operation);
          }
        }
      }
      operations.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      return operations;
    } catch (e) {
      LoggerService.logError(
        'OutboxHiveStorage -> readAllOperations()',
        exception: e,
      );
      return [];
    }
  }

  Future<void> migrateGuestOperations(String newUserKey) async {
    try {
      final box = await openStorage(_boxName);
      for (final key in box.keys) {
        final value = box.get(key);
        if (value is Map) {
          final map = CustomHiveStorage.castStoredMap(value);
          final operation = PendingOperation.fromMap(map);
          if (operation.userKey == null || operation.userKey == 'guest') {
            final updated = operation.copyWith(userKey: newUserKey);
            await box.put(key, updated.toMap());
          }
        }
      }
    } catch (e, stackTrace) {
      LoggerService.logError(
        'OutboxHiveStorage -> migrateGuestOperations() failed',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> updateOperation(PendingOperation operation) async {
    await writeOperation(operation);
  }

  Future<int> pendingCount() async {
    final box = await openStorage(_boxName);
    return box.length;
  }

  Future<void> clearAll() async {
    LoggerService.logTrace('OutboxHiveStorage -> clearAll()');
    await clearBox(_boxName);
  }
}
