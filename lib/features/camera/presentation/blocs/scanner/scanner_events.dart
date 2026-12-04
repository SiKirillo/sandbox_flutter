part of '../../../camera.dart';

abstract class ScannerBlocEvent {}

class Init_ScannerEvent extends ScannerBlocEvent {
  final BuildContext context;
  final ScannerSettingsOptions settings;

  Init_ScannerEvent({
    required this.context,
    required this.settings,
  });
}

class InitScannerController_ScannerEvent extends ScannerBlocEvent {}

class RestartScannerController_ScannerEvent extends ScannerBlocEvent {}

class HandleScannerLifecycle_ScannerEvent extends ScannerBlocEvent {
  final AppLifecycleState lifecycleState;

  HandleScannerLifecycle_ScannerEvent({
    required this.lifecycleState,
  });
}

class TakeScan_ScannerEvent extends ScannerBlocEvent {
  final ScannedCodeEntity code;
  final ScannerType type;
  final List<BarcodeFormat> formats;
  final CustomBlocResponse<Failure, void>? onResponse;
  final VoidCallback? onDuplicate;

  TakeScan_ScannerEvent({
    required this.code,
    required this.type,
    required this.formats,
    this.onResponse,
    this.onDuplicate,
  });
}

class ClearScans_ScannerEvent extends ScannerBlocEvent {}

class ToggleOrientationMode_ScannerEvent extends ScannerBlocEvent {}

class ToggleTorch_ScannerEvent extends ScannerBlocEvent {}

class UpdateFocusPosition_ScannerEvent extends ScannerBlocEvent {
  final TapDownDetails details;
  final BoxConstraints constraints;
  final CustomBlocResponse<Failure, void>? onResponse;

  UpdateFocusPosition_ScannerEvent({
    required this.details,
    required this.constraints,
    this.onResponse,
  });
}

class UpdatePermissionStatus_ScannerEvent extends ScannerBlocEvent {
  final bool? isPermissionGranted;

  UpdatePermissionStatus_ScannerEvent({
    this.isPermissionGranted,
  });
}

class Reset_ScannerEvent extends ScannerBlocEvent {}

class HandleFailure_ScannerEvent extends ScannerBlocEvent {}
