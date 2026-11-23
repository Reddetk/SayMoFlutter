// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/inputs/app_text_field.dart';
import '../../design_system/molecules/settings_input_card.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 509:3052, 390 x 844.
///
/// The exported subtitle box is 262x64 while its 39 characters at 32 px need
/// three lines, so the frame itself clips it. We keep the 262x64 box and clip:
/// changing the height or the type role would move everything below it.
class ProgramScreen extends StatelessWidget {
  const ProgramScreen({super.key, this.onBack, this.onChangeLevel,
      this.level = 'Средний'});
  final VoidCallback? onBack, onChangeLevel;
  final String level;

  static const title = 'Программа';
  static const subtitle = 'Вы занимаетесь уже X дней, так держать!';
  static const levelLabel = 'Уровень сложности:';
  static const buttonLabel = 'Изменить';

  static const _contentLeft = 12.0;
  static const _contentTop = 30.0;
  static const _contentWidth = 366.0;
  static const _subtitleWidth = 262.0;
  static const _subtitleHeight = 64.0;
  static const _buttonLeft = 118.0;
  static const _buttonTop = 730.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('program-background'),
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
              padding: const EdgeInsets.only(left: _contentLeft, top: _contentTop),
              child: SizedBox(width: _contentWidth, child: Column(
                mainAxisSize: MainAxisSize.min, children: [
                SizedBox(height: AppControlSize.headerHeight, child: Stack(children: [
                  Positioned(left: 0, top: 0, child: Semantics(
                    button: true, label: 'Назад',
                    child: GestureDetector(
                      key: const Key('program-back'),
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
                const AppText(title, variant: AppTextVariant.h2,
                    textAlign: TextAlign.center, boxHeight: 44),
                const SizedBox(height: AppSpacing.xxxl),
                // Exported 262x64 box, clipped as the frame clips it.
                // Frame 509:3083: Inter Bold 24/32, text/secondary, two lines in
                // a 262x64 box — the screen used the Onest h2 role, which is
                // wider than the box and clipped the sentence.
                const SizedBox(width: _subtitleWidth, height: _subtitleHeight,
                  child: AppText(subtitle,
                    variant: AppTextVariant.h3, tone: AppTextTone.secondary,
                    textAlign: TextAlign.center, maxLines: 2)),
                const SizedBox(height: AppSpacing.xxxl),
                SettingsInputCard(width: 300, fieldHeight: 52,
                  fieldKind: AppInputKind.settingsCentered,
                  label: levelLabel, value: level),
              ])),
            ),
          )),
          Positioned(left: _buttonLeft, top: _buttonTop,
            child: AppButton(label: buttonLabel, onPressed: onChangeLevel)),
        ]);
      }),
    ),
  );
}
