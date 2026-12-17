part of '../../_common/common.dart';

/// Raw dark-theme channel values.
///
/// Read them through [PaletteColors]. Green is kept dark enough that a white
/// label on it stays at least 4.5:1.
final class _DarkPaletteColors {
  /// Common
  final green = Color(0xFF146C3E); // Primary action, white label stays ≥4.5:1
  late final green75 = green.withValues(alpha: 0.75);
  late final green50 = green.withValues(alpha: 0.5);
  late final green25 = green.withValues(alpha: 0.25);
  late final green125 = green.withValues(alpha: 0.125);

  final orange = Color(0xFFFFB232); // Primary
  late final orange75 = orange.withValues(alpha: 0.75);
  late final orange50 = orange.withValues(alpha: 0.5);
  late final orange25 = orange.withValues(alpha: 0.25);
  late final orange125 = orange.withValues(alpha: 0.125);

  final red = Color(0xFFF85558); // Primary
  late final red75 = red.withValues(alpha: 0.75);
  late final red50 = red.withValues(alpha: 0.5);
  late final red25 = red.withValues(alpha: 0.25);
  late final red125 = red.withValues(alpha: 0.125);

  final gray = Color(0xFFA8B3AB); // Base
  late final gray75 = gray.withValues(alpha: 0.75);
  late final gray50 = gray.withValues(alpha: 0.5);
  late final gray25 = gray.withValues(alpha: 0.25);
  late final gray125 = gray.withValues(alpha: 0.125);

  final black = Color(0xFF292F2B);
  late final black75 = black.withValues(alpha: 0.75);
  late final black50 = black.withValues(alpha: 0.5);
  late final black25 = black.withValues(alpha: 0.25);
  late final black125 = black.withValues(alpha: 0.125);

  final oase = Color(0xFF93A084); // Secondary
  late final oase75 = oase.withValues(alpha: 0.75);
  late final oase50 = oase.withValues(alpha: 0.5);

  final white = Color(0xFFFFFFFF);
  late final white75 = white.withValues(alpha: 0.75);
  late final white50 = white.withValues(alpha: 0.5);
  late final white25 = white.withValues(alpha: 0.25);
  late final white125 = white.withValues(alpha: 0.125);

  final darkAlternative = Color(0xFF1B2026); // Night Alternative
  final stroke = Color(0xFF3A463F); // Stroke Dark Base
  final strokeAlternative = Color(0xFF2A342E); // Stroke Dark Alt

  final transparent = Color(0x00000000);

  /// Scaffold & dialogs
  final scaffold = Color(0xFF101614); // DarkBg Main
  final scaffoldAlternative = Color(0xFF1A221E); // Elevated surface
  final dialog = Color(0xFF1A221E);

  /// Reminders
  final remindersGreen = Color(0xFF146C3E);
  final remindersBlue = Color(0xFF2A67F5);
  final remindersDarkGreen = Color(0xFF2A933E);
  final remindersOrange = Color(0xFFE1851E);
  final remindersPurple = Color(0xFF9A29BF);
  final remindersRed = Color(0xFFCF2F2D);
}
