part of '../../../common.dart';

/// Preferences box `core` for first launch, locale, and theme mode.
///
/// A missing `is_first_launch` flag reads as true. Locale is stored as
/// language and script codes, not as a serialized [Locale].
class AppPreferencesStorage extends CustomPreferencesDatasource {
  AppPreferencesStorage() : super(id: 'core');

  Future<bool> readInitialConfiguration() async {
    LoggerService.logTrace('AppPreferencesStorage -> readInitialConfiguration()');
    return (await read('is_first_launch')) ?? true;
  }

  Future<void> writeInitialConfiguration(bool isFirstLaunch) async {
    LoggerService.logTrace('AppPreferencesStorage -> writeInitialConfiguration()');
    await write('is_first_launch', isFirstLaunch);
  }

  Future<Locale?> readLocale() async {
    LoggerService.logTrace('AppPreferencesStorage -> readLocale()');
    final languageCode = await read('locale.language_code');
    final scriptCode = await read('locale.script_code');
    if (languageCode == null || languageCode == '') {
      return null;
    }

    return Locale.fromSubtags(languageCode: languageCode, scriptCode: scriptCode);
  }

  Future<void> writeLocale(Locale locale) async {
    LoggerService.logTrace('AppPreferencesStorage -> writeLocale()');
    await write('locale.language_code', locale.languageCode);
    await write('locale.script_code', locale.scriptCode);
  }

  Future<ThemeMode?> readThemeMode() async {
    LoggerService.logTrace('AppPreferencesStorage -> readThemeMode()');
    final saved = await read('${CustomPreferencesDatasource.safeKey}theme_mode') as String?;
    if (saved == null || saved.isEmpty) return null;
    for (final mode in ThemeMode.values) {
      if (mode.name == saved) return mode;
    }
    return null;
  }

  Future<void> writeThemeMode(ThemeMode mode) async {
    LoggerService.logTrace('AppPreferencesStorage -> writeThemeMode($mode)');
    await write('${CustomPreferencesDatasource.safeKey}theme_mode', mode.name);
  }
}
