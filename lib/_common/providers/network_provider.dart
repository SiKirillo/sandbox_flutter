part of '../common.dart';

/// Tracks online/offline via [connectivity_plus].
///
/// [init] is idempotent: a previous subscription is cancelled before a new
/// listen. Call [dispose] on teardown (tests / locator reset); note that
/// [ChangeNotifierProvider.value] does not dispose this GetIt singleton.
class NetworkProvider with ChangeNotifier {
  final _connectivity = Connectivity();
  bool _isConnected = false;
  StreamSubscription<List<ConnectivityResult>>? _connectivitySubscription;

  bool get isConnected => _isConnected;
  bool _isHaveConnection(List<ConnectivityResult> connections) {
    return connections.isContainsAtLeastOne([
      ConnectivityResult.wifi,
      ConnectivityResult.ethernet,
      ConnectivityResult.mobile,
      ConnectivityResult.satellite,
      ConnectivityResult.vpn,
      ConnectivityResult.other,
    ]);
  }

  Future<void> init() async {
    LoggerService.logTrace('NetworkProvider -> init()');

    await _connectivitySubscription?.cancel();
    _connectivitySubscription = null;

    final initialConnections = await _connectivity.checkConnectivity();
    final isConnected = _isHaveConnection(initialConnections);

    if (_isConnected != isConnected) {
      _isConnected = isConnected;
      notifyListeners();
    }

    _connectivitySubscription = _connectivity.onConnectivityChanged.listen((events) {
      final next = _isHaveConnection(events);
      if (_isConnected != next) {
        LoggerService.logTrace('NetworkProvider -> onConnectivityChanged(isConnected: $next)');
        _isConnected = next;
        notifyListeners();
      }
    });
  }

  @override
  void dispose() {
    _connectivitySubscription?.cancel();
    _connectivitySubscription = null;
    super.dispose();
  }
}
