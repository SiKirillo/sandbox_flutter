part of 'firebase_core_service.dart';

class FirebaseRemoteConfigService {
  static FirebaseRemoteConfig? _remoteConfig;
  static FlavorMode? _flavor;
  static bool _ready = false;

  static const _fetchTimeout = Duration(seconds: 5);
  static const _minimumFetchInterval = Duration(hours: 12);

  static Future<void> init(FlavorMode flavor, FirebaseApp app) async {
    LoggerService.logTrace('FirebaseRemoteConfigService -> init(flavor: $flavor)');
    _flavor = flavor;

    try {
      final remoteConfig = FirebaseRemoteConfig.instanceFor(app: app);
      _remoteConfig = remoteConfig;
      await remoteConfig.ensureInitialized();
      await remoteConfig.setConfigSettings(RemoteConfigSettings(
        fetchTimeout: _fetchTimeout,
        minimumFetchInterval: _minimumFetchInterval,
      ));
      await remoteConfig.setDefaults(_getFlavorModeSettings(flavor));
      _ready = true;
      await remoteConfig.fetchAndActivate().timeout(_fetchTimeout);
    } on Object catch (e) {
      LoggerService.logError('FirebaseRemoteConfigService -> init()', exception: e);
    }
  }

  static bool isFeatureEnabled(FirebaseRemoteFlag flag) {
    final remoteConfig = _remoteConfig;
    if (!_ready || remoteConfig == null) {
      return _defaultBool(flag);
    }
    return remoteConfig.getBool(flag.key);
  }

  static double getDoubleFlag(FirebaseRemoteFlag flag) {
    final remoteConfig = _remoteConfig;
    if (!_ready || remoteConfig == null) {
      return _defaultDouble(flag);
    }
    return remoteConfig.getDouble(flag.key);
  }

  /// Kept for FlappyBird-style params from older sandboxes / product leftovers.
  static double getFlappyBirdParam(FirebaseRemoteFlag flag) => getDoubleFlag(flag);

  static int getIntFlag(FirebaseRemoteFlag flag) {
    final remoteConfig = _remoteConfig;
    if (!_ready || remoteConfig == null) {
      return _defaultInt(flag);
    }
    return remoteConfig.getInt(flag.key);
  }

  static bool _defaultBool(FirebaseRemoteFlag flag) {
    final value = _defaults()[flag.key];
    if (value is bool) return value;
    return false;
  }

  static double _defaultDouble(FirebaseRemoteFlag flag) {
    final value = _defaults()[flag.key];
    if (value is num) return value.toDouble();
    return 0;
  }

  static int _defaultInt(FirebaseRemoteFlag flag) {
    final value = _defaults()[flag.key];
    if (value is num) return value.toInt();
    return 0;
  }

  static Map<String, dynamic> _defaults() {
    return _getFlavorModeSettings(_flavor ?? FlavorMode.prod);
  }

  static Map<String, dynamic> _getFlavorModeSettings(FlavorMode flavor) {
    // Same defaults per flavor for now; extend per product as needed.
    switch (flavor) {
      case FlavorMode.prod:
      case FlavorMode.staging:
      case FlavorMode.stable:
      case FlavorMode.dev:
      case FlavorMode.none:
        return {
          FirebaseRemoteFlag.commonSelectLanguage.key: true,
        };
    }
  }
}

enum FirebaseRemoteFlag {
  /// Common
  commonSelectLanguage,
}

extension FirebaseRemoteFlagExtension on FirebaseRemoteFlag {
  String get key => switch (this) {
        FirebaseRemoteFlag.commonSelectLanguage => 'select_language_enabled',
      };
}
