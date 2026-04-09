import 'package:shared_preferences/shared_preferences.dart';

import 'package:physics/core/logging/app_logger.dart';

class HighScoreService {
  static const _key = 'high_score';

  final _log = AppLogger.instance;

  Future<int> getHighScore() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getInt(_key) ?? 0;
    _log.i('HighScore load: $value');
    return value;
  }

  Future<void> setHighScore(int value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_key, value);
    _log.i('HighScore save: $value');
  }
}

