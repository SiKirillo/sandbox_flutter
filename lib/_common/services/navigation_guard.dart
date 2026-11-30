part of '../common.dart';

/// Debounces duplicate navigations to the same named route (+ optional extra).
class NavigationGuard {
  NavigationGuard._();

  static final _activeRoutes = <String>{};

  static String routeKey(String name, {Object? extra}) {
    if (extra == null) return name;
    return '$name:${identityHashCode(extra)}';
  }

  static bool tryAcquire(String name, {Object? extra}) {
    return _activeRoutes.add(routeKey(name, extra: extra));
  }

  static void release(String name, {Object? extra}) {
    _activeRoutes.remove(routeKey(name, extra: extra));
  }

  static void releaseByName(String name) {
    _activeRoutes.removeWhere(
      (route) => route == name || route.startsWith('$name:'),
    );
  }

  static void clear() {
    _activeRoutes.clear();
  }
}
