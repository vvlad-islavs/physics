import 'package:flutter/material.dart';

import 'package:physics/core/core.dart';
import 'package:physics/features/game/game.dart';

enum GameStatus { idle, running, gameOver }

class GameViewModel extends ChangeNotifier {
  GameViewModel({
    required HighScoreService highScoreService,
    required SettingsService settingsService,
  })  : _highScoreService = highScoreService,
        _settingsService = settingsService,
        _engine = GamePhysicsEngine(
          config: GameConfig.defaults(
            platformDownSpeed: GameSettings.defaults.platformDownSpeed,
          ),
        );

  final HighScoreService _highScoreService;
  final SettingsService _settingsService;
  final _log = AppLogger.instance;

  final GamePhysicsEngine _engine;

  Size _viewport = Size.zero;

  Size get viewport => _viewport;

  GameStatus _status = GameStatus.idle;

  GameStatus get status => _status;

  GameSettings _settings = GameSettings.defaults;

  GameSettings get settings => _settings;

  List<Platform> get platforms => _engine.state?.platforms ?? const <Platform>[];

  Ball? get ball => _engine.state?.ball;

  int get score => ((_engine.state?.scorePx ?? 0) / 10).floor();

  int _highScore = 0;

  int get highScore => _highScore;

  Future<void> init() async {
    _log.i('GameViewModel init');
    _highScore = await _highScoreService.getHighScore();
    _settings = await _settingsService.load();
    _engine.setConfig(GameConfig.defaults(platformDownSpeed: _settings.platformDownSpeed));
    _log.i('Loaded settings: downSpeed=${_settings.platformDownSpeed.toStringAsFixed(0)}');
    _log.i('Loaded highScore=$_highScore');
    notifyListeners();
  }

  Future<void> reloadSettings() async {
    _settings = await _settingsService.load();
    _engine.setConfig(GameConfig.defaults(platformDownSpeed: _settings.platformDownSpeed));
    _log.i('Settings reloaded: downSpeed=${_settings.platformDownSpeed.toStringAsFixed(0)}');
    notifyListeners();
  }

  void setViewportSize(Size size) {
    if (size == _viewport) return;
    _viewport = size;
    _engine.setViewportSize(size);
    notifyListeners();
  }

  void setInputTilt(double value) {
    _engine.setInputTilt(value);
  }

  void onTapJump() {
    if (_viewport == Size.zero) return;
    if (_status != GameStatus.running) return;
    if (_engine.state?.stuckPlatformId == null) return;
    _engine.jumpFromPlatform();
    notifyListeners();
  }

  void startGame() {
    if (_viewport == Size.zero) return;
    _engine.setConfig(GameConfig.defaults(platformDownSpeed: _settings.platformDownSpeed));
    _engine.resetWorld();
    _status = GameStatus.running;
    _log.game('start');
    notifyListeners();
  }

  void tickFrame(double dtSeconds) {
    if (_status != GameStatus.running) return;
    if (_viewport == Size.zero) return;
    if (dtSeconds <= 0) return;

    final isGameOver = _engine.update(dtSeconds);
    if (isGameOver) _gameOver();

    notifyListeners();
  }

  void _gameOver() {
    _status = GameStatus.gameOver;
    final s = score;
    _log.game('gameOver score=$s');
    if (s > _highScore) {
      _highScore = s;
      _highScoreService.setHighScore(s);
      _log.game('newHighScore=$_highScore');
    }
  }
}
