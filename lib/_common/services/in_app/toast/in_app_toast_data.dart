part of 'in_app_toast_provider.dart';

/// Payload for the one toast slot.
///
/// [key] identifies the toast for the builder. [failure] copies
/// [Failure.message] into the description. The toast does not dismiss on a timer;
/// something has to call [InAppToastProvider.removeToast].
final class InAppToastData {
  final int id;
  final ValueKey<String> key;
  final Object? label;
  final Object description;
  final String? actionText;
  final VoidCallback? onAction;

  const InAppToastData({
    required this.id,
    required this.key,
    this.label,
    required this.description,
    this.actionText,
    this.onAction,
  }) :  assert(label is Widget || label is String || label == null),
        assert(description is Widget || description is String);

  factory InAppToastData.custom({
    required ValueKey<String> key,
    Object? label,
    required Object description,
    String? actionText,
    VoidCallback? onAction,
  }) {
    return InAppToastData(
      id: Object.hash(key, label, description, actionText),
      key: key,
      label: label,
      description: description,
      actionText: actionText,
      onAction: onAction,
    );
  }

  factory InAppToastData.failure({
    required ValueKey<String> key,
    Object? label,
    required Failure failure,
    String? actionText,
    VoidCallback? onAction,
  }) {
    final description = failure.message;
    return InAppToastData(
      id: Object.hash(key, label, description, actionText),
      key: key,
      label: label,
      description: description,
      actionText: actionText,
      onAction: onAction,
    );
  }

  bool isEqual(InAppToastData? compare) {
    return id == compare?.id && key == compare?.key && label == compare?.label && description == compare?.description && actionText == compare?.actionText && onAction == compare?.onAction;
  }
}
