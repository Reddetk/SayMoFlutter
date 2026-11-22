// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/buttons/app_button.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/settings_input_card.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 509:2937, 390 x 844.
class PersonalInfoScreen extends StatelessWidget {
  const PersonalInfoScreen({super.key, this.onBack, this.onEdit,
      this.onFirstNameChanged, this.onLastNameChanged});
  final VoidCallback? onBack, onEdit;
  final ValueChanged<String>? onFirstNameChanged, onLastNameChanged;

  static const title = 'Личные данные';
  static const firstNameLabel = 'Имя';
  static const lastNameLabel = 'Фамилия';
  static const firstNameValue = 'Иван';
  static const lastNameValue = 'Иванов';
  static const editLabel = 'Редактировать';

  static const _contentWidth = 366.0;
  static const _contentLeft = 12.0;
  static const _contentTop = 30.0;
  static const _headerToCards = 96.0;
  static const _cardGap = 32.0;
  static const _buttonTop = 723.0;
  static const _buttonLeft = 93.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('personal-background'),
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
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min, children: [
                // Header row: 64 round back on the left, the logo on the right.
                SizedBox(height: 64, child: Stack(children: [
                  Positioned(left: 0, top: 0, child: Semantics(
                    button: true, label: 'Назад',
                    child: GestureDetector(
                      key: const Key('personal-back'),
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
                const SizedBox(height: 24),
                const SizedBox(width: _contentWidth, child: AppText(title,
                    variant: AppTextVariant.h2, textAlign: TextAlign.center,
                    boxHeight: 44)),
                const SizedBox(height: _headerToCards),
                Align(alignment: Alignment.center, child: SettingsInputCard(
                    label: firstNameLabel, value: firstNameValue,
                    onChanged: onFirstNameChanged)),
                const SizedBox(height: _cardGap),
                Align(alignment: Alignment.center, child: SettingsInputCard(
                    label: lastNameLabel, value: lastNameValue,
                    onChanged: onLastNameChanged)),
              ])),
            ),
          )),
          Positioned(left: _buttonLeft, top: _buttonTop,
            child: AppButton(label: editLabel, onPressed: onEdit)),
        ]);
      }),
    ),
  );
}
