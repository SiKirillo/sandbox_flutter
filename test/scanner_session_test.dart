import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:sandbox_flutter/_common/common.dart';
import 'package:sandbox_flutter/features/camera/camera.dart';

Init_ScannerEvent _initEvent() {
  return Init_ScannerEvent(
    orientations: const [DeviceOrientation.portraitUp],
    settings: const ScannerSettingsOptions(),
  );
}

Future<void> _flush() async {
  await Future<void>.delayed(Duration.zero);
  await Future<void>.delayed(Duration.zero);
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('stale session after init await does not become ready', () async {
    final bloc = ScannerBloc();
    final release = Completer<bool>();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) {
      return release.future;
    };
    bloc.debugIsCameraGranted = () async => true;
    bloc.debugCreateController = (_) {
      fail('scanner controller must not be created after abort');
    };

    bloc.add(_initEvent());
    await _flush();
    bloc.add(Reset_ScannerEvent());
    await _flush();
    release.complete(true);
    await Future<void>.delayed(OtherConstants.defaultAnimationDuration);
    await _flush();

    expect(bloc.state.isReady, isFalse);
    expect(bloc.state.controller, isNull);
    await bloc.close();
  });

  test('stale session on restart leaves the scanner idle', () async {
    final bloc = ScannerBloc();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) async =>
        true;
    bloc.debugIsCameraGranted = () async => false;
    bloc.add(_initEvent());
    await Future<void>.delayed(OtherConstants.defaultAnimationDuration);
    await _flush();
    expect(bloc.state.isReady, isTrue);

    final release = Completer<bool>();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) {
      return release.future;
    };
    bloc.add(RestartScannerController_ScannerEvent());
    await _flush();
    bloc.add(Reset_ScannerEvent());
    await _flush();
    release.complete(true);
    await _flush();

    expect(bloc.state.isReady, isFalse);
    expect(bloc.state.controller, isNull);
    await bloc.close();
  });

  test('stale session on permission grant does not open the scanner', () async {
    final bloc = ScannerBloc();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) async =>
        true;
    bloc.debugIsCameraGranted = () async => false;
    bloc.add(_initEvent());
    await Future<void>.delayed(OtherConstants.defaultAnimationDuration);
    await _flush();

    final permission = Completer<bool>();
    bloc.debugIsCameraGranted = () => permission.future;
    bloc.debugCreateController = (_) {
      fail('scanner controller must not be created after abort');
    };
    bloc.add(UpdatePermissionStatus_ScannerEvent());
    await _flush();
    bloc.add(Reset_ScannerEvent());
    await _flush();
    permission.complete(true);
    await _flush();

    expect(bloc.state.isReady, isFalse);
    expect(bloc.state.controller, isNull);
    await bloc.close();
  });

  test('late controller is disposed and not emitted', () async {
    final bloc = ScannerBloc();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) async =>
        true;
    bloc.debugIsCameraGranted = () async => true;
    var created = 0;
    bloc.debugCreateController = (settings) {
      created += 1;
      bloc.add(Reset_ScannerEvent());
      return MobileScannerController(
        autoStart: false,
        formats: settings.formats,
      );
    };

    bloc.add(_initEvent());
    await Future<void>.delayed(OtherConstants.defaultAnimationDuration);
    await _flush();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    await _flush();

    expect(created, 1);
    expect(bloc.state.controller, isNull);
    await bloc.close();
  });

  test('bloc closed during init await does not emit ready', () async {
    final bloc = ScannerBloc();
    final release = Completer<bool>();
    bloc.debugReleasePhotoCamera = ({settleDelay = Duration.zero}) {
      return release.future;
    };
    bloc.debugIsCameraGranted = () async => true;

    bloc.add(_initEvent());
    await _flush();
    final closed = bloc.close();
    release.complete(true);
    await closed;
    await Future<void>.delayed(OtherConstants.defaultAnimationDuration);
    await _flush();

    expect(bloc.state.isReady, isFalse);
    expect(bloc.state.controller, isNull);
  });
}
