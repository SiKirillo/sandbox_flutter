part of '../common.dart';

/// Permission outcome, including two states the plugin does not report.
///
/// [serviceDisabled] means the system location service is off.
/// [cancelled] means the user dismissed the in-app sheet. [limited] is still
/// a grant for [AppPermissionResult.isGranted].
enum AppPermissionStatus {
  granted,
  limited,
  denied,
  permanentlyDenied,
  serviceDisabled,
  cancelled,
}

/// The status a screen should branch on.
///
/// [isGranted] is true for both granted and limited. A plain denial is not
/// [isPermanentlyDenied]; that getter is only the permanent case, which is
/// when the sheet offers the system settings.
final class AppPermissionResult {
  final AppPermissionStatus status;

  const AppPermissionResult(this.status);

  bool get isGranted => status == AppPermissionStatus.granted || status == AppPermissionStatus.limited;
  bool get isPermanentlyDenied => status == AppPermissionStatus.permanentlyDenied;
  bool get isCancelled => status == AppPermissionStatus.cancelled;
  bool get isServiceDisabled => status == AppPermissionStatus.serviceDisabled;
}

/// Camera and location permission flow.
///
/// Call this instead of `permission_handler` from a screen. A denial can open
/// a bottom sheet that sends the user to settings. Location also reports
/// [AppPermissionStatus.serviceDisabled] when the system service is off.
/// A new capability still needs the iOS usage string and the Android manifest
/// entry in the same change.
final class PermissionService {
  Future<bool> isCameraGranted() async {
    final status = await Permission.camera.status;
    return status == PermissionStatus.granted || status == PermissionStatus.limited;
  }

  Future<bool> isLocationGranted() async {
    final serviceStatus = await Permission.location.serviceStatus;
    final status = await Permission.location.status;
    return serviceStatus == ServiceStatus.enabled && (status == PermissionStatus.granted || status == PermissionStatus.limited);
  }

  AppPermissionStatus mapPermissionStatus(PermissionStatus status) {
    return switch (status) {
      PermissionStatus.granted => AppPermissionStatus.granted,
      PermissionStatus.limited => AppPermissionStatus.limited,
      PermissionStatus.provisional => AppPermissionStatus.limited,
      PermissionStatus.permanentlyDenied => AppPermissionStatus.permanentlyDenied,
      PermissionStatus.restricted => AppPermissionStatus.permanentlyDenied,
      PermissionStatus.denied => AppPermissionStatus.denied,
    };
  }

  Future<AppPermissionResult> requestCameraPermission({BuildContext? context}) async {
    LoggerService.logTrace('PermissionService -> requestCameraPermission()');
    final response = await locator<InAppDialogsProvider>().showBottomSheetCustom(
      child: _CameraPermissionBottomSheet(),
    );

    if (response != true) {
      return const AppPermissionResult(AppPermissionStatus.cancelled);
    }

    PermissionStatus status = await Permission.camera.status;
    if (status == PermissionStatus.denied) {
      status = await Permission.camera.request();
    }

    final result = AppPermissionResult(mapPermissionStatus(status));
    if (!result.isGranted) {
      await locator<InAppDialogsProvider>().showDialogCustom(
        child: CustomActionDialog(
          title: 'permissions.camera.camera_disabled.label'.tr(),
          content: 'permissions.camera.camera_disabled.description'.tr(),
          cancelText: 'button.cancel'.tr(),
          actionText: 'permissions.camera.camera_disabled.button'.tr(),
          onCancel: () {},
          onAction: () {
            Future.delayed(OtherConstants.defaultAnimationDuration).then((_) {
              openAppSettings();
            });
          },
        ),
        context: context,
      );
    }

    return result;
  }

  Future<AppPermissionResult> requestLocationPermission({BuildContext? context}) async {
    LoggerService.logTrace('PermissionService -> requestLocationPermission()');
    /// Without location package
    // ServiceStatus serviceStatus = await Permission.location.serviceStatus;
    // if (serviceStatus != ServiceStatus.enabled) {
    //   final response = await DialogsUtil.showBottomSheetCustom(
    //     context: context,
    //     child: _LocationServiceDisabledBottomSheet(),
    //   );
    //
    //   serviceStatus = await Permission.location.serviceStatus;
    //   if (response != true || serviceStatus != ServiceStatus.enabled) {
    //     return false;
    //   }
    // }

    /// With location package
    PermissionStatus status = await Permission.location.status;

    /// Show request location custom dialog if permission hasn't been requested or has been denied
    if (status == PermissionStatus.denied || status == PermissionStatus.permanentlyDenied) {
      final response = await locator<InAppDialogsProvider>().showBottomSheetCustom(
        child: _LocationPermissionBottomSheet(),
      );

      if (response == true) {
        /// Show dialog with "Settings" button if permission has been denied permanently
        await _checkIfPermissionDenied(status, context);
        status = await Permission.location.request();
      } else {
        return const AppPermissionResult(AppPermissionStatus.cancelled);
      }
    }

    final result = AppPermissionResult(mapPermissionStatus(status));
    if (result.isGranted) {
      bool isServiceEnabled = await locator<LocationService>().isLocationServiceGranted();
      if (!isServiceEnabled) {
        isServiceEnabled = await locator<LocationService>().requestLocationServicePermission();
        if (!isServiceEnabled) {
          return const AppPermissionResult(AppPermissionStatus.serviceDisabled);
        }
      }
    }

    return result;
  }

  Future<void> _checkIfPermissionDenied(PermissionStatus status, BuildContext? context) async {
    if (status == PermissionStatus.permanentlyDenied) {
      await locator<InAppDialogsProvider>().showDialogCustom(
        child: CustomActionDialog(
          title: 'permissions.location.location_disabled.label'.tr(),
          content: 'permissions.location.location_disabled.description'.tr(),
          cancelText: 'button.cancel'.tr(),
          actionText: 'permissions.location.location_disabled.button'.tr(),
          onCancel: () {},
          onAction: () {
            Future.delayed(OtherConstants.defaultAnimationDuration).then((_) {
              openAppSettings();
            });
          },
        ),
        context: context,
      );
    }
  }
}

/// Permission.camera
class _CameraPermissionBottomSheet extends StatelessWidget {
  const _CameraPermissionBottomSheet();

  void _onOpenPermissionHandler() {
    AppRouter.configs.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      options: DialogWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
        withCloseButton: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            ImageConstants.alertTriangle,
            height: 80.0,
            width: 80.0,
          ),
          SizedBox(height: 32.0),
          CustomText(
            text: 'permissions.camera.camera_not_granted.label'.tr(),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
          SizedBox(height: 8.0),
          CustomText(
            text: 'permissions.camera.camera_not_granted.description'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PaletteColors.textBlack().withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
            maxLines: 10,
          ),
          SizedBox(height: 32.0),
          CustomButton(
            content: 'button.continue'.tr(),
            onTap: _onOpenPermissionHandler,
          ),
        ],
      ),
    );
  }
}

/// Permission.location
class _LocationServiceDisabledBottomSheet extends StatefulWidget {
  const _LocationServiceDisabledBottomSheet();

  @override
  State<_LocationServiceDisabledBottomSheet> createState() => _LocationServiceDisabledBottomSheetState();
}

class _LocationServiceDisabledBottomSheetState extends State<_LocationServiceDisabledBottomSheet> {
  bool _isProcessing = false;

  Future<void> _onOpenAppSettingsHandler() async {
    if (_isProcessing) return;
    _isProcessing = true;
    try {
      await Future.delayed(OtherConstants.defaultAnimationDuration);
      await openAppSettings();
      await Future.delayed(OtherConstants.defaultAnimationDuration);
      AppRouter.configs.pop(true);
    } finally {
      _isProcessing = false;
    }
  }

  void _onCancelHandler() {
    AppRouter.configs.pop(false);
  }

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      options: DialogWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
        withCloseButton: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            ImageConstants.alertTriangle,
            height: 80.0,
            width: 80.0,
          ),
          SizedBox(height: 32.0),
          CustomText(
            text: 'permissions.location.location_disabled.label'.tr(),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
          SizedBox(height: 8.0),
          CustomText(
            text: 'permissions.location.location_disabled.description'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PaletteColors.textBlack().withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
            maxLines: 10,
          ),
          SizedBox(height: 32.0),
          CustomButton(
            content: 'permissions.location.location_disabled.button'.tr(),
            onTap: _onOpenAppSettingsHandler,
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'button.cancel'.tr(),
            onTap: _onCancelHandler,
            options: CustomButtonOptions(
              variant: CustomButtonVariant.secondary,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPermissionBottomSheet extends StatelessWidget {
  const _LocationPermissionBottomSheet();

  void _onOpenPermissionHandler() {
    AppRouter.configs.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    return DialogWrapper(
      options: DialogWrapperOptions(
        contentPadding: EdgeInsets.fromLTRB(24.0, 32.0, 24.0, 24.0),
        withCloseButton: true,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvgPicture.asset(
            ImageConstants.alertTriangle,
            height: 80.0,
            width: 80.0,
          ),
          SizedBox(height: 32.0),
          CustomText(
            text: 'permissions.location.location_not_granted.label'.tr(),
            style: Theme.of(context).textTheme.headlineSmall,
            textAlign: TextAlign.center,
            maxLines: 3,
          ),
          SizedBox(height: 8.0),
          CustomText(
            text: 'permissions.location.location_not_granted.description'.tr(),
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: PaletteColors.textBlack().withValues(alpha: 0.5),
            ),
            textAlign: TextAlign.center,
            maxLines: 10,
          ),
          SizedBox(height: 32.0),
          CustomButton(
            content: 'button.continue'.tr(),
            onTap: _onOpenPermissionHandler,
          ),
          SizedBox(height: 8.0),
          CustomButton(
            content: 'button.prohibit'.tr(),
            options: CustomButtonOptions(variant: CustomButtonVariant.secondary),
            onTap: () {
              AppRouter.configs.pop(false);
            },
          ),
        ],
      ),
    );
  }
}