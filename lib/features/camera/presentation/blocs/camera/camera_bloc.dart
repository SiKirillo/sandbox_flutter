part of '../../../camera.dart';

class CameraBloc extends CustomBloc<CameraBlocEvent, CameraState> {
  int _cameraSession = 0;

  CameraBloc() : super(CameraState.initial()) {
    on<Init_CameraEvent>(_onInit);
    on<InitCamera_CameraEvent>(_onInitCamera);
    on<SwitchCamera_CameraEvent>(_onSwitchCamera);
    on<ToggleFlashMode_CameraEvent>(_onToggleFlashMode);
    on<ToggleGridMode_CameraEvent>(_onToggleGridMode);
    on<ToggleOrientationMode_CameraEvent>(_onToggleOrientationMode);
    on<UpdateFocusPosition_CameraEvent>(_onUpdateFocusPosition);
    on<UpdatePermissionStatus_CameraEvent>(_onUpdatePermissionStatus);
    on<TakePhoto_CameraEvent>(_onTakePhoto);
    on<ClearPhoto_CameraEvent>(_onClearPhoto);
    on<Reset_CameraEvent>(_onReset);
    on<HandleFailure_CameraEvent>(_onHandleFailure);
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    super.onError(error, stackTrace);
    locator<InAppOverlayProvider>().hide();
    add(HandleFailure_CameraEvent());
  }

  Future<void> _onInit(Init_CameraEvent event, Emitter<CameraState> emit) async {
    final cameras = await availableCameras();
    await Future.delayed(OtherConstants.defaultAnimationDuration);
    final isPermissionGranted = await locator<PermissionService>().isCameraGranted();
    final supportedOrientations = locator<DeviceService>().orientations(event.context);

    emit(state.copyWith(
      cameras: cameras,
      orientations: supportedOrientations,
      isPermissionGranted: isPermissionGranted,
      isReady: true,
    ));

    add(InitCamera_CameraEvent());
  }

  Future<void> _onInitCamera(InitCamera_CameraEvent event, Emitter<CameraState> emit) async {
    if (state.cameras.isEmpty) {
      emit(state.copyWith(
        isCameraSwitching: false,
      ));
      return;
    }

    /// Temporal solution (camera plugin doesn't handle new iPhone 17+)
    // ResolutionPreset resolutionPreset = ResolutionPreset.max;
    // if (Platform.isIOS) {
    //   final iosData = await locator<DeviceService>().deviceData.iosInfo;
    //   if (iosData.modelName.contains('iPhone 17')) {
    //     resolutionPreset = ResolutionPreset.ultraHigh;
    //   }
    // }

    final controller = CameraController(
      state.cameras[state.selectedCameraIndex],
      ResolutionPreset.max,
      enableAudio: false,
      imageFormatGroup: ImageFormatGroup.jpeg,
    );

    await controller.initialize();
    final maxZoomLevel = await controller.getMaxZoomLevel();
    final minZoomLevel = await controller.getMinZoomLevel();

    await Future.wait([
      controller.setFocusMode(FocusMode.auto),
      controller.setFlashMode(state.selectedFlashMode),
      if (state.orientations.length < 2 || state.isOrientationLocked)
        controller.lockCaptureOrientation(DeviceOrientation.portraitUp),
    ]);

    emit(state.copyWithForced(controller: controller));
    emit(state.copyWith(
      maxZoomLevel: maxZoomLevel,
      minZoomLevel: minZoomLevel,
      isCameraSwitching: false,
    ));
  }

  Future<void> _onSwitchCamera(SwitchCamera_CameraEvent event, Emitter<CameraState> emit) async {
    state.controller!.pausePreview();
    emit(state.copyWith(
      isCameraSwitching: true,
    ));

    final nextCameraIndex = (state.selectedCameraIndex + 1) % state.cameras.length;
    emit(state.copyWith(selectedCameraIndex: nextCameraIndex));
    add(InitCamera_CameraEvent());
  }

  void _onToggleFlashMode(ToggleFlashMode_CameraEvent event, Emitter<CameraState> emit) {
    if (!state.isCameraReady) return;
    final nextMode = switch (state.selectedFlashMode) {
      FlashMode.off => FlashMode.always,
      _ => FlashMode.off,
    };

    state.controller?.setFlashMode(nextMode);
    emit(state.copyWith(selectedFlashMode: nextMode));
  }

  void _onToggleGridMode(ToggleGridMode_CameraEvent event, Emitter<CameraState> emit) {
    emit(state.copyWith(isGridShowed: !state.isGridShowed));
  }

  Future<void> _onToggleOrientationMode(ToggleOrientationMode_CameraEvent event, Emitter<CameraState> emit) async {
    final isOrientationLocked = !state.isOrientationLocked;
    if (isOrientationLocked) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      await state.controller?.lockCaptureOrientation(DeviceOrientation.portraitUp);
    } else {
      SystemChrome.setPreferredOrientations(state.orientations);
      await state.controller?.unlockCaptureOrientation();
    }

    emit(state.copyWith(isOrientationLocked: isOrientationLocked));
  }

  Future<void> _onUpdateFocusPosition(UpdateFocusPosition_CameraEvent event, Emitter<CameraState> emit) async {
    if (!state.isCameraReady) return;
    final offset = event.details.localPosition;

    /// Convert the tapped point to a normalized point (0.0 - 1.0)
    final dx = offset.dx / event.constraints.maxWidth;
    final dy = offset.dy / event.constraints.maxHeight;

    state.controller?.setFocusPoint(Offset(dx, dy));
    emit(state.copyWith(
      currentFocusPositionX: event.details.localPosition.dx,
      currentFocusPositionY: event.details.localPosition.dy,
    ));

    event.onResponse?.onResult?.call(null);
  }

  Future<void> _onUpdatePermissionStatus(UpdatePermissionStatus_CameraEvent event, Emitter<CameraState> emit) async {
    final isPermissionGranted = event.isPermissionGranted ?? await locator<PermissionService>().isCameraGranted();
    emit(state.copyWith(isPermissionGranted: isPermissionGranted));
  }

  void _invalidateCameraSession() {
    _cameraSession++;
  }

  Future<void> _safeResumePreview(CameraController? controller, int session) async {
    if (controller == null || session != _cameraSession) return;
    if (!controller.value.isInitialized) return;

    try {
      await controller.resumePreview();
    } on Exception catch (e, stackTrace) {
      LoggerService.logWarning(
        'CameraBloc -> failed to resume preview',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  Future<void> _onTakePhoto(TakePhoto_CameraEvent event, Emitter<CameraState> emit) async {
    if (!state.isCameraReady || state.isProcessing) return;
    emit(state.copyWith(isProcessing: true));

    try {
      PhotoTraceLogger.log('capture.start');
      final captureSw = Stopwatch()..start();
      final file = await state.controller!.takePicture();
      captureSw.stop();
      PhotoTraceLogger.log(
        'capture.done',
        bytes: await File(file.path).length(),
        elapsedMs: captureSw.elapsedMilliseconds,
      );
      state.controller?.pausePreview();
      emit(state.updatePhoto(imageFile: file));
    } on Exception catch (e) {
      PhotoTraceLogger.log('capture.error', details: e.toString());
      LoggerService.logError('Error while taking photo: $e');
    } finally {
      PhotoTraceLogger.log('capture.finalized');
      emit(state.copyWith(isProcessing: false));
    }
  }

  void _onClearPhoto(ClearPhoto_CameraEvent event, Emitter<CameraState> emit) {
    emit(state.updatePhoto(imageFile: null));

    final controller = state.controller;
    final session = _cameraSession;
    if (controller != null && controller.value.isInitialized) {
      unawaited(_safeResumePreview(controller, session));
    }
  }

  Future<void> _onReset(Reset_CameraEvent event, Emitter<CameraState> emit) async {
    _invalidateCameraSession();
    final controller = state.controller;
    if (controller != null) {
      try {
        if (controller.value.isInitialized) {
          await controller.pausePreview();
        }
        await controller.dispose();
      } on Exception catch (e, stackTrace) {
        LoggerService.logWarning(
          'CameraBloc -> failed to dispose camera on reset',
          exception: e,
          stackTrace: stackTrace,
        );
      }
    }

    emit(CameraState.initial());
  }

  void _onHandleFailure(HandleFailure_CameraEvent event, Emitter<CameraState> emit) {
    emit(state.copyWith(isProcessing: false));
  }
}
