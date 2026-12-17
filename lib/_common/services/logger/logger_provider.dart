part of 'logger_service.dart';

/// Whether the Talker screen is the current route.
///
/// The root stack hides the logger button while this is open. Only
/// [LoggerScreen] changes the flag.
class LoggerProvider with ChangeNotifier {
  bool _isOpened = false;
  bool get isOpened => _isOpened;

  void _open() {
    _isOpened = true;
    notifyListeners();
  }

  void _close() {
    _isOpened = false;
    notifyListeners();
  }
}