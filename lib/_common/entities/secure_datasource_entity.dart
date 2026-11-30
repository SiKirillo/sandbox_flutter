part of '../common.dart';

/// Abstract model of secure storage.
/// To separate all other implementations we use personal id and build mode name.
class CustomSecureDatasource {
  final String id;

  /// FSS 10.x defaults to [AndroidOptions.resetOnError] = true, which wipes
  /// Keystore values on read errors (common on MIUI). EncryptedSharedPreferences
  /// is deprecated in 10.3.1 and ignored — do not enable it on existing installs.
  static const _storage = FlutterSecureStorage(
    aOptions: AndroidOptions(resetOnError: false),
    iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
  );

  const CustomSecureDatasource({required this.id});

  static Future<void> deleteStorage() async {
    await _storage.deleteAll();
  }

  Future<String?> read(String key) async {
    return await _storage.read(key: _getStorageID(key));
  }

  Future<void> write(String key, String? value) async {
    await _storage.write(key: _getStorageID(key), value: value);
  }

  Future<void> delete(String key) async {
    await _storage.delete(key: _getStorageID(key));
  }

  String _getStorageID(String key) {
    return '$id.secure_storage.${locator<DeviceService>().getFlavorMode().toStringSuffix()}.$key';
  }
}
