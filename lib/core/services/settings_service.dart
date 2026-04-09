import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:physics/core/models/models.dart';
import 'package:physics/core/logging/app_logger.dart';

class SettingsService {
  static const _kBallColor = 'settings_ball_color';
  static const _kPlatformColor = 'settings_platform_color';
  static const _kPlatformDownSpeed = 'settings_platform_down_speed';

  final _log = AppLogger.instance;

  Future<GameSettings> load() async {
    final prefs = await SharedPreferences.getInstance();
    final ball = prefs.getInt(_kBallColor);
    final platform = prefs.getInt(_kPlatformColor);
    final speed = prefs.getDouble(_kPlatformDownSpeed);

    final settings = GameSettings.defaults.copyWith(
      ballColor: ball == null ? null : Color(ball),
      platformColor: platform == null ? null : Color(platform),
      platformDownSpeed: speed,
    );
    _log.i('Settings load: downSpeed=${settings.platformDownSpeed.toStringAsFixed(0)}');
    return settings;
  }

  Future<void> save(GameSettings s) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_kBallColor, s.ballColor.toARGB32());
    await prefs.setInt(_kPlatformColor, s.platformColor.toARGB32());
    await prefs.setDouble(_kPlatformDownSpeed, s.platformDownSpeed);
    _log.i('Settings save: downSpeed=${s.platformDownSpeed.toStringAsFixed(0)}');
  }
}

