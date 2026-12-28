import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sandbox_flutter/_common/common.dart';
import 'package:shared_preferences/shared_preferences.dart';

Future<void> _bootLocaleHarness() async {
  TestWidgetsFlutterBinding.ensureInitialized();
  SharedPreferences.setMockInitialValues({});
  PackageInfo.setMockInitialValues(
    appName: 'Flutter Sandbox',
    packageName: 'com.example.sandbox_flutter',
    version: '1.0.0',
    buildNumber: '1',
    buildSignature: '',
  );
  await CustomPreferencesDatasource.init();
  locator.registerLazySingleton(DeviceService.new);
  await locator<DeviceService>().init();
  locator.registerLazySingleton(AppPreferencesStorage.new);
  locator.registerLazySingleton(LocaleProvider.new);
}

void main() {
  setUp(_bootLocaleHarness);

  tearDown(() async {
    await locator.reset();
  });

  test('missing locale keys start the app in English', () async {
    final locale = locator<LocaleProvider>();
    await locale.init();
    expect(locale.language, LanguageType.en);
    expect(await locator<AppPreferencesStorage>().readLocale(), isNull);
  });

  test('legacy locale keys migrate to safe+ and delete the old keys', () async {
    final storage = locator<AppPreferencesStorage>();
    await storage.write('locale.language_code', 'ru');
    await storage.write('locale.script_code', null);

    final migrated = await storage.readLocale();
    expect(migrated?.languageCode, 'ru');
    expect(
      storage.read(
        '${CustomPreferencesDatasource.safeKey}locale.language_code',
      ),
      'ru',
    );
    expect(storage.read('locale.language_code'), isNull);

    await locator<LocaleProvider>().init();
    expect(locator<LocaleProvider>().language, LanguageType.ru);
  });

  test(
    'deletePreferencesSafely keeps a saved English or Russian locale',
    () async {
      final storage = locator<AppPreferencesStorage>();
      await storage.writeLocale(LanguageType.ru.toLocale());
      await CustomPreferencesDatasource.deletePreferencesSafely();
      expect((await storage.readLocale())?.languageCode, 'ru');

      await storage.writeLocale(LanguageType.en.toLocale());
      await CustomPreferencesDatasource.deletePreferencesSafely();
      expect((await storage.readLocale())?.languageCode, 'en');
    },
  );
}
