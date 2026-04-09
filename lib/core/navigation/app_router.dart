import 'package:auto_route/auto_route.dart';

import 'package:physics/features/game/presentation/game_page.dart';
import 'package:physics/features/menu/presentation/about_page.dart';
import 'package:physics/features/menu/presentation/how_to_play_page.dart';
import 'package:physics/features/menu/presentation/settings_page.dart';
import 'package:physics/features/menu/presentation/start_page.dart';

part 'app_router.gr.dart';

@AutoRouterConfig(replaceInRouteName: 'Page,Route')
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: StartRoute.page, initial: true),
    AutoRoute(page: GameRoute.page),
    AutoRoute(page: SettingsRoute.page),
    AutoRoute(page: HowToPlayRoute.page),
    AutoRoute(page: AboutRoute.page),
  ];
}
