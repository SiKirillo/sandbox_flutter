part of '../common.dart';

/// Frame-by-frame GIF. Replaces [Image] for a GIF that must play, pause, or reverse.
///
/// Use [GifsBuilder] when the animation has to be controlled. [Image] does not
/// expose that. Pass a [GifController] to stop or reverse it; without one the
/// widget owns a controller that auto-plays after decode.
class GifsBuilder extends StatefulWidget {
  final GifController? controller;
  final ImageProvider provider;
  final int frameRate;
  final FilterQuality filterQuality;
  final Widget? onLoading;
  final ValueChanged<Object?>? onError;

  const GifsBuilder({
    super.key,
    this.controller,
    required this.provider,
    this.frameRate = GifsBuilder.defaultFrameRate,
    this.filterQuality = FilterQuality.low,
    this.onLoading,
    this.onError,
  });

  GifsBuilder.asset(
    String asset, {
    super.key,
    this.controller,
    this.frameRate = GifsBuilder.defaultFrameRate,
    this.filterQuality = FilterQuality.low,
    this.onLoading,
    this.onError,
    String? package,
    AssetBundle? bundle,
  }) : provider = AssetImage(asset, package: package, bundle: bundle);

  GifsBuilder.network(
    String url, {
    super.key,
    this.controller,
    this.frameRate = GifsBuilder.defaultFrameRate,
    this.filterQuality = FilterQuality.low,
    this.onLoading,
    this.onError,
    Map<String, String>? headers,
  }) : provider = NetworkImage(url, headers: headers);

  GifsBuilder.memory(
    Uint8List bytes, {
    super.key,
    this.controller,
    this.frameRate = GifsBuilder.defaultFrameRate,
    this.filterQuality = FilterQuality.low,
    this.onLoading,
    this.onError,
  }) : provider = MemoryImage(bytes);

  static const defaultFrameRate = 30;

  /// Cached GIF-s library
  static final cachedGIFs = <String, List<GifFrameItem>>{};

  /// Returns a list of sliced frames, if it exists
  static List<GifFrameItem> getCachedGIF(
    ImageProvider provider, {
    int? frameRate = GifsBuilder.defaultFrameRate,
  }) {
    final key = GifsBuilder.getImageKey(provider, frameRate: frameRate);
    if (GifsBuilder.cachedGIFs.containsKey(key)) {
      return GifsBuilder.cachedGIFs[key]!;
    }

    return [];
  }

  /// Generates a list of sliced frames
  static Future<void> precacheGIF(
    ImageProvider provider, {
    int? frameRate = GifsBuilder.defaultFrameRate,
    ValueChanged<Object?>? onError,
  }) async {
    try {
      final key = GifsBuilder.getImageKey(provider, frameRate: frameRate);
      Uint8List? data;

      if (GifsBuilder.cachedGIFs.containsKey(key)) {
        return;
      }

      /// Convert gif-s to bytes
      if (provider is AssetImage) {
        final imageKey = await provider.obtainKey(const ImageConfiguration());
        final bytes = await imageKey.bundle.load(imageKey.name);
        data = bytes.buffer.asUint8List();
      }

      if (provider is NetworkImage) {
        final uri = Uri.parse(provider.url);
        final response = await http.get(uri, headers: provider.headers);
        data = response.bodyBytes;
      }

      if (provider is FileImage) {
        data = await provider.file.readAsBytes();
      }

      if (provider is MemoryImage) {
        data = provider.bytes;
      }

      if (data == null) {
        return;
      }

      /// Render gif-s
      final frames = <GifFrameItem>[];
      final codec = await instantiateImageCodec(data, allowUpscaling: false);
      for (int i = 0; i < codec.frameCount; i++) {
        final frameInfo = await codec.getNextFrame();
        Duration duration = frameInfo.duration;

        if (frameRate != null) {
          duration = Duration(milliseconds: (1000 / frameRate).ceil());
        }

        frames.add(
          GifFrameItem(
            imageInfo: ImageInfo(image: frameInfo.image),
            duration: duration,
          ),
        );
      }

      if (key != null) {
        GifsBuilder.cachedGIFs.putIfAbsent(key, () => frames);
      }
    } catch (e) {
      if (onError == null) {
        rethrow;
      } else {
        onError.call(e);
      }
    }
  }

  static String? getImageKey(
    ImageProvider provider, {
    int? frameRate = GifsBuilder.defaultFrameRate,
  }) {
    if (provider is AssetImage) {
      return '${provider.assetName}-$frameRate';
    }

    if (provider is NetworkImage) {
      return '${provider.url}-$frameRate';
    }

    if (provider is MemoryImage) {
      return '${provider.bytes.toString()}-$frameRate';
    }

    if (provider is FileImage) {
      return '${provider.file.path}-$frameRate';
    }

    return null;
  }

  @override
  State<GifsBuilder> createState() => _GifsBuilderState();
}

class _GifsBuilderState extends State<GifsBuilder> {
  late final GifController _controller;
  late final bool _ownsController;

  @override
  void initState() {
    super.initState();
    _ownsController = widget.controller == null;
    _controller = widget.controller ?? GifController();
    _controller.addListener(_listener);
    _loadImage();
  }

  @override
  void didUpdateWidget(covariant GifsBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.provider != widget.provider) {
      _loadImage(updateFrames: true);
    }
  }

  @override
  void dispose() {
    _controller.removeListener(_listener);
    if (_ownsController) {
      _controller.stop();
      _controller.dispose();
    }
    super.dispose();
  }

  void _listener() {
    if (mounted) {
      setState(() {});
    }
  }

  Future<void> _loadImage({bool updateFrames = false}) async {
    await GifsBuilder.precacheGIF(widget.provider, frameRate: widget.frameRate, onError: widget.onError);
    _controller.configure(GifsBuilder.getCachedGIF(widget.provider, frameRate: widget.frameRate), updateFrames: updateFrames);
  }

  @override
  Widget build(BuildContext context) {
    if (_controller.status == GifAnimationStatus.loading || !_controller.hasFrames) {
      return SizedBox(
        child: widget.onLoading ?? const SizedBox.shrink(),
      );
    }

    return RawImage(
      image: _controller.currentFrame.imageInfo.image,
      filterQuality: widget.filterQuality,
    );
  }
}

/// Playback phase of a [GifController].
///
/// `loading` lasts until at least one frame has been decoded. `reversing` is
/// the backward play, not a negative speed on `playing`.
enum GifAnimationStatus {
  loading,
  playing,
  stopped,
  paused,
  reversing,
}

/// Play, pause, and reverse control for [GifsBuilder].
///
/// This is a [ChangeNotifier]. [autoPlay] starts playback after frames exist.
/// [isLoop] false stops on the last frame and calls [onFinish]. Dispose the
/// controller when the screen created it.
class GifController extends ChangeNotifier {
  final bool autoPlay;
  final VoidCallback? onFinish;
  final VoidCallback? onStart;
  final ValueChanged<int>? onFrame;
  final bool isLoop;

  GifController({
    this.autoPlay = true,
    this.onFinish,
    this.onStart,
    this.onFrame,
    this.isLoop = true,
    this._isInverted = false,
  });

  final _frames = <GifFrameItem>[];
  int _currentIndex = 0;
  bool _isInverted;

  GifAnimationStatus status = GifAnimationStatus.loading;
  GifFrameItem get currentFrame => _frames[_currentIndex];

  Future<void> _run() async {
    switch (status) {
      case GifAnimationStatus.playing:
      case GifAnimationStatus.reversing:
        _runNextFrame();
        break;

      case GifAnimationStatus.stopped:
        onFinish?.call();
        _currentIndex = 0;
        break;

      case GifAnimationStatus.loading:
      case GifAnimationStatus.paused:
    }
  }

  Future<void> _runNextFrame() async {
    await Future.delayed(_frames[_currentIndex].duration);

    if (status == GifAnimationStatus.reversing) {
      if (_currentIndex > 0) {
        _currentIndex--;
      } else if (isLoop) {
        _currentIndex = _frames.length - 1;
      } else {
        status = GifAnimationStatus.stopped;
      }
    } else {
      if (_currentIndex < _frames.length - 1) {
        _currentIndex++;
      } else if (isLoop) {
        _currentIndex = 0;
      } else {
        status = GifAnimationStatus.stopped;
      }
    }

    onFrame?.call(_currentIndex);
    notifyListeners();
    _run();
  }

  void play({int initialFrame = 0, bool? isInverted}) {
    if (status == GifAnimationStatus.loading) return;
    _isInverted = isInverted ?? _isInverted;

    if (status == GifAnimationStatus.stopped || status == GifAnimationStatus.paused) {
      status = _isInverted ? GifAnimationStatus.reversing : GifAnimationStatus.playing;

      final isValidInitialFrame = initialFrame >= 0 && initialFrame < _frames.length;
      if (isValidInitialFrame) {
        _currentIndex = initialFrame;
      } else {
        _currentIndex = status == GifAnimationStatus.reversing ? _frames.length - 1 : 0;
      }
      onStart?.call();
      _run();
    } else {
      status = _isInverted ? GifAnimationStatus.reversing : GifAnimationStatus.playing;
    }
  }

  void stop() {
    status = GifAnimationStatus.stopped;
  }

  void pause() {
    status = GifAnimationStatus.paused;
  }

  void seek(int index) {
    _currentIndex = index;
    notifyListeners();
  }

  void configure(List<GifFrameItem> frames, {bool updateFrames = false}) {
    if (updateFrames) {
      _frames.clear();
    }
    _frames.addAll(frames);
    if (_frames.isEmpty) {
      status = GifAnimationStatus.stopped;
    }
    if (!updateFrames) {
      if (_frames.isNotEmpty) {
        status = GifAnimationStatus.stopped;
        if (autoPlay) {
          play();
        }
      }
    }
    notifyListeners();
  }

  bool get hasFrames => _frames.isNotEmpty;
}

/// One decoded GIF frame and how long it stays on screen.
///
/// [GifsBuilder] replaces the file's frame delay with 1000 ms divided by its
/// frame rate. [duration] is that overridden delay, not the value in the GIF.
class GifFrameItem {
  final ImageInfo imageInfo;
  final Duration duration;

  GifFrameItem({
    required this.imageInfo,
    required this.duration,
  });
}