part of '../../common.dart';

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
      final textStyle = options.textStyle ?? Theme.of(context).textTheme.displaySmall?.copyWith(
        color: PaletteColors.buttonHyperlink(),
        decoration: TextDecoration.underline,
        decorationColor: PaletteColors.buttonHyperlink(),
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
      child: Padding(
        padding: options.padding,
        child: _buildContentWidget(context),
      ),
    );
  }
}
