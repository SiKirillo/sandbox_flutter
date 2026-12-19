part of '../../../camera.dart';

class CameraBloc extends CustomBloc<CameraBlocEvent, CameraState> {
  int _cameraSession = 0;
  Future<void>? _disposeInFlight;
  Completer<void>? _initInFlight;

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
    on<SetPhoto_CameraEvent>(_onSetPhoto);
    on<ClearPhoto_CameraEvent>(_onClearPhoto);
    on<Reset_CameraEvent>(_onReset);
    on<HandleFailure_CameraEvent>(_onHandleFailure);
  }

  int get cameraSession => _cameraSession;
  bool get _isHardwareIdle =>
      state.controller == null &&
      _disposeInFlight == null &&
      _initInFlight == null;

  /// Ensures photo camera hardware is released (session invalidated, state cleared,
  /// native dispose finished — including abort-path disposes from a cancelled init).
  /// Returns `false` if the wait timed out or a controller reappeared after release.
  Future<bool> ensureHardwareReleased({
    Duration timeout = const Duration(seconds: 3),
  }) async {
    if (_isHardwareIdle) {
      // Abort any untracked _onInit still sitting between awaits.
      _invalidateCameraSession();
      return true;
    }

    final deadline = DateTime.now().add(timeout);
    Duration remaining() {
      final left = deadline.difference(DateTime.now());
      return left.isNegative ? Duration.zero : left;
    }

    try {
      if (state.controller != null) {
        // Subscribe before add so we cannot miss the null emit from Reset.
        final cleared = stream.firstWhere((s) => s.controller == null);
        add(Reset_CameraEvent());
        await cleared.timeout(remaining());
      } else {
        // Controller already null (e.g. CameraScreen.dispose Reset in flight).
        // Do not add another Reset — CustomBloc would drop it and stream.firstWhere
        // would hang waiting for an emit that never comes. Just bump session so any
        // mid-flight InitCamera aborts; then wait on tracked futures below.
        _invalidateCameraSession();
      }

      // Wait until the cancelled InitCamera handler finishes (including abort dispose).
      final initInFlight = _initInFlight;
      if (initInFlight != null) {
        await initInFlight.future.timeout(remaining());
      }

      // Drain dispose chain: Reset dispose and any late abort dispose.
      while (true) {
        final inFlight = _disposeInFlight;
        if (inFlight == null) {
          break;
        }

        await inFlight.timeout(remaining());
        await Future<void>.delayed(Duration.zero);
      }

      return _isHardwareIdle;
    } on TimeoutException {
      LoggerService.logWarning(
        'CameraBloc -> ensureHardwareReleased() timed out '
        '(controller=${state.controller != null}, '
        'disposeInFlight=${_disposeInFlight != null}, '
        'initInFlight=${_initInFlight != null})',
      );

      return false;
    }
  }

  @override
  void onError(Object error, StackTrace stackTrace) {
    super.onError(error, stackTrace);
    locator<InAppOverlayProvider>().hide();
    add(HandleFailure_CameraEvent());
  }

  Future<void> _onInit(
    Init_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    final session = _cameraSession;
    final cameras = await availableCameras();
    await Future.delayed(OtherConstants.defaultAnimationDuration);
    if (!_isSessionActive(session)) {
      return;
    }

    final isPermissionGranted = await locator<PermissionService>()
        .isCameraGranted();
    if (!_isSessionActive(session)) {
      return;
    }

    final supportedOrientations = locator<DeviceService>().orientations(
      event.context,
    );

    emit(
      state.copyWith(
        cameras: cameras,
        orientations: supportedOrientations,
        isPermissionGranted: isPermissionGranted,
        isReady: true,
      ),
    );

    if (!_isSessionActive(session)) {
      return;
    }

    add(InitCamera_CameraEvent());
  }

  Future<void> _disposeController(CameraController? controller) async {
    if (controller == null) return;
    try {
      if (controller.value.isInitialized) {
        await controller.pausePreview();
      }
      await controller.dispose();
    } on Exception catch (e, stackTrace) {
      LoggerService.logWarning(
        'CameraBloc -> failed to dispose camera controller',
        exception: e,
        stackTrace: stackTrace,
      );
    }
  }

  /// Tracks native dispose so [ensureHardwareReleased] can wait for completion.
  Future<void> _disposeControllerTracked(CameraController? controller) async {
    if (controller == null) return;
    final future = _disposeController(controller);
    _disposeInFlight = future;
    try {
      await future;
    } finally {
      if (identical(_disposeInFlight, future)) {
        _disposeInFlight = null;
      }
    }
  }

  bool _isSessionActive(int session) => !isClosed && session == _cameraSession;

  Future<void> _onInitCamera(
    InitCamera_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    if (state.cameras.isEmpty) {
      emit(state.copyWith(isCameraSwitching: false));
      return;
    }

    final initDone = Completer<void>();
    _initInFlight = initDone;
    final session = _cameraSession;

    try {
      final previous = state.controller;
      if (previous != null) {
        emit(state.copyWithForced(controller: null));
        await _disposeControllerTracked(previous);
      }

      if (!_isSessionActive(session)) {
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

      try {
        await controller.initialize();
        if (!_isSessionActive(session)) {
          await _disposeControllerTracked(controller);
          return;
        }

        final maxZoomLevel = await controller.getMaxZoomLevel();
        final minZoomLevel = await controller.getMinZoomLevel();

        await Future.wait([
          controller.setFocusMode(FocusMode.auto),
          controller.setFlashMode(state.selectedFlashMode),
          if (state.orientations.length < 2 || state.isOrientationLocked)
            controller.lockCaptureOrientation(DeviceOrientation.portraitUp),
        ]);

        if (!_isSessionActive(session)) {
          await _disposeControllerTracked(controller);
          return;
        }

        emit(state.copyWithForced(controller: controller));
        // Reset may have invalidated the session at an await boundary before this emit;
        // drop the controller immediately if we lost ownership.
        if (!_isSessionActive(session)) {
          emit(state.copyWithForced(controller: null));
          await _disposeControllerTracked(controller);
          return;
        }

        emit(
          state.copyWith(
            maxZoomLevel: maxZoomLevel,
            minZoomLevel: minZoomLevel,
            isCameraSwitching: false,
          ),
        );
      } on Exception catch (e, stackTrace) {
        await _disposeControllerTracked(controller);
        LoggerService.logWarning(
          'CameraBloc -> failed to init camera',
          exception: e,
          stackTrace: stackTrace,
        );

        if (_isSessionActive(session)) {
          emit(state.copyWith(isCameraSwitching: false));
        }
      }
    } finally {
      if (!initDone.isCompleted) {
        initDone.complete();
      }
      if (identical(_initInFlight, initDone)) {
        _initInFlight = null;
      }
    }
  }

  Future<void> _onSwitchCamera(
    SwitchCamera_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    final current = state.controller;
    if (current != null && current.value.isInitialized) {
      try {
        await current.pausePreview();
      } on Exception catch (e, stackTrace) {
        LoggerService.logWarning(
          'CameraBloc -> failed to pause preview on switch',
          exception: e,
          stackTrace: stackTrace,
        );
      }
    }

    emit(state.copyWith(isCameraSwitching: true));

    final nextCameraIndex =
        (state.selectedCameraIndex + 1) % state.cameras.length;
    emit(state.copyWith(selectedCameraIndex: nextCameraIndex));
    add(InitCamera_CameraEvent());
  }

  void _onToggleFlashMode(
    ToggleFlashMode_CameraEvent event,
    Emitter<CameraState> emit,
  ) {
    if (!state.isCameraReady) return;
    final nextMode = switch (state.selectedFlashMode) {
      FlashMode.off => FlashMode.always,
      _ => FlashMode.off,
    };

    state.controller?.setFlashMode(nextMode);
    emit(state.copyWith(selectedFlashMode: nextMode));
  }

  void _onToggleGridMode(
    ToggleGridMode_CameraEvent event,
    Emitter<CameraState> emit,
  ) {
    emit(state.copyWith(isGridShowed: !state.isGridShowed));
  }

  Future<void> _onToggleOrientationMode(
    ToggleOrientationMode_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    final isOrientationLocked = !state.isOrientationLocked;
    if (isOrientationLocked) {
      SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
      await state.controller?.lockCaptureOrientation(
        DeviceOrientation.portraitUp,
      );
    } else {
      SystemChrome.setPreferredOrientations(state.orientations);
      await state.controller?.unlockCaptureOrientation();
    }

    emit(state.copyWith(isOrientationLocked: isOrientationLocked));
  }

  Future<void> _onUpdateFocusPosition(
    UpdateFocusPosition_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    if (!state.isCameraReady) return;
    final offset = event.details.localPosition;

    /// Convert the tapped point to a normalized point (0.0 - 1.0)
    final dx = offset.dx / event.constraints.maxWidth;
    final dy = offset.dy / event.constraints.maxHeight;

    state.controller?.setFocusPoint(Offset(dx, dy));
    emit(
      state.copyWith(
        currentFocusPositionX: event.details.localPosition.dx,
        currentFocusPositionY: event.details.localPosition.dy,
      ),
    );

    event.onResponse?.onResult?.call(null);
  }

  Future<void> _onUpdatePermissionStatus(
    UpdatePermissionStatus_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    final isPermissionGranted =
        event.isPermissionGranted ??
        await locator<PermissionService>().isCameraGranted();
    emit(state.copyWith(isPermissionGranted: isPermissionGranted));
  }

  void _invalidateCameraSession() {
    _cameraSession++;
  }

  Future<void> _safeResumePreview(
    CameraController? controller,
    int session,
  ) async {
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

  Future<void> _onTakePhoto(
    TakePhoto_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    if (!state.isCameraReady || state.isProcessing) return;
    final session = _cameraSession;
    emit(state.copyWith(isProcessing: true));

    try {
      final rawFile = await state.controller!.takePicture();
      if (isClosed || session != _cameraSession) return;

      // Event fields map from settings: maxHeightPx=maxLongestPx, maxWidthPx=maxShortestPx.
      final file = await locator<CameraRepository>().compressXFileToMaxSize(
        rawFile,
        event.maxSizeMB,
        event.maxHeightPx,
        event.maxWidthPx,
      );

      if (isClosed || session != _cameraSession) return;
      state.controller?.pausePreview();
      emit(state.updatePhoto(imageFile: file));
    } on Exception catch (e) {
      LoggerService.logError('Error while taking photo: $e');
    } finally {
      if (!isClosed && session == _cameraSession) {
        emit(state.copyWith(isProcessing: false));
      }
    }
  }

  void _onSetPhoto(SetPhoto_CameraEvent event, Emitter<CameraState> emit) {
    emit(state.updatePhoto(imageFile: event.imageFile));
  }

  void _onClearPhoto(ClearPhoto_CameraEvent event, Emitter<CameraState> emit) {
    emit(state.updatePhoto(imageFile: null));

    final controller = state.controller;
    final session = _cameraSession;
    if (controller != null && controller.value.isInitialized) {
      unawaited(_safeResumePreview(controller, session));
    }
  }

  Future<void> _onReset(
    Reset_CameraEvent event,
    Emitter<CameraState> emit,
  ) async {
    _invalidateCameraSession();
    final controller = state.controller;
    emit(CameraState.initial());
    await _disposeControllerTracked(controller);
  }

  void _onHandleFailure(
    HandleFailure_CameraEvent event,
    Emitter<CameraState> emit,
  ) {
    emit(state.copyWith(isProcessing: false));
  }
}
