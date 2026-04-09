import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import 'package:physics/features/game/view_model/game_view_model.dart';

class GamePainter extends CustomPainter {
  GamePainter({
    required this.vm,
  }) : super(repaint: vm);

  final GameViewModel vm;

  @override
  void paint(Canvas canvas, Size size) {
    _paintBackground(canvas, size);

    final ball = vm.ball;
    final platformColor = vm.settings.platformColor;
    final ballColor = vm.settings.ballColor;
    for (final p in vm.platforms) {
      final r = RRect.fromRectAndRadius(
        Rect.fromLTWH(p.x, p.y, p.width, p.height),
        const Radius.circular(10),
      );
      final paint = Paint()
        ..color = platformColor
        ..style = PaintingStyle.fill;
      canvas.drawRRect(r, paint);

      final gloss = Paint()
        ..shader = ui.Gradient.linear(
          Offset(p.x, p.y),
          Offset(p.x, p.y + p.height),
          const [Color(0xAAFFFFFF), Color(0x00FFFFFF)],
        );
      canvas.drawRRect(r, gloss);
    }

    if (ball != null) {
      final center = Offset(ball.x, ball.y);
      final base = Paint()
        ..shader = ui.Gradient.radial(
          center.translate(-ball.radius * 0.3, -ball.radius * 0.3),
          ball.radius * 1.4,
          [ballColor, const Color(0xFFEF476F)],
        );
      canvas.drawCircle(center, ball.radius, base);

      final highlight = Paint()
        ..color = const Color(0xAAFFFFFF)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6);
      canvas.drawCircle(
        center.translate(-ball.radius * 0.35, -ball.radius * 0.35),
        ball.radius * 0.22,
        highlight,
      );
    }
  }

  void _paintBackground(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final bg = Paint()
      ..shader = ui.Gradient.linear(
        Offset(0, 0),
        Offset(0, size.height),
        const [
          Color(0xFF0B1020),
          Color(0xFF121A33),
          Color(0xFF0B1020),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawRect(rect, bg);

    final stars = Paint()..color = const Color(0x18FFFFFF);
    for (var i = 0; i < 60; i++) {
      final dx = (i * 97) % (size.width.toInt().clamp(1, 100000));
      final dy = (i * 193) % (size.height.toInt().clamp(1, 100000));
      canvas.drawCircle(Offset(dx.toDouble(), dy.toDouble()), (i % 3 + 1).toDouble(), stars);
    }
  }

  @override
  bool shouldRepaint(covariant GamePainter oldDelegate) => oldDelegate.vm != vm;
}

