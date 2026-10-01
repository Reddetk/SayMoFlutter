/// Размерные токены: отступы, радиусы, размеры контролов, обводки.
/// Значения — из Figma-переменных и измерений component set'ов SayMo.
library;

/// Базовая сетка отступов (кратно 4) из фреймов SayMo.
abstract final class AppSpacing {
  static const double xxs = 4;
  static const double xs = 8;
  static const double sm = 12;
  static const double md = 16;
  static const double lg = 24;
  static const double xl = 32;
  static const double xxl = 48;
  static const double xxxl = 64;
}

/// Радиусы скругления из component set'ов.
abstract final class AppRadius {
  /// Card/Subscription, инпуты настроек.
  static const double card = 14;

  /// Button/*, Input/* — основной радиус контролов.
  static const double control = 16;

  /// Popup/*, Button/Screen Switcher, крупные блоки.
  static const double block = 20;

  /// Круглые кнопки (Attach, Button Group/Cirkled).
  /// В виджетах удобнее StadiumBorder — это его числовой эквивалент.
  static const double pill = 100;
}

/// Типовые размеры контролов.
abstract final class AppControlSize {
  /// Button/Primary, Button/Inverse — высота.
  static const double buttonHeight = 56;

  /// Button/Primary — горизонтальные/вертикальные паддинги.
  static const double buttonPaddingH = 32;
  static const double buttonPaddingV = 16;

  /// Input/Email, Input/Password, Input/Code — высота.
  static const double inputHeight = 54;
  static const double inputPaddingH = 30;
  static const double inputPaddingV = 15;

  /// Круги уроков на карте (completed/locked).
  static const double lessonCircle = 68;

  /// Активный (текущий) круг урока.
  static const double lessonCircleActive = 193;
}

/// Толщины обводок.
abstract final class AppStroke {
  static const double thin = 1;

  /// Input/* в состоянии Active.
  static const double input = 2;

  /// Обводка иконок (chevron, paper_clip и т.п.).
  static const double icon = 3;

  /// Пунктирная дорожка уроков.
  static const double lessonPath = 4;
}
