part of '../../common.dart';

/// Padding that adds a top safe inset and the keyboard inset.
///
/// Use this inside an existing [ScaffoldWrapper] when one region needs insets
/// the scaffold did not take. It is not a second scaffold. The keyboard inset
/// subtracts [navigationBarHeight] so a bar is not padded twice.
class ContentWrapper extends StatelessWidget {
  final EdgeInsets padding;
  final List<SafeAreaType> safeAreas;
  final double navigationBarHeight;
  final bool withKeyboardResize;
  final Widget child;

  const ContentWrapper({
    super.key,
    this.padding = EdgeInsets.zero,
    this.safeAreas = const [SafeAreaType.top],
    this.navigationBarHeight = 0.0,
    this.withKeyboardResize = true,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final safeAreaInsets = safeAreas.isContainsAtLeastOne([SafeAreaType.all, SafeAreaType.vertical, SafeAreaType.top])
        ? MediaQuery.viewPaddingOf(context).top
        : 0.0;
    final keyboardInsets = withKeyboardResize
        ? math.max(MediaQuery.viewInsetsOf(context).bottom - navigationBarHeight, 0.0)
        : 0.0;

    return Padding(
      padding: EdgeInsets.only(
        top: padding.top + safeAreaInsets,
        bottom: padding.bottom + keyboardInsets,
        left: padding.left,
        right: padding.right,
      ),
      child: child,
    );
  }
}