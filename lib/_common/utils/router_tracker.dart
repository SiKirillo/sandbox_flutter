part of '../common.dart';

/// Tracks current route name and debounces duplicate navigations to the same
/// named route (+ optional extra).
class RouteTracker extends RouteObserver<PageRoute<dynamic>> {
  String? currentRoute;

  final _activeRoutes = <String>{};

  String routeKey(String name, {Object? extra}) {
    if (extra == null) return name;
    return '$name:${identityHashCode(extra)}';
  }

  bool tryAcquire(String name, {Object? extra}) {
    return _activeRoutes.add(routeKey(name, extra: extra));
  }

  void release(String name, {Object? extra}) {
    _activeRoutes.remove(routeKey(name, extra: extra));
  }

  void releaseByName(String name) {
    _activeRoutes.removeWhere(
      (route) => route == name || route.startsWith('$name:'),
    );
  }

  void clear() {
    _activeRoutes.clear();
  }

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (route is PageRoute) {
      currentRoute = route.settings.name;
    }
    super.didPush(route, previousRoute);
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _releaseNavigationGuard(route);
    if (previousRoute is PageRoute) {
      currentRoute = previousRoute.settings.name;
    }
    super.didPop(route, previousRoute);
  }

  @override
  void didRemove(Route<dynamic> route, Route<dynamic>? previousRoute) {
    _releaseNavigationGuard(route);
    super.didRemove(route, previousRoute);
  }

  void _releaseNavigationGuard(Route<dynamic> route) {
    final routeName = route.settings.name;
    if (routeName == null) {
      return;
    }
    releaseByName(routeName);
  }
}
