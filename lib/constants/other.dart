part of '../_common/common.dart';

/// Shared motion and scroll physics.
///
/// The default transition is 300 ms and the short delay is 50 ms. Scrollables
/// use [defaultScrollPhysics] (bouncing, always scrollable) unless a wrapper
/// turns physics off because the content fits.
class OtherConstants {
  static const defaultAnimationDuration = Duration(milliseconds: 300);
  static const defaultDelayDuration = Duration(milliseconds: 50);
  static const defaultScrollPhysics = BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics());
}