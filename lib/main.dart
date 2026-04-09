import 'package:flutter/material.dart';

import 'package:physics/core/core.dart';

void main() {
  runApp(const PhysicsApp());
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
      routerConfig: appRouter.config(
        navigatorObservers: () => [RouteLogObserver()],
      ),
    );
  }
}
