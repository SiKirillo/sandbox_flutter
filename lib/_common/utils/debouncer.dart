part of '../common.dart';

/// Edge behavior for [DebounceController] / [Debouncer.debounce].
/// Mirrors `BehaviorType` from `flutter_debouncer` without taking that dependency.
enum DebounceBehavior {
  /// Run after [duration] of inactivity (classic debounce).
  trailingEdge,

  /// Run immediately on the first call; ignore further calls until [duration] elapses.
  leadingEdge,
}

/// Standalone trailing/leading debounce (composition-friendly, like package `Debouncer`).
final class DebounceController {
  Timer? _timer;

  void call(
    VoidCallback action, {
    Duration duration = const Duration(milliseconds: 500),
    DebounceBehavior behavior = DebounceBehavior.trailingEdge,
  }) {
    if (_timer == null && behavior == DebounceBehavior.leadingEdge) {
      action();
    }

    _timer?.cancel();
    _timer = Timer(duration, () {
      _timer = null;
      if (behavior == DebounceBehavior.trailingEdge) {
        action();
      }
    });
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Standalone leading-edge throttle (like package `Throttler` since 2.1.x).
final class ThrottleController {
  Timer? _timer;

  void call(
    VoidCallback action, {
    Duration duration = const Duration(milliseconds: 500),
  }) {
    if (_timer != null) return;

    _timer = Timer(duration, () {
      _timer = null;
    });
    action();
  }

  void cancel() {
    _timer?.cancel();
    _timer = null;
  }
}

/// Mixin for [State] / widgets (health-food API) with throttle + leading/trailing from
/// `flutter_debouncer` ideas. Prefer [disposeDebouncer] in `dispose`.
mixin Debouncer {
  final DebounceController _debounce = DebounceController();
  final ThrottleController _throttle = ThrottleController();

  /// Debounces [action]. Default [duration] 500ms, trailing edge (HF-compatible).
  void debounce(
    VoidCallback action, [
    Duration duration = const Duration(milliseconds: 500),
    DebounceBehavior behavior = DebounceBehavior.trailingEdge,
  ]) {
    _debounce.call(action, duration: duration, behavior: behavior);
  }

  /// Leading-edge throttle: runs [action] immediately, then ignores calls until [duration].
  void throttle(
    VoidCallback action, [
    Duration duration = const Duration(milliseconds: 500),
  ]) {
    _throttle.call(action, duration: duration);
  }

  /// Cancels pending debounce and throttle timers.
  void cancelDebouncer() {
    _debounce.cancel();
    _throttle.cancel();
  }

  /// Alias of [cancelDebouncer] (health-food name).
  void disposeDebouncer() => cancelDebouncer();
}
