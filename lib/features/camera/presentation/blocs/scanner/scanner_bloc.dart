part of '../../../camera.dart';

class ScannerBloc extends CustomBloc<ScannerBlocEvent, ScannerState> {
  int _scannerSession = 0;

  ScannerBloc() : super(ScannerState.initial()) {
    on<Init_ScannerEvent>(_onInit);
    on<InitScannerController_ScannerEvent>(_onInitScannerController);
    on<RestartScannerController_ScannerEvent>(_onRestartScannerController);
    on<HandleScannerLifecycle_ScannerEvent>(_onHandleScannerLifecycle);
    on<TakeScan_ScannerEvent>(_onTakeScan);
    on<ClearScans_ScannerEvent>(_onClearScans);
    on<ToggleOrientationMode_ScannerEvent>(_onToggleOrientationMode);
    on<ToggleTorch_ScannerEvent>(_onToggleTorch);
    on<UpdateFocusPosition_ScannerEvent>(_onUpdateFocusPosition);
    on<UpdatePermissionStatus_ScannerEvent>(_onUpdatePermissionStatus);
    on<Reset_ScannerEvent>(_onReset);
    on<HandleFailure_ScannerEvent>(_onHandleFailure);
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    super.onError(error, stackTrace);
    locator<InAppOverlayProvider>().hide();
    add(HandleFailure_ScannerEvent());
  }

  void _invalidateScannerSession() {
    _scannerSession++;
  }

  MobileScannerController _createScannerController(ScannerSettingsOptions settings) {
    return MobileScannerController(
      formats: settings.formats,
      detectionSpeed: DetectionSpeed.normal,
      detectionTimeoutMs: 50,
    );
  }

  Future<void> _disposeScannerController(MobileScannerController controller) async {
    try {
      if (controller.value.isRunning) {
        await controller.stop();
      }
      await controller.dispose();
    } on Exception catch (e, stackTrace) {
      LoggerService.logWarning(
        'ScannerBloc -> failed to dispose scanner controller',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _onInit(Init_ScannerEvent event, Emitter<ScannerState> emit) async {
    final photoCameraReleased = await releasePhotoCamera();
    await Future.delayed(OtherConstants.defaultAnimationDuration);

    final isPermissionGranted = await locator<PermissionService>().isCameraGranted();
    final supportedOrientations = locator<DeviceService>().orientations(event.context);

    emit(state.copyWith(
      settings: event.settings,
      orientations: supportedOrientations,
      isPermissionGranted: isPermissionGranted,
      isPhotoCameraReleased: photoCameraReleased,
      isReady: true,
    ));

    if (isPermissionGranted && photoCameraReleased) {
      add(InitScannerController_ScannerEvent());
    }
  }

  Future<void> _onInitScannerController(InitScannerController_ScannerEvent event, Emitter<ScannerState> emit) async {
    if (!state.isPermissionGranted || state.controller != null) {
      return;
    }

    final controller = _createScannerController(state.settings);
    emit(state.copyWithForced(controller: controller));
  }

  Future<void> _onRestartScannerController(RestartScannerController_ScannerEvent event, Emitter<ScannerState> emit) async {
    final photoCameraReleased = await releasePhotoCamera();

    final oldController = state.controller;
    if (oldController != null) {
      await _disposeScannerController(oldController);
    }

    if (isClosed) return;

    emit(state.copyWithForced(controller: null));
    emit(state.copyWith(isPhotoCameraReleased: photoCameraReleased));

    if (!state.isPermissionGranted || !photoCameraReleased) {
      return;
    }

    final controller = _createScannerController(state.settings);
    emit(state.copyWithForced(controller: controller));
  }

  Future<void> _onHandleScannerLifecycle(HandleScannerLifecycle_ScannerEvent event, Emitter<ScannerState> emit) async {
    final session = _scannerSession;
    final controller = state.controller;
    if (controller == null) return;

    switch (event.lifecycleState) {
      case AppLifecycleState.resumed:
        if (!controller.value.isRunning && session == _scannerSession) {
          try {
            await controller.start();
          } on Exception catch (e, stackTrace) {
            LoggerService.logWarning(
              'ScannerBloc -> failed to start scanner on lifecycle resume',
              exception: e,
              stackTrace: stackTrace,
            );
          }
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.paused:
        if (controller.value.isRunning && session == _scannerSession) {
          try {
            await controller.stop();
          } on Exception catch (e, stackTrace) {
            LoggerService.logWarning(
              'ScannerBloc -> failed to stop scanner on lifecycle pause',
              exception: e,
              stackTrace: stackTrace,
            );
          }
        }
      default:
        break;
    }
  }

  void _onTakeScan(TakeScan_ScannerEvent event, Emitter<ScannerState> emit) {
    if (event.type == ScannerType.one && state.scannedCodes.isNotEmpty) return;
    if (event.code.text.isEmpty || !_isAllowedBarcodeFormat(event.code, event.formats)) {
      return;
    }

    if (state.scannedCodes.any((code) => code.text == event.code.text)) {
      if (event.type == ScannerType.many) {
        event.onDuplicate?.call();
      }
      return;
    }

    LoggerService.logInfo(
      'ScannerBloc -> scanned: format=${event.code.format?.name ?? 'unknown'}, text=${event.code.text}',
    );

    emit(state.updateScans(scannedCodes: {...state.scannedCodes, event.code}));
    event.onResponse?.onResult?.call(null);
  }

  bool _isAllowedBarcodeFormat(ScannedCodeEntity code, List<BarcodeFormat> formats) {
    if (formats.isEmpty) return true;
    if (code.format == null || code.format == BarcodeFormat.unknown) return true;
    return formats.contains(code.format);
  }

  void _onClearScans(ClearScans_ScannerEvent event, Emitter<ScannerState> emit) {
    emit(state.updateScans(scannedCodes: {}));
  }

  Future<void> _onToggleOrientationMode(ToggleOrientationMode_ScannerEvent event, Emitter<ScannerState> emit) async {
    final isOrientationLocked = !state.isOrientationLocked;
    if (isOrientationLocked) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    } else {
      SystemChrome.setPreferredOrientations(state.orientations);
    }

    emit(state.copyWith(isOrientationLocked: isOrientationLocked));
  }

  Future<void> _onToggleTorch(ToggleTorch_ScannerEvent event, Emitter<ScannerState> emit) async {
    final controller = state.controller;
    if (controller == null) return;

    await controller.toggleTorch();
    emit(state.copyWith(
      isTorchOn: controller.value.torchState == TorchState.on,
    ));
  }

  Future<void> _onUpdateFocusPosition(UpdateFocusPosition_ScannerEvent event, Emitter<ScannerState> emit) async {
    final controller = state.controller;
    if (controller == null || !controller.value.isRunning) return;

    final offset = event.details.localPosition;
    final dx = offset.dx / event.constraints.maxWidth;
    final dy = offset.dy / event.constraints.maxHeight;

    await controller.setFocusPoint(Offset(dx, dy));
    emit(state.copyWith(
      currentFocusPositionX: offset.dx,
      currentFocusPositionY: offset.dy,
    ));

    event.onResponse?.onResult?.call(null);
  }

  Future<void> _onUpdatePermissionStatus(UpdatePermissionStatus_ScannerEvent event, Emitter<ScannerState> emit) async {
    final isPermissionGranted = event.isPermissionGranted ?? await locator<PermissionService>().isCameraGranted();
    emit(state.copyWith(isPermissionGranted: isPermissionGranted));

    if (isPermissionGranted && state.isPhotoCameraReleased && state.controller == null) {
      add(InitScannerController_ScannerEvent());
    }
  }

  Future<void> _onReset(Reset_ScannerEvent event, Emitter<ScannerState> emit) async {
    _invalidateScannerSession();

    final controller = state.controller;
    if (controller != null) {
      await _disposeScannerController(controller);
    }

    emit(ScannerState.initial());
  }

  void _onHandleFailure(HandleFailure_ScannerEvent event, Emitter<ScannerState> emit) {
    emit(state.copyWith(isProcessing: false));
  }

  /// Releases the photo [CameraController] so [mobile_scanner] can use the device camera.
  /// Ownership stays in [CameraBloc] — waits for state clear, init quiescence, and native dispose.
  /// Returns `false` when release is not confirmed (caller must not open the scanner).
  Future<bool> releasePhotoCamera({
    Duration settleDelay = const Duration(milliseconds: 500),
  }) async {
    final cameraBloc = locator<CameraBloc>();
    final released = await cameraBloc.ensureHardwareReleased();
    if (!released) {
      LoggerService.logWarning(
        'ScannerBloc -> releasePhotoCamera() did not confirm camera hardware release',
      );
    }

    await Future.delayed(settleDelay);
    return released;
  }
}
