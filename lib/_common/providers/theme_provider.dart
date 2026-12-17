part of '../common.dart';

/// Holds [ThemeMode], listens to platform brightness, persists mode via [AppPreferencesStorage].
class ThemeProvider extends ChangeNotifier with WidgetsBindingObserver {
  ThemeMode _mode = ThemeMode.system;
  Brightness _brightness = Brightness.light;
  bool _isInitialized = false;

  ThemeMode get mode => _mode;

  /// Platform brightness from the OS (not yet resolved against [mode]).
  Brightness get platformBrightness => _brightness;

  /// Brightness actually driving the UI right now.
  Brightness get brightness => _resolvedBrightness;

  bool get isDark => _resolvedBrightness == Brightness.dark;
  bool get isLight => !isDark;

  Brightness get _resolvedBrightness {
    switch (_mode) {
      case ThemeMode.light:
        return Brightness.light;
      case ThemeMode.dark:
        return Brightness.dark;
      case ThemeMode.system:
        return _brightness;
    }
  }

  Future<void> init({ThemeMode defaultMode = ThemeMode.system}) async {
    if (_isInitialized) return;
    _isInitialized = true;

    LoggerService.logTrace('ThemeProvider -> init(defaultMode: $defaultMode)');
    _brightness = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    _mode = await locator<AppPreferencesStorage>().readThemeMode() ?? defaultMode;

    WidgetsBinding.instance.addObserver(this);
  }

  Future<void> setMode(ThemeMode mode) async {
    if (mode == _mode) return;
    LoggerService.logTrace('ThemeProvider -> setMode($mode)');
    _mode = mode;
    notifyListeners();
    await locator<AppPreferencesStorage>().writeThemeMode(mode);
  }

  Future<void> toggle() => setMode(isDark ? ThemeMode.light : ThemeMode.dark);

  /// [init] can read platform brightness before the view exists, so palette
  /// colors then disagree with the [ThemeMode.system] theme on screen.
  void adoptResolvedBrightness(Brightness resolved) {
    if (_mode != ThemeMode.system || _resolvedBrightness == resolved) {
      return;
    }

    _brightness = resolved;
    notifyListeners();
  }

  @override
  void didChangePlatformBrightness() {
    final next = WidgetsBinding.instance.platformDispatcher.platformBrightness;
    if (next == _brightness) return;

    final wasDark = isDark;
    _brightness = next;

    if (_mode == ThemeMode.system && wasDark != isDark) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
