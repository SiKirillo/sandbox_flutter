part of '../../_common/common.dart';

/// Raw light-theme channel values.
///
/// Read them through [PaletteColors]. The names are channels (`green`, `white75`),
/// not widget roles.
final class _LightPaletteColors {
  /// Common
  final green = Color(0xFF146C3E); // Primary action
  late final green75 = green.withValues(alpha: 0.75);
  late final green50 = green.withValues(alpha: 0.5);
  late final green25 = green.withValues(alpha: 0.25);
  late final green125 = green.withValues(alpha: 0.125);

  final orange = Color(0xFFFFB232); // Primary
  late final orange75 = orange.withValues(alpha: 0.75);
  late final orange50 = orange.withValues(alpha: 0.5);
  late final orange25 = orange.withValues(alpha: 0.25);
  late final orange125 = orange.withValues(alpha: 0.125);

  final red = Color(0xFFC5363A); // Error
  late final red75 = red.withValues(alpha: 0.75);
  late final red50 = red.withValues(alpha: 0.5);
  late final red25 = red.withValues(alpha: 0.25);
  late final red125 = red.withValues(alpha: 0.125);

  final gray = Color(0xFF5C6A63); // Secondary text on canvas
  late final gray75 = gray.withValues(alpha: 0.75);
  late final gray50 = gray.withValues(alpha: 0.5);
  late final gray25 = gray.withValues(alpha: 0.25);
  late final gray125 = gray.withValues(alpha: 0.125);

  final black = Color(0xFF1A2420);
  late final black75 = black.withValues(alpha: 0.75);
  late final black50 = black.withValues(alpha: 0.5);
  late final black25 = black.withValues(alpha: 0.25);
  late final black125 = black.withValues(alpha: 0.125);

  final oase = Color(0xFF93A084); // Secondary
  late final oase75 = oase.withValues(alpha: 0.75);
  late final oase50 = oase.withValues(alpha: 0.5);

  final white = Color(0xFFFFFFFF);
  final accentOn = Color(0xFFFFFFFF); // Mockup `--accent-on` on primary buttons

  final darkAlternative = Color(0xFF555E59); // Dark Alternative
  final stroke = Color(0xFFD7E0DA); // Stroke Base
  final strokeAlternative = Color(0xFFC5D0C9); // Stroke Alternative

  final transparent = Color(0x00000000);
  final barrier = Color(0x8A000000); // rgba(0,0,0,.54)

  /// Scaffold & dialogs
  final scaffold = Color(0xFFF3F6F4);
  final scaffoldAlternative = Color(0xFFE6EEE8); // Elevated surface
  final dialog = Color(0xFFFFFFFF);
  final controlSecondary = Color(0xFFD7E0DA);
  final moduleCover = Color(0xFFD0DAD3);
  final moduleCoverActive = Color(0xFFC5D0C9);
  final moduleSelected = Color(0xFFE6EEE8);
  final moduleSelectedBorder = Color(0xB85865F2); // rgba(88,101,242,0.72)
  final moduleSelectedInner = Color(0x475865F2); // rgba(88,101,242,0.28)
  final moduleSelectedOuter = Color(0x1F5865F2); // rgba(88,101,242,0.12)
  final accentSoft = Color(0xFF5865F2);
  final noticeBg = Color(0xFFE8EAF8);
  final noticeBorder = Color(0x525865F2);
  final toastBg = Color(0xFF111214);
  final dropdownMenuBg = Color(0xFFFFFFFF);
  final success = Color(0xFF23A55A);
  final successInk = Color(0xFF146C3E);
  final soft = Color(0xFF6B7280);
  final meta = Color(0xFF5C6A63);
  final coverChip = Color(0xAD111214);
  final cameraBg = Color(0xFF08090B);
  final cameraBar = Color(0xFF030405);
  final cameraInk = Color(0xFFF2F3F5);
  final cameraMuted = Color(0xFF9AA0AA);
  final cameraLine = Color(0x38FFFFFF);
  final cameraChip = Color(0x1AFFFFFF);
  final cameraGrid = Color(0x6BFFFFFF);
  final cameraCorner = Color(0xDBFFFFFF);
  final themeMidnightStart = Color(0xFF5865F2);
  final themeMidnightEnd = Color(0xFF1E1F22);
  final themeMidnightGlow = Color(0x385865F2);

  /// Reminders
  final remindersGreen = Color(0xFF146C3E);
  final remindersBlue = Color(0xFF2A67F5);
  final remindersDarkGreen = Color(0xFF2A933E);
  final remindersOrange = Color(0xFFE1851E);
  final remindersPurple = Color(0xFF9A29BF);
  final remindersRed = Color(0xFFCF2F2D);
}
