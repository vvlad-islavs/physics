import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:physics/core/core.dart';

@RoutePage()
class StartPage extends StatefulWidget {
  const StartPage({super.key});

  @override
  State<StartPage> createState() => _StartPageState();
}

class _StartPageState extends State<StartPage> {
  final _highScoreService = HighScoreService();
  final _settingsService = SettingsService();

  final ValueNotifier<_StartUiState> _ui = ValueNotifier(
    const _StartUiState(
      highScore: 0,
      settings: GameSettings.defaults,
    ),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final hs = await _highScoreService.getHighScore();
    final s = await _settingsService.load();
    if (!mounted) return;
    _ui.value = _ui.value.copyWith(highScore: hs, settings: s);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return ValueListenableBuilder<_StartUiState>(
              valueListenable: _ui,
              builder: (context, ui, _) {
                return SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(
                    constraints: BoxConstraints(minHeight: constraints.maxHeight),
                    child: Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 420),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const SizedBox(height: 10),
                            const Text(
                              'Ball Jump',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.w900,
                                color: Colors.white,
                                letterSpacing: 0.2,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'Рекорд: ${ui.highScore}',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: Colors.white.withValues(alpha: 0.75),
                              ),
                            ),
                            const SizedBox(height: 22),
                            _PreviewRow(settings: ui.settings),
                            const SizedBox(height: 22),
                            SizedBox(
                              width: double.infinity,
                              child: FilledButton(
                                onPressed: () async {
                                  await context.router.push(const GameRoute());
                                  await _load();
                                },
                                style: FilledButton.styleFrom(
                                  backgroundColor: scheme.primary,
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('Играть', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () async {
                                  await context.router.push(const SettingsRoute());
                                  await _load();
                                },
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Настройки', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => context.router.push(const HowToPlayRoute()),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Как играть', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: OutlinedButton(
                                onPressed: () => context.router.push(const AboutRoute()),
                                style: OutlinedButton.styleFrom(
                                  side: BorderSide(color: Colors.white.withValues(alpha: 0.18)),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Об игре', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              width: double.infinity,
                              child: TextButton(
                                onPressed: () => SystemNavigator.pop(),
                                style: TextButton.styleFrom(
                                  foregroundColor: Colors.white.withValues(alpha: 0.85),
                                  padding: const EdgeInsets.symmetric(vertical: 14),
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                                ),
                                child: const Text('Выйти', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }

  @override
  void dispose() {
    _ui.dispose();
    super.dispose();
  }
}

class _StartUiState {
  const _StartUiState({
    required this.highScore,
    required this.settings,
  });

  final int highScore;
  final GameSettings settings;

  _StartUiState copyWith({
    int? highScore,
    GameSettings? settings,
  }) {
    return _StartUiState(
      highScore: highScore ?? this.highScore,
      settings: settings ?? this.settings,
    );
  }
}

class _PreviewRow extends StatelessWidget {
  const _PreviewRow({required this.settings});

  final GameSettings settings;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _ColorDot(color: settings.ballColor, label: 'Шар'),
        const SizedBox(width: 14),
        _ColorDot(color: settings.platformColor, label: 'Платформы'),
        const SizedBox(width: 14),
        _SpeedChip(speed: settings.platformDownSpeed),
      ],
    );
  }
}

class _ColorDot extends StatelessWidget {
  const _ColorDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 26,
          height: 26,
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            boxShadow: [BoxShadow(blurRadius: 16, color: color.withValues(alpha: 0.35))],
          ),
        ),
        const SizedBox(height: 6),
        Text(label, style: TextStyle(color: Colors.white.withValues(alpha: 0.65), fontSize: 12)),
      ],
    );
  }
}

class _SpeedChip extends StatelessWidget {
  const _SpeedChip({required this.speed});

  final double speed;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white.withValues(alpha: 0.12)),
      ),
      child: Text(
        '↓ ${speed.toStringAsFixed(0)}',
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 13),
      ),
    );
  }
}

