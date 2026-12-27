part of '../../_common/common.dart';

/// Semantic colors for the active theme.
///
/// Widgets call these accessors. A raw [Color], `Colors.white`, or
/// `Colors.black` is not used for surfaces or body text: the light and dark
/// values live in the private palettes, and dark body text stays at least
/// 4.5:1. [PaletteColors.button] accepts a [Brightness] when the caller is
/// not yet under the resolved theme.
final class PaletteColors {
  static final light = _LightPaletteColors();
  static final dark = _DarkPaletteColors();
  static bool get _isDark => locator<ThemeProvider>().isDark;

  static Color transparent() => _isDark ? dark.transparent : light.transparent;

  /// Mockup `.modal-scrim` `rgba(0, 0, 0, .54)`.
  static Color barrier() => _isDark ? dark.barrier : light.barrier;

  /// Scaffold & dialogs
  static Color scaffold() => _isDark ? dark.scaffold : light.scaffold;
  static Color scaffoldGreen() => _isDark ? dark.green : light.green;
  static Color dialog() => _isDark ? dark.dialog : light.dialog;
  static Color dialogShadow() => _isDark ? dark.white125 : light.black125;

  /// Nav bar
  static Color navBar() =>
      _isDark ? dark.darkAlternative : light.scaffoldAlternative;
  static Color navBarShadow() => _isDark ? dark.white25 : light.black25;
  static Color navBarItemDisabled() => _isDark ? dark.gray : light.gray;
  static Color navBarItemActive() => _isDark ? dark.green : light.green;

  /// Elevated tiles / module cards (not the tab bar).
  static Color elevatedSurface() =>
      _isDark ? dark.scaffoldAlternative : light.scaffoldAlternative;
  static Color moduleCover() => _isDark ? dark.moduleCover : light.moduleCover;
  static Color moduleCoverActive() =>
      _isDark ? dark.moduleCoverActive : light.moduleCoverActive;
  static Color moduleSelected() =>
      _isDark ? dark.moduleSelected : light.moduleSelected;
  static Color moduleSelectedBorder() =>
      _isDark ? dark.moduleSelectedBorder : light.moduleSelectedBorder;
  static Color moduleSelectedInner() =>
      _isDark ? dark.moduleSelectedInner : light.moduleSelectedInner;
  static Color moduleSelectedOuter() =>
      _isDark ? dark.moduleSelectedOuter : light.moduleSelectedOuter;
  static Color accentSoft() => _isDark ? dark.accentSoft : light.accentSoft;
  static Color meta() => _isDark ? dark.meta : light.meta;
  static Color coverChip() => _isDark ? dark.coverChip : light.coverChip;
  static Color cameraInk() => _isDark ? dark.cameraInk : light.cameraInk;
  static Color cameraMuted() => _isDark ? dark.cameraMuted : light.cameraMuted;
  static Color cameraLine() => _isDark ? dark.cameraLine : light.cameraLine;
  static Color cameraChip() => _isDark ? dark.cameraChip : light.cameraChip;
  static Color cameraBar() => _isDark ? dark.cameraBar : light.cameraBar;
  static Color themeMidnightStart() =>
      _isDark ? dark.themeMidnightStart : light.themeMidnightStart;
  static Color themeMidnightEnd() =>
      _isDark ? dark.themeMidnightEnd : light.themeMidnightEnd;
  static Color themeMidnightGlow() =>
      _isDark ? dark.themeMidnightGlow : light.themeMidnightGlow;

  /// Text
  static Color text() => _isDark ? dark.white : light.black;
  static Color text75() => _isDark ? dark.white75 : light.black75;
  static Color text50() => _isDark ? dark.white50 : light.black50;
  static Color text25() => _isDark ? dark.white25 : light.black25;
  static Color text125() => _isDark ? dark.white125 : light.black125;
  static Color textAlternative() => _isDark ? dark.oase : light.darkAlternative;
  static Color textRed() => _isDark ? dark.red : light.red;
  static Color textOrange() => _isDark ? dark.orange : light.orange;
  static Color textGreen() => _isDark ? dark.green : light.green;
  static Color textBlack() => _isDark ? dark.black : light.black;
  static Color textWhite() => _isDark ? dark.white : light.white;
  static Color accentOn() => _isDark ? dark.accentOn : light.accentOn;
  static Color textGray() => _isDark ? dark.gray : light.gray;

  /// Buttons
  static Color button(CustomButtonVariant variant, {Brightness? brightness}) {
    final isDark = brightness != null ? brightness == Brightness.dark : _isDark;
    switch (variant) {
      case CustomButtonVariant.primary:
        return isDark ? dark.green : light.green;
      case CustomButtonVariant.secondary:
        return isDark ? dark.controlSecondary : light.controlSecondary;
      case CustomButtonVariant.warning:
        // Mockup `--warn` gold; white/red-on-red made the label disappear.
        return isDark ? dark.orange : light.orange;
    }
  }

  static Color buttonContent(
    CustomButtonVariant variant, {
    Brightness? brightness,
  }) {
    final isDark = brightness != null ? brightness == Brightness.dark : _isDark;
    switch (variant) {
      case CustomButtonVariant.primary:
        return isDark ? dark.white : light.white;
      case CustomButtonVariant.secondary:
        return isDark ? dark.white : light.black;
      case CustomButtonVariant.warning:
        return isDark ? dark.darkAlternative : light.black;
    }
  }

  static Color buttonBorder() =>
      _isDark ? dark.strokeAlternative : light.stroke;
  static Color buttonBorderAlternative() =>
      _isDark ? dark.stroke : light.strokeAlternative;
  static Color buttonWarning() => _isDark ? dark.red : light.red;

  /// Indicator
  static Color pageIndicatorDisabled() => _isDark ? dark.white50 : light.gray25;
  static Color pageIndicatorActive() => _isDark ? dark.green : light.green;
  static Color progressIndicator() => _isDark ? dark.green : light.green;
  static Color progressIndicatorBG() => _isDark ? dark.dialog : light.dialog;
  static Color progressIndicatorShadow() =>
      _isDark ? dark.white125 : light.black125;

  /// Text field — mockup uses surface-warm (`darkAlternative`) on dark.
  static Color textField() =>
      _isDark ? dark.darkAlternative : light.scaffoldAlternative;
  static Color textFieldCursor() => _isDark ? dark.green : light.green;
  static Color textFieldRequired() => _isDark ? dark.red : light.red;
  static Color textFieldError() => _isDark ? dark.red : light.red;
  static Color textFieldFocused() => _isDark ? dark.green : light.green;
  static Color textFieldText() => _isDark ? dark.white : light.black;
  static Color textFieldTextHint() => _isDark ? dark.white75 : light.gray;

  /// In app notification
  static Color notification(InAppNotificationType theme) {
    switch (theme) {
      case InAppNotificationType.success:
        return _isDark ? dark.green : light.green;
      case InAppNotificationType.warning:
        return _isDark ? dark.red : light.red;
      case InAppNotificationType.info:
        return _isDark ? dark.green : light.green;
    }
  }

  static Color notificationContent(InAppNotificationType theme) {
    switch (theme) {
      case InAppNotificationType.success:
      case InAppNotificationType.warning:
      case InAppNotificationType.info:
        return _isDark ? dark.white : light.white;
    }
  }

  static Color notificationShadow(InAppNotificationType theme) {
    switch (theme) {
      case InAppNotificationType.success:
      case InAppNotificationType.warning:
      case InAppNotificationType.info:
        return _isDark ? dark.white125 : light.black125;
    }
  }

  static Color notificationCounter(
    bool onMainScreen,
    bool onNotificationScreen,
  ) {
    if (onMainScreen && !onNotificationScreen)
      return _isDark ? dark.white : light.white;
    if (onNotificationScreen) return _isDark ? dark.dialog : light.dialog;
    return _isDark ? dark.dialog : light.dialog;
  }

  static Color notificationCounterBorder(bool onMainScreen) {
    if (onMainScreen) return _isDark ? dark.green75 : light.green75;
    return _isDark ? dark.white25 : light.black125;
  }

  static Color notificationCounterText(bool onMainScreen) {
    if (onMainScreen) return _isDark ? dark.green : light.green;
    return _isDark ? dark.white : light.black;
  }

  /// Divider
  static Color divider() => _isDark ? dark.stroke : light.strokeAlternative;

  /// Date picker
  static Color datePickerText() => _isDark ? dark.white : light.black75;

  /// Home appbar
  static Color homeAppbarText() => _isDark ? dark.white : light.white;
  static Color homeAppbarTextAlternative() =>
      _isDark ? dark.black : light.black;

  /// Card
  static Color card() =>
      _isDark ? dark.scaffoldAlternative : light.scaffoldAlternative;

  /// Scanner
  static Color scannerBG() => _isDark ? dark.black50 : light.black50;
  static Color scannerAim() => _isDark ? dark.white : light.white;
  static Color scannerButton() => _isDark ? dark.white : light.white;
  static Color scannerButtonContent() => _isDark ? dark.black : light.black;

  /// Reminders
  static Color remindersGreen() =>
      _isDark ? dark.remindersGreen : light.remindersGreen;
  static Color remindersBlue() =>
      _isDark ? dark.remindersBlue : light.remindersBlue;
  static Color remindersDarkGreen() =>
      _isDark ? dark.remindersDarkGreen : light.remindersDarkGreen;
  static Color remindersOrange() =>
      _isDark ? dark.remindersOrange : light.remindersOrange;
  static Color remindersPurple() =>
      _isDark ? dark.remindersPurple : light.remindersPurple;
  static Color remindersRed() =>
      _isDark ? dark.remindersRed : light.remindersRed;

  // ---------------------------------------------------------------------------
  // Sandbox-only API — no HF equivalent → transparent (previous color in comment)
  // ---------------------------------------------------------------------------

  /// was: Color(0xFFF9F9F9)
  static Color scaffoldBG() => transparent();

  /// was: Color(0xFF0C3480)
  static Color splashBG() => transparent();

  /// was: Color(0xFFFFFFFF).withValues(alpha: 0.4)
  static Color overlay() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color overlayBG() => transparent();

  /// was: Color(0xFFE0E0E0)
  static Color overlayBorder() => transparent();

  /// was: Color(0xA0B71C1C)
  static Color loggerButton() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color loggerButtonContent() => transparent();

  /// was: Color(0x7F000000)
  static Color loggerButtonShadow() => transparent();

  /// was: Color(0x80000000) barrier / Color(0xFFFFFFFF) bg
  static Color dialogBG() => transparent();

  /// was: Color(0xFFF13545)
  static Color dialogAction() => textGreen();

  /// was: Color(0xFF00B0EB)
  static Color dialogInfo() => textGreen();

  /// was: Color(0xFF202020)
  static Color dialogCancel() => text();

  /// was: Color(0xFFFCFCFC)
  static Color bottomSheetBG() => transparent();

  /// was: Color(0xFFD9D9D9)
  static Color bottomSheetScrollTab() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color appBarBG() => transparent();

  /// was: Color(0xFF000000).withValues(alpha: 0.1)
  static Color appBarDivider() => transparent();

  /// Bar surface. [type] is kept for the existing call sites; both roles share [navBar].
  static Color navigationBarBG(CustomNavigationBarType type) => navBar();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.5)
  static Color navigationBarShadow() => transparent();

  /// Selected icon and label. High contrast against [navigationBarBG], not a fill.
  static Color navigationBarActive(CustomNavigationBarType type) => text();

  /// Idle icon and label.
  static Color navigationBarDisable(CustomNavigationBarType type) =>
      navBarItemDisabled();

  /// was: Color(0xFFFCFCFC)
  static Color textGrey() => transparent();

  /// was: Color(0xFFF9F9F9)
  static Color textFieldBG() => transparent();

  /// was: Color(0xFFF7F7F7)
  static Color textFieldSearchBG() => transparent();

  /// was: Color(0xFFE0E0E0)
  static Color textFieldBorder() => transparent();

  /// was: Color(0xFF00B0EB)
  static Color textFieldBorderFocused() => transparent();

  /// was: Color(0xFFF13545)
  static Color textFieldBorderError() => transparent();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.5)
  static Color textFieldIcon() => transparent();

  /// was: Color(0xFF4D4D4D)
  static Color textFieldIconActive() => transparent();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.4)
  static Color textFieldIconDisable() => transparent();

  /// was: Color(0xFFF13545).withValues(alpha: 0.86)
  static Color textFieldIconError() => transparent();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.4)
  static Color textFieldTextDisable() => transparent();

  /// was: Color(0xFF4D4D4D)
  static Color textFieldLabel() => transparent();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.86)
  static Color textFieldTextHelper() => transparent();

  /// was: Color(0xFFF13545).withValues(alpha: 0.08)
  static Color textFieldTextErrorBG() => transparent();

  /// was: Color(0xFFF13545)
  static Color textFieldTextError() => transparent();

  /// was: Color(0xFFF1F1F1)
  static Color buttonDisable() => transparent();

  /// was: blue→splashWhite, white→splashBlue, appbar→splashAppBar, attention→splashAttention
  static Color buttonSplash(CustomButtonType type) => transparent();

  /// was: Color(0x00000000)
  static Color buttonText() => transparent();

  /// was: Color(0xFFF1F1F1)
  static Color buttonTextDisable() => transparent();

  /// was: Color(0xFF5673AA)
  static Color buttonTextSplash() => transparent();

  /// was: Color(0xFF0C3480)
  static Color buttonOutline() => transparent();

  /// was: Color(0xFFF1F1F1)
  static Color buttonOutlineDisable() => transparent();

  /// was: Color(0xFF5673AA)
  static Color buttonOutlineSplash() => transparent();

  /// was: blue→Color(0xFF2853A3), white→Color(0xFFFFFFFF), appbar→blue, attention→Color(0xFFF13545)
  static Color buttonSmall(CustomButtonType type) => transparent();

  /// was: Color(0xFFF1F1F1) via buttonOutlineDisable
  static Color buttonSmallDisable() => transparent();

  /// was: type-specific splash alphas
  static Color buttonSmallSplash(CustomButtonType type) => transparent();

  /// was: same as buttonContent mapping
  static Color buttonSmallContent(CustomButtonType type) => transparent();

  /// was: Color(0xFF0C3480)
  /// Mockup `.link-btn` uses accent-soft + soft underline.
  static Color buttonHyperlink() => accentSoft();

  static Color buttonHyperlinkUnderline() =>
      accentSoft().withValues(alpha: 0.35);

  /// was: Color(0xFFFFFFFF)
  static Color buttonContentWhite() => transparent();

  /// was: Color(0xFF0C3480)
  static Color buttonContentBlue() => transparent();

  /// was: Color(0xFFF13545)
  static Color buttonContentRed() => transparent();

  /// was: Color(0xFF4D4D4D).withValues(alpha: 0.3)
  static Color buttonContentDisable() => transparent();

  /// was: Color(0xFF4CAF50)
  static Color switchActiveBG() => scaffoldGreen();

  /// was: Color(0xFFD1D5DB)
  static Color switchInactiveBG() => buttonBorder();

  /// was: Color(0xFFFFFFFF)
  static Color switchActiveThumb() => textWhite();

  /// was: Color(0xFFFFFFFF)
  static Color switchInactiveThumb() => textWhite();

  /// was: Color(0xFF333333)
  static Color popupMenuBG() => transparent();

  /// was: Color(0xFF144662).withValues(alpha: 0.2)
  static Color popupMenuShadow() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color popupMenuText() => transparent();

  /// was: Color(0xFFF13545)
  static Color popupMenuImportantText() => transparent();

  /// was: appbar→Color(0xFFFFFFFF), card→Color(0xFF1A1A1A)
  static Color popupMenuIcon(CustomPopupMenuType type) => transparent();

  /// Mockup dropdown field = surface-warm + border-soft.
  static Color dropdownBG() => textField();

  static Color dropdownItemBG() =>
      _isDark ? dark.dropdownMenuBg : light.dropdownMenuBg;

  static Color dropdownBorder() => buttonBorderAlternative();

  static Color dropdownBorderFocused() => textFieldFocused();

  static Color dropdownBorderError() => textFieldError();

  static Color dropdownIconActive() => textGray();

  static Color dropdownIconDisable() => textFieldTextHint();

  static Color dropdownText() => text();

  static Color dropdownTextDisable() => textGray();

  static Color dropdownTextHint() => textGray();

  static Color noticeBg() => _isDark ? dark.noticeBg : light.noticeBg;

  static Color noticeBorder() =>
      _isDark ? dark.noticeBorder : light.noticeBorder;

  static Color toastBg() => _isDark ? dark.toastBg : light.toastBg;

  static Color successMark() => _isDark ? dark.success : light.success;
  static Color successInk() => _isDark ? dark.successInk : light.successInk;

  static Color textSoft() => _isDark ? dark.soft : light.soft;

  /// was: Color(0xFF5673AA) — alias of pageIndicatorDisabled HF API
  static Color pageIndicatorDisable() => pageIndicatorDisabled();

  /// was: Color(0xFFFFFFFF)
  static Color checkboxCheck() => scaffold();

  /// was: Color(0xFF0C3480)
  static Color checkboxActive() => scaffoldGreen();

  /// was: Color(0xFFB8B8B8)
  static Color checkboxBorder() => buttonBorder();

  /// was: Color(0xFFFFFFFF)
  static Color sliderTrackActive() => transparent();

  /// was: Color(0xFF3A60A7)
  static Color sliderTrackDisable() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color sliderThumb() => transparent();

  /// was: Color(0xFFFFFFFF).withValues(alpha: 0.2)
  static Color sliderOverlay() => transparent();

  /// was: Color(0xFF4FAF47)
  static Color tabButtonActive() => transparent();

  /// was: Color(0xFFF1F1F1)
  static Color tabButtonDisable() => transparent();

  /// was: Color(0xFFFFFFFF).withValues(alpha: 0.2)
  static Color tabButtonLengthActive() => transparent();

  /// was: Color(0xFFFFFFFF)
  static Color tabButtonLengthDisable() => transparent();

  /// was: Color(0xFFFFFFFF) — prefer [card]
  static Color cardBG() => card();

  /// was: Color(0xFFD1D5DB).withValues(alpha: 0.3)
  static Color cardBorder() => transparent();

  /// Mockup `.toast` background `#111214`.
  static Color inAppToastBG() => toastBg();

  static Color inAppToastText() => text();

  /// Mockup `.inapp-note` background `#1a1c2b`.
  static Color inAppNotificationBG() => noticeBg();

  static Color inAppNotificationText() => text();

  /// Mockup `--camera-bar`.
  static Color cameraBG() => cameraBar();

  /// Mockup `--camera-bg`.
  static Color cameraPreviewBG() => _isDark ? dark.cameraBg : light.cameraBg;

  static Color cameraOverlayBG() => cameraPreviewBG();

  static Color cameraGridOverlay() =>
      _isDark ? dark.cameraGrid : light.cameraGrid;

  static Color cameraBlurOverlay() => cameraPreviewBG().withValues(alpha: 0.5);

  static Color cameraButtonWhite() => cameraInk();

  static Color cameraButtonBlack() => cameraBar();

  static Color cameraFocusArea() => cameraInk();

  static Color cameraScannerArea() => cameraInk().withValues(alpha: 0.92);

  static Color cameraScannerSuccess() => successMark();

  static Color cameraPictureCardBG() => cameraBar();

  static Color cameraPictureCardBGWhite() => elevatedSurface();

  static Color cameraPictureCardBorder() => cameraLine();

  static Color cameraPictureCardBorderWhite() => buttonBorder();

  /// was: Color(0xFFF3F4F6)
  static Color logoGreyLiteBG() => transparent();

  /// was: Color(0xFFE53935)
  static Color auditPhotoStatusError() => transparent();

  /// was: Color(0xFF2E7D32)
  static Color auditPhotoStatusSuccess() => transparent();

  /// was: Color(0xFFAFCA0A)
  static Color appbarIndicatorActive() => transparent();

  /// was: Color(0xFFF9F9F9).withValues(alpha: 0.1)
  static Color appbarIndicatorDisable() => transparent();
}
