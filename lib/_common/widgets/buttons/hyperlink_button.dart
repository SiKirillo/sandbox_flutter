part of '../../common.dart';

/// Underlined inline link. Replaces a [GestureDetector] wrapped around [Text].
///
/// Use [CustomHyperlinkButton] for a link. Do not build one from [Text] and a
/// gesture detector. This is not a 56 px button; a text action that should
/// still look like a button is [CustomButton.text].
class CustomHyperlinkButton extends StatelessWidget {
  final Object content;
  final CustomButtonOptions options;
  final VoidCallback onTap;

  const CustomHyperlinkButton({
    super.key,
    required this.content,
    this.options = const CustomButtonOptions(
      padding: EdgeInsets.all(2.0),
    ),
    required this.onTap,
  }) : assert(content is Widget || content is String);

  Widget _buildContentWidget(BuildContext context) {
    if (content is String) {
      // Mockup `.link-btn`: 13 / 500 / accent-soft, soft underline.
      final textStyle = options.textStyle ??
          TextTypography.medium14().copyWith(
            fontSize: 13.0,
            height: 1.2,
            color: PaletteColors.buttonHyperlink(),
            decoration: TextDecoration.underline,
            decorationColor: PaletteColors.buttonHyperlinkUnderline(),
            decorationThickness: 1.0,
          );

      return CustomText(
        text: content as String,
        style: textStyle,
        maxLines: 2,
        textAlign: TextAlign.center,
        isVerticalCentered: false,
      );
    }

    if (content is Widget) return content as Widget;
    throw ArgumentError.value(
      content,
      'content',
      'Expected String or Widget',
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48.0),
        child: Padding(
          padding: options.padding,
          child: Center(child: _buildContentWidget(context)),
        ),
      ),
    );
  }
}
