part of '../../common.dart';

/// Generic outbox operation. Domain/type are free-form strings owned by the consumer.
class PendingOperation {
  final String id;
  final String domain;
  final String type;
  final Map<String, dynamic> payload;
  final DateTime createdAt;
  final int retryCount;
  final String? groupKey;
  final String? userKey;

  const PendingOperation({
    required this.id,
    required this.domain,
    required this.type,
    required this.payload,
    required this.createdAt,
    this.retryCount = 0,
    this.groupKey,
    this.userKey,
  });

  PendingOperation copyWith({
    int? retryCount,
    Map<String, dynamic>? payload,
    String? userKey,
  }) {
    return PendingOperation(
      id: id,
      domain: domain,
      type: type,
      payload: payload ?? this.payload,
      createdAt: createdAt,
      retryCount: retryCount ?? this.retryCount,
      groupKey: groupKey,
      userKey: userKey ?? this.userKey,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'domain': domain,
        'type': type,
        'payload': payload,
        'createdAt': createdAt.toIso8601String(),
        'retryCount': retryCount,
        'groupKey': groupKey,
        'userKey': userKey,
      };

  factory PendingOperation.fromMap(Map<String, dynamic> map) {
    return PendingOperation(
      id: map['id'] as String,
      domain: map['domain'] as String,
      type: map['type'] as String,
      payload: CustomHiveStorage.castStoredMap(map['payload']),
      createdAt: DateTime.parse(map['createdAt'] as String),
      retryCount: map['retryCount'] as int? ?? 0,
      groupKey: map['groupKey'] as String?,
      userKey: map['userKey'] as String?,
    );
  }
}

/// Builds a [PendingOperation] with a new UUID.
///
/// The user key comes from [userKey], then [resolveUserKey], then `'guest'`.
/// Domain and type are free-form strings owned by the caller.
class PendingOperationFactory {
  static const _uuid = Uuid();

  /// [resolveUserKey] defaults to `'guest'`. Inject auth-aware key from the app.
  static PendingOperation create({
    required String domain,
    required String type,
    required Map<String, dynamic> payload,
    String? groupKey,
    String? userKey,
    String Function()? resolveUserKey,
  }) {
    return PendingOperation(
      id: _uuid.v4(),
      domain: domain,
      type: type,
      payload: payload,
      createdAt: DateTime.now(),
      groupKey: groupKey,
      userKey: userKey ?? resolveUserKey?.call() ?? 'guest',
    );
  }
}
