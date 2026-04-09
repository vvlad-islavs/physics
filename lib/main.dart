import 'dart:async';
import 'dart:ui';

import 'package:flutter/material.dart';

import 'package:physics/core/core.dart';

void main() {
  final log = AppLogger.instance;

  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (details) {
        log.e(details.exceptionAsString(), error: details.exception, stackTrace: details.stack);
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        log.e('Uncaught platform error', error: error, stackTrace: stack);
        return true;
      };

      runApp(const PhysicsApp());
    },
    (error, stackTrace) {
      log.e('Uncaught zoned error', error: error, stackTrace: stackTrace);
    },
  );
}

class PhysicsApp extends StatelessWidget {
  const PhysicsApp({super.key});

  @override
  Widget build(BuildContext context) {
    final appRouter = AppRouter();
    return MaterialApp.router(
      title: 'Ball Jump',
      theme: AppTheme.light(),
      debugShowCheckedModeBanner: false,
      routerConfig: appRouter.config(navigatorObservers: () => [RouteLogObserver()]),
    );
  }
}
