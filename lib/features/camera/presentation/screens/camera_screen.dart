part of '../../camera.dart';

typedef CameraCallbackEntity = XFile?;

class CameraScreen extends StatefulWidget {
  static const routePath = '/camera';

  final CameraSettingsOptions settings;

  const CameraScreen({
    super.key,
    this.settings = const CameraSettingsOptions(),
  });

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen>
    with WidgetsBindingObserver {
  final _focusAreaKey = GlobalKey<CameraFocusAreaState>();
  double _currentZoomLevel = 1.0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    Future.delayed(Duration.zero).then((_) {
      locator<CameraBloc>().add(Init_CameraEvent(context: context));
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;

    final controller = locator<CameraBloc>().state.controller;
    if (controller == null || !controller.value.isInitialized) {
      return;
    }

    if (state == AppLifecycleState.resumed) {
      unawaited(
        controller.resumePreview().catchError((
          Object e,
          StackTrace stackTrace,
        ) {
          LoggerService.logWarning(
            'CameraScreen -> failed to resume preview on lifecycle resume',
            exception: e,
            stackTrace: stackTrace,
          );
        }),
      );
      locator<CameraBloc>().add(UpdatePermissionStatus_CameraEvent());
    }

    if (state == AppLifecycleState.inactive) {
      unawaited(
        controller.pausePreview().catchError((Object e, StackTrace stackTrace) {
          LoggerService.logWarning(
            'CameraScreen -> failed to pause preview on lifecycle inactive',
            exception: e,
            stackTrace: stackTrace,
          );
        }),
      );
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    locator<CameraBloc>().add(Reset_CameraEvent());
    super.dispose();
  }

  Future<void> _handlePermissionStatus() async {
    if (!await locator<PermissionService>().isCameraGranted()) {
      final result = await locator<PermissionService>().requestCameraPermission(
        context: context,
      );
      locator<CameraBloc>().add(
        UpdatePermissionStatus_CameraEvent(
          isPermissionGranted: result.isGranted,
        ),
      );
      await Future.delayed(OtherConstants.defaultAnimationDuration);
    }
  }

  void _onTakePictureHandler() {
    locator<CameraBloc>().add(
      TakePhoto_CameraEvent(
        maxSizeMB: widget.settings.maxSizeMB,
        maxHeightPx: widget.settings.maxLongestPx,
        maxWidthPx: widget.settings.maxShortestPx,
      ),
    );
  }

  void _onDeletePhotoHandler() {
    locator<CameraBloc>().add(ClearPhoto_CameraEvent());
  }

  void _onSendPhotoHandler() {
    AppRouter.configs.pop(locator<CameraBloc>().state.imageFile);
  }

  void _onFocusHandler(TapDownDetails details, BoxConstraints constraints) {
    locator<CameraBloc>().add(
      UpdateFocusPosition_CameraEvent(
        details: details,
        constraints: constraints,
        onResponse: CustomBlocResponse(
          onResult: (result) {
            _focusAreaKey.currentState?.startAnimation();
          },
        ),
      ),
    );
  }

  void _onHandleScaleUpdate(ScaleUpdateDetails details) {
    if (!context.read<CameraBloc>().state.isCameraReady) return;
    final cameraMinZoomLevel = context.read<CameraBloc>().state.minZoomLevel;
    final cameraMaxZoomLevel = context.read<CameraBloc>().state.maxZoomLevel;
    double zoom = _currentZoomLevel + (details.scale.clamp(0.975, 1.025) - 1.0);
    zoom = zoom.clamp(cameraMinZoomLevel, cameraMaxZoomLevel);
    setState(() {
      _currentZoomLevel = zoom;
    });

    context.read<CameraBloc>().state.controller!.setZoomLevel(zoom);
  }

  IconData _flashIcon(FlashMode mode) {
    return switch (mode) {
      FlashMode.off => Icons.flash_off,
      FlashMode.auto => Icons.flash_auto,
      FlashMode.always => Icons.flash_on,
      FlashMode.torch => Icons.flashlight_on,
    };
  }

  Future<XFile> _assetToFile(String asset) async {
    final data = await rootBundle.load(asset);
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/${asset.split('/').last}');
    await file.writeAsBytes(data.buffer.asUint8List(), flush: true);
    return XFile(file.path);
  }

  Future<void> _openGallery() async {
    await locator<InAppDialogsProvider>().showBottomSheetCustom(
      child: CameraGallerySheet(
        onPickAsset: (asset) async {
          final file = await _assetToFile(asset);
          locator<CameraBloc>().add(SetPhoto_CameraEvent(imageFile: file));
        },
        onPickFile: () async {
          final picked = await ImagePicker().pickImage(
            source: ImageSource.gallery,
          );
          if (picked == null) return;
          locator<CameraBloc>().add(SetPhoto_CameraEvent(imageFile: picked));
        },
      ),
    );
  }

  Widget _buildTopOverlay(CameraState state, Orientation orientation) {
    return CameraTopOverlay(
      orientation: orientation,
      flashIcon: _flashIcon(state.selectedFlashMode),
      flashActive: state.selectedFlashMode != FlashMode.off,
      onToggleFlash: () =>
          locator<CameraBloc>().add(ToggleFlashMode_CameraEvent()),
      showGridButton: true,
      isGridShowed: state.isGridShowed,
      onToggleGrid: () =>
          locator<CameraBloc>().add(ToggleGridMode_CameraEvent()),
      isOrientationLocked: state.isOrientationLocked,
      onToggleOrientation: () =>
          locator<CameraBloc>().add(ToggleOrientationMode_CameraEvent()),
      showOrientationButton:
          locator<DeviceService>().orientations(context).length > 1,
      title: 'demo.home.camera'.tr(),
      backLabel: 'demo.gallery.library'.tr(),
      onBack: () => AppNavigation.pop(),
    );
  }

  Widget _buildCameraPreviewPortrait(CameraController? controller) {
    if (controller == null) {
      return CameraLoadingView();
    }

    final cameraAspectRatio = controller.value.aspectRatio;
    final sizes = CameraSizeEntity.calculate(cameraAspectRatio, true, context);

    return Stack(
      fit: StackFit.expand,
      children: [
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isCameraSwitching != current.isCameraSwitching,
          builder: (_, state) {
            if (state.isCameraSwitching) {
              return Positioned.fill(
                child: Container(color: PaletteColors.cameraBG()),
              );
            }

            return Positioned(
              top: sizes.topOverlayHeight,
              left: 0.0,
              right: 0.0,
              bottom: sizes.bottomOverlayHeight,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  return ClipRect(
                    child: FittedBox(
                      fit: BoxFit.cover,
                      child: SizedBox(
                        height: sizes.cameraViewHeight,
                        width: sizes.cameraViewWidth,
                        child: GestureDetector(
                          onTapDown: (details) =>
                              _onFocusHandler(details, constraints),
                          onScaleUpdate: _onHandleScaleUpdate,
                          child: CameraPreview(controller),
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isGridShowed != current.isGridShowed,
          builder: (_, state) {
            if (!state.isGridShowed) return SizedBox();

            return Positioned.fill(
              top: sizes.topOverlayHeight,
              bottom: sizes.bottomOverlayHeight,
              child: CameraGridOverlay(),
            );
          },
        ),
        Positioned.fill(
          top: sizes.topOverlayHeight,
          bottom: sizes.bottomOverlayHeight,
          child: CameraCornersOverlay(
            length: MediaQuery.sizeOf(context).shortestSide * 0.15,
          ),
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) {
            return prev.currentFocusPositionY !=
                    current.currentFocusPositionY ||
                prev.currentFocusPositionX != current.currentFocusPositionX;
          },
          builder: (_, state) {
            return Positioned(
              top:
                  state.currentFocusPositionY +
                  CameraFocusArea.calculateSize * 0.5,
              left:
                  state.currentFocusPositionX -
                  CameraFocusArea.calculateSize * 0.5,
              child: CameraFocusArea(key: _focusAreaKey),
            );
          },
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isProcessing != current.isProcessing,
          builder: (_, state) {
            if (!state.isProcessing) return SizedBox();

            return Positioned.fill(
              top: sizes.topOverlayHeight,
              bottom: sizes.bottomOverlayHeight,
              child: Stack(
                children: [
                  Positioned.fill(child: CameraBlurOverlay()),
                  Center(child: CustomProgressIndicator()),
                ],
              ),
            );
          },
        ),
        Positioned(
          top: 0.0,
          left: 0.0,
          right: 0.0,
          height: sizes.topOverlayHeight,
          child: BlocBuilder<CameraBloc, CameraState>(
            buildWhen: (prev, current) {
              return prev.selectedFlashMode != current.selectedFlashMode ||
                  prev.isGridShowed != current.isGridShowed ||
                  prev.isOrientationLocked != current.isOrientationLocked;
            },
            builder: (_, state) =>
                _buildTopOverlay(state, Orientation.portrait),
          ),
        ),
        Positioned(
          bottom: 0.0,
          left: 0.0,
          right: 0.0,
          height: sizes.bottomOverlayHeight,
          child: CameraBottomOverlay(
            orientation: Orientation.portrait,
            offset: Offset.zero,
            onTakePicture: _onTakePictureHandler,
            onOpenGallery: _openGallery,
            galleryThumbAsset: ImageConstants.cameraDesk,
          ),
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) => prev.imageFile != current.imageFile,
          builder: (_, state) {
            if (state.imageFile == null) return SizedBox();

            return Positioned.fill(
              child: CameraPicturePreviewOverlay(
                image: state.imageFile!,
                orientation: Orientation.portrait,
                isLandscapeLeft: false,
                offset: Offset.zero,
                borderSize: sizes.picturePreviewOverlayHeight,
                aspectRatio: controller.value.aspectRatio,
                isOrientationLocked: state.isOrientationLocked,
                showOrientationButton:
                    locator<DeviceService>().orientations(context).length > 1,
                onCancel: _onDeletePhotoHandler,
                onSubmit: _onSendPhotoHandler,
                onToggleOrientation: () => locator<CameraBloc>().add(
                  ToggleOrientationMode_CameraEvent(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCameraPreviewLandscape(
    CameraController? controller,
    bool isLandscapeLeft,
  ) {
    if (controller == null) {
      return CameraLoadingView();
    }

    final cameraAspectRatio = controller.value.aspectRatio;
    final sizes = CameraSizeEntity.calculate(cameraAspectRatio, false, context);

    return Stack(
      fit: StackFit.expand,
      children: [
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isCameraSwitching != current.isCameraSwitching,
          builder: (_, state) {
            if (state.isCameraSwitching) {
              return Positioned.fill(
                child: Container(color: PaletteColors.cameraBG()),
              );
            }

            return Positioned(
              top: 0.0,
              bottom: 0.0,
              left: isLandscapeLeft
                  ? sizes.topOverlayHeight
                  : sizes.bottomOverlayHeight,
              child: LayoutBuilder(
                builder: (_, constraints) {
                  return FittedBox(
                    child: SizedBox(
                      height: sizes.cameraViewWidth,
                      width: sizes.cameraViewHeight,
                      child: GestureDetector(
                        onTapDown: (details) =>
                            _onFocusHandler(details, constraints),
                        onScaleUpdate: _onHandleScaleUpdate,
                        child: CameraPreview(controller),
                      ),
                    ),
                  );
                },
              ),
            );
          },
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isGridShowed != current.isGridShowed,
          builder: (_, state) {
            if (!state.isGridShowed) return SizedBox();

            return Positioned.fill(
              left: isLandscapeLeft
                  ? sizes.topOverlayHeight
                  : sizes.bottomOverlayHeight,
              right: isLandscapeLeft
                  ? sizes.bottomOverlayHeight
                  : sizes.topOverlayHeight,
              child: CameraGridOverlay(),
            );
          },
        ),
        Positioned.fill(
          left: isLandscapeLeft
              ? sizes.topOverlayHeight
              : sizes.bottomOverlayHeight,
          right: isLandscapeLeft
              ? sizes.bottomOverlayHeight
              : sizes.topOverlayHeight,
          child: CameraCornersOverlay(
            length: MediaQuery.sizeOf(context).shortestSide * 0.15,
          ),
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) {
            return prev.currentFocusPositionY !=
                    current.currentFocusPositionY ||
                prev.currentFocusPositionX != current.currentFocusPositionX;
          },
          builder: (_, state) {
            final topPosition =
                state.currentFocusPositionY -
                CameraFocusArea.calculateSize * 0.5;
            final leftPosition =
                state.currentFocusPositionX +
                CameraFocusArea.calculateSize * 0.5;
            final rightPosition =
                sizes.cameraViewHeight +
                sizes.topOverlayHeight -
                (state.currentFocusPositionX +
                    CameraFocusArea.calculateSize * 0.5);

            return Positioned(
              top: topPosition,
              left: isLandscapeLeft ? leftPosition : null,
              right: isLandscapeLeft ? null : rightPosition,
              child: CameraFocusArea(key: _focusAreaKey),
            );
          },
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) =>
              prev.isProcessing != current.isProcessing,
          builder: (_, state) {
            if (!state.isProcessing) return SizedBox();

            return Positioned.fill(
              left: isLandscapeLeft
                  ? sizes.topOverlayHeight
                  : sizes.bottomOverlayHeight,
              right: isLandscapeLeft
                  ? sizes.bottomOverlayHeight
                  : sizes.topOverlayHeight,
              child: Stack(
                children: [
                  Positioned.fill(child: CameraBlurOverlay()),
                  Center(child: CustomProgressIndicator()),
                ],
              ),
            );
          },
        ),
        Positioned(
          top: 0.0,
          bottom: 0.0,
          left: isLandscapeLeft ? 0.0 : null,
          right: isLandscapeLeft ? null : 0.0,
          width: sizes.topOverlayHeight,
          child: BlocBuilder<CameraBloc, CameraState>(
            buildWhen: (prev, current) {
              return prev.selectedFlashMode != current.selectedFlashMode ||
                  prev.isGridShowed != current.isGridShowed ||
                  prev.isOrientationLocked != current.isOrientationLocked;
            },
            builder: (_, state) =>
                _buildTopOverlay(state, Orientation.landscape),
          ),
        ),
        Positioned(
          top: 0.0,
          bottom: 0.0,
          left: isLandscapeLeft ? null : 0.0,
          right: isLandscapeLeft ? 0.0 : null,
          width: sizes.bottomOverlayHeight,
          child: CameraBottomOverlay(
            orientation: Orientation.landscape,
            offset: Offset.zero,
            onTakePicture: _onTakePictureHandler,
            onOpenGallery: _openGallery,
            galleryThumbAsset: ImageConstants.cameraDesk,
          ),
        ),
        BlocBuilder<CameraBloc, CameraState>(
          buildWhen: (prev, current) => prev.imageFile != current.imageFile,
          builder: (_, state) {
            if (state.imageFile == null) return SizedBox();

            return Positioned.fill(
              child: CameraPicturePreviewOverlay(
                image: state.imageFile!,
                orientation: Orientation.landscape,
                isLandscapeLeft: isLandscapeLeft,
                offset: Offset.zero,
                borderSize: sizes.picturePreviewOverlayHeight,
                aspectRatio: controller.value.aspectRatio,
                isOrientationLocked: state.isOrientationLocked,
                showOrientationButton:
                    locator<DeviceService>().orientations(context).length > 1,
                onCancel: _onDeletePhotoHandler,
                onSubmit: _onSendPhotoHandler,
                onToggleOrientation: () => locator<CameraBloc>().add(
                  ToggleOrientationMode_CameraEvent(),
                ),
              ),
            );
          },
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      options: ScaffoldWrapperOptions(
        safeArea: [SafeAreaType.all],
        withKeyboardResize: false,
        backgroundColor: PaletteColors.cameraBG(),
      ),
      child: BlocBuilder<CameraBloc, CameraState>(
        buildWhen: (prev, current) {
          return prev.controller != current.controller ||
              prev.isCameraReady != current.isCameraReady ||
              prev.isPermissionGranted != current.isPermissionGranted ||
              prev.isOrientationLocked != current.isOrientationLocked ||
              prev.isProcessing != current.isProcessing ||
              prev.isReady != current.isReady;
        },
        builder: (_, state) {
          if (!state.isReady) {
            return CameraLoadingView();
          }

          if (state.cameras.isEmpty) {
            return CameraNoCamerasErrorView(
              onRequestPermission: _handlePermissionStatus,
            );
          }

          if (!state.isCameraReady) {
            return CameraLoadingView();
          }

          if (!state.isPermissionGranted) {
            return CameraPermissionErrorView(
              onRequestPermission: _handlePermissionStatus,
            );
          }

          return AbsorbPointer(
            absorbing: state.isProcessing,
            child: ClipRRect(
              child: NativeDeviceOrientedWidget(
                key: ValueKey(state.isOrientationLocked),
                portrait: (_) => _buildCameraPreviewPortrait(state.controller),
                landscapeLeft: (_) =>
                    _buildCameraPreviewLandscape(state.controller, true),
                landscapeRight: (_) =>
                    _buildCameraPreviewLandscape(state.controller, false),
                fallback: (_) => _buildCameraPreviewPortrait(state.controller),
              ),
            ),
          );
        },
      ),
    );
  }
}
