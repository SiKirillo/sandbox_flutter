part of '../../common.dart';

/// Decides whether a queued mutation may leave the device.
///
/// [hasAuthToken] defaults to true, so a build that never injects a token
/// check will sync whenever [NetworkProvider] is online. [shouldSyncNow]
/// requires both.
class OfflineSyncPolicy {
  /// Inject from the app (e.g. token exists). Defaults to always true.
  static Future<bool> Function() hasAuthToken = () async => true;

  static bool get isOnline => locator<NetworkProvider>().isConnected;

  static Future<bool> canEnqueueRemoteSync() => hasAuthToken();

  static Future<bool> shouldSyncNow() async {
    return isOnline && await hasAuthToken();
  }
}
