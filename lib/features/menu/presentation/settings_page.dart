import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

import 'package:physics/core/core.dart';

@RoutePage()
class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _settingsService = SettingsService();
  final _highScoreService = HighScoreService();

  final ValueNotifier<_SettingsUiState> _ui = ValueNotifier(
    const _SettingsUiState(
      settings: GameSettings.defaults,
      highScore: 0,
    ),
  );

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final s = await _settingsService.load();
    final hs = await _highScoreService.getHighScore();
    if (!mounted) return;
    _ui.value = _ui.value.copyWith(settings: s, highScore: hs);
  }

  Future<void> _save(GameSettings s) async {
    _ui.value = _ui.value.copyWith(settings: s);
    await _settingsService.save(s);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Настройки'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ValueListenableBuilder<_SettingsUiState>(
          valueListenable: _ui,
          builder: (context, ui, _) {
            final settings = ui.settings;
            return ListView(
              padding: const EdgeInsets.all(16),
              children: [
                _Section(
                  title: 'Рекорд',
                  child: Text(
                    'Максимум: ${ui.highScore}',
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                  ),
                ),
                const SizedBox(height: 12),
                _Section(
                  title: 'Цвет шарика',
                  child: _ColorPickerRow(
                    selected: settings.ballColor,
                    onSelect: (c) => _save(settings.copyWith(ballColor: c)),
                  ),
                ),
                const SizedBox(height: 12),
                _Section(
                  title: 'Цвет платформ',
                  child: _ColorPickerRow(
                    selected: settings.platformColor,
                    onSelect: (c) => _save(settings.copyWith(platformColor: c)),
                  ),
                ),
                const SizedBox(height: 12),
                _Section(
                  title: 'Скорость платформ вниз',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${settings.platformDownSpeed.toStringAsFixed(0)} px/s',
                        style: TextStyle(color: Colors.white.withValues(alpha: 0.8), fontWeight: FontWeight.w700),
                      ),
                      Slider(
                        value: settings.platformDownSpeed.clamp(40, 220),
                        min: 40,
                        max: 220,
                        divisions: 18,
                        onChanged: (v) => _save(settings.copyWith(platformDownSpeed: v)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                FilledButton(
                  onPressed: () => context.router.maybePop(),
                  child: const Text('Готово'),
                ),
              ],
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

class _SettingsUiState {
  const _SettingsUiState({
    required this.settings,
    required this.highScore,
  });

  final GameSettings settings;
  final int highScore;

  _SettingsUiState copyWith({
    GameSettings? settings,
    int? highScore,
  }) {
    return _SettingsUiState(
      settings: settings ?? this.settings,
      highScore: highScore ?? this.highScore,
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(color: Colors.white.withValues(alpha: 0.7), fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _ColorPickerRow extends StatelessWidget {
  const _ColorPickerRow({
    required this.selected,
    required this.onSelect,
  });

  final Color selected;
  final ValueChanged<Color> onSelect;

  static const _palette = <Color>[
    Color(0xFFFFD166),
    Color(0xFFEF476F),
    Color(0xFF06D6A0),
    Color(0xFF118AB2),
    Color(0xFF6C63FF),
    Color(0xFFFFFFFF),
  ];

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in _palette)
          InkWell(
            onTap: () => onSelect(c),
            borderRadius: BorderRadius.circular(999),
            child: Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: c,
                shape: BoxShape.circle,
                border: Border.all(
                  color: c == selected ? Colors.white : Colors.white.withValues(alpha: 0.2),
                  width: c == selected ? 3 : 1,
                ),
                boxShadow: [BoxShadow(blurRadius: 18, color: c.withValues(alpha: 0.25))],
              ),
            ),
          ),
      ],
    );
  }
}

