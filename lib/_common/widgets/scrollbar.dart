part of '../common.dart';

/// Shared scrollbar. Replaces [Scrollbar], [RawScrollbar], and [CupertinoScrollbar].
///
/// Scrollable project widgets use [CustomScrollbar]. Do not wrap a list in
/// [Scrollbar] yourself. [isScrollbarVisible] false keeps the controller and
/// hides the thumb. List builders already include this wrapper.
class CustomScrollbar extends StatelessWidget {
  final ScrollController? controller;
  final bool isScrollbarVisible;
  final Widget child;

  const CustomScrollbar({
    super.key,
    this.controller,
    this.isScrollbarVisible = false,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return cupertino.CupertinoScrollbar(
      controller: controller,
      thickness: isScrollbarVisible ? 3.0 : 0.0,
      thicknessWhileDragging: isScrollbarVisible ? 8.0 : 0.0,
      child: child,
    );
  }
}
