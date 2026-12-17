part of '../common.dart';

/// Separated [AnimatedList] inside [CustomScrollbar].
///
/// Use this when rows insert and remove with a motion. Do not use [AnimatedList]
/// directly. [removedSeparatorBuilder] is required because a removed row and
/// its separator animate out together.
class CustomListViewAnimatedBuilder extends StatelessWidget {
  final ScrollController? controller;
  final int initialItemCount;
  final EdgeInsets padding;
  final Axis scrollDirection;
  final bool shrinkWrap;
  final bool isScrollEnabled, isScrollbarVisible;
  final bool isReversed;
  final Widget Function(BuildContext, int, Animation<double>) separatorBuilder;
  final Widget Function(BuildContext, int, Animation<double>) removedSeparatorBuilder;
  final Widget Function(BuildContext, int, Animation<double>) itemBuilder;

  const CustomListViewAnimatedBuilder({
    super.key,
    this.controller,
    required this.initialItemCount,
    this.padding = EdgeInsets.zero,
    this.scrollDirection = Axis.vertical,
    this.shrinkWrap = false,
    this.isScrollEnabled = true,
    this.isScrollbarVisible = false,
    this.isReversed = false,
    required this.separatorBuilder,
    required this.removedSeparatorBuilder,
    required this.itemBuilder,
  }) : assert(initialItemCount >= 0);

  @override
  Widget build(BuildContext context) {
    return CustomScrollbar(
      controller: controller,
      isScrollbarVisible: isScrollbarVisible,
      child: AnimatedList.separated(
        controller: controller,
        initialItemCount: initialItemCount,
        physics: isScrollEnabled
            ? OtherConstants.defaultScrollPhysics
            : NeverScrollableScrollPhysics(),
        scrollDirection: scrollDirection,
        shrinkWrap: shrinkWrap,
        reverse: isReversed,
        padding: padding,
        itemBuilder: itemBuilder,
        separatorBuilder: separatorBuilder,
        removedSeparatorBuilder: removedSeparatorBuilder,
      ),
    );
  }
}
