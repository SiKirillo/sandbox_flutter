part of '../common.dart';

/// Abstract model of shared preferences.
/// To separate all other implementations we use personal id and build mode name.
/// Keys that contain [safeKey] (or legacy `safe_`) survive [deletePreferencesSafely].
///
/// **Must call [init] before using any instance** (e.g. during app bootstrap).
class CustomPreferencesDatasource {
  final String id;
  static late SharedPreferences _preferences;

  const CustomPreferencesDatasource({required this.id});

  /// Marker for keys that must survive logout wipe. Prefer embedding in the
  /// logical key, e.g. `'${safeKey}locale.language_code'`.
  static const safeKey = 'safe+';

  static Future<void> init() async {
    _preferences = await SharedPreferences.getInstance();
  }

  static Future<void> deletePreferences() async {
    await _preferences.clear();
  }

  static Future<void> deletePreferencesSafely() async {
    final keys = _preferences.getKeys();
    for (final key in keys) {
      if (!_isSafeStorageKey(key)) {
        await _preferences.remove(key);
      }
    }
  }

  static bool _isSafeStorageKey(String key) {
    return key.contains(safeKey) || key.contains('safe_');
  }

  dynamic read(String key) {
    return _preferences.get(_getStorageID(key));
  }

  Future<void> write(String key, dynamic value) async {
    if (value == null) {
      await delete(key);
      return;
    }

    switch (value.runtimeType) {
      case const (String): {
        await _preferences.setString(_getStorageID(key), value);
        break;
      }

      case const (int): {
        await _preferences.setInt(_getStorageID(key), value);
        break;
      }

      case const (double): {
        await _preferences.setDouble(_getStorageID(key), value);
        break;
      }

      case const (bool): {
        await _preferences.setBool(_getStorageID(key), value);
        break;
      }

      case const (List<String>): {
        await _preferences.setStringList(_getStorageID(key), value);
        break;
      }

      default: {
        throw Exception('Invalid value type: ${value.runtimeType}');
      }
    }
  }

  Future<void> delete(String key) async {
    await _preferences.remove(_getStorageID(key));
  }

  String _getStorageID(String key) {
    return '$id.shared_preferences.${locator<DeviceService>().getFlavorMode().toStringSuffix()}.$key';
  }
}
