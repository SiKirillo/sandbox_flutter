part of '../common.dart';

/// Tracks current route name and releases [NavigationGuard] on pop/remove.
class RouteTracker extends RouteObserver<PageRoute<dynamic>> {
  String? currentRoute;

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
    NavigationGuard.releaseByName(routeName);
  }
}
