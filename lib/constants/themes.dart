part of '../_common/common.dart';

/// App theme data: [light] and [dark] [ThemeData] with custom colors and typography.
class ThemeConstants {
  static ThemeData get light => ThemeData.lerp(ThemeData.light(), _lightTheme, 1.0).copyWith(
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

  static ThemeData get dark => ThemeData.lerp(ThemeData.dark(), _darkTheme, 1.0).copyWith(
    pageTransitionsTheme: PageTransitionsTheme(
      builders: <TargetPlatform, PageTransitionsBuilder>{
        TargetPlatform.android: ZoomPageTransitionsBuilder(
          allowEnterRouteSnapshotting: false,
        ),
      },
    ),
  );

  static final _lightTheme = ThemeData(
    fontFamily: kIsWeb || Platform.isAndroid ? 'Montserrat' : 'OpenSans',
    brightness: Brightness.light,
    scaffoldBackgroundColor: PaletteColors.light.scaffold,
    canvasColor: PaletteColors.light.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: PaletteColors.light.scaffold,
      // was: Color(0xFFFFFFFF).withValues(alpha: 0.2)
      shadowColor: PaletteColors.light.transparent,
      surfaceTintColor: PaletteColors.light.transparent,
      elevation: 0.0,
      titleTextStyle: TextStyle(
        fontFamily: kIsWeb || Platform.isAndroid ? 'Montserrat' : 'OpenSans',
        fontSize: 14.0,
        fontWeight: FontWeight.w700,
        height: 17.0 / 14.0,
        // was: Color(0xFF000000)
        color: PaletteColors.light.black,
        letterSpacing: 0.0,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      // was: Color(0xFFFCFCFC)
      backgroundColor: PaletteColors.light.dialog,
      surfaceTintColor: PaletteColors.light.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PaletteColors.light.dialog,
      surfaceTintColor: PaletteColors.light.transparent,
      titleTextStyle: TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        height: 20.0 / 16.0,
        color: PaletteColors.light.black,
        letterSpacing: 0.0,
      ),
      contentTextStyle: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        color: PaletteColors.light.black.withValues(alpha: 0.7),
        letterSpacing: 0.0,
      ),
    ),
    textTheme: _getTextThemeByType(ThemeMode.light),
    inputDecorationTheme: _getInputFieldThemeByType(ThemeMode.light),
    dividerTheme: DividerThemeData(
      color: PaletteColors.light.strokeAlternative,
    ),
    listTileTheme: ListTileThemeData(
      tileColor: PaletteColors.light.transparent,
    ),
  );

  static final _darkTheme = ThemeData(
    fontFamily: kIsWeb || Platform.isAndroid ? 'Montserrat' : 'OpenSans',
    brightness: Brightness.dark,
    scaffoldBackgroundColor: PaletteColors.dark.scaffold,
    canvasColor: PaletteColors.dark.scaffold,
    appBarTheme: AppBarTheme(
      backgroundColor: PaletteColors.dark.scaffold,
      // was: Color(0xFFFFFFFF).withValues(alpha: 0.2)
      shadowColor: PaletteColors.dark.transparent,
      surfaceTintColor: PaletteColors.dark.transparent,
      elevation: 0.0,
      titleTextStyle: TextStyle(
        fontFamily: kIsWeb || Platform.isAndroid ? 'Montserrat' : 'OpenSans',
        fontSize: 14.0,
        fontWeight: FontWeight.w700,
        height: 17.0 / 14.0,
        // was: Color(0xFF000000)
        color: PaletteColors.dark.white,
        letterSpacing: 0.0,
      ),
    ),
    bottomSheetTheme: BottomSheetThemeData(
      // was: Color(0xFFFCFCFC)
      backgroundColor: PaletteColors.dark.dialog,
      surfaceTintColor: PaletteColors.dark.transparent,
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: PaletteColors.dark.dialog,
      surfaceTintColor: PaletteColors.dark.transparent,
      titleTextStyle: TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        height: 20.0 / 16.0,
        color: PaletteColors.dark.white,
        letterSpacing: 0.0,
      ),
      contentTextStyle: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        color: PaletteColors.dark.white.withValues(alpha: 0.7),
        letterSpacing: 0.0,
      ),
    ),
    textTheme: _getTextThemeByType(ThemeMode.dark),
    inputDecorationTheme: _getInputFieldThemeByType(ThemeMode.dark),
    dividerTheme: DividerThemeData(
      color: PaletteColors.dark.stroke,
    ),
    listTileTheme: ListTileThemeData(
      tileColor: PaletteColors.dark.transparent,
    ),
  );

  static TextTheme _getTextThemeByType(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;
    final textPrimary = isDark ? PaletteColors.dark.white : PaletteColors.light.black;
    final textOnAccent = isDark ? PaletteColors.dark.white : PaletteColors.light.white;

    return TextTheme(
      /// Headline labels
      headlineLarge: TextStyle(
        fontSize: 24.0,
        fontWeight: FontWeight.w700,
        height: 29.0 / 24.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),
      headlineMedium: TextStyle(
        fontSize: 21.0,
        fontWeight: FontWeight.w700,
        height: 26.0 / 21.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),
      headlineSmall: TextStyle(
        fontSize: 18.0,
        fontWeight: FontWeight.w700,
        height: 22.0 / 18.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),

      /// Smaller headline labels
      labelMedium: TextStyle(
        fontSize: 16.0,
        fontWeight: FontWeight.w700,
        height: 20.0 / 16.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),
      labelSmall: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w700,
        height: 15.0 / 12.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),

      /// Default texts
      bodyLarge: TextStyle(
        fontSize: 15.0,
        fontWeight: FontWeight.w600,
        height: 18.0 / 15.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),
      bodyMedium: TextStyle(
        fontSize: 13.0,
        fontWeight: FontWeight.w500,
        height: 18.0 / 13.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),
      bodySmall: TextStyle(
        fontSize: 12.0,
        fontWeight: FontWeight.w500,
        height: 16.0 / 12.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),

      /// Smaller default texts
      titleSmall: TextStyle(
        fontSize: 11.0,
        fontWeight: FontWeight.w400,
        height: 13.0 / 11.0,
        color: textPrimary,
        letterSpacing: 0.0,
      ),

      /// Service (button) texts
      displayMedium: TextStyle(
        fontSize: 15.0,
        fontWeight: FontWeight.w500,
        height: 18.0 / 15.0,
        color: textOnAccent,
        letterSpacing: 0.0,
      ),
      displaySmall: TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        height: 17.0 / 14.0,
        color: textOnAccent,
        letterSpacing: 0.0,
      ),
    );
  }

  static InputDecorationTheme _getInputFieldThemeByType(ThemeMode mode) {
    final isDark = mode == ThemeMode.dark;

    return InputDecorationTheme(
      filled: true,
      errorMaxLines: 3,
      helperMaxLines: 3,
      contentPadding: SizeConstants.defaultTextInputPadding,
      // was: Color(0xFF4D4D4D).withValues(alpha: 0.5)
      iconColor: isDark ? PaletteColors.dark.white75 : PaletteColors.light.gray,
      // was: Color(0xFFF9F9F9)
      fillColor: isDark ? PaletteColors.dark.scaffoldAlternative : PaletteColors.light.scaffoldAlternative,
      labelStyle: TextStyle(
        fontSize: 15.0,
        fontWeight: FontWeight.w400,
        height: 18.0 / 15.0,
        // was: Color(0xFF4D4D4D)
        color: isDark ? PaletteColors.dark.white75 : PaletteColors.light.gray,
        letterSpacing: 0.0,
      ),
      hintStyle: TextStyle(
        fontSize: 15.0,
        fontWeight: FontWeight.w400,
        height: 18.0 / 15.0,
        // was: Color(0xFF4D4D4D)
        color: isDark ? PaletteColors.dark.white75 : PaletteColors.light.gray,
        letterSpacing: 0.0,
      ),
      helperStyle: TextStyle(
        fontSize: 14.0,
        fontWeight: FontWeight.w400,
        height: 19.0 / 14.0,
        // was: Color(0xFF4D4D4D).withValues(alpha: 0.86)
        color: isDark ? PaletteColors.dark.white50 : PaletteColors.light.gray75,
        letterSpacing: 0.0,
      ),
      errorStyle: TextStyle(
        fontSize: 11.0,
        fontWeight: FontWeight.w500,
        height: 14.0 / 11.0,
        // was: Color(0xFFF13545)
        color: isDark ? PaletteColors.dark.red : PaletteColors.light.red,
        letterSpacing: 0.0,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFFE0E0E0)
          color: isDark ? PaletteColors.dark.stroke : PaletteColors.light.stroke,
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFF00B0EB)
          color: isDark ? PaletteColors.dark.green : PaletteColors.light.green,
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFFE0E0E0)
          color: isDark ? PaletteColors.dark.stroke : PaletteColors.light.stroke,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFFF13545)
          color: isDark ? PaletteColors.dark.red : PaletteColors.light.red,
        ),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFFF13545)
          color: isDark ? PaletteColors.dark.red : PaletteColors.light.red,
        ),
      ),
      disabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.all(Radius.circular(8.0)),
        borderSide: BorderSide(
          width: 1.0,
          // was: Color(0xFFE0E0E0)
          color: isDark ? PaletteColors.dark.stroke : PaletteColors.light.stroke,
        ),
      ),
    );
  }
}
