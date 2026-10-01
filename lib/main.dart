import 'package:flutter/material.dart';

import 'core/theme/app_colors.dart';
import 'core/theme/app_theme.dart';

void main() {
  runApp(const SayMoApp());
}

class SayMoApp extends StatelessWidget {
  const SayMoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'SayMo',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomePlaceholder(),
    );
  }
}

/// Временный экран-заглушка: градиент из токенов + логотип-текст.
/// Заменяется на Launch Screen, когда будут готовы атомы и молекулы.
class HomePlaceholder extends StatelessWidget {
  const HomePlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              AppColors.background,
              AppColors.backgroundGradientEnd,
            ],
          ),
        ),
        child: Center(
          child: Text(
            'SAY MO.',
            style: Theme.of(context).textTheme.headlineMedium,
          ),
        ),
      ),
    );
  }
}
