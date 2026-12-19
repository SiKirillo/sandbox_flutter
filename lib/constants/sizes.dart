part of '../_common/common.dart';

/// Shared control heights and the width breakpoints.
///
/// Mobile is below 540, tablet is at least 540, web is at least 850. Call
/// [SizeConstants.isMobile], [SizeConstants.isTablet], or [SizeConstants.isWeb]
/// inside `build`. A screen that switches whole layouts uses [ResponsiveWrapper]
/// instead of a one-off [MediaQuery] branch.
class SizeConstants {
  static const defaultButtonHeight = 56.0;
  static const defaultButtonIconSize = 24.0;
  static const defaultAppBarSize = 64.0;
  /// Mockup tab row is 52 px before the home-indicator inset.
  static const defaultNavigationBarSize = 52.0;
  /// Mockup fields are 48 px tall with 12 px horizontal inset.
  static const defaultTextInputPadding = EdgeInsets.fromLTRB(12.0, 14.0, 12.0, 14.0);
  static const defaultTextInputOtpPadding = EdgeInsets.fromLTRB(16.0, 23.0, 12.0, 15.0);
  static const defaultTextInputSearchPadding = EdgeInsets.fromLTRB(12.0, 14.0, 12.0, 14.0);

  static const defaultSmallDeviceSize = 375.0;
  static const defaultTabletDeviceSize = 540.0;
  static const defaultWebDeviceSize = 850.0;

  /// True if screen width is below [defaultTabletDeviceSize].
  static bool isMobile({required BuildContext context}) {
    return MediaQuery.sizeOf(context).width < defaultTabletDeviceSize;
  }

  static bool isTablet({required BuildContext context}) {
    return MediaQuery.sizeOf(context).width >= defaultTabletDeviceSize;
  }

  /// True if tablet and device is in portrait.
  static bool isTabletPortrait({required BuildContext context}) {
    return isTablet(context: context) && MediaQuery.orientationOf(context) == Orientation.portrait;
  }

  /// True if tablet and device is in landscape.
  static bool isTabletLandscape({required BuildContext context}) {
    return isTablet(context: context) && MediaQuery.orientationOf(context) == Orientation.landscape;
  }

  /// True if screen width is at least [defaultWebDeviceSize].
  static bool isWeb({required BuildContext context}) {
    return MediaQuery.sizeOf(context).width >= defaultWebDeviceSize;
  }
}
