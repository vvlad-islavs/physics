import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:sensors_plus/sensors_plus.dart';

import 'package:physics/core/core.dart';
import 'package:physics/features/game/game.dart';

@RoutePage()
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage> with SingleTickerProviderStateMixin {
  late final GameViewModel _vm;

  Ticker? _ticker;
  Duration _last = Duration.zero;

  StreamSubscription<AccelerometerEvent>? _accSub;
  GameStatus _lastStatus = GameStatus.idle;

  @override
  void initState() {
    _vm = GameViewModel(
      highScoreService: HighScoreService(),
      settingsService: SettingsService(),
    );
    _vm.init().then((_) => _vm.startGame());

    _ticker = createTicker(_onTick)..start();
    _accSub = accelerometerEventStream().listen(_onAccel);

    super.initState();
  }

  void _onTick(Duration elapsed) {
    final last = _last;
    _last = elapsed;
    if (last == Duration.zero) return;
    final dt = (elapsed - last).inMicroseconds / 1e6;
    _vm.tickFrame(dt);
  }

  void _onAccel(AccelerometerEvent e) {
    // e.x: left/right, roughly [-10..10] m/s^2. Normalize and low-pass.
    final raw = (-e.x / 9.81).clamp(-1.0, 1.0);
    // Minimal smoothing for maximum responsiveness.
    _vm.setInputTilt(raw);
  }

  Future<void> _handleStatus() async {
    final s = _vm.status;
    if (_lastStatus == s) return;
    _lastStatus = s;

    if (!mounted) return;
    if (s != GameStatus.gameOver) return;

    final action = await showDialog<_GameOverAction>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        final scheme = Theme.of(context).colorScheme;
        return AlertDialog(
          backgroundColor: const Color(0xFF0E1630),
          surfaceTintColor: Colors.transparent,
          title: const Text('Поражение'),
          titleTextStyle: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.w900,
            fontSize: 20,
          ),
          contentTextStyle: TextStyle(
            color: Colors.white.withValues(alpha: 0.85),
            fontWeight: FontWeight.w600,
            fontSize: 16,
            height: 1.25,
          ),
          content: Text('Счёт: ${_vm.score}\nРекорд: ${_vm.highScore}'),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(_GameOverAction.menu),
              style: TextButton.styleFrom(
                foregroundColor: Colors.white.withValues(alpha: 0.9),
              ),
              child: const Text('В меню', style: TextStyle(fontWeight: FontWeight.w800)),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(_GameOverAction.retry),
              style: FilledButton.styleFrom(backgroundColor: scheme.primary),
              child: const Text('Заново', style: TextStyle(fontWeight: FontWeight.w900)),
            ),
          ],
        );
      },
    );

    if (!mounted) return;
    if (action == _GameOverAction.menu) {
      Navigator.of(context).pop();
    } else {
      _vm.startGame();
    }
  }

  @override
  void dispose() {
    _ticker?.dispose();
    _accSub?.cancel();
    _vm.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = Size(constraints.maxWidth, constraints.maxHeight);
            _vm.setViewportSize(size);

            return GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: _vm.onTapJump,
              child: Stack(
                children: [
                  CustomPaint(
                    size: size,
                    painter: GamePainter(vm: _vm),
                  ),
                  Positioned(
                    top: 14,
                    left: 14,
                    child: AnimatedBuilder(
                      animation: _vm,
                      builder: (context, _) {
                        SchedulerBinding.instance.addPostFrameCallback((_) => _handleStatus());
                        return _ScoreChip(score: _vm.score);
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

enum _GameOverAction { menu, retry }

class _ScoreChip extends StatelessWidget {
  const _ScoreChip({required this.score});

  final int score;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        '$score',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 18,
          fontWeight: FontWeight.w800,
          letterSpacing: 0.2,
        ),
      ),
    );
  }
}

