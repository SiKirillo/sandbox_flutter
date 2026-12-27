part of '../../_common/common.dart';

/// Raw dark-theme channel values.
///
/// Read them through [PaletteColors]. Aligned with the Open Design Discord
/// shell mockup so white labels on [green] stay at least 4.5:1.
final class _DarkPaletteColors {
  /// Common — primary accent is Discord blurple (`#5865F2`).
  final green = Color(0xFF5865F2);
  late final green75 = green.withValues(alpha: 0.75);
  late final green50 = green.withValues(alpha: 0.5);
  late final green25 = green.withValues(alpha: 0.25);
  late final green125 = green.withValues(alpha: 0.125);

  final orange = Color(0xFFF0B232); // Guest / warn badge
  late final orange75 = orange.withValues(alpha: 0.75);
  late final orange50 = orange.withValues(alpha: 0.5);
  late final orange25 = orange.withValues(alpha: 0.25);
  late final orange125 = orange.withValues(alpha: 0.125);

  final red = Color(0xFFF85558);
  late final red75 = red.withValues(alpha: 0.75);
  late final red50 = red.withValues(alpha: 0.5);
  late final red25 = red.withValues(alpha: 0.25);
  late final red125 = red.withValues(alpha: 0.125);

  final gray = Color(0xFF949BA4); // Muted body
  late final gray75 = gray.withValues(alpha: 0.75);
  late final gray50 = gray.withValues(alpha: 0.5);
  late final gray25 = gray.withValues(alpha: 0.25);
  late final gray125 = gray.withValues(alpha: 0.125);

  final black = Color(0xFF111214);
  late final black75 = black.withValues(alpha: 0.75);
  late final black50 = black.withValues(alpha: 0.5);
  late final black25 = black.withValues(alpha: 0.25);
  late final black125 = black.withValues(alpha: 0.125);

  final oase = Color(0xFFB5BAC1); // Soft secondary text
  late final oase75 = oase.withValues(alpha: 0.75);
  late final oase50 = oase.withValues(alpha: 0.5);

  final white = Color(0xFFF2F3F5);
  final accentOn = Color(0xFFFFFFFF); // Mockup `--accent-on` on primary buttons
  late final white75 = white.withValues(alpha: 0.75);
  late final white50 = white.withValues(alpha: 0.5);
  late final white25 = white.withValues(alpha: 0.25);
  late final white125 = white.withValues(alpha: 0.125);

  final darkAlternative = Color(0xFF1E1F22); // Tab bar / surface-warm
  final stroke = Color(0xFF3F4147); // Soft border
  final strokeAlternative = Color(0xFF4E5058); // Stronger chrome

  final transparent = Color(0x00000000);
  final barrier = Color(0x8A000000); // rgba(0,0,0,.54)

  /// Scaffold & dialogs
  final scaffold = Color(0xFF313338); // App bg
  final scaffoldAlternative = Color(0xFF2B2D31); // Elevated surface / tiles
  final dialog = Color(0xFF313338);
  final controlSecondary = Color(0xFF4E5058);
  final moduleCover = Color(0xFF24262B);
  final moduleCoverActive = Color(0xFF292C39);
  final moduleSelected = Color(0xFF30323A);
  final moduleSelectedBorder = Color(0xB85865F2); // rgba(88,101,242,0.72)
  final moduleSelectedInner = Color(0x475865F2); // rgba(88,101,242,0.28)
  final moduleSelectedOuter = Color(0x1F5865F2); // rgba(88,101,242,0.12)
  final accentSoft = Color(0xFFC9CDFB);
  final noticeBg = Color(0xFF1A1C2B); // In-app note card
  final noticeBorder = Color(0x525865F2); // rgba(88,101,242,0.32)
  final toastBg = Color(0xFF111214);
  final dropdownMenuBg = Color(0xFF111214);
  final success = Color(0xFF23A55A);
  final successInk = Color(0xFF7EE2A8);
  final soft = Color(0xFFB5BAC1); // Secondary body on notices
  final meta = Color(0xFF80848E);
  final coverChip = Color(0xAD111214); // rgba(17,18,20,0.68)
  final cameraBg = Color(0xFF08090B);
  final cameraBar = Color(0xFF030405);
  final cameraInk = Color(0xFFF2F3F5);
  final cameraMuted = Color(0xFF9AA0AA);
  final cameraLine = Color(0x38FFFFFF); // rgba(255,255,255,0.22)
  final cameraChip = Color(0x1AFFFFFF); // rgba(255,255,255,0.10)
  final cameraGrid = Color(0x6BFFFFFF); // rgba(255,255,255,0.42)
  final cameraCorner = Color(0xDBFFFFFF); // rgba(255,255,255,0.86)
  final themeMidnightStart = Color(0xFF5865F2);
  final themeMidnightEnd = Color(0xFF1E1F22);
  final themeMidnightGlow = Color(0x385865F2);

  /// Reminders
  final remindersGreen = Color(0xFF146C3E);
  final remindersBlue = Color(0xFF2A67F5);
  final remindersDarkGreen = Color(0xFF2A933E);
  final remindersOrange = Color(0xFFE1851E);
  final remindersPurple = Color(0xFF5865F2);
  final remindersRed = Color(0xFFCF2F2D);
}
