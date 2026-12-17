part of '../common.dart';

/// Capitalization and measured text size.
///
/// [toCamelCase] uppercases the first character and lowercases the rest; it
/// does not produce camelCase. [calculateSize] lays the string out with
/// [TextPainter] and ignores the widget tree's text scaler.
extension StringExtension on String {
  /// First letter uppercase, rest lowercase.
  String toCamelCase() {
    if (isEmpty) return '';
    return '${this[0].toUpperCase()}${substring(1).toLowerCase()}';
  }

  /// Measures text size with [TextPainter] using optional [style], [maxLines], and [maxWidth].
  Size calculateSize({
    TextStyle? style,
    int maxLines = 1,
    double maxWidth = double.maxFinite,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: this,
        style: style,
      ),
      maxLines: maxLines,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: maxWidth);
    return painter.size;
  }
}