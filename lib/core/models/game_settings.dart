import 'package:flutter/material.dart';

class GameSettings {
  const GameSettings({
    required this.ballColor,
    required this.platformColor,
    required this.platformDownSpeed,
  });

  final Color ballColor;
  final Color platformColor;
  final double platformDownSpeed; // px/s

  static const defaults = GameSettings(
    ballColor: Color(0xFFFFD166),
    platformColor: Color(0xFF3EE08F),
    platformDownSpeed: 80, // 160/2
  );

  GameSettings copyWith({
    Color? ballColor,
    Color? platformColor,
    double? platformDownSpeed,
  }) {
    return GameSettings(
      ballColor: ballColor ?? this.ballColor,
      platformColor: platformColor ?? this.platformColor,
      platformDownSpeed: platformDownSpeed ?? this.platformDownSpeed,
    );
  }
}

