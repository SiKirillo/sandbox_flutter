part of '../../common.dart';

/// Project progress spinner. Replaces [CircularProgressIndicator].
///
/// Use [CustomProgressIndicator] or [CustomProgressIndicator.simple]. Do not
/// use [CircularProgressIndicator]. The default form is a disc with a shadow
/// and a small arc. [simple] is the bare arc used by the checkbox and the splash.
class CustomProgressIndicator extends StatelessWidget {
  final double iconSize;
  final double indicatorSize;
  final Color? iconColor;
  final double? indicatorValue;
  final Color? indicatorColor;
  final bool withShadow;

  const CustomProgressIndicator({
    super.key,
    this.iconSize = 40.0,
    this.indicatorSize = 16.0,
    this.iconColor,
    this.indicatorValue,
    this.indicatorColor,
    this.withShadow = true,
  }) : assert(iconSize > 0.0 && indicatorSize > 0.0);

  static Widget simple({double? size, double? value, Color? color}) {
    return Builder(
      builder: (context) {
        final reduceMotion = MediaQuery.disableAnimationsOf(context);
        return SizedBox.square(
          dimension: size ?? 16.0,
          child: CircularProgressIndicator(
            value: value ?? (reduceMotion ? 0.75 : null),
            color: color ?? PaletteColors.progressIndicator(),
            strokeWidth: 2.5,
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: iconSize,
      width: iconSize,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: iconColor ?? PaletteColors.progressIndicatorBG(),
        boxShadow: [
          if (withShadow)
            BoxShadow(
              offset: Offset(0.0, iconSize * 0.25),
              blurRadius: iconSize * 0.5,
              color: PaletteColors.progressIndicatorShadow(),
            ),
        ],
      ),
      child: Center(
        child: CustomProgressIndicator.simple(
          size: indicatorSize,
          value: indicatorValue,
          color: indicatorColor,
        ),
      ),
    );
  }
}
