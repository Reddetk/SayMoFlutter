// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/molecules/level_selector.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 509:3084, 390 x 844.
class DifficultyScreen extends StatelessWidget {
  const DifficultyScreen({super.key, this.onBack, this.onConfirm,
      this.onLevelChanged, this.level});
  final VoidCallback? onBack, onConfirm;
  final ValueChanged<String>? onLevelChanged;
  final String? level;

  static const title = 'Изменение уровня сложности';
  static const subtitle = 'Прогресс по уже пройденным занятиям сохранится, '
      'выберите новый уровень';
  static const options = ['Легкий', 'Средний', 'Сложный'];
  static const confirmLabel = 'Подтвердить';

  static const _left = 12.0;
  static const _top = 30.0;
  static const _width = 366.0;
  static const _buttonLeft = 101.0;
  static const _buttonTop = 730.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('difficulty-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: LayoutBuilder(builder: (context, viewport) {
        return Stack(children: [
          SingleChildScrollView(child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: viewport.maxHeight),
            child: Padding(
              padding: const EdgeInsets.only(left: _left, top: _top),
              child: SizedBox(width: _width, child: Column(
                mainAxisSize: MainAxisSize.min, children: [
                SizedBox(height: AppControlSize.headerHeight, child: Stack(children: [
                  Positioned(left: 0, top: 0, child: Semantics(
                    button: true, label: 'Назад',
                    child: GestureDetector(
                      key: const Key('difficulty-back'),
                      onTap: onBack,
                      behavior: HitTestBehavior.opaque,
                      child: Container(width: 64, height: 64,
                        decoration: const BoxDecoration(
                          color: FigmaTokens.colorButtonInverseBgDefault,
                          shape: BoxShape.circle),
                        child: const Center(child: AppIcon(AppIconKind.chevronLeft))),
                    ),
                  )),
                  Positioned(left: 192, top: 12,
                    child: SvgPicture.asset('assets/icons/logo_saymo_type.svg',
                      width: 174, height: 40,
                      colorFilter: const ColorFilter.mode(
                          FigmaTokens.colorTextPrimary, BlendMode.srcIn))),
                ])),
                const SizedBox(height: AppSpacing.lg),
                // Frame: 315x72 two-line title, centred.
                const SizedBox(width: 315, child: AppText(title,
                    variant: AppTextVariant.h2, textAlign: TextAlign.center,
                    maxLines: 2, boxHeight: 72)),
                const SizedBox(height: AppSpacing.xxxl),
                const SizedBox(width: 321, child: AppText(subtitle,
                    variant: AppTextVariant.body, textAlign: TextAlign.center,
                    maxLines: 2)),
                const SizedBox(height: AppSpacing.xl),
                LevelSelector(options: options, selected: level,
                    onChanged: onLevelChanged),
              ])),
            ),
          )),
          Positioned(left: _buttonLeft, top: _buttonTop,
            child: AppButton(label: confirmLabel, onPressed: onConfirm)),
        ]);
      }),
    ),
  );
}
