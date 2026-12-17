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
      svg.cache.putIfAbsent(loader.cacheKey(null), () => loader.loadBytes(null));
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
  static const settings = '$_base/settings.svg';
  static const slidersHorizontal = '$_base/sliders-horizontal.svg';
  static const success = '$_base/success.svg';
  static const trash = '$_base/trash.svg';
  static const trendingUp = '$_base/trending-up.svg';
  static const user = '$_base/user.svg';
}
