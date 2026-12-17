part of '../common.dart';

/// Project text widget. Replaces [Text].
///
/// Every user-facing string in the project goes through [CustomText]. Do not
/// use [Text]. Overflow defaults to ellipsis. [isVerticalCentered] (the
/// default) adds a baseline shift because the engine has no vertical text
/// alignment; turn it off for a multiline block where that padding would clip.
class CustomText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign textAlign;
  final bool softWrap;
  final TextOverflow overflow;
  final int? maxLines;
  final double? textScaleFactor;
  final TextWidthBasis? textWidthBasis;

  /// Flutter engine does not support text vertical alignment.
  /// This is custom solution for that
  final bool isVerticalCentered;

  const CustomText({
    super.key,
    required this.text,
    this.style,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.overflow = TextOverflow.ellipsis,
    this.maxLines,
    this.textScaleFactor,
    this.textWidthBasis,
    this.isVerticalCentered = true,
  })  : assert(maxLines == null || maxLines > 0),
        assert(textScaleFactor == null || textScaleFactor >= 0);

  @override
  Widget build(BuildContext context) {
    if (!isVerticalCentered) {
      return Text(
        text,
        key: key,
        style: style,
        textAlign: textAlign,
        softWrap: softWrap,
        overflow: overflow,
        textScaler: textScaleFactor != null ? TextScaler.linear(textScaleFactor!) : MediaQuery.textScalerOf(context),
        textWidthBasis: textWidthBasis,
        maxLines: maxLines,
      );
    }

    final height = style?.height ?? 1.0;
    final fontSize = style?.fontSize ?? 14.0;
    final bottomPadding = (height * fontSize - fontSize) / 2.0;
    final baseline = (height * fontSize) - height * fontSize / 4.0;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Baseline(
        baselineType: TextBaseline.alphabetic,
        baseline: baseline,
        child: Text(
          text,
          key: key,
          style: style,
          textAlign: textAlign,
          softWrap: softWrap,
          overflow: overflow,
          textScaler: textScaleFactor != null ? TextScaler.linear(textScaleFactor!) : MediaQuery.textScalerOf(context),
          textWidthBasis: textWidthBasis,
          maxLines: maxLines,
        ),
      ),
    );
  }
}

/// Project rich text widget. Replaces [Text.rich] and [RichText].
///
/// Use [CustomRichText] for an [InlineSpan]. Do not use [Text.rich] or
/// [RichText]. Overflow defaults to ellipsis. Unlike [CustomText], this widget
/// does not apply the vertical baseline shift.
class CustomRichText extends StatelessWidget {
  final InlineSpan span;
  final TextAlign textAlign;
  final bool softWrap;
  final TextOverflow overflow;
  final int? maxLines;
  final double? textScaleFactor;
  final TextWidthBasis? textWidthBasis;

  const CustomRichText({
    super.key,
    required this.span,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.overflow = TextOverflow.ellipsis,
    this.maxLines,
    this.textScaleFactor,
    this.textWidthBasis,
  })  : assert(maxLines == null || maxLines > 0),
        assert(textScaleFactor == null || textScaleFactor >= 0);

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      span,
      key: key,
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      textScaler: textScaleFactor != null ? TextScaler.linear(textScaleFactor!) : MediaQuery.textScalerOf(context),
      textWidthBasis: textWidthBasis,
      maxLines: maxLines,
    );
  }
}

/// Highlights the first case-insensitive match of [pattern] inside [text].
///
/// Use this instead of a hand-built [Text.rich] for search hits. Only the
/// first match is marked. That slice takes [backgroundColor] and does not
/// keep [style]; [style] is applied to the whole string only when nothing matches.
class CustomMatchText extends StatelessWidget {
  final String text;
  final String? pattern;
  final TextStyle? style;
  final Color? backgroundColor;
  final TextAlign textAlign;
  final bool softWrap;
  final TextOverflow overflow;
  final int? maxLines;
  final double? textScaleFactor;
  final TextWidthBasis? textWidthBasis;

  const CustomMatchText({
    super.key,
    required this.text,
    required this.pattern,
    this.style,
    this.backgroundColor,
    this.textAlign = TextAlign.start,
    this.softWrap = true,
    this.overflow = TextOverflow.ellipsis,
    this.maxLines,
    this.textScaleFactor,
    this.textWidthBasis,
  });

  static TextSpan buildTextSpan({
    required String text,
    required String? pattern,
    TextStyle? textStyle,
    Color? backgroundColor,
  }) {
    final formattedText = text.toLowerCase();
    final formattedPattern = pattern?.toLowerCase();

    if (formattedPattern == null || !formattedText.contains(formattedPattern)) {
      return TextSpan(
        text: text,
        style: textStyle,
      );
    }

    final matchBeginIndex = formattedText.indexOf(formattedPattern);
    final matchEndIndex = matchBeginIndex + formattedPattern.length;

    final valueBeginPart = text.substring(0, matchBeginIndex);
    final valueMatchPart = text.substring(matchBeginIndex, matchEndIndex);
    final valueEndPart = text.substring(matchEndIndex);

    return TextSpan(
      children: [
        if (valueBeginPart.isNotEmpty)
          TextSpan(
            text: valueBeginPart,
          ),
        TextSpan(
          text: valueMatchPart,
          style: TextStyle(
            backgroundColor: backgroundColor,
          ),
        ),
        if (valueEndPart.isNotEmpty)
          TextSpan(
            text: valueEndPart,
          ),
      ],
      style: textStyle,
    );
  }

  @override
  Widget build(BuildContext context) {
    return CustomRichText(
      span: CustomMatchText.buildTextSpan(
        text: text,
        pattern: pattern,
        textStyle: style,
        backgroundColor: backgroundColor,
      ),
      textAlign: textAlign,
      softWrap: softWrap,
      overflow: overflow,
      textScaleFactor: textScaleFactor,
      textWidthBasis: textWidthBasis,
      maxLines: maxLines,
    );
  }
}
