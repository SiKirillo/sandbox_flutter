part of '../_common/common.dart';

/// Shared motion and scroll physics.
///
/// The default transition is 300 ms and the short delay is 50 ms. Scrollables
/// use [defaultScrollPhysics] (bouncing, always scrollable) unless a wrapper
/// turns physics off because the content fits.
class OtherConstants {
  static const defaultAnimationDuration = Duration(milliseconds: 300);
  static const defaultDelayDuration = Duration(milliseconds: 50);
  static const defaultScrollPhysics = BouncingScrollPhysics(
    parent: AlwaysScrollableScrollPhysics(),
  );

  /// Open Design Home mockup `--motion-fast`.
  static const motionFast = Duration(milliseconds: 80);

  /// Open Design Home mockup `--motion-base`.
  static const motionBase = Duration(milliseconds: 200);

  /// Open Design Home mockup `.press-ripple`.
  static const pressRipple = Duration(milliseconds: 480);

  /// Open Design Home mockup `--ease-standard`.
  static const easeStandard = Cubic(0.2, 0.0, 0.0, 1.0);

  /// Open Design Home mockup press-ripple curve.
  static const pressRippleCurve = Curves.easeOut;
}
