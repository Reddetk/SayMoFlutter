import 'package:flutter/material.dart';

/// Цветовые токены, извлечённые из Figma-файла SayMo.
/// Источник: https://www.figma.com/design/U4dwOGhwU1jwFI6IKu6IDg/SayMo
///
/// Имена исходных сущностей Figma сохранены в комментариях.
/// Менять значения — только синхронно с дизайн-файлом.
abstract final class AppColors {
  // ── Бренд ─────────────────────────────────────────────────────────────

  /// color/green-500 — primary-кнопки, активные элементы, штрихи.
  static const Color primary = Color(0xFF1A4C3A);

  /// Button/Primary State=Hover.
  static const Color primaryHover = Color(0xFF000000);

  /// color/green-200 — фон тарифов, secondary-кнопки, блоки.
  static const Color green200 = Color(0xFFCEE0C8);

  /// Button/Secondary State=Hover.
  static const Color green300 = Color(0xFFAAC3AC);

  // ── Фоны экранов ──────────────────────────────────────────────────────

  /// color/gradient — верх градиента фона экранов.
  static const Color background = Color(0xFFF5F6FB);

  /// color/gradient — низ градиента фона экранов.
  static const Color backgroundGradientEnd = Color(0xFFE8EBF4);

  /// Белые поверхности: карточки, инпуты, попапы.
  static const Color surface = Color(0xFFFFFFFF);

  /// Неактивный таб-свитчер, ховеры белых кнопок.
  static const Color surfaceMuted = Color(0xFFE8EBF4);

  // ── Текст ─────────────────────────────────────────────────────────────

  static const Color textPrimary = Color(0xFF000000);

  /// Основной цвет текста на светлых поверхностях (Body в Figma).
  static const Color textSecondary = Color(0xFF1A4C3A);

  /// Текст на primary-кнопках и активных элементах.
  static const Color textOnPrimary = Color(0xFFFFFFFF);

  // ── Состояния ─────────────────────────────────────────────────────────

  /// Ошибки: рамки инпутов, error-тексты, попапы ошибок.
  static const Color error = Color(0xFFD81E5B);

  /// color/bluegray-300 — заблокированные уроки, disabled-иконки.
  static const Color disabled = Color(0xFFB6B8CD);

  /// Тёмный вариант disabled (номера заблокированных уроков).
  static const Color disabledDark = Color(0xFF868AAF);

  // ── Прочее ────────────────────────────────────────────────────────────

  /// Пунктирная «дорожка» уроков на главном экране.
  static const Color lessonPath = Color(0xFF333238);

  /// Затемнение фона под попапами (bluegray 50%).
  static const Color scrim = Color(0x80B6B8CD);
}
