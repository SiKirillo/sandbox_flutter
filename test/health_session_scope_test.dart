import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sandbox_flutter/_common/common.dart';
import 'package:sandbox_flutter/features/demo/demo.dart';
import 'package:shared_preferences/shared_preferences.dart';

String _healthSessionScope() {
  final auth = locator<DemoAuthRepository>();
  if (!auth.hasSession || auth.isGuest) {
    return 'guest';
  }
  return (auth.displayName ?? 'guest').toLowerCase();
}

Future<void> _bootHealthScopeHarness() async {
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
  locator.registerLazySingleton(DemoAuthRepository.new);
  locator.registerLazySingleton<HealthSessionScope>(() => _healthSessionScope);
}

void main() {
  setUp(_bootHealthScopeHarness);

  tearDown(() async {
    await locator.reset();
  });

  test(
    'health scope is guest with no session and with a guest session',
    () async {
      final auth = locator<DemoAuthRepository>();
      expect(locator<HealthSessionScope>()(), 'guest');

      await auth.signInAsGuest();
      expect(locator<HealthSessionScope>()(), 'guest');
    },
  );

  test('health scope uses the lowercased member display name', () async {
    final auth = locator<DemoAuthRepository>();
    await auth.ensureMockupAccount();
    final error = await auth.login(
      name: 'Alex Rivera',
      password: 'sandboxdemo',
    );
    expect(error, isNull);
    expect(locator<HealthSessionScope>()(), 'alex rivera');
  });
}
