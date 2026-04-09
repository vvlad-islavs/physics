import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:physics/features/game/models/models.dart';
import 'package:physics/features/game/physics/game_config.dart';

class GamePhysicsState {
  GamePhysicsState({
    required this.viewport,
    required this.platforms,
    required this.ball,
    required this.scorePx,
    required this.stuckPlatformId,
    required this.stuckPlatformOffsetX,
  });

  Size viewport;
  final List<Platform> platforms;
  Ball ball;
  double scorePx;
  int? stuckPlatformId;
  double stuckPlatformOffsetX;
}

class GamePhysicsEngine {
  GamePhysicsEngine({
    required GameConfig config,
    math.Random? random,
  })  : _config = config,
        _rng = random ?? math.Random();

  final math.Random _rng;
  GameConfig _config;

  double _tilt = 0; // -1..1

  GamePhysicsState? _state;
  GamePhysicsState? get state => _state;

  void setConfig(GameConfig config) {
    _config = config;
  }

  void setViewportSize(Size size) {
    if (size == Size.zero) return;
    final s = _state;
    if (s == null) {
      _state = _createInitial(size);
      return;
    }
    if (s.viewport == size) return;
    s.viewport = size;
  }

  void setInputTilt(double tilt) {
    _tilt = tilt.clamp(-1.0, 1.0);
  }

  void resetWorld() {
    final s = _state;
    if (s == null) return;
    _state = _createInitial(s.viewport);
  }

  void jumpFromPlatform() {
    final s = _state;
    if (s == null) return;
    // Jump is only allowed when the ball is stuck to a platform.
    if (s.stuckPlatformId == null) return;
    s.stuckPlatformId = null;
    s.ball.vy = -_config.jumpSpeed;
    s.ball.vx = _tilt * _config.maxHorizSpeed * _config.tiltSensitivity;
  }

  bool update(double dtSeconds) {
    final s = _state;
    if (s == null) return false;
    if (dtSeconds <= 0) return false;

    final dt = dtSeconds.clamp(0.0, 1 / 30);

    _stepPlatforms(s, dt);
    _stepBall(s, dt);
    s.scorePx += _config.platformDownSpeed * dt;

    final b = s.ball;
    if ((b.y + b.radius) >= s.viewport.height) {
      return true; // game over
    }
    return false;
  }

  GamePhysicsState _createInitial(Size viewport) {
    final w = viewport.width;
    final h = viewport.height;
    final r = math.max(14.0, math.min(w, h) * 0.03);
    final ball = Ball(x: w * 0.5, y: h * 0.55, vx: 0, vy: 0, radius: r);

    final platforms = _generatePlatforms(viewport);
    return GamePhysicsState(
      viewport: viewport,
      platforms: platforms,
      ball: ball,
      scorePx: 0,
      stuckPlatformId: null,
      stuckPlatformOffsetX: 0,
    );
  }

  List<Platform> _generatePlatforms(Size viewport) {
    final w = viewport.width;
    final h = viewport.height;
    final gap = h / (_config.platformCount + 1);

    return List<Platform>.generate(_config.platformCount, (i) {
      final pw = _lerp(_config.platformMinW, _config.platformMaxW, _rng.nextDouble()).clamp(60.0, w * 0.45);
      final x = _rng.nextDouble() * (w - pw);
      final y = (i + 1) * gap;
      final vx = (_rng.nextBool() ? 1 : -1) * _lerp(60, 140, _rng.nextDouble());
      return Platform(
        id: i,
        x: x,
        y: y,
        width: pw.toDouble(),
        height: _config.platformH,
        vx: vx.toDouble(),
      );
    });
  }

  void _stepPlatforms(GamePhysicsState s, double dt) {
    final w = s.viewport.width;
    final h = s.viewport.height;

    for (final p in s.platforms) {
      p.y += _config.platformDownSpeed * dt;
      p.x += p.vx * dt;

      if (p.x <= 0) {
        p.x = 0;
        p.vx = p.vx.abs();
      } else if (p.x + p.width >= w) {
        p.x = w - p.width;
        p.vx = -p.vx.abs();
      }

      if (p.y > h + 40) {
        final topMostY = _topMostPlatformY(s);
        final gap = _nextPlatformGapPx();
        // Respawn just above the top-most platform to guarantee reachability.
        // Gap is derived from theoretical jump height: v^2/(2g) with safety margin.
        final newY = (topMostY - gap).clamp(-h, -10.0);
        p.y = newY.toDouble();
        final pw = _lerp(_config.platformMinW, _config.platformMaxW, _rng.nextDouble()).clamp(60.0, w * 0.45);
        p
          ..width = pw.toDouble()
          ..x = _rng.nextDouble() * (w - pw)
          ..vx = (_rng.nextBool() ? 1 : -1) * _lerp(60, 140, _rng.nextDouble());
      }
    }
  }

  void _stepBall(GamePhysicsState s, double dt) {
    final b = s.ball;

    final stuckPlatformId = s.stuckPlatformId;
    if (stuckPlatformId != null) {
      Platform? p;
      for (final e in s.platforms) {
        if (e.id == stuckPlatformId) {
          p = e;
          break;
        }
      }
      if (p == null) {
        s.stuckPlatformId = null;
      } else {
        b.x = (p.x + s.stuckPlatformOffsetX).clamp(b.radius, s.viewport.width - b.radius);
        b.y = p.y - b.radius;
        b.vx = 0;
        b.vy = 0;
        return;
      }
    }

    // More responsive: drive vx directly towards target.
    final targetVx = _tilt * _config.maxHorizSpeed * _config.tiltSensitivity;
    b.vx = targetVx;

    b.vy += _config.gravity * dt;
    b.x += b.vx * dt;
    b.y += b.vy * dt;

    if (b.x < -b.radius) {
      b.x = s.viewport.width + b.radius;
    } else if (b.x > s.viewport.width + b.radius) {
      b.x = -b.radius;
    }

    if (b.vy <= 0) return;

    for (final p in s.platforms) {
      final withinX = b.x >= (p.x - b.radius) && b.x <= (p.x + p.width + b.radius);
      if (!withinX) continue;

      final ballBottom = b.y + b.radius;
      final platformTop = p.y;
      final closeY = (ballBottom - platformTop).abs() <= math.max(14.0, _config.platformDownSpeed * dt + 6);
      if (!closeY) continue;

      s.stuckPlatformId = p.id;
      s.stuckPlatformOffsetX = (b.x - p.x).clamp(0.0, p.width);
      b.y = p.y - b.radius;
      b.vx = 0;
      b.vy = 0;
      break;
    }
  }

  static double _lerp(double a, double b, double t) => a + (b - a) * t;

  double _nextPlatformGapPx() {
    final jumpHeight = (_config.jumpSpeed * _config.jumpSpeed) / (2 * _config.gravity); // px
    final minGap = math.max(70.0, jumpHeight * 0.45);
    final maxGap = math.max(minGap + 10.0, jumpHeight * 0.82);
    final t = _rng.nextDouble();
    return _lerp(minGap, maxGap, t);
  }

  double _topMostPlatformY(GamePhysicsState s) {
    var minY = double.infinity;
    for (final p in s.platforms) {
      if (p.y < minY) minY = p.y;
    }
    if (minY.isFinite) return minY;
    return 0;
  }
}

