part of '../common.dart';

/// Base Hive storage keyed by [id] + flavor suffix.
class CustomHiveStorage {
  final String id;

  const CustomHiveStorage({required this.id});

  static Future<void> init() async {
    await Hive.initFlutter();
  }

  Future<Box> openStorage(String name) async {
    return await Hive.openBox(_getStorageID(name));
  }

  Future<void> clearBox(String name) async {
    try {
      final box = await openStorage(name);
      await box.clear();
    } catch (e) {
      LoggerService.logError(
        'CustomHiveStorage -> clearBox($name) failed',
        exception: e,
      );
    }
  }

  String _getStorageID(String key) {
    return '$id.hive.${locator<DeviceService>().getFlavorMode().toStringSuffix()}.$key';
  }

  /// Recursively converts Hive `_Map<dynamic, dynamic>` graphs into plain
  /// `Map<String, dynamic>` / `List` trees safe for entity parsers.
  static Map<String, dynamic> castStoredMap(dynamic value) {
    final casted = castStoredValue(value);
    if (casted is Map<String, dynamic>) {
      return casted;
    }

    if (casted is Map) {
      return Map<String, dynamic>.from(casted);
    }

    throw FormatException('Expected Map, got ${value.runtimeType}');
  }

  static dynamic castStoredValue(dynamic value) {
    if (value is Map) {
      return Map<String, dynamic>.fromEntries(
        value.entries.map(
          (entry) => MapEntry(entry.key.toString(), castStoredValue(entry.value)),
        ),
      );
    }

    if (value is List) {
      return value.map(castStoredValue).toList();
    }

    return value;
  }
}
