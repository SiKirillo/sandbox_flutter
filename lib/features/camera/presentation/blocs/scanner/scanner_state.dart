part of '../../../camera.dart';

class ScannerState extends CustomBlocState {
  final MobileScannerController? controller;
  final ScannerSettingsOptions settings;
  final List<DeviceOrientation> orientations;
  final bool isOrientationLocked;
  final bool isPermissionGranted;
  final bool isPhotoCameraReleased;
  final bool isTorchOn;
  final double currentFocusPositionX;
  final double currentFocusPositionY;
  final Set<ScannedCodeEntity> scannedCodes;

  const ScannerState({
    required this.controller,
    required this.settings,
    required this.orientations,
    required this.isOrientationLocked,
    required this.isPermissionGranted,
    required this.isPhotoCameraReleased,
    required this.isTorchOn,
    required this.currentFocusPositionX,
    required this.currentFocusPositionY,
    required this.scannedCodes,
    super.isProcessing = false,
    super.isReady = false,
  });

  bool get isScannerReady => controller != null;

  factory ScannerState.initial() {
    return const ScannerState(
      controller: null,
      settings: ScannerSettingsOptions(),
      orientations: [],
      isOrientationLocked: false,
      isPermissionGranted: false,
      isPhotoCameraReleased: false,
      isTorchOn: false,
      currentFocusPositionX: 0.0,
      currentFocusPositionY: 0.0,
      scannedCodes: {},
    );
  }

  @override
  ScannerState copyWith({
    ScannerSettingsOptions? settings,
    List<DeviceOrientation>? orientations,
    bool? isOrientationLocked,
    bool? isPermissionGranted,
    bool? isPhotoCameraReleased,
    bool? isTorchOn,
    double? currentFocusPositionX,
    double? currentFocusPositionY,
    Set<ScannedCodeEntity>? scannedCodes,
    bool? isProcessing,
    bool? isReady,
  }) {
    return ScannerState(
      controller: controller,
      settings: settings ?? this.settings,
      orientations: orientations ?? this.orientations,
      isOrientationLocked: isOrientationLocked ?? this.isOrientationLocked,
      isPermissionGranted: isPermissionGranted ?? this.isPermissionGranted,
      isPhotoCameraReleased: isPhotoCameraReleased ?? this.isPhotoCameraReleased,
      isTorchOn: isTorchOn ?? this.isTorchOn,
      currentFocusPositionX: currentFocusPositionX ?? this.currentFocusPositionX,
      currentFocusPositionY: currentFocusPositionY ?? this.currentFocusPositionY,
      scannedCodes: scannedCodes ?? this.scannedCodes,
      isProcessing: isProcessing ?? this.isProcessing,
      isReady: isReady ?? this.isReady,
    );
  }

  @override
  ScannerState copyWithForced({MobileScannerController? controller}) {
    return ScannerState(
      controller: controller,
      settings: settings,
      orientations: orientations,
      isOrientationLocked: isOrientationLocked,
      isPermissionGranted: isPermissionGranted,
      isPhotoCameraReleased: isPhotoCameraReleased,
      isTorchOn: isTorchOn,
      currentFocusPositionX: currentFocusPositionX,
      currentFocusPositionY: currentFocusPositionY,
      scannedCodes: scannedCodes,
      isProcessing: isProcessing,
      isReady: isReady,
    );
  }

  ScannerState updateScans({Set<ScannedCodeEntity>? scannedCodes}) {
    return ScannerState(
      controller: controller,
      settings: settings,
      orientations: orientations,
      isOrientationLocked: isOrientationLocked,
      isPermissionGranted: isPermissionGranted,
      isPhotoCameraReleased: isPhotoCameraReleased,
      isTorchOn: isTorchOn,
      currentFocusPositionX: currentFocusPositionX,
      currentFocusPositionY: currentFocusPositionY,
      scannedCodes: scannedCodes ?? {},
      isProcessing: isProcessing,
      isReady: isReady,
    );
  }
}
