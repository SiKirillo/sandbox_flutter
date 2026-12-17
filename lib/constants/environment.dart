part of '../_common/common.dart';

/// App name, placeholder API host, and mock signing fingerprints.
///
/// [appAPI] is not a live backend. The fingerprints are stand-ins; the
/// release certificate check compares the installed signature with them.
/// Replace the fingerprints before a real release.
final class EnvironmentConstants {
  static const appName = 'Flutter Sandbox';
  static const appAPI = 'https://www.google.com/';

  /// Mock SHA-256 signing fingerprints (colon-separated). Replace with real keys before release.
  static const fingerprintDebugKey = '00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF';
  static const fingerprintStagingGooglePlayKey = '11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00';
  static const fingerprintReleaseUploadKey = '22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11';
  static const fingerprintReleaseGooglePlayKey = '33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22:33:44:55:66:77:88:99:AA:BB:CC:DD:EE:FF:00:11:22';
}
