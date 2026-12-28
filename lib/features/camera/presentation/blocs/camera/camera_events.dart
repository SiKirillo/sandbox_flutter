part of '../../../camera.dart';

abstract class CameraBlocEvent {}

class Init_CameraEvent extends CameraBlocEvent {
  final List<DeviceOrientation> orientations;

  Init_CameraEvent({required this.orientations});
}

class InitCamera_CameraEvent extends CameraBlocEvent {}

class SwitchCamera_CameraEvent extends CameraBlocEvent {}

class ToggleFlashMode_CameraEvent extends CameraBlocEvent {}

class ToggleGridMode_CameraEvent extends CameraBlocEvent {}

class ToggleOrientationMode_CameraEvent extends CameraBlocEvent {}

class UpdateFocusPosition_CameraEvent extends CameraBlocEvent {
  final TapDownDetails details;
  final BoxConstraints constraints;
  final CustomBlocResponse<Failure, void>? onResponse;

  UpdateFocusPosition_CameraEvent({
    required this.details,
    required this.constraints,
    this.onResponse,
  });
}

class UpdatePermissionStatus_CameraEvent extends CameraBlocEvent {
  final bool? isPermissionGranted;

  UpdatePermissionStatus_CameraEvent({this.isPermissionGranted});
}

class TakePhoto_CameraEvent extends CameraBlocEvent {
  final double maxSizeMB;
  final int maxHeightPx, maxWidthPx;

  TakePhoto_CameraEvent({
    required this.maxSizeMB,
    required this.maxHeightPx,
    required this.maxWidthPx,
  });
}

class ClearPhoto_CameraEvent extends CameraBlocEvent {}

class SetPhoto_CameraEvent extends CameraBlocEvent {
  final XFile imageFile;

  SetPhoto_CameraEvent({required this.imageFile});
}

class Reset_CameraEvent extends CameraBlocEvent {}

class HandleFailure_CameraEvent extends CameraBlocEvent {}
