part of '../../common.dart';

enum CustomButtonType {
  filled,
  bordered,
  icon,
  text,
}

enum CustomButtonVariant {
  primary, // green
  secondary, // default
  warning, // alarm
}

/// Styled button with [content], [onTap], [variant], and [CustomButtonOptions]; supports disabled/expanded.
class CustomButton extends StatelessWidget {
  final Object content;
  final CustomButtonOptions options;
  final CustomButtonType type;
  final bool isExpanded;
  final bool isDisabled;
  final bool isLoading;
  final VoidCallback onTap;

  const CustomButton({
    super.key,
    required this.content,
    this.options = const CustomButtonOptions(),
    this.type = CustomButtonType.filled,
    this.isExpanded = true,
    this.isDisabled = false,
    this.isLoading = false,
    required this.onTap,
  }) : assert(content is Widget || content is String);

  const CustomButton.icon({
    super.key,
    required this.content,
    this.options = const CustomButtonOptions(size: 48.0, borderRadius: BorderRadius.all(Radius.circular(48.0))),
    this.type = CustomButtonType.icon,
    this.isExpanded = false,
    this.isDisabled = false,
    this.isLoading = false,
    required this.onTap,
  }) : assert(content is Widget || content is String);

  const CustomButton.text({
    super.key,
    required this.content,
    this.options = const CustomButtonOptions(height: 32.0, padding: EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0)),
    this.type = CustomButtonType.text,
    this.isExpanded = false,
    this.isDisabled = false,
    this.isLoading = false,
    required this.onTap,
  }) : assert(content is Widget || content is String);

  BoxDecoration _getButtonDecoration(BuildContext context) {
    if (options.decoration != null) {
      return options.decoration!;
    }

    switch (type) {
      case CustomButtonType.filled:
        return BoxDecoration(
          color: options.backgroundColor ?? PaletteColors.button(options.variant, brightness: Theme.of(context).brightness),
          borderRadius: options.borderRadius,
          boxShadow: options.boxShadow,
        );

      case CustomButtonType.bordered:
        return BoxDecoration(
          color: options.backgroundColor ?? PaletteColors.transparent(),
          border: Border.all(color: options.borderColor ?? PaletteColors.buttonBorder()),
          borderRadius: options.borderRadius,
          boxShadow: options.boxShadow,
        );

      default:
        return BoxDecoration(
          color: options.backgroundColor ?? PaletteColors.transparent(),
          borderRadius: options.borderRadius,
          boxShadow: options.boxShadow,
        );
    }
  }

  Widget _buildContentWidget(BuildContext context) {
    if (content is String) {
      final Color contentColor;
      switch (type) {
        default:
          contentColor = options.contentColor ?? PaletteColors.buttonContent(options.variant, brightness: Theme.of(context).brightness);
          break;
      }

      return CustomText(
        text: content as String,
        style: options.textStyle ?? TextTypography.medium18().copyWith(height: 1.0, color: contentColor),
        textAlign: TextAlign.center,
        /// Without this text takes the full max width from parent constraints.
        // textWidthBasis: hugContent ? TextWidthBasis.longestLine : null,
        maxLines: 3,
        isVerticalCentered: true,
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
    /// TODO: remove old version
    // final height = options.size ?? options.height;
    // final explicitWidth = options.size ?? options.width;
    // final hugContent = !isExpanded && explicitWidth == null;
    // final width = isExpanded ? double.maxFinite : explicitWidth;

    // Widget button = Stack(
    //   children: [
    //     Positioned.fill(child: DecoratedBox(decoration: _getButtonDecoration(context))),
    //     Material(
    //       color: Colors.transparent,
    //       borderRadius: options.borderRadius,
    //       child: InkWell(
    //         onTap: onTap,
    //         borderRadius: options.borderRadius,
    //         splashColor: options.splashColor,
    //         child: Container(
    //           height: height,
    //           width: width,
    //           padding: options.padding,
    //           alignment: options.contentAlignment,
    //           child: isLoading
    //               ? CustomProgressIndicator.circle(
    //             size: options.progressSize,
    //             color: options.contentColor ?? PaletteColors.buttonContent(options.buttonTheme),
    //           )
    //               : _buildContentWidget(context, hugContent: hugContent),
    //         ),
    //       ),
    //     ),
    //   ],
    // );
    //
    // /// Text/Widget content otherwise expands to max width; IntrinsicWidth
    // /// sizes to content, Align(widthFactor) reports that size even under stretch.
    // if (hugContent) {
    //   button = Align(widthFactor: 1, child: IntrinsicWidth(child: button));
    // }
    //
    // return AbsorbPointer(
    //   absorbing: isDisabled,
    //   child: OpacityWrapper(isOpaque: isDisabled, opacity: 0.75, child: button),
    // );

    final isIcon = type == CustomButtonType.icon;
    final height = isIcon ? options.size : options.height;
    final width = isExpanded ? double.maxFinite : (isIcon ? options.size : options.width);

    return AbsorbPointer(
      absorbing: isDisabled,
      child: Opacity(
        opacity: isDisabled ? 0.4 : 1.0,
        child: Container(
          height: height,
          width: width,
          constraints: options.constraints,
          decoration: _getButtonDecoration(context),
          child: TextButton(
            onPressed: isDisabled ? null : onTap,
            style: TextButton.styleFrom(
              padding: options.padding,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              // foregroundColor: _getSplashColor(),
              shape: RoundedRectangleBorder(
                borderRadius: options.borderRadius,
              ),
            ),
            child: _buildContentWidget(context),
          ),
        ),
      ),
    );
  }
}

final class CustomButtonOptions {
  final double? height, width;
  final double? size;
  final double progressSize;
  final BoxConstraints? constraints;
  final EdgeInsets padding;
  final BorderRadiusGeometry borderRadius;
  final BoxDecoration? decoration;
  final Color? backgroundColor, contentColor, borderColor, splashColor;
  final List<BoxShadow>? boxShadow;
  final TextStyle? textStyle;
  final CustomButtonVariant variant;

  const CustomButtonOptions({
    this.height = SizeConstants.defaultButtonHeight,
    this.width,
    this.size = SizeConstants.defaultButtonIconSize,
    this.progressSize = 20.0,
    this.constraints,
    this.padding = const EdgeInsets.fromLTRB(20.0, 0.0, 20.0, 0.0),
    this.borderRadius = const BorderRadius.all(Radius.circular(12.0)),
    this.decoration,
    this.backgroundColor,
    this.contentColor,
    this.borderColor,
    this.splashColor,
    this.boxShadow,
    this.textStyle,
    this.variant = CustomButtonVariant.primary,
  });
}
