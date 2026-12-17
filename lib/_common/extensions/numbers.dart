part of '../common.dart';

/// Grouped integers and a `HH:MM:SS` timer built from a second count.
///
/// [toFormattedWithDots] truncates the fraction, formats with the current
/// locale, then replaces the narrow no-break space with a dot.
extension NumbersExtension on num {
  /// Formats integer with thousands separator (dot) using [LocaleProvider] for [language].
  String toFormattedWithDots({LanguageType? language}) {
    return localization.NumberFormat('#,###', locator<LocaleProvider>().getLocale(language: language).toString()).format(truncate()).replaceAll(' ', '.');
  }

  /// 00:00:00
  String toTimerFormat() {
    final hours = (this ~/ 3600).toInt();
    final minutes = ((this % 3600) ~/ 60).toInt();
    final seconds = (this % 60).toInt();
    String twoDigits(int n) => n.toString().padLeft(2, '0');
    return '${twoDigits(hours)}:${twoDigits(minutes)}:${twoDigits(seconds)}';
  }
}