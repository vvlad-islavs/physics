import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class HowToPlayPage extends StatelessWidget {
  const HowToPlayPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Как играть'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            _TipCard(
              title: 'Прыжок',
              text: 'Тап по экрану работает только когда мяч “прилип” к платформе.',
            ),
            _TipCard(
              title: 'Горизонталь',
              text: 'Наклоняй устройство — мяч ускоряется влево/вправо.',
            ),
            _TipCard(
              title: 'Счёт',
              text: 'Счёт растёт по мере продвижения вверх.',
            ),
            _TipCard(
              title: 'Проигрыш',
              text: 'Если коснулся низа экрана — игра окончена.',
            ),
          ],
        ),
      ),
    );
  }
}

class _TipCard extends StatelessWidget {
  const _TipCard({required this.title, required this.text});

  final String title;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.black.withValues(alpha: 0.18),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.white.withValues(alpha: 0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w900)),
          const SizedBox(height: 8),
          Text(text, style: TextStyle(color: Colors.white.withValues(alpha: 0.82), height: 1.25)),
        ],
      ),
    );
  }
}

