part of '../common.dart';

/// Expanding-dot indicator for a page index. Replaces a hand-built dot row.
///
/// Use [CustomPageIndicator] with [InAppSlider] or any pager. Do not lay out
/// dots manually. A [count] of zero builds an empty box. The active dot
/// expands by 2.5.
class CustomPageIndicator extends StatelessWidget {
  final int index;
  final int count;

  const CustomPageIndicator({
    super.key,
    required this.index,
    required this.count,
  })  : assert(index >= 0 && count >= 0),
        assert(index < count || count == 0);

  @override
  Widget build(BuildContext context) {
    if (count == 0) {
      return const SizedBox.shrink();
    }
    
    return AnimatedSmoothIndicator(
      activeIndex: index,
      count: count,
      effect: ExpandingDotsEffect(
        expansionFactor: 2.5,
        dotHeight: 6.0,
        dotWidth: 6.0,
        spacing: 8.0,
        radius: 6.0,
        activeDotColor: PaletteColors.pageIndicatorActive(),
        dotColor: PaletteColors.pageIndicatorDisable(),
      ),
    );
  }
}
