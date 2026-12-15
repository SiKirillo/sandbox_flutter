part of '../common.dart';

/// A scrollbar wrapping [CupertinoScrollbar] with optional visibility and shared [controller].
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
