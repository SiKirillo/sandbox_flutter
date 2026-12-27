import 'dart:ui';

import 'package:flutter/material.dart';

import '../../../common.dart';
import '../../../services/logger/logger_service.dart';

/// Shows bottom sheets and dialogs on the root navigator.
///
/// [init] must receive the router key during startup. Screens call
/// [showBottomSheetCustom], [showDialogCustom], or [showGeneralDialogCustom]
/// instead of [showModalBottomSheet], [showDialog], and [showGeneralDialog].
/// [showGeneralDialogCustom] is the one that can sit above an open sheet.
class InAppDialogsProvider {
  late final GlobalKey<NavigatorState> _key;

  void init(GlobalKey<NavigatorState> key) {
    LoggerService.logTrace('InAppDialogsProvider -> init()');
    _key = key;
  }

  Future<T?> showBottomSheetCustom<T>({
    required Widget child,
    BuildContext? context,
    bool withBarrierColor = true,
    bool withBlur = true,
    bool isDraggable = false,
    bool withSafeArea = true,
  }) async {
    LoggerService.logTrace('InAppDialogsProvider -> showBottomSheet()');
    final buildContext = context ?? _key.currentContext;
    if (buildContext == null) {
      LoggerService.logWarning(
        'InAppDialogsProvider -> showBottomSheet(): build context is null',
      );
      return null;
    }

    return await showModalBottomSheet<T>(
      constraints: BoxConstraints(maxWidth: double.maxFinite),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
      ),
      barrierColor: withBarrierColor
          ? PaletteColors.barrier()
          : PaletteColors.transparent(),
      backgroundColor: PaletteColors.transparent(),
      isScrollControlled: true,
      enableDrag: isDraggable,
      useRootNavigator: true,
      useSafeArea: withSafeArea,
      context: buildContext,
      builder: (_) {
        final bottomSheet = Container(
          padding: EdgeInsets.only(
            bottom: MediaQuery.viewPaddingOf(buildContext).bottom,
          ),
          margin: EdgeInsets.only(
            top: MediaQuery.viewPaddingOf(buildContext).top,
          ),
          decoration: BoxDecoration(
            color: PaletteColors.dialog(),
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
            boxShadow: [
              BoxShadow(
                color: PaletteColors.textBlack().withValues(alpha: 0.45),
                blurRadius: 40.0,
                offset: const Offset(0.0, 18.0),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.vertical(top: Radius.circular(24.0)),
            child: child,
          ),
        );

        if (withBlur) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
            child: bottomSheet,
          );
        }

        return bottomSheet;
      },
    );
  }

  Future<T?> showDialogCustom<T>({
    required Widget child,
    BuildContext? context,
    bool withBarrierColor = true,
    bool withBlur = true,
  }) async {
    LoggerService.logTrace('InAppDialogsProvider -> showDialog()');
    final buildContext = context ?? _key.currentContext;
    if (buildContext == null) {
      LoggerService.logWarning(
        'InAppDialogsProvider -> showDialog(): build context is null',
      );
      return null;
    }

    return await showDialog<T>(
      barrierColor: withBarrierColor
          ? PaletteColors.barrier()
          : PaletteColors.transparent(),
      useRootNavigator: true,
      context: buildContext,
      builder: (_) {
        if (withBlur) {
          return BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 2.0, sigmaY: 2.0),
            child: child,
          );
        }

        return child;
      },
    );
  }

  /// Full-screen route with a customizable transition (fade by default).
  /// Use for overlays that must sit above an open bottom sheet / dialog.
  Future<T?> showGeneralDialogCustom<T>({
    required Widget child,
    BuildContext? context,
    bool barrierDismissible = false,
    String barrierLabel = 'dismiss',
    Color? barrierColor,
    Duration transitionDuration = const Duration(milliseconds: 400),
    RouteTransitionsBuilder? transitionBuilder,
  }) async {
    LoggerService.logTrace('InAppDialogsProvider -> showGeneralDialogCustom()');
    final buildContext = context ?? _key.currentContext;
    if (buildContext == null) {
      LoggerService.logWarning(
        'InAppDialogsProvider -> showGeneralDialogCustom(): build context is null',
      );
      return null;
    }

    return await showGeneralDialog<T>(
      context: buildContext,
      useRootNavigator: true,
      barrierDismissible: barrierDismissible,
      barrierLabel: barrierLabel,
      barrierColor: barrierColor ?? PaletteColors.transparent(),
      transitionDuration: transitionDuration,
      pageBuilder: (dialogContext, animation, secondaryAnimation) => child,
      transitionBuilder:
          transitionBuilder ??
          (context, animation, secondaryAnimation, child) {
            return FadeTransition(
              opacity: CurvedAnimation(
                parent: animation,
                curve: Curves.easeInOut,
              ),
              child: child,
            );
          },
    );
  }
}
