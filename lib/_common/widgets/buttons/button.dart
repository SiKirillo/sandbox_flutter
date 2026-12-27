part of '../../common.dart';

/// Visual kind of [CustomButton]: filled, bordered, icon, or text.
///
/// The type picks the decoration and the default size. It is not a separate widget.
enum CustomButtonType { filled, bordered, icon, text }

/// Color role for [CustomButton], resolved by [PaletteColors.button].
///
/// Primary is the green action, secondary is the neutral one, warning is the
/// alarm color. Pass the variant through [CustomButtonOptions], not a raw [Color].
enum CustomButtonVariant {
  primary, // green
  secondary, // default
  warning, // alarm
}

/// Project button. Replaces [ElevatedButton], [FilledButton], [OutlinedButton],
/// [TextButton], and [IconButton].
///
/// Simple actions in the project use [CustomButton] only. Do not use those
/// Material buttons. A [String] content value is drawn with [CustomText].
/// [CustomButton.icon] is a 48 px circle; [CustomButton.text] is a short text
/// action. A disabled button absorbs taps and drops to 40% opacity.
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
    this.options = const CustomButtonOptions(
      size: 48.0,
      borderRadius: BorderRadius.all(Radius.circular(48.0)),
    ),
    this.type = CustomButtonType.icon,
    this.isExpanded = false,
    this.isDisabled = false,
    this.isLoading = false,
    required this.onTap,
  }) : assert(content is Widget || content is String);

  const CustomButton.text({
    super.key,
    required this.content,
    this.options = const CustomButtonOptions(
      height: 32.0,
      padding: EdgeInsets.fromLTRB(12.0, 0.0, 12.0, 0.0),
    ),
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
          color:
              options.backgroundColor ?? PaletteColors.button(options.variant),
          borderRadius: options.borderRadius,
          boxShadow: options.boxShadow,
        );

      case CustomButtonType.bordered:
        return BoxDecoration(
          color: options.backgroundColor ?? PaletteColors.transparent(),
          border: Border.all(
            color: options.borderColor ?? PaletteColors.buttonBorder(),
          ),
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

  Color _resolveContentColor() {
    return switch (type) {
      CustomButtonType.bordered => options.contentColor ?? PaletteColors.text(),
      _ => options.contentColor ?? PaletteColors.buttonContent(options.variant),
    };
  }

  Widget _buildContentWidget(BuildContext context) {
    if (isLoading) {
      return CustomProgressIndicator.simple(
        size: options.progressSize,
        color: _resolveContentColor(),
      );
    }

    if (content is String) {
      final contentColor = _resolveContentColor();
      final baseStyle =
          options.textStyle ?? TextTypography.medium18().copyWith(height: 1.0);

      return CustomText(
        text: content as String,
        style: baseStyle.copyWith(color: contentColor),
        textAlign: TextAlign.center,

        /// Without this text takes the full max width from parent constraints.
        // textWidthBasis: hugContent ? TextWidthBasis.longestLine : null,
        maxLines: 3,
        isVerticalCentered: true,
      );
    }

    if (content is Widget) return content as Widget;
    throw ArgumentError.value(content, 'content', 'Expected String or Widget');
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
    final width = isExpanded
        ? double.maxFinite
        : (isIcon ? options.size : options.width);

    final radius = options.borderRadius is BorderRadius
        ? options.borderRadius as BorderRadius
        : BorderRadius.circular(12.0);

    Widget button = AbsorbPointer(
      absorbing: isDisabled || isLoading,
      child: Opacity(
        opacity: isDisabled ? 0.45 : 1.0,
        child: Container(
          height: height,
          width: width,
          constraints: options.constraints,
          decoration: _getButtonDecoration(context),
          child: TextButton(
            onPressed: (isDisabled || isLoading) ? null : onTap,
            style: TextButton.styleFrom(
              padding: options.padding,
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              splashFactory: options.pressMotion
                  ? NoSplash.splashFactory
                  : null,
              overlayColor: options.pressMotion
                  ? PaletteColors.transparent()
                  : options.splashColor,
              shape: RoundedRectangleBorder(borderRadius: options.borderRadius),
            ),
            child: _buildContentWidget(context),
          ),
        ),
      ),
    );

    if (options.pressMotion && !isDisabled && !isLoading) {
      button = PressRippleHost(
        borderRadius: radius,
        pressOffset: type != CustomButtonType.text,
        child: button,
      );
    }

    return button;
  }
}

/// Size, padding, colors, and typography for [CustomButton].
///
/// [variant] selects the palette unless [backgroundColor] or [contentColor]
/// is set. [decoration] replaces the type's box entirely when it is non-null.
/// [size] is the icon button's box; [height] is the filled button and defaults
/// to [SizeConstants.defaultButtonHeight].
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
  final bool pressMotion;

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
    this.pressMotion = false,
  });

  CustomButtonOptions copyWith({
    double? height,
    double? width,
    double? size,
    double? progressSize,
    BoxConstraints? constraints,
    EdgeInsets? padding,
    BorderRadiusGeometry? borderRadius,
    BoxDecoration? decoration,
    Color? backgroundColor,
    Color? contentColor,
    Color? borderColor,
    Color? splashColor,
    List<BoxShadow>? boxShadow,
    TextStyle? textStyle,
    CustomButtonVariant? variant,
    bool? pressMotion,
  }) {
    return CustomButtonOptions(
      height: height ?? this.height,
      width: width ?? this.width,
      size: size ?? this.size,
      progressSize: progressSize ?? this.progressSize,
      constraints: constraints ?? this.constraints,
      padding: padding ?? this.padding,
      borderRadius: borderRadius ?? this.borderRadius,
      decoration: decoration ?? this.decoration,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      contentColor: contentColor ?? this.contentColor,
      borderColor: borderColor ?? this.borderColor,
      splashColor: splashColor ?? this.splashColor,
      boxShadow: boxShadow ?? this.boxShadow,
      textStyle: textStyle ?? this.textStyle,
      variant: variant ?? this.variant,
      pressMotion: pressMotion ?? this.pressMotion,
    );
  }
}
