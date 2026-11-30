part of '../../common.dart';

/// Offline / network UX helpers. Auth session awareness is injectable.
class NetworkGuard {
  static bool suppressNotifications = false;

  /// Inject from the app (logged-in / guest session). Defaults to true.
  static bool Function() hasAuthSession = () => true;

  static String get noConnectionMessage => 'errors.other.no_internet'.tr();

  static String get offlineAwareMessage => 'errors.other.no_internet'.tr();

  static String get authRequiredOfflineMessage => 'errors.other.no_internet'.tr();

  static String get connectionTimeoutMessage => 'errors.http.server_errors.504'.tr();

  static String get sendTimeoutMessage => 'errors.http.server_errors.504'.tr();

  static String get receiveTimeoutMessage => 'errors.http.server_errors.504'.tr();

  static String get criticalNoConnectionMessage =>
      hasAuthSession() ? noConnectionMessage : authRequiredOfflineMessage;

  static String get sessionAwareOfflineMessage =>
      hasAuthSession() ? offlineAwareMessage : authRequiredOfflineMessage;

  static bool isNoConnectionUserMessage(String message) {
    if (message.isEmpty) {
      return false;
    }
    if (message == noConnectionMessage ||
        message == offlineAwareMessage ||
        message == authRequiredOfflineMessage) {
      return true;
    }
    return _looksLikeNetworkError(message);
  }

  static void notifyNoConnection({bool criticalNotification = false}) {
    if (suppressNotifications) {
      return;
    }
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.warning(
        message: criticalNotification ? criticalNoConnectionMessage : sessionAwareOfflineMessage,
      ),
    );
  }

  static Never failOffline({
    bool notifyUser = true,
    bool criticalNotification = false,
  }) {
    final shouldNotify = notifyUser && !suppressNotifications;
    if (shouldNotify) {
      notifyNoConnection(criticalNotification: criticalNotification);
    }
    throw StateError(noConnectionMessage);
  }

  static bool isDioNetworkError(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.unknown:
        return exception.error is SocketException;
      default:
        return false;
    }
  }

  static String? timeoutMessage(DioException exception) {
    switch (exception.type) {
      case DioExceptionType.connectionTimeout:
        return connectionTimeoutMessage;
      case DioExceptionType.sendTimeout:
        return sendTimeoutMessage;
      case DioExceptionType.receiveTimeout:
        return receiveTimeoutMessage;
      default:
        return null;
    }
  }

  static bool isTimeoutUserMessage(String message) {
    if (message.isEmpty) {
      return false;
    }
    return message == connectionTimeoutMessage ||
        message == sendTimeoutMessage ||
        message == receiveTimeoutMessage;
  }

  static bool _looksLikeNetworkError(String rawMessage) {
    final lower = rawMessage.toLowerCase();
    return lower.contains('socketexception') ||
        lower.contains('network is unreachable') ||
        lower.contains('failed host lookup') ||
        lower.contains('connection timed out') ||
        lower.contains('connection refused') ||
        lower.contains('connection errored') ||
        lower.contains('connection error') ||
        lower.contains('network error');
  }

  static void ensureOnline({
    bool notifyUser = true,
    bool criticalNotification = false,
  }) {
    if (!OfflineSyncPolicy.isOnline) {
      failOffline(
        notifyUser: notifyUser,
        criticalNotification: criticalNotification,
      );
    }
  }
}
