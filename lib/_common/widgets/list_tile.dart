part of '../common.dart';

/// Project list row. Replaces [ListTile].
///
/// Use [CustomListTile]. Do not use [ListTile]. A string title or subtitle is
/// drawn with [CustomText]. An empty string title is omitted, not rendered as
/// a blank line. [isDisabled] absorbs the tap.
class CustomListTile extends StatelessWidget {
  final Object title;
  final Object? subtitle;
  final Widget? leading, trailing;
  final bool isDisabled;
  final CustomListTileOptions options;
  final VoidCallback? onTap;

  const CustomListTile({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.trailing,
    this.isDisabled = false,
    this.options = const CustomListTileOptions(),
    this.onTap,
  }) : assert(title is String || title is Widget),
       assert(subtitle is String || subtitle is Widget || subtitle == null);

  Widget? _buildTitleWidget(BuildContext context) {
    if (title is String) {
      if (title == '') return null;
      return CustomText(
        text: title as String,
        style: options.titleStyle ?? Theme.of(context).textTheme.headlineSmall,
        isVerticalCentered: false,
      );
    }

    if (title is Widget) return title as Widget;
    throw ArgumentError.value(title, 'title', 'Expected String or Widget');
  }

  Widget? _buildSubtitleWidget(BuildContext context) {
    if (subtitle is String) {
      if (subtitle == '') return null;
      return CustomText(
        text: subtitle as String,
        style: options.subtitleStyle ?? Theme.of(context).textTheme.bodyMedium,
        isVerticalCentered: false,
      );
    }

    if (subtitle is Widget) return subtitle as Widget;
    return null;
  }

  Widget _buildTitleAndSubtitleWidget(BuildContext context) {
    final titleWidget = _buildTitleWidget(context);
    final subtitleWidget = _buildSubtitleWidget(context);

    if (titleWidget == null && subtitleWidget == null) {
      return const SizedBox.shrink();
    }

    return Column(
      mainAxisAlignment: options.titleAndSubtitleAlignment,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        ?titleWidget,
        if (subtitleWidget != null) ...[
          SizedBox(height: options.titleIndent),
          subtitleWidget,
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: PaletteColors.transparent(),
      child: AbsorbPointer(
        absorbing: isDisabled,
        child: InkWell(
          onTap: onTap,
          borderRadius: options.borderRadius,
          splashFactory: options.showSplash ? null : NoSplash.splashFactory,
          splashColor: options.showSplash ? null : PaletteColors.transparent(),
          highlightColor: options.showSplash
              ? null
              : PaletteColors.transparent(),
          child: OpacityWrapper(
            isOpaque: isDisabled,
            child: Ink(
              height: options.height,
              padding: options.padding,
              decoration: BoxDecoration(
                border: options.border,
                borderRadius: options.borderRadius,
                color: options.backgroundColor,
              ),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: options.contentAlignment,
                      children: <Widget>[
                        if (leading != null) ...[
                          leading!,
                          SizedBox(width: options.leadingIndent),
                        ],
                        Expanded(child: _buildTitleAndSubtitleWidget(context)),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    SizedBox(width: options.trailingIndent),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Metrics and text styles for [CustomListTile].
///
/// A null [height] sizes the row to its child. Indents are the gaps around
/// the leading widget, the title, and the trailing widget.
class CustomListTileOptions {
  final double? height;
  final EdgeInsets padding;
  final BorderRadius borderRadius;
  final BoxBorder? border;
  final double titleIndent, leadingIndent, trailingIndent;
  final MainAxisAlignment titleAndSubtitleAlignment;
  final CrossAxisAlignment contentAlignment;
  final TextStyle? titleStyle, subtitleStyle;
  final Color? backgroundColor;
  final bool showSplash;

  const CustomListTileOptions({
    this.height,
    this.padding = const EdgeInsets.all(8.0),
    this.borderRadius = BorderRadius.zero,
    this.border,
    this.titleIndent = 4.0,
    this.leadingIndent = 16.0,
    this.trailingIndent = 16.0,
    this.titleAndSubtitleAlignment = MainAxisAlignment.center,
    this.contentAlignment = CrossAxisAlignment.center,
    this.titleStyle,
    this.subtitleStyle,
    this.backgroundColor,
    this.showSplash = true,
  }) : assert(height == null || height >= 0),
       assert(titleIndent >= 0 && leadingIndent >= 0 && trailingIndent >= 0);
}
