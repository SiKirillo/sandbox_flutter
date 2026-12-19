part of '../_common/common.dart';

/// Turns [AppBloc.status] into a route.
///
/// Mounted once around the active page. Dispatches [Init_AppEvent], applies
/// [DeviceService.orientations] (a phone stays portrait; a tablet may rotate),
/// and precaches [ImageConstants]. [AppStatus.splash] does not navigate.
/// Welcome, logged-in, and logged-out replace the stack through [AppNavigation.go].
class ScreenBuilder extends StatefulWidget {
  final Widget child;

  const ScreenBuilder({super.key, required this.child});

  @override
  State<ScreenBuilder> createState() => _ScreenBuilderState();
}

class _ScreenBuilderState extends State<ScreenBuilder>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    locator<AppBloc>().add(Init_AppEvent());
    Future.delayed(Duration.zero).then((_) {
      if (mounted) {
        SystemChrome.setPreferredOrientations(
          locator<DeviceService>().orientations(context),
        );
        ImageConstants.precacheAssets(context);
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onWelcomeStepHandler() {
    AppNavigation.go(OnboardingScreen.routePath);
  }

  bool _isInsideShell() {
    final path = AppRouter.configs.state.uri.path;
    return path == HomeScreen.routePath ||
        path == WidgetGalleryScreen.routePath ||
        path == AccountScreen.routePath;
  }

  void _onLoggedInStepHandler() {
    if (_isInsideShell()) {
      return;
    }
    AppNavigation.go(HomeScreen.routePath);
  }

  void _onLoggedOutStepHandler() {
    if (AppRouter.configs.state.uri.path == AccountScreen.routePath) {
      return;
    }
    AppNavigation.go(AccountScreen.routePath);
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AppBloc, AppState>(
      listenWhen: (prev, current) {
        return prev.status != current.status;
      },
      listener: (context, state) {
        switch (state.status) {
          case AppStatus.welcome:
            {
              _onWelcomeStepHandler();
              break;
            }

          case AppStatus.loggedIn:
            {
              _onLoggedInStepHandler();
              break;
            }

          case AppStatus.loggedOut:
            {
              _onLoggedOutStepHandler();
              break;
            }

          default:
            break;
        }
      },
      child: widget.child,
    );
  }
}
