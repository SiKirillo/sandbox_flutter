import 'dart:async';
import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart' as material_ui;
import 'package:provider/provider.dart';

import '_common/common.dart';
import '_common/services/firebase/firebase_core_service.dart';
import '_common/services/logger/logger_service.dart';
import '_common/services/in_app/dialogs/in_app_dialogs_provider.dart';
import '_common/services/in_app/notifications/in_app_notification_provider.dart';
import '_common/services/in_app/overlay/in_app_overlay_provider.dart';
import '_common/services/in_app/slider/in_app_slider_provider.dart';
import '_common/services/in_app/toast/in_app_toast_provider.dart';
import 'features/camera/camera.dart';

/// Starts the process inside a guarded zone and builds the widget tree.
///
/// Startup runs to completion before [runApp]. If that startup throws, a
/// minimal [CustomText] screen is still mounted so the process does not sit
/// on a blank frame. After the first frame, an Android release build compares
/// the signing certificate with [EnvironmentConstants] and exits when it
/// does not match.
Future<void> main() async {
  runZonedGuarded(() async {
    try {
      await _init();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_verifySignatureAfterFirstFrame());
      });

      runApp(
        EasyLocalization(
          supportedLocales: LocaleProvider.supportedLocales,
          startLocale: locator<LocaleProvider>().language.toLocale(),
          fallbackLocale: Locale('en'),
          // assetLoader: MergedAssetLoader(),
          path: 'assets/translations',
          useOnlyLangCode: true,
          useFallbackTranslations: true,
          ignorePluralRules: false,
          child: FlutterApp(),
        ),
      );
    } catch (error, stackTrace) {
      LoggerService.logError(
        'Init failed',
        exception: error,
        stackTrace: stackTrace,
      );
      runApp(
        MaterialApp(
          home: material_ui.MaterialUiCompatibilityBridge(
            child: Material(
              type: MaterialType.transparency,
              child: ScaffoldWrapper(
                child: Center(child: CustomText(text: _initFailedMessage())),
              ),
            ),
          ),
        ),
      );
    }
  }, _reportStartupError);
}

/// Release-only. Runs after the first frame. Crashlytics is already initialized in [_init].
Future<void> _verifySignatureAfterFirstFrame() async {
  if (!Platform.isAndroid) return;
  if (locator<DeviceService>().getBuildMode() != BuildMode.release) return;

  final device = locator<DeviceService>();
  final result = await locator<SigningCertificateService>().inspect(
    BuildMode.release,
  );

  final raw = result.raw?.trim() ?? '';
  final normalized = result.normalized ?? '';
  final message = 'SigningCertificate flavor=${device.getFlavorMode().toStringSuffix()} raw="$raw" normalized=$normalized valid=${result.isValid} error=${result.error ?? ''}';

  debugPrint(message);
  if (result.isValid) {
    LoggerService.logInfo(message);
    return;
  }

  LoggerService.logError(message);
  try {
    await FirebaseCrashlyticsService.recordInvalidSignature(
      message: message,
      normalized: normalized,
    ).timeout(const Duration(seconds: 10));
  } on Object catch (error, stackTrace) {
    _reportStartupError(error, stackTrace);
  }

  exit(0);
}

String _initFailedMessage() {
  try {
    final translated = 'errors.init_failed'.tr();
    if (translated.isNotEmpty && translated != 'errors.init_failed') {
      return translated;
    }
  } on Object {
    /// EasyLocalization may still be uninitialized.
  }
  return 'Something went wrong. Please restart the app.\nЧто-то пошло не так. Перезапустите приложение.';
}

void _reportStartupError(Object error, StackTrace stackTrace) {
  try {
    LoggerService.logError(
      'Uncaught app exception',
      exception: error,
      stackTrace: stackTrace,
    );

    if (!locator<DeviceService>().showExperimentalFeatures) {
      FirebaseCrashlyticsService.recordError(
        error: error,
        stackTrace: stackTrace,
      );
    }

    locator<InAppOverlayProvider>().hide();
  } on Object {
    /// Locator or Crashlytics may still be uninitialized.
  }
}

Future<void> _init() async {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);

  /// Init services
  initLocator();
  await Future.wait([
    locator<DeviceService>().init(),
    CustomPreferencesDatasource.init(),
    CustomHiveStorage.init(),
  ]);

  /// Init logger
  await LoggerService.init(
    isEnabled: locator<DeviceService>().getBuildMode() != BuildMode.release,
  );
  Bloc.observer = LoggerService.talkerBloc;

  /// Init remote datasource
  await Future.wait([
    locator<NetworkProvider>().init(),
    CustomRemoteDatasource.init(
      // onRefreshToken: () => locator<AuthRepository>().refreshToken(),
      // onExpiredToken: () => locator<AppRepository>().logout(isExpired: true),
      onServerError: (message) {
        locator<InAppOverlayProvider>().hide();
        locator<InAppNotificationProvider>().addNotification(
          InAppNotificationData.warning(message: message),
        );
      },
    ),
  ]);

  /// Init Firebase
  // final firebase = await FirebaseCoreService.init(
  //   name: 'default',
  //   options: switch (locator<DeviceService>().getFlavorMode()) {
  //     FlavorMode.prod => prod.DefaultFirebaseOptions.currentPlatform,
  //     FlavorMode.staging => staging.DefaultFirebaseOptions.currentPlatform,
  //     FlavorMode.stable => stable.DefaultFirebaseOptions.currentPlatform,
  //     FlavorMode.dev => dev.DefaultFirebaseOptions.currentPlatform,
  //     _ => throw Exception('Unsupported flavor'),
  //   },
  // );
  //
  // await Future.wait([
  //   FirebaseCrashlyticsService.init(),
  //   FirebaseRemoteConfigService.init(locator<DeviceService>().getFlavorMode(), firebase),
  // ]);
  //
  // FirebaseMessagingService.registerBackgroundMessageHandler();

  /// Init localization
  await EasyLocalization.ensureInitialized();
  EasyLocalization.logger.enableBuildModes = [];
  await locator<LocaleProvider>().init();

  /// Init theme (needs prefs from above). Dark matches the product-shell mockup.
  // Product-shell mockup is dark-only — force dark even if prefs say light.
  await locator<ThemeProvider>().init(defaultMode: ThemeMode.dark);
  if (locator<ThemeProvider>().mode != ThemeMode.dark) {
    await locator<ThemeProvider>().setMode(ThemeMode.dark);
  }

  /// Init navigation
  GoRouter.optionURLReflectsImperativeAPIs = true;

  /// Init in-app custom elements
  locator<InAppDialogsProvider>().init(AppRouter.key);
  locator<InAppOverlayProvider>().init(AppRouter.key);
}

/// Root [MaterialApp.router].
///
/// Provides the global blocs and notifiers, locks [TextScaler] to 1.0, and
/// drops the keyboard when the background is tapped. The notification banner,
/// toast, non-prod build ribbon, and experimental logger button are stacked
/// here. Screens do not mount a second copy of those overlays.
class FlutterApp extends StatelessWidget {
  const FlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        /// Common
        BlocProvider.value(value: locator<AppBloc>()),
        BlocProvider.value(value: locator<CameraBloc>()),
        BlocProvider.value(value: locator<ScannerBloc>()),
      ],
      child: MultiProvider(
        providers: [
          /// Service
          ChangeNotifierProvider.value(value: locator<ThemeProvider>()),
          ChangeNotifierProvider.value(value: locator<NetworkProvider>()),
          ChangeNotifierProvider.value(value: locator<LoggerProvider>()),
          ChangeNotifierProvider.value(value: locator<LocaleProvider>()),
          /// In-app elements
          ChangeNotifierProvider.value(value: locator<InAppNotificationProvider>()),
          ChangeNotifierProvider.value(value: locator<InAppToastProvider>()),
          ChangeNotifierProvider.value(value: locator<InAppSliderProvider>()),
        ],
        builder: (context, _) {
          final theme = context.watch<ThemeProvider>();
          final language = context.watch<LocaleProvider>().language;

          return MaterialApp.router(
            title: EnvironmentConstants.appName,
            debugShowCheckedModeBanner: false,
            // Product-shell mockup is dark — both slots point at the dark theme
            // so Material brightness stays aligned with [PaletteColors].
            theme: ThemeConstants.dark,
            darkTheme: ThemeConstants.dark,
            themeMode: ThemeMode.dark,
            localizationsDelegates: [
              EasyLocalization.of(context)!.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
              ...material_ui.GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: context.supportedLocales,
            locale: context.locale,
            routerConfig: AppRouter.configs,
            builder: (context, screen) {
              final resolved = Theme.of(context).brightness;
              if (theme.mode == ThemeMode.system && theme.brightness != resolved) {
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  theme.adoptResolvedBrightness(resolved);
                });
              }

              return material_ui.MaterialUiCompatibilityBridge(
                child: Material(
                  type: MaterialType.transparency,
                  child: AnnotatedRegion<SystemUiOverlayStyle>(
                    value: SystemUiOverlayStyle(
                      statusBarBrightness: context.watch<ThemeProvider>().brightness,
                    ),
                    child: MediaQuery(
                      /// To prevent system text scaling
                      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(1.0)),
                      child: DefaultTextStyle(
                        style: Theme.of(context).textTheme.bodyMedium!,
                        child: GestureDetector(
                          /// To hide keyboard if we touch the screen
                          onTap: () {
                            FocusManager.instance.primaryFocus?.unfocus();
                          },
                          child: Stack(
                            children: <Widget>[
                              Positioned.fill(
                                child: Container(
                                  color: Theme.of(context).scaffoldBackgroundColor,
                                ),
                              ),
                              if (screen != null)
                                Positioned.fill(
                                  child: ScreenBuilder(
                                    // Screens read copy with 'key'.tr() and do
                                    // not subscribe to locale, so the shell
                                    // remounts when the language changes.
                                    child: KeyedSubtree(
                                      key: ValueKey(language),
                                      child: screen,
                                    ),
                                  ),
                                ),
                              SafeArea(child: InAppNotificationBuilder()),
                              // Mockup toast sits above the tab bar (`bottom: 70`).
                              Positioned(
                                left: 0.0,
                                right: 0.0,
                                bottom: SizeConstants.defaultNavigationBarSize + MediaQuery.viewPaddingOf(context).bottom + 18.0,
                                child: InAppToastBuilder(
                                  key: ValueKey('app-toast'),
                                ),
                              ),
                              if (locator<DeviceService>().getFlavorMode() != FlavorMode.prod)
                                Positioned(
                                  bottom: 0.0,
                                  right: 0.0,
                                  child: DevBuildVersionPlaceholder(),
                                ),
                              if (locator<DeviceService>().showExperimentalFeatures && !context.watch<LoggerProvider>().isOpened)
                                Positioned(
                                  bottom: 60.0,
                                  right: 4.0,
                                  child: LoggerScreen.button(
                                    () => AppRouter.configs.pushNamed(
                                      LoggerScreen.routePath,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
