part of 'firebase_core_service.dart';

/// Crashlytics and analytics hooks that no-op without a [FirebaseApp].
///
/// [init] and [recordError] log a warning and return when Firebase was never
/// initialized. The release signature path calls [recordInvalidSignature] and
/// has to tolerate that skip.
class FirebaseCrashlyticsService {
  static bool get _isFirebaseReady => Firebase.apps.isNotEmpty;

  static Future<void> init() async {
    LoggerService.logTrace('FirebaseCrashlyticsService -> init()');
    if (!_isFirebaseReady) {
      LoggerService.logWarning(
        'FirebaseCrashlyticsService -> init() skipped: Firebase not initialized',
      );
      return;
    }

    await Future.wait([
      FirebaseCrashlytics.instance.setCrashlyticsCollectionEnabled(true),
      FirebaseAnalytics.instance.setAnalyticsCollectionEnabled(true),
      FirebaseCrashlytics.instance.log('FirebaseCrashlyticsService -> init()'),
      FirebaseCrashlytics.instance.setCustomKey('app_version', locator<DeviceService>().getBuildVersionPlaceholder()),
    ]);

    FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterError;
    PlatformDispatcher.instance.onError = (error, stack) {
      FirebaseCrashlytics.instance.recordError(error, stack, fatal: true);
      return true;
    };
  }

  static Future<void> recordError({
    required dynamic error,
    required dynamic stackTrace,
    bool isFatal = false,
  }) async {
    if (!_isFirebaseReady) {
      LoggerService.logError(
        'FirebaseCrashlyticsService -> recordError() skipped: Firebase not initialized',
        exception: error is Object ? error : null,
        stackTrace: stackTrace is StackTrace ? stackTrace : null,
      );
      return;
    }

    await FirebaseCrashlytics.instance.recordError(error, stackTrace, fatal: isFatal);
  }

  /// Non-fatal for a certificate that is not in the allowlist. [normalized] is the hex that was rejected.
  static Future<void> recordInvalidSignature({
    required String message,
    required String normalized,
  }) async {
    if (!_isFirebaseReady) {
      LoggerService.logError(
        'FirebaseCrashlyticsService -> recordInvalidSignature() skipped: Firebase not initialized\n'
        '$message\nsigning_certificate=$normalized',
      );
      return;
    }

    await Future.wait([
      FirebaseCrashlytics.instance.log(message),
      FirebaseCrashlytics.instance.setCustomKey('signing_certificate', normalized),
      FirebaseCrashlytics.instance.recordError(StateError(message), StackTrace.current, fatal: false),
    ]);
    await FirebaseCrashlytics.instance.sendUnsentReports();
  }

  static Future<void> crash() async {
    if (!_isFirebaseReady) {
      LoggerService.logWarning(
        'FirebaseCrashlyticsService -> crash() skipped: Firebase not initialized',
      );
      return;
    }

    await FirebaseCrashlytics.instance.log('FirebaseCrashlyticsService -> crash()');
    FirebaseCrashlytics.instance.crash();
  }
}
