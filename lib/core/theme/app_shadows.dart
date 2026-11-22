// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';

/// Тени из Figma (эффект DROP_SHADOW).
abstract final class AppShadows {
  /// Тень кнопок, инпутов, кругов уроков: black 25%, offset (0, 4), blur 4.
  static const List<BoxShadow> control = [
    BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 4),
      blurRadius: 4,
    ),
  ];

  /// Тень крупных карточек/попапов поверх карты уроков: offset (0, 27), blur 36.
  static const List<BoxShadow> card = [
    BoxShadow(
      color: Color(0x40000000),
      offset: Offset(0, 27),
      blurRadius: 36,
    ),
  ];
}
