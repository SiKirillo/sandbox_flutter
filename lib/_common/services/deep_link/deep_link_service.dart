part of '../../common.dart';

/// Listens to [AppLinks] and delivers parsed links via [onOpen].
///
/// Optional [readyWhen]: gate opens until the predicate is true (e.g. main route).
/// Cold start waits [startupDelay] before attempting navigation.
class DeepLinkService extends StatefulWidget {
  final Widget? child;
  final DeepLinkParser parser;
  final Future<void> Function(DeepLinkMatch match) onOpen;
  final bool Function()? readyWhen;
  final Duration startupDelay;
  final Duration readyHold;
  final Duration dedupeWindow;

  const DeepLinkService({
    super.key,
    required this.child,
    required this.parser,
    required this.onOpen,
    this.readyWhen,
    this.startupDelay = const Duration(milliseconds: 1500),
    this.readyHold = const Duration(seconds: 1),
    this.dedupeWindow = const Duration(seconds: 2),
  });

  @override
  State<DeepLinkService> createState() => _DeepLinkServiceState();
}

class _DeepLinkServiceState extends State<DeepLinkService> {
  final AppLinks _appLinks = AppLinks();
  StreamSubscription<Uri>? _subscription;
  DeepLinkMatch? _pending;
  Timer? _pendingOpenTimer;
  DateTime? _readyReachedAt;
  bool _hasReachedReady = false;
  bool _isOpening = false;
  bool _startupNavigationReady = false;
  String? _lastOpenedKey;
  DateTime _lastOpenedAt = DateTime.fromMillisecondsSinceEpoch(0);

  @override
  void initState() {
    super.initState();
    _listen();
    _prepareStartupNavigation();
  }

  Future<void> _prepareStartupNavigation() async {
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await Future<void>.delayed(widget.startupDelay);
      if (!mounted) return;
      _startupNavigationReady = true;
      _tryOpenPending();
    });
  }

  Future<void> _listen() async {
    try {
      final initial = await _appLinks.getInitialLink();
      if (initial != null) {
        _handleUri(initial);
      }
    } on Exception {
      /// ignore — not critical for app start
    }

    _subscription = _appLinks.uriLinkStream.listen(_handleUri, onError: (_) {});
  }

  void _handleUri(Uri uri) {
    final match = widget.parser.parse(uri);
    if (match == null) return;
    if (_isOpening) return;

    final key = match.id ?? match.uri.toString();
    final now = DateTime.now();
    if (_lastOpenedKey == key && now.difference(_lastOpenedAt) < widget.dedupeWindow) {
      return;
    }

    _pending = match;
    if (!_startupNavigationReady) {
      _schedulePendingOpenCheck();
      return;
    }

    _tryOpenPending();
  }

  void _schedulePendingOpenCheck() {
    if (_pendingOpenTimer?.isActive ?? false) return;
    _pendingOpenTimer = Timer(const Duration(milliseconds: 350), () {
      _pendingOpenTimer = null;
      _tryOpenPending();
    });
  }

  Future<void> _tryOpenPending() async {
    if (_isOpening) return;

    final match = _pending;
    if (match == null) return;
    if (!_startupNavigationReady) {
      _schedulePendingOpenCheck();
      return;
    }

    final readyWhen = widget.readyWhen;
    if (readyWhen != null) {
      if (!_hasReachedReady) {
        if (!readyWhen()) {
          _readyReachedAt = null;
          _schedulePendingOpenCheck();
          return;
        }

        _readyReachedAt ??= DateTime.now();
        if (DateTime.now().difference(_readyReachedAt!) < widget.readyHold) {
          _schedulePendingOpenCheck();
          return;
        }

        _hasReachedReady = true;
      }
    }

    final nav = AppRouter.key.currentState;
    if (nav == null || !nav.mounted) {
      _schedulePendingOpenCheck();
      return;
    }

    if (!mounted) return;

    _pending = null;
    _lastOpenedKey = match.id ?? match.uri.toString();
    _lastOpenedAt = DateTime.now();
    _isOpening = true;
    try {
      await widget.onOpen(match);
    } finally {
      _isOpening = false;
    }
  }

  @override
  void dispose() {
    _pendingOpenTimer?.cancel();
    _subscription?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child ?? const SizedBox.shrink();
}
