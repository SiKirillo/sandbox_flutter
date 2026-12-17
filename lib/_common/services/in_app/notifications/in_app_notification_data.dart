part of 'in_app_notification_provider.dart';

/// Banner tone: warning, success, or info.
///
/// The builder keeps a warning on screen for 10 seconds and every other type
/// for 4 seconds.
enum InAppNotificationType {
  warning,
  success,
  info,
}

/// One banner. [message] is a [String] or a [Widget].
///
/// [id] hashes the message, type, and flags, so equal content shares an id.
/// [fromFailure] always uses the warning tone. [isIgnored] makes the provider
/// drop the item.
final class InAppNotificationData {
  final int id;
  final Object message;
  final InAppNotificationType type;
  final bool isImportant;
  final bool isIgnored;

  const InAppNotificationData({
    required this.id,
    required this.message,
    required this.type,
    this.isImportant = false,
    this.isIgnored = false,
  }) : assert(message is Widget || message is String);

  factory InAppNotificationData.fromFailure({
    required Failure failure,
    bool isImportant = false,
    bool isIgnored = false,
  }) {
    final message = failure.message;
    final type = InAppNotificationType.warning;
    return InAppNotificationData(
      id: Object.hash(message, type, isImportant, isIgnored),
      message: message,
      type: type,
      isImportant: isImportant,
      isIgnored: isIgnored,
    );
  }

  factory InAppNotificationData.warning({
    required Object message,
    bool isImportant = false,
    bool isIgnored = false,
  }) {
    final type = InAppNotificationType.warning;
    return InAppNotificationData(
      id: Object.hash(message, type, isImportant, isIgnored),
      message: message,
      type: type,
      isImportant: isImportant,
      isIgnored: isIgnored,
    );
  }

  factory InAppNotificationData.success({
    required Object message,
    bool isImportant = false,
    bool isIgnored = false,
  }) {
    final type = InAppNotificationType.success;
    return InAppNotificationData(
      id: Object.hash(message, type, isImportant, isIgnored),
      message: message,
      type: type,
      isImportant: isImportant,
      isIgnored: isIgnored,
    );
  }

  factory InAppNotificationData.info({
    required Object message,
    bool isImportant = false,
    bool isIgnored = false,
  }) {
    final type = InAppNotificationType.info;
    return InAppNotificationData(
      id: Object.hash(message, type, isImportant, isIgnored),
      message: message,
      type: type,
      isImportant: isImportant,
      isIgnored: isIgnored,
    );
  }

  bool isEqual(InAppNotificationData? compare) {
    return id == compare?.id && message == compare?.message && type == compare?.type && isImportant == compare?.isImportant && isIgnored == compare?.isIgnored;
  }
}
