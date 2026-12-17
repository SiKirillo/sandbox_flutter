part of '../../common.dart';

/// Pull-to-refresh that reveals [CustomProgressIndicator]. Replaces [RefreshIndicator].
///
/// Use [CustomPullToRefreshIndicator] around a box scroll view. Do not use
/// [RefreshIndicator]. A sliver scroll view uses [SliverRefreshIndicator] inside
/// [ScrollableWrapper] instead.
class CustomPullToRefreshIndicator extends StatelessWidget {
  final double size;
  final Future<void> Function() onRefresh;
  final Widget child;

  const CustomPullToRefreshIndicator({
    super.key,
    this.size = 30.0,
    required this.onRefresh,
    required this.child,
  }) : assert(size > 0.0);

  @override
  Widget build(BuildContext context) {
    return CustomRefreshIndicator(
      onRefresh: onRefresh,
      builder: (_, child, controller) {
        return Stack(
          alignment: Alignment.topCenter,
          children: <Widget>[
            AnimatedBuilder(
              animation: controller,
              builder: (_, child) {
                return SizedBox(
                  height: controller.value * size,
                  child: Opacity(
                    opacity: 0.5,
                    child: CustomProgressIndicator(),
                  ),
                );
              },
            ),
            Transform.translate(
              offset: Offset(0.0, controller.value * size),
              child: child,
            ),
          ],
        );
      },
      child: child,
    );
  }
}
