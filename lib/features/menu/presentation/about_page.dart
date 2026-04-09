import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';

@RoutePage()
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Об игре'),
        backgroundColor: Colors.transparent,
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Ball Jump — мини-аркада в стиле Doodle Jump.',
              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 12),
            Text(
              'Цель: подниматься как можно выше, прыгая по платформам.\n\n'
              'Управление: наклон устройства — движение по горизонтали.\n'
              'Прыжок: тап по экрану, но только когда мяч стоит на платформе.\n\n'
              'Проигрыш: касание нижнего края экрана.',
              style: TextStyle(color: Colors.white.withValues(alpha: 0.82), height: 1.25, fontSize: 15),
            ),
          ],
        ),
      ),
    );
  }
}

