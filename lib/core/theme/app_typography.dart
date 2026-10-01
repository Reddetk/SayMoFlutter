import 'package:flutter/painting.dart';

/// Текстовые токены из стилей Figma-файла SayMo.
///
/// Шрифты: Inter (UI-текст) и Onest (заголовки экранов).
/// fontFamily задаётся по имени — сами TTF/OTF подключаются в pubspec.yaml
/// отдельным коммитом. До подключения файлов Flutter откатится на Roboto:
/// это ожидаемо и сборку не ломает.
abstract final class AppTypography {
  static const String inter = 'Inter';
  static const String onest = 'Onest';

  /// Display — крупные цифры уроков (Inter Bold 128/128, tracking -0.5).
  static const TextStyle display = TextStyle(
    fontFamily: inter,
    fontSize: 128,
    height: 128 / 128,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Heading/H1 — «SAY MO.» (Onest Bold 64/72).
  static const TextStyle headingH1 = TextStyle(
    fontFamily: onest,
    fontSize: 64,
    height: 72 / 64,
    fontWeight: FontWeight.w700,
  );

  /// Heading/H2 — заголовки экранов (Onest Bold 32/40, tracking -0.5).
  static const TextStyle headingH2 = TextStyle(
    fontFamily: onest,
    fontSize: 32,
    height: 40 / 32,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Heading/H3 — заголовки блоков (Inter Bold 24/32, tracking -0.5).
  static const TextStyle headingH3 = TextStyle(
    fontFamily: inter,
    fontSize: 24,
    height: 32 / 24,
    fontWeight: FontWeight.w700,
    letterSpacing: -0.5,
  );

  /// Label — текст кнопок и инпутов (Inter SemiBold 18/24, tracking 0.2).
  static const TextStyle label = TextStyle(
    fontFamily: inter,
    fontSize: 18,
    height: 24 / 18,
    fontWeight: FontWeight.w600,
    letterSpacing: 0.2,
  );

  /// Подзаголовок лаунч-экрана (Inter Medium 16/22.4).
  static const TextStyle labelMedium = TextStyle(
    fontFamily: inter,
    fontSize: 16,
    height: 22.4 / 16,
    fontWeight: FontWeight.w500,
  );

  /// Body — основной текст (Inter Regular 16/24).
  static const TextStyle body = TextStyle(
    fontFamily: inter,
    fontSize: 16,
    height: 24 / 16,
    fontWeight: FontWeight.w400,
  );
}
