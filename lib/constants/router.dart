part of '../_common/common.dart';

/// GoRouter configuration: routes (splash, camera, logger), [key], and [configs].
/// Use [init] to merge feature/shell routes. Use [defaultSwipeablePageBuilder]
/// for swipe-back page construction. Prefer [AppNavigation] for guarded pushes.
final class AppRouter {
  static GlobalKey<NavigatorState> get key => _rootRouterKey;
  static final _rootRouterKey = GlobalKey<NavigatorState>();
  static final _routingConfig = ValueNotifier<RoutingConfig>(_initialConfig);
  static final _initialConfig = RoutingConfig(
    routes: [
      /// Demo shell
      GoRoute(
        path: OnboardingScreen.routePath,
        name: OnboardingScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          OnboardingScreen.routePath,
          const OnboardingScreen(),
          canSwipe: false,
        ),
      ),
      GoRoute(
        path: LoginScreen.routePath,
        name: LoginScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          LoginScreen.routePath,
          const LoginScreen(),
          canSwipe: false,
        ),
      ),
      GoRoute(
        path: RegistrationScreen.routePath,
        name: RegistrationScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          RegistrationScreen.routePath,
          const RegistrationScreen(),
        ),
      ),
      StatefulShellRoute.indexedStack(
        builder: (_, _, navigationShell) =>
            HomeBuilder(navigationShell: navigationShell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: HomeScreen.routePath,
                name: HomeScreen.routePath,
                pageBuilder: (_, state) => shellPage(
                  state.pageKey,
                  HomeScreen.routePath,
                  const HomeScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: WidgetGalleryScreen.routePath,
                name: WidgetGalleryScreen.routePath,
                pageBuilder: (_, state) => shellPage(
                  state.pageKey,
                  WidgetGalleryScreen.routePath,
                  const WidgetGalleryScreen(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AccountScreen.routePath,
                name: AccountScreen.routePath,
                pageBuilder: (_, state) => shellPage(
                  state.pageKey,
                  AccountScreen.routePath,
                  const AccountScreen(),
                ),
              ),
            ],
          ),
        ],
      ),

      /// Splash
      GoRoute(
        path: SplashScreen.routePath,
        name: SplashScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          SplashScreen.routePath,
          SplashScreen(),
        ),
      ),

      /// Camera & Scanner
      GoRoute(
        path: CameraScreen.routePath,
        name: CameraScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          CameraScreen.routePath,
          CameraScreen(
            settings:
                (state.extra as CameraSettingsOptions?) ??
                CameraSettingsOptions(),
          ),
        ),
      ),
      GoRoute(
        path: ScannerScreen.routePath,
        name: ScannerScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          ScannerScreen.routePath,
          ScannerScreen(
            settings:
                (state.extra as ScannerSettingsOptions?) ??
                ScannerSettingsOptions(),
          ),
        ),
      ),
      GoRoute(
        path: CameraPicturePreviewScreen.routePath,
        name: CameraPicturePreviewScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          CameraPicturePreviewScreen.routePath,
          CameraPicturePreviewScreen(data: state.extra as CameraPreviewEntity),
        ),
      ),

      /// Logger
      GoRoute(
        path: LoggerScreen.routePath,
        name: LoggerScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          LoggerScreen.routePath,
          LoggerScreen(),
        ),
      ),

      /// Health Connect
      GoRoute(
        path: HealthConnectScreen.routePath,
        name: HealthConnectScreen.routePath,
        pageBuilder: (_, state) => defaultSwipeablePageBuilder(
          state.pageKey,
          HealthConnectScreen.routePath,
          const HealthConnectScreen(),
        ),
      ),
    ],
  );

  static final configs = GoRouter.routingConfig(
    navigatorKey: _rootRouterKey,
    initialLocation: SplashScreen.routePath,
    observers: [LoggerService.talkerRoute, locator<RouteTracker>()],
    routingConfig: _routingConfig,
  );

  /// Merges [routes] (e.g. [StatefulShellRoute.indexedStack] branches) into the router.
  static void init(List<RouteBase> routes) {
    _routingConfig.value = RoutingConfig(
      routes: [..._initialConfig.routes, ...routes],
    );
  }

  /// Builds a [SwipeablePage] for [screen]; [canSwipe] enables edge-swipe back (disabled on web).
  static SwipeablePage defaultSwipeablePageBuilder(
    LocalKey? key,
    String? path,
    Widget screen, {
    bool canSwipe = true,
  }) {
    return SwipeablePage(
      key: key,
      name: path,
      canSwipe: canSwipe && !kIsWeb,
      canOnlySwipeFromEdge: true,
      transitionDuration: OtherConstants.defaultAnimationDuration,
      reverseTransitionDuration: OtherConstants.defaultAnimationDuration,
      builder: (context) => screen,
    );
  }

  /// Helper for shell branch pages that still want swipeable transitions.
  static SwipeablePage shellPage(LocalKey key, String name, Widget child) {
    return defaultSwipeablePageBuilder(key, name, child, canSwipe: false);
  }
}

/// Guarded navigation helpers on top of [AppRouter.configs].
class AppNavigation {
  static Future<T?> push<T extends Object?>(String name, {Object? extra}) {
    if (!NavigationGuard.tryAcquire(name, extra: extra)) {
      return Future<T?>.value(null);
    }

    return AppRouter.configs
        .pushNamed<T>(name, extra: extra)
        .whenComplete(() => NavigationGuard.release(name, extra: extra));
  }

  static Future<T?> pushPage<T extends Object?>(
    BuildContext context, {
    required String routeName,
    required WidgetBuilder builder,
  }) {
    if (!NavigationGuard.tryAcquire(routeName)) {
      return Future<T?>.value(null);
    }

    return Navigator.of(context)
        .push<T>(
          MaterialPageRoute<T>(
            settings: RouteSettings(name: routeName),
            builder: builder,
          ),
        )
        .whenComplete(() => NavigationGuard.release(routeName));
  }

  static void go(String name, {Object? extra}) {
    AppRouter.configs.goNamed(name, extra: extra);
  }

  static void replace(String name, {Object? extra}) {
    AppRouter.configs.pushReplacementNamed(name, extra: extra);
  }

  static void pop<T extends Object?>([T? result]) {
    if (AppRouter.configs.canPop()) {
      AppRouter.configs.pop(result);
    }
  }

  static void popNavigator<T extends Object?>(
    BuildContext context, [
    T? result,
  ]) {
    if (!context.mounted) return;
    Navigator.of(context).pop(result);
  }
}

T? readRouteExtra<T>(BuildContext context) {
  final extra = GoRouterState.of(context).extra;
  return extra is T ? extra : null;
}
