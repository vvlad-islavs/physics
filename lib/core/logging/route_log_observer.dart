import 'package:auto_route/auto_route.dart';
import 'package:flutter/widgets.dart';

import 'package:physics/core/logging/app_logger.dart';

class RouteLogObserver extends AutoRouterObserver {
  RouteLogObserver({AppLogger? logger}) : _logger = logger ?? AppLogger.instance;

  final AppLogger _logger;

  @override
  void didPush(Route route, Route? previousRoute) {
    _logger.nav('push ${_name(route)} (from ${_name(previousRoute)})');
  }

  @override
  void didPop(Route route, Route? previousRoute) {
    _logger.nav('pop ${_name(route)} (to ${_name(previousRoute)})');
  }

  @override
  void didReplace({Route? newRoute, Route? oldRoute}) {
    _logger.nav('replace ${_name(oldRoute)} -> ${_name(newRoute)}');
  }

  @override
  void didRemove(Route route, Route? previousRoute) {
    _logger.nav('remove ${_name(route)} (to ${_name(previousRoute)})');
  }

  @override
  void didInitTabRoute(TabPageRoute route, TabPageRoute? previousRoute) {
    _logger.nav('initTab ${route.name} (from ${previousRoute?.name ?? '-'})');
  }

  @override
  void didChangeTabRoute(TabPageRoute route, TabPageRoute previousRoute) {
    _logger.nav('changeTab ${previousRoute.name} -> ${route.name}');
  }

  String _name(Route? r) => r?.settings.name ?? r?.runtimeType.toString() ?? '-';
}

