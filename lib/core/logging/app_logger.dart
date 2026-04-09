import 'package:flutter/foundation.dart';

class AppLogger {
  AppLogger._();

  static final AppLogger instance = AppLogger._();

  void i(String message) => _print('I', message);
  void w(String message) => _print('W', message);
  void e(String message, {Object? error, StackTrace? stackTrace}) {
    _print('E', '$message${error == null ? '' : ' | $error'}');
    if (stackTrace != null) {
      debugPrint(stackTrace.toString());
    }
  }

  void nav(String message) => _print('NAV', message);
  void game(String message) => _print('GAME', message);

  void _print(String tag, String message) {
    debugPrint('[BallJump][$tag] $message');
  }
}

