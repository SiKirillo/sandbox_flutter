import 'package:flutter_test/flutter_test.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:sandbox_flutter/_common/common.dart';
import 'package:sandbox_flutter/_common/services/in_app/notifications/in_app_notification_provider.dart';
import 'package:sandbox_flutter/features/demo/demo.dart';
import 'package:shared_preferences/shared_preferences.dart';

final class _CountingNotificationProvider extends InAppNotificationProvider {
  int addCount = 0;

  @override
  void addNotification(
    InAppNotificationData notification, {
    bool withValidation = false,
  }) {
    addCount += 1;
    super.addNotification(notification, withValidation: withValidation);
  }
}

Future<void> _bootAuthHarness() async {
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
  locator.registerLazySingleton<_CountingNotificationProvider>(
    _CountingNotificationProvider.new,
  );
  locator.registerLazySingleton<InAppNotificationProvider>(
    () => locator<_CountingNotificationProvider>(),
  );
}

void main() {
  group('DemoAuthRepository rules', () {
    test('hash is stable sha256 hex and not the password', () {
      final hash = DemoAuthRepository.hashPassword('secret');
      expect(hash, hasLength(64));
      expect(hash, isNot('secret'));
      expect(hash, DemoAuthRepository.hashPassword('secret'));
    });

    test('registration rejects empty name, short password, mismatch, and duplicate', () {
      expect(
        DemoAuthRepository.validateRegistration(
          name: '  ',
          password: 'abcd',
          confirmPassword: 'abcd',
          existing: const [],
        ),
        DemoAuthError.emptyName,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: 'abc',
          confirmPassword: 'abc',
          existing: const [],
        ),
        DemoAuthError.shortPassword,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: 'abcd',
          confirmPassword: 'abce',
          existing: const [],
        ),
        DemoAuthError.passwordMismatch,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'ada',
          password: 'abcd',
          confirmPassword: 'abcd',
          existing: const [DemoAccount(name: 'Ada', passwordHash: 'x')],
        ),
        DemoAuthError.nameTaken,
      );
      expect(
        DemoAuthRepository.validateRegistration(
          name: 'Ada',
          password: '    ',
          confirmPassword: '    ',
          existing: const [],
        ),
        DemoAuthError.shortPassword,
      );
    });

    test('login uses one error for unknown name and wrong password', () {
      final accounts = [
        DemoAccount(
          name: 'Ada',
          passwordHash: DemoAuthRepository.hashPassword('abcd'),
        ),
      ];

      expect(
        DemoAuthRepository.validateLogin(
          name: 'Missing',
          password: 'abcd',
          existing: accounts,
        ),
        DemoAuthError.wrongPassword,
      );
      expect(
        DemoAuthRepository.validateLogin(
          name: 'Ada',
          password: 'wrong',
          existing: accounts,
        ),
        DemoAuthError.wrongPassword,
      );
      expect(
        DemoAuthRepository.validateLogin(
          name: 'Ada',
          password: 'abcd',
          existing: accounts,
        ),
        isNull,
      );
    });
  });

  group('DemoAuthRepository corrupt storage', () {
    setUp(_bootAuthHarness);

    tearDown(() async {
      await locator.reset();
    });

    test('invalid JSON warns once', () async {
      final storage = locator<AppPreferencesStorage>();
      await storage.write(
        '${CustomPreferencesDatasource.safeKey}demo.accounts',
        '{',
      );
      final auth = locator<DemoAuthRepository>();
      final notifications = locator<_CountingNotificationProvider>();

      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 1);
      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 1);
    });

    test('non-list JSON warns once', () async {
      final storage = locator<AppPreferencesStorage>();
      await storage.write(
        '${CustomPreferencesDatasource.safeKey}demo.accounts',
        '{"name":"Ada"}',
      );
      final auth = locator<DemoAuthRepository>();
      final notifications = locator<_CountingNotificationProvider>();

      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 1);
      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 1);
    });

    test('successful write clears the corrupt warning flag', () async {
      final storage = locator<AppPreferencesStorage>();
      await storage.write(
        '${CustomPreferencesDatasource.safeKey}demo.accounts',
        '{',
      );
      final auth = locator<DemoAuthRepository>();
      final notifications = locator<_CountingNotificationProvider>();

      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 1);

      final error = await auth.register(
        name: 'Ada',
        password: 'abcd',
        confirmPassword: 'abcd',
      );
      expect(error, isNull);
      expect(auth.hasAccounts, isTrue);

      await storage.write(
        '${CustomPreferencesDatasource.safeKey}demo.accounts',
        '{',
      );
      expect(auth.hasAccounts, isFalse);
      expect(notifications.addCount, 2);
    });
  });
}
