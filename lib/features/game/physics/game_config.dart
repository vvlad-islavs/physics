class GameConfig {
  const GameConfig({
    required this.gravity,
    required this.jumpSpeed,
    required this.maxHorizSpeed,
    required this.platformDownSpeed,
    required this.platformCount,
    required this.platformMinW,
    required this.platformMaxW,
    required this.platformH,
    required this.tiltSensitivity,
  });

  final double gravity; // px/s^2
  final double jumpSpeed; // px/s (up)
  final double maxHorizSpeed; // px/s
  final double platformDownSpeed; // px/s
  final int platformCount;
  final double platformMinW;
  final double platformMaxW;
  final double platformH;
  final double tiltSensitivity; // multiply tilt [-1..1]

  factory GameConfig.defaults({required double platformDownSpeed}) {
    return GameConfig(
      gravity: 2600,
      jumpSpeed: 1050,
      maxHorizSpeed: 900,
      platformDownSpeed: platformDownSpeed,
      platformCount: 8,
      platformMinW: 80,
      platformMaxW: 140,
      platformH: 18,
      tiltSensitivity: 1.6,
    );
  }
}

