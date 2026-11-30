part of '../../common.dart';

class OfflineSyncPolicy {
  /// Inject from the app (e.g. token exists). Defaults to always true.
  static Future<bool> Function() hasAuthToken = () async => true;

  static bool get isOnline => locator<NetworkProvider>().isConnected;

  static Future<bool> canEnqueueRemoteSync() => hasAuthToken();

  static Future<bool> shouldSyncNow() async {
    return isOnline && await hasAuthToken();
  }
}
