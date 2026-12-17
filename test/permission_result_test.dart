import 'package:flutter_test/flutter_test.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:sandbox_flutter/_common/common.dart';

void main() {
  group('AppPermissionResult', () {
    test('isGranted for granted and limited', () {
      expect(const AppPermissionResult(AppPermissionStatus.granted).isGranted, isTrue);
      expect(const AppPermissionResult(AppPermissionStatus.limited).isGranted, isTrue);
      expect(const AppPermissionResult(AppPermissionStatus.denied).isGranted, isFalse);
      expect(const AppPermissionResult(AppPermissionStatus.cancelled).isGranted, isFalse);
    });

    test('flags for permanent denial, cancel, service off', () {
      expect(
        const AppPermissionResult(AppPermissionStatus.permanentlyDenied).isPermanentlyDenied,
        isTrue,
      );
      expect(const AppPermissionResult(AppPermissionStatus.cancelled).isCancelled, isTrue);
      expect(
        const AppPermissionResult(AppPermissionStatus.serviceDisabled).isServiceDisabled,
        isTrue,
      );
    });
  });

  group('PermissionService.mapPermissionStatus', () {
    final service = PermissionService();

    test('maps plugin statuses to app statuses', () {
      expect(service.mapPermissionStatus(PermissionStatus.granted), AppPermissionStatus.granted);
      expect(service.mapPermissionStatus(PermissionStatus.limited), AppPermissionStatus.limited);
      expect(service.mapPermissionStatus(PermissionStatus.provisional), AppPermissionStatus.limited);
      expect(
        service.mapPermissionStatus(PermissionStatus.permanentlyDenied),
        AppPermissionStatus.permanentlyDenied,
      );
      expect(
        service.mapPermissionStatus(PermissionStatus.restricted),
        AppPermissionStatus.permanentlyDenied,
      );
      expect(service.mapPermissionStatus(PermissionStatus.denied), AppPermissionStatus.denied);
    });
  });
}
