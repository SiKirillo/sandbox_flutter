part of '../../common.dart';

/// Selectable tab built on [CustomButton], with an optional count badge.
///
/// Use [CustomTabButton] for this pattern. Do not nest another button inside
/// it. [length] is formatted with grouping dots. Selection flips the palette
/// colors; it does not change the route by itself.
class CustomTabButton extends StatelessWidget {
  final String label;
  final int? length;
  final bool isSelected;
  final Color? buttonColorDisable;
  final Color? buttonTextColorDisable;
  final VoidCallback onTap;

  const CustomTabButton({
    super.key,
    required this.label,
    this.length,
    this.isSelected = false,
    this.buttonColorDisable,
    this.buttonTextColorDisable,
    required this.onTap,
  });

  Color get _buttonColor => isSelected ? PaletteColors.tabButtonActive() : buttonColorDisable ?? PaletteColors.tabButtonDisable();
  Color get _buttonLengthColor => isSelected ? PaletteColors.tabButtonLengthActive() : PaletteColors.tabButtonLengthDisable();
  Color get _buttonTextColor => isSelected ? PaletteColors.textWhite() : buttonTextColorDisable ?? PaletteColors.textGrey();

  @override
  Widget build(BuildContext context) {
    return CustomButton(
      content: Row(
        children: [
          CustomText(
            text: label,
            style: TextTypography.medium18().copyWith(
              height: 1.0,
              color: _buttonTextColor,
            ),
            maxLines: 1,
          ),
          if (length != null) ...[
            SizedBox(width: 6.0),
            Container(
              constraints: BoxConstraints(
                minWidth: 18.0,
              ),
              padding: EdgeInsets.symmetric(
                vertical: 2.0,
                horizontal: 4.0,
              ),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.all(Radius.circular(6.0)),
                color: Colors.white.withValues(alpha: 0.2),
              ),
              child: Center(
                child: CustomText(
                  text: length!.toFormattedWithDots(),
                  style: TextTypography.semiBold16().copyWith(color: _buttonTextColor),
                  maxLines: 1,
                ),
              ),
            ),
          ],
        ],
      ),
      onTap: onTap,
      options: CustomButtonOptions(
        height: 32.0,
        padding: EdgeInsets.symmetric(
          vertical: 6.0,
          horizontal: 8.0,
        ),
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        backgroundColor: _buttonColor,
      ),
      isExpanded: false,
    );
  }
}
