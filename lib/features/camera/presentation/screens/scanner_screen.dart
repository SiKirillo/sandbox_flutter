part of '../../camera.dart';

typedef ScannerCallbackEntity = Set<ScannedCodeEntity>;

class ScannerScreen extends StatefulWidget {
  static const routePath = '/scanner';

  final ScannerSettingsOptions settings;

  const ScannerScreen({
    super.key,
    this.settings = const ScannerSettingsOptions(),
  });

  @override
  State<ScannerScreen> createState() => _ScannerScreenState();
}

class _ScannerScreenState extends State<ScannerScreen>
    with WidgetsBindingObserver {
  static const _scanWindowSize = 280.0;

  final _scannerAreaKey = GlobalKey<CameraScannerAreaState>();
  final _focusAreaKey = GlobalKey<CameraFocusAreaState>();

  bool _isScanCooldown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    locator<ScannerBloc>().add(
      Init_ScannerEvent(context: context, settings: widget.settings),
    );
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted || ModalRoute.of(context)?.isCurrent != true) return;
    locator<ScannerBloc>().add(
      HandleScannerLifecycle_ScannerEvent(lifecycleState: state),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    locator<ScannerBloc>().add(Reset_ScannerEvent());
    super.dispose();
  }

  Future<void> _handlePermissionStatus() async {
    if (!await locator<PermissionService>().isCameraGranted()) {
      final result = await locator<PermissionService>().requestCameraPermission(
        context: context,
      );
      locator<ScannerBloc>().add(
        UpdatePermissionStatus_ScannerEvent(
          isPermissionGranted: result.isGranted,
        ),
      );
      await Future.delayed(OtherConstants.defaultAnimationDuration);
    }
  }

  void _onFocusHandler(TapDownDetails details, BoxConstraints constraints) {
    locator<ScannerBloc>().add(
      UpdateFocusPosition_ScannerEvent(
        details: details,
        constraints: constraints,
        onResponse: CustomBlocResponse(
          onResult: (_) {
            _focusAreaKey.currentState?.startAnimation();
          },
        ),
      ),
    );
  }

  void _toggleTorchHandler() {
    locator<ScannerBloc>().add(ToggleTorch_ScannerEvent());
  }

  void _startScanCooldown() {
    _isScanCooldown = true;
    unawaited(
      Future.delayed(Duration(seconds: 2), () {
        if (mounted) {
          setState(() {
            _isScanCooldown = false;
          });
        } else {
          _isScanCooldown = false;
        }
      }),
    );
  }

  void _showScanSuccessNotification(ScannedCodeEntity code) {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.success(
        message: 'camera.scanner.code_added'.tr(
          namedArgs: {'barcode': code.text},
        ),
        isImportant: true,
      ),
    );
  }

  void _showDuplicateCodeNotification() {
    locator<InAppNotificationProvider>().addNotification(
      InAppNotificationData.warning(
        message: 'camera.scanner.code_already_added'.tr(),
        isImportant: true,
      ),
    );
    _startScanCooldown();
  }

  void _onScanSuccess(ScannedCodeEntity code) {
    _scannerAreaKey.currentState?.startAnimation();

    if (widget.settings.type == ScannerType.one) {
      AppRouter.configs.pop({code});
      return;
    }

    _showScanSuccessNotification(code);
    widget.settings.onScanned?.call({code});
    _startScanCooldown();
  }

  void _onDetectHandler(BarcodeCapture capture) {
    if (_isScanCooldown) return;

    for (final barcode in capture.barcodes) {
      final value = barcode.rawValue;
      if (value == null || value.isEmpty) continue;

      final code = ScannedCodeEntity(text: value, format: barcode.format);

      locator<ScannerBloc>().add(
        TakeScan_ScannerEvent(
          code: code,
          type: widget.settings.type,
          formats: widget.settings.formats,
          onDuplicate: widget.settings.type == ScannerType.many
              ? _showDuplicateCodeNotification
              : null,
          onResponse: CustomBlocResponse(onResult: (_) => _onScanSuccess(code)),
        ),
      );

      if (widget.settings.type == ScannerType.one) break;
    }
  }

  void _onSendCodesHandler() {
    AppRouter.configs.pop(locator<ScannerBloc>().state.scannedCodes);
  }

  Widget _buildTopOverlay(ScannerState state, Orientation orientation) {
    return CameraTopOverlay(
      orientation: orientation,
      flashActive: state.isTorchOn,
      onToggleFlash: _toggleTorchHandler,
      isOrientationLocked: state.isOrientationLocked,
      onToggleOrientation: () =>
          locator<ScannerBloc>().add(ToggleOrientationMode_ScannerEvent()),
      showOrientationButton:
          locator<DeviceService>().orientations(context).length > 1,
      title: 'demo.home.scanner'.tr(),
      backLabel: 'demo.gallery.library'.tr(),
      onBack: () => AppNavigation.pop(),
    );
  }

  Widget _buildScannerViewport(BoxConstraints constraints, ScannerState state) {
    final controller = state.controller;
    if (controller == null) {
      return Center(child: CustomProgressIndicator());
    }

    final scanSize = math.min(
      _scanWindowSize,
      math.min(constraints.maxWidth, constraints.maxHeight) * 0.62,
    );
    final scanWindow = Rect.fromCenter(
      center: Offset(constraints.maxWidth * 0.5, constraints.maxHeight * 0.5),
      width: scanSize,
      height: scanSize,
    );

    return Stack(
      fit: StackFit.expand,
      children: [
        GestureDetector(
          onTapDown: (details) => _onFocusHandler(details, constraints),
          child: MobileScanner(
            controller: controller,
            onDetect: _onDetectHandler,
            scanWindow: scanWindow,
            fit: BoxFit.cover,
            placeholderBuilder: (_) => Center(child: CustomProgressIndicator()),
            errorBuilder: (context, error) {
              LoggerService.logWarning(
                'ScannerScreen -> camera error: ${error.errorCode.message}',
              );

              return Center(
                child: CustomButton.icon(
                  content: SvgPicture.asset(
                    ImageConstants.refresh,
                    width: 40.0,
                    height: 40.0,
                    colorFilter: ColorFilter.mode(
                      PaletteColors.cameraButtonWhite(),
                      BlendMode.srcIn,
                    ),
                  ),
                  onTap: () => locator<ScannerBloc>().add(
                    RestartScannerController_ScannerEvent(),
                  ),
                  options: CustomButtonOptions(
                    size: 56.0,
                    padding: EdgeInsets.zero,
                    splashColor: PaletteColors.cameraButtonWhite().withValues(
                      alpha: 0.2,
                    ),
                  ),
                ),
              );
            },
          ),
        ),
        Positioned(
          top:
              state.currentFocusPositionY - CameraFocusArea.calculateSize * 0.5,
          left:
              state.currentFocusPositionX - CameraFocusArea.calculateSize * 0.5,
          child: IgnorePointer(child: CameraFocusArea(key: _focusAreaKey)),
        ),
      ],
    );
  }

  Widget _buildScannerPreview(ScannerState state) {
    final orientation = MediaQuery.orientationOf(context);
    final isPortrait = orientation == Orientation.portrait;
    final sizes = CameraSizeEntity.calculate(4 / 3, isPortrait, context);

    late final Widget topOverlay;
    late final Widget bottomOverlay;
    late final Widget scannerViewport;

    if (isPortrait) {
      scannerViewport = Positioned(
        top: sizes.topOverlayHeight,
        left: 0.0,
        right: 0.0,
        bottom: sizes.bottomOverlayHeight,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20.0, 22.0, 20.0, 12.0),
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 330.0),
                    child: AspectRatio(
                      aspectRatio: 591 / 788,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border.all(color: PaletteColors.cameraLine()),
                          borderRadius: BorderRadius.circular(24.0),
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24.0),
                          child: LayoutBuilder(
                            builder: (_, constraints) {
                              final scanSize = constraints.maxWidth * 0.62;
                              return Stack(
                                fit: StackFit.expand,
                                children: [
                                  _buildScannerViewport(constraints, state),
                                  IgnorePointer(
                                    child: Center(
                                      child: CameraScannerArea(
                                        key: _scannerAreaKey,
                                        size: scanSize,
                                      ),
                                    ),
                                  ),
                                ],
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              SizedBox(height: 14.0),
              ConstrainedBox(
                constraints: BoxConstraints(
                  maxWidth:
                      '0'
                          .calculateSize(
                            style: TextTypography.regular12().copyWith(
                              height: 1.4,
                            ),
                          )
                          .width *
                      27,
                ),
                child: CustomText(
                  text: 'camera.scanner.note'.tr(),
                  style: TextTypography.regular12().copyWith(
                    height: 1.4,
                    color: PaletteColors.cameraMuted(),
                  ),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                ),
              ),
            ],
          ),
        ),
      );

      topOverlay = Positioned(
        top: 0.0,
        left: 0.0,
        right: 0.0,
        height: sizes.topOverlayHeight,
        child: _buildTopOverlay(state, Orientation.portrait),
      );

      bottomOverlay = Positioned(
        bottom: 0.0,
        left: 0.0,
        right: 0.0,
        height: sizes.bottomOverlayHeight,
        child: BlocBuilder<ScannerBloc, ScannerState>(
          buildWhen: (prev, current) =>
              prev.scannedCodes != current.scannedCodes,
          builder: (_, state) {
            return CameraBottomOverlay(
              orientation: Orientation.portrait,
              offset: Offset.zero,
              showSendButton:
                  widget.settings.type == ScannerType.many &&
                  state.scannedCodes.isNotEmpty,
              confirmButtonBorderSize: sizes.picturePreviewOverlayHeight,
              onSendCodes: _onSendCodesHandler,
              hint: state.scannedCodes.isEmpty
                  ? 'camera.scanner.empty'.tr()
                  : state.scannedCodes.last.text,
            );
          },
        ),
      );
    } else {
      scannerViewport = Positioned(
        top: 0.0,
        bottom: 0.0,
        left: sizes.topOverlayHeight,
        right: sizes.bottomOverlayHeight,
        child: LayoutBuilder(
          builder: (_, constraints) =>
              _buildScannerViewport(constraints, state),
        ),
      );

      topOverlay = Positioned(
        top: 0.0,
        bottom: 0.0,
        left: 0.0,
        width: sizes.topOverlayHeight,
        child: _buildTopOverlay(state, Orientation.landscape),
      );

      bottomOverlay = Positioned(
        top: 0.0,
        bottom: 0.0,
        right: 0.0,
        width: sizes.bottomOverlayHeight,
        child: BlocBuilder<ScannerBloc, ScannerState>(
          buildWhen: (prev, current) =>
              prev.scannedCodes != current.scannedCodes,
          builder: (_, state) {
            return CameraBottomOverlay(
              orientation: Orientation.landscape,
              offset: Offset.zero,
              showSendButton:
                  widget.settings.type == ScannerType.many &&
                  state.scannedCodes.isNotEmpty,
              confirmButtonBorderSize: sizes.picturePreviewOverlayHeight,
              onSendCodes: _onSendCodesHandler,
              hint: state.scannedCodes.isEmpty
                  ? 'camera.scanner.empty'.tr()
                  : state.scannedCodes.last.text,
            );
          },
        ),
      );
    }

    return Stack(
      fit: StackFit.expand,
      children: [
        scannerViewport,
        if (!isPortrait)
          Positioned.fill(
            top: 0.0,
            bottom: 0.0,
            left: sizes.topOverlayHeight,
            right: sizes.bottomOverlayHeight,
            child: IgnorePointer(
              child: Center(child: CameraScannerArea(key: _scannerAreaKey)),
            ),
          ),
        topOverlay,
        bottomOverlay,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return ScaffoldWrapper(
      options: ScaffoldWrapperOptions(
        safeArea: [SafeAreaType.all],
        withKeyboardResize: false,
        backgroundColor: PaletteColors.cameraPreviewBG(),
      ),
      child: BlocBuilder<ScannerBloc, ScannerState>(
        buildWhen: (prev, current) {
          return prev.controller != current.controller ||
              prev.isPermissionGranted != current.isPermissionGranted ||
              prev.isPhotoCameraReleased != current.isPhotoCameraReleased ||
              prev.isOrientationLocked != current.isOrientationLocked ||
              prev.isTorchOn != current.isTorchOn ||
              prev.currentFocusPositionX != current.currentFocusPositionX ||
              prev.currentFocusPositionY != current.currentFocusPositionY ||
              prev.scannedCodes != current.scannedCodes ||
              prev.isReady != current.isReady;
        },
        builder: (_, state) {
          if (!state.isReady || !state.isPhotoCameraReleased) {
            return CameraLoadingView();
          }

          if (!state.isPermissionGranted) {
            return CameraPermissionErrorView(
              onRequestPermission: _handlePermissionStatus,
            );
          }

          if (!state.isScannerReady) {
            return CameraLoadingView();
          }

          return ClipRRect(child: _buildScannerPreview(state));
        },
      ),
    );
  }
}
