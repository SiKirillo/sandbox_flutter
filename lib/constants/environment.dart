part of '../_common/common.dart';

/// App-wide environment values.
final class EnvironmentConstants {
  static const appName = 'Flutter Sandbox';
  static const appAPI = 'https://www.google.com/';

  /// Mock SHA-256 signing fingerprints (colon-separated). Replace with real keys before release.
  static const fingerprintDebugKey = '00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF';
  static const fingerprintStagingGooglePlayKey = '11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00';
  static const fingerprintReleaseUploadKey = '22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11';
  static const fingerprintReleaseGooglePlayKey = '33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22';
}
