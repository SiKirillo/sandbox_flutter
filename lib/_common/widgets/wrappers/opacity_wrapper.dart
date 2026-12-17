part of '../../common.dart';

/// Fades [child] while [isOpaque] is true. Replaces [Opacity] and [AnimatedOpacity].
///
/// Use [OpacityWrapper] for a disabled or busy fade. Do not use [Opacity] or
/// [AnimatedOpacity]. The duration is [OtherConstants.defaultAnimationDuration],
/// and the faded opacity defaults to 0.5.
class OpacityWrapper extends StatelessWidget {
  final bool isOpaque;
  final double opacity;
  final Widget child;

  const OpacityWrapper({
    super.key,
    required this.isOpaque,
    this.opacity = 0.5,
    required this.child,
  }) : assert(opacity >= 0.0 && opacity <= 1.0);

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      duration: OtherConstants.defaultAnimationDuration,
      opacity: isOpaque ? opacity : 1.0,
      child: child,
    );
  }
}
