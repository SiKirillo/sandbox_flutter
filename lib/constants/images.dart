part of '../_common/common.dart';

/// Icon asset paths, including the theme-specific ones.
///
/// Paths are read from here, not spelled out at the call site. [precacheAssets]
/// runs from [ScreenBuilder] so the first frame does not decode those icons.
final class ImageConstants {
  static const svgPrefix = '.svg';

  static const _base = 'assets/icons';
  static bool get _isDark => locator<ThemeProvider>().isDark;

  /// Preloads SVG and image assets used in the app to avoid first-frame jank.
  static void precacheAssets(BuildContext context) {
    final svgLoaders = <SvgAssetLoader>[
      // const SvgAssetLoader(icBackground),
    ];

    for (final loader in svgLoaders) {
      svg.cache.putIfAbsent(
        loader.cacheKey(null),
        () => loader.loadBytes(null),
      );
    }

    // precacheImage(AssetImage('something'), context);
  }

  /// Service
  static const alertTriangle = '$_base/alert-triangle.svg';
  static const arrowLeft = '$_base/arrow-left.svg';
  static const arrowRight = '$_base/arrow-right.svg';
  static const calendar = '$_base/calendar.svg';
  static const check = '$_base/check.svg';
  static const chevronDown = '$_base/chevron-down.svg';
  static const chevronRight = '$_base/chevron-right.svg';
  static const circle = '$_base/circle.svg';
  static const close = '$_base/close.svg';
  static const closeCircle = '$_base/close-circle.svg';
  static const eye = '$_base/eye.svg';
  static const eyeOff = '$_base/eye-off.svg';
  static const fileText = '$_base/file-text.svg';
  static const globe = '$_base/globe.svg';
  static const info = '$_base/info.svg';
  static const mail = '$_base/mail.svg';
  static const minus = '$_base/minus.svg';
  static const plus = '$_base/plus.svg';
  static const search = '$_base/search.svg';
  static const searchAffix = '$_base/search-affix.svg';
  static const settings = '$_base/settings.svg';
  static const slidersHorizontal = '$_base/sliders-horizontal.svg';
  static const success = '$_base/success.svg';
  static const trash = '$_base/trash.svg';
  static const trendingUp = '$_base/trending-up.svg';
  static const user = '$_base/user.svg';

  /// Shell tabs from the Open Design board.
  static const tabHome = '$_base/tab-home.svg';
  static const tabWidgets = '$_base/tab-widgets.svg';
  static const tabAccount = '$_base/tab-account.svg';
  static const cameraFlash = '$_base/camera-flash.svg';
  static const cameraGrid = '$_base/camera-grid.svg';
  static const cameraImage = '$_base/camera-image.svg';
  static const cameraBack = '$_base/camera-back.svg';
  static const reviewDiscard = '$_base/review-discard.svg';
  static const themeMoon = '$_base/theme-moon.svg';
  static const healthMark = '$_base/health-mark.svg';
  static const healthRun = '$_base/health-run.svg';
  static const healthRide = '$_base/health-ride.svg';
  static const healthWalk = '$_base/health-walk.svg';
  static const lock = '$_base/lock.svg';
  static const refresh = '$_base/refresh.svg';
  static const qrCode = '$_base/qr-code.svg';

  /// Module covers and camera stills copied from the Open Design board.
  static const coverCamera = 'assets/covers/camera.jpg';
  static const coverScanner = 'assets/covers/scanner.jpg';
  static const coverLog = 'assets/covers/log.jpg';
  static const coverHealth = 'assets/covers/health.jpg';
  static const coverWidgets = 'assets/covers/widgets.jpg';
  static const cameraDesk = 'assets/camera/desk.jpg';
  static const cameraCables = 'assets/camera/cables.jpg';
  static const cameraKeyboard = 'assets/camera/keyboard.jpg';
}
