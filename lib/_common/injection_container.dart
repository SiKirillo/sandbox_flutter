part of 'common.dart';

final locator = GetIt.instance;

void initLocator() {
  _initCommon();
}

void _initCommon() {
  /// Common
  locator.registerLazySingleton(
    () => AppBloc(AppState.initial()),
  );
  locator.registerLazySingleton(
    () => AppPreferencesStorage(),
  );
  locator.registerLazySingleton(
    () => AppRepository(),
  );
  locator.registerLazySingleton(
    () => DemoAuthRepository(),
  );

  /// Camera & Scanner
  locator.registerLazySingleton(
    () => CameraBloc(),
  );
  locator.registerLazySingleton(
    () => ScannerBloc(),
  );
  locator.registerLazySingleton(
    () => CameraRepository(),
  );

  /// Health Connect
  locator.registerLazySingleton(
    () => HealthActivityRepository(),
  );
  locator.registerLazySingleton(
    () => HealthConnectService(),
  );

  /// Providers
  locator.registerLazySingleton(
    () => ThemeProvider(),
  );
  locator.registerLazySingleton(
    () => NetworkProvider(),
  );

  /// Offline outbox
  locator.registerLazySingleton(
    () => OutboxHiveStorage(),
  );
  locator.registerLazySingleton(
    () => OutboxRepository(locator<OutboxHiveStorage>()),
  );

  /// Services
  locator.registerLazySingleton(
    () => BiometricService(),
  );
  locator.registerLazySingleton(
    () => DeviceService(),
  );
  locator.registerLazySingleton(
    () => LoggerService(),
  );
  locator.registerLazySingleton(
    () => PermissionService(),
  );
  locator.registerLazySingleton(
    () => LocaleProvider(),
  );
  locator.registerLazySingleton(
    () => LocationService(),
  );
  locator.registerLazySingleton(
    () => RouteTracker(),
  );
  locator.registerLazySingleton(
    () => SigningCertificateService(),
  );

  /// Widgets
  locator.registerLazySingleton(
    () => InAppNotificationProvider(),
  );
  locator.registerLazySingleton(
    () => InAppToastProvider(),
  );
  locator.registerLazySingleton(
    () => InAppSliderProvider(),
  );
  locator.registerLazySingleton(
    () => InAppDialogsProvider(),
  );
  locator.registerLazySingleton(
    () => InAppOverlayProvider(),
  );
  locator.registerLazySingleton(
    () => LoggerProvider(),
  );
}
