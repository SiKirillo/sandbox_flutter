import 'dart:ui';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../common.dart';
import '../../../services/logger/logger_service.dart';

part 'in_app_overlay_placeholder.dart';

/// Full-screen blurred barrier for work that must block input.
///
/// [show] replaces an entry that is already up. [hide] is safe when nothing
/// is showing. Logout and startup error handling call [hide]. Do not add a
/// second modal barrier for the same wait.
class InAppOverlayProvider {
  late final GlobalKey<NavigatorState> _key;
  OverlayEntry? _overlay;

  void init(GlobalKey<NavigatorState> key) {
    LoggerService.logTrace('InAppOverlayProvider -> init()');
    _key = key;
  }

  void show({BuildContext? context, String? text}) {
    LoggerService.logTrace('InAppOverlayProvider -> show()');
    final overlayState = context != null ? Overlay.maybeOf(context) : _key.currentState?.overlay;
    if (overlayState == null) {
      LoggerService.logWarning('InAppOverlayProvider -> show(): navigator state or context is null');
      return;
    }

    if (_overlay != null) {
      hide();
    }

    _overlay = OverlayEntry(
      builder: (context) {
        return BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
          child: ColoredBox(
            color: PaletteColors.overlay(),
            child: Center(
              child: InAppOverlayPlaceholder(text: text),
            ),
          ),
        );
      },
    );

    overlayState.insert(_overlay!);
  }

  void hide() {
    LoggerService.logTrace('InAppOverlayProvider -> hide()');
    if (_overlay == null) return;
    _overlay!.remove();
    _overlay!.dispose();
    _overlay = null;
  }
}
