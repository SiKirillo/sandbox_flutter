part of '../../common.dart';

/// Cross-fade between two children. Replaces [AnimatedCrossFade].
///
/// Use [CustomCrossFadeAnimation]. Do not use [AnimatedCrossFade].
/// [showFirst] selects the visible child. Both curves use the same 300 ms default.
class CustomCrossFadeAnimation extends StatelessWidget {
  final Duration duration;
  final Curve animation;
  final bool showFirst;
  final Widget firstChild;
  final Widget secondChild;

  const CustomCrossFadeAnimation({
    super.key,
    this.duration = const Duration(milliseconds: 300),
    this.animation = Curves.easeInOut,
    this.showFirst = true,
    required this.firstChild,
    required this.secondChild,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedCrossFade(
      duration: duration,
      firstCurve: animation,
      secondCurve: animation,
      crossFadeState: showFirst
          ? CrossFadeState.showFirst
          : CrossFadeState.showSecond,
      firstChild: firstChild,
      secondChild: secondChild,
    );
  }
}
