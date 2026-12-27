part of '../_common/common.dart';

/// Light and dark [ThemeData] mounted by the root app.
///
/// Both themes set an Android [ZoomPageTransitionsBuilder] with enter-route
/// snapshotting disabled. That avoids a Material 3 ripple bug during page
/// transitions. Screens do not build their own [ThemeData].
final class ThemeConstants {
  static ThemeData
  get light => ThemeData.lerp(ThemeData.light(), _lightTheme, 1.0).copyWith(
    scaffoldBackgroundColor: PaletteColors.light.scaffold,
    canvasColor: PaletteColors.light.scaffold,
    colorScheme: _lightTheme.colorScheme,
    // lerp drops these, and the sheet reads bottomSheetTheme.backgroundColor.
    bottomSheetTheme: _lightTheme.bottomSheetTheme,
    dialogTheme: _lightTheme.dialogTheme,

    /// You need to disable the ripple effect during the transition animation
    /// from one screen to another (Material3 bug)
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(
          allowEnterRouteSnapshotting: false,
        ),
      },
    ),
  );

  static ThemeData
  get dark => ThemeData.lerp(ThemeData.dark(), _darkTheme, 1.0).copyWith(
    scaffoldBackgroundColor: PaletteColors.dark.scaffold,
    canvasColor: PaletteColors.dark.scaffold,
    colorScheme: _darkTheme.colorScheme,
    // lerp drops these, and the sheet reads bottomSheetTheme.backgroundColor.
    bottomSheetTheme: _darkTheme.bottomSheetTheme,
    dialogTheme: _darkTheme.dialogTheme,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(
          allowEnterRouteSnapshotting: false,
        ),
      },
    ),
  );

  static final _lightTheme = ThemeData(
    // useMaterial3: false,
    fontFamily: TextTypography._fontFamily,
    brightness: Brightness.light,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: PaletteColors.light.green,
          brightness: Brightness.light,
        ).copyWith(
          primary: PaletteColors.light.green,
          onPrimary: PaletteColors.light.white,
          surface: PaletteColors.light.scaffold,
          onSurface: PaletteColors.light.black,
          surfaceContainerLowest: PaletteColors.light.scaffold,
          surfaceContainerLow: PaletteColors.light.scaffold,
          surfaceContainer: PaletteColors.light.scaffoldAlternative,
          error: PaletteColors.light.red,
          onError: PaletteColors.light.white,
        ),
    scaffoldBackgroundColor: PaletteColors.light.scaffold,
    canvasColor: PaletteColors.light.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: PaletteColors.light.scaffold,
      surfaceTintColor: PaletteColors.light.transparent,
      elevation: 0.0,
      titleTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w700,
        height: 17.0 / 14.0,
        color: PaletteColors.light.black,
        letterSpacing: 0.0,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: PaletteColors.light.dialog,
      surfaceTintColor: PaletteColors.light.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PaletteColors.light.dialog,
      surfaceTintColor: PaletteColors.light.transparent,
      titleTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        height: 20.0 / 16.0,
        color: PaletteColors.light.black,
        letterSpacing: 0.0,
      ),
      contentTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        color: PaletteColors.light.black.withValues(alpha: 0.7),
        letterSpacing: 0.0,
      ),
    ),
    inputDecorationTheme: _getInputFieldThemeByType(),
  );

  static final _darkTheme = ThemeData(
    // useMaterial3: false,
    fontFamily: TextTypography._fontFamily,
    brightness: Brightness.dark,
    colorScheme:
        ColorScheme.fromSeed(
          seedColor: PaletteColors.dark.green,
          brightness: Brightness.dark,
        ).copyWith(
          primary: PaletteColors.dark.green,
          onPrimary: PaletteColors.dark.white,
          surface: PaletteColors.dark.scaffold,
          onSurface: PaletteColors.dark.white,
          surfaceContainerLowest: PaletteColors.dark.scaffold,
          surfaceContainerLow: PaletteColors.dark.scaffold,
          surfaceContainer: PaletteColors.dark.scaffoldAlternative,
          error: PaletteColors.dark.red,
          onError: PaletteColors.dark.white,
        ),
    scaffoldBackgroundColor: PaletteColors.dark.scaffold,
    canvasColor: PaletteColors.dark.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: PaletteColors.dark.scaffold,
      surfaceTintColor: PaletteColors.dark.transparent,
      elevation: 0.0,
      titleTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 14.0,
        fontWeight: FontWeight.w700,
        height: 17.0 / 14.0,
        color: PaletteColors.dark.white,
        letterSpacing: 0.0,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      backgroundColor: PaletteColors.dark.dialog,
      surfaceTintColor: PaletteColors.dark.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PaletteColors.dark.dialog,
      surfaceTintColor: PaletteColors.dark.transparent,
      titleTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        height: 20.0 / 16.0,
        color: PaletteColors.dark.white,
        letterSpacing: 0.0,
      ),
      contentTextStyle: TextStyle(
        fontFamily: TextTypography._fontFamily,
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        color: PaletteColors.dark.white.withValues(alpha: 0.7),
        letterSpacing: 0.0,
      ),
    ),
    inputDecorationTheme: _getInputFieldThemeByType(),
  );

  static InputDecorationTheme _getInputFieldThemeByType() {
    return InputDecorationTheme(
      filled: true,
      errorMaxLines: 3,
      helperMaxLines: 3,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(12.0)),
      ),
    );
  }
}

/// Google Sans styles named `{weight}{fontSize}`.
///
/// Size and weight come from here. A feature does not invent a `fontSize`
/// on a [TextStyle]; it copies one of these styles and overrides color.
/// Micro / mono chrome (block labels, cover codes) uses [mono].
abstract final class TextTypography {
  static bool get _isDark => locator<ThemeProvider>().isDark;
  static const _fontFamily = 'GoogleSans';
  static const _fontFamilyMono = 'SpaceMono';

  static Color get _primary =>
      _isDark ? PaletteColors.dark.white : PaletteColors.light.black;

  /// Open Design `--font-mono` for block labels and cover codes.
  static TextStyle mono({
    double fontSize = 9.0,
    FontWeight fontWeight = FontWeight.w500,
    double? height,
    double letterSpacing = 0.12 * 9.0,
    Color? color,
  }) {
    return TextStyle(
      fontFamily: _fontFamilyMono,
      fontSize: fontSize,
      fontWeight: fontWeight,
      height: height ?? 1.2,
      letterSpacing: letterSpacing,
      color: color ?? _primary,
    );
  }

  /// Semi-bold — screen titles, section headers
  static TextStyle semiBold40() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 40,
    fontWeight: FontWeight.w600,
    height: 44 / 40,
    color: _primary,
  );
  static TextStyle semiBold36() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 36,
    fontWeight: FontWeight.w600,
    height: 40 / 36,
    color: _primary,
  );
  static TextStyle semiBold32() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w600,
    height: 36 / 32,
    color: _primary,
  );

  /// Mockup `.page-title`: 30 / 700 / 1.14 / -0.02em.
  static TextStyle bold30() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 30,
    fontWeight: FontWeight.w700,
    height: 1.14,
    letterSpacing: -0.6,
    color: _primary,
  );
  static TextStyle semiBold28() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w600,
    height: 32 / 28,
    color: _primary,
  );

  /// Mockup `.profile-head h2`: 28 / 750 / -.02em. Weight 750 maps to w700.
  static TextStyle bold28() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 28,
    fontWeight: FontWeight.w700,
    height: 32 / 28,
    letterSpacing: -0.56,
    color: _primary,
  );
  static TextStyle semiBold24() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 24,
    fontWeight: FontWeight.w600,
    height: 28 / 24,
    color: _primary,
  );

  /// Mockup `.avatar`: 22 / 750. Weight 750 maps to w700.
  static TextStyle bold22() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 22,
    fontWeight: FontWeight.w700,
    height: 1.0,
    color: _primary,
  );
  static TextStyle semiBold20() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w600,
    height: 24 / 20,
    color: _primary,
  );
  static TextStyle semiBold16() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w600,
    height: 20 / 16,
    color: _primary,
  );
  static TextStyle bold18() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w700,
    height: 22 / 18,
    color: _primary,
  );
  static TextStyle semiBold14() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w600,
    height: 18 / 14,
    color: _primary,
  );

  /// Mockup Health secondary buttons: 13 / 600.
  static TextStyle semiBold13() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 13,
    fontWeight: FontWeight.w600,
    height: 16 / 13,
    color: _primary,
  );
  static TextStyle semiBold12() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w600,
    height: 16 / 12,
    color: _primary,
  );
  static TextStyle semiBold10() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w600,
    height: 14 / 10,
    color: _primary,
  );

  /// Medium — buttons, labels, emphasized UI text
  static TextStyle medium32() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 32,
    fontWeight: FontWeight.w500,
    height: 36 / 32,
    color: _primary,
  );
  static TextStyle medium20() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 20,
    fontWeight: FontWeight.w500,
    height: 24 / 20,
    color: _primary,
  );
  static TextStyle medium18() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 18,
    fontWeight: FontWeight.w500,
    height: 22 / 18,
    color: _primary,
  );
  static TextStyle medium16() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w500,
    height: 20 / 16,
    color: _primary,
  );
  static TextStyle medium14() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w500,
    height: 18 / 14,
    color: _primary,
  );
  static TextStyle medium12() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w500,
    height: 16 / 12,
    color: _primary,
  );
  static TextStyle medium10() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w500,
    height: 14 / 10,
    color: _primary,
  );

  /// Regular — body text, descriptions, hints
  static TextStyle regular16() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 16,
    fontWeight: FontWeight.w400,
    height: 20 / 16,
    color: _primary,
  );
  static TextStyle regular14() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 14,
    fontWeight: FontWeight.w400,
    height: 18 / 14,
    color: _primary,
  );
  static TextStyle regular12() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 12,
    fontWeight: FontWeight.w400,
    height: 16 / 12,
    color: _primary,
  );
  static TextStyle regular10() => TextStyle(
    fontFamily: _fontFamily,
    fontSize: 10,
    fontWeight: FontWeight.w400,
    height: 14 / 10,
    color: _primary,
  );
}
