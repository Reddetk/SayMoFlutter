// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/icons/app_icon.dart';
import '../../design_system/molecules/settings_row.dart';

/// Final Figma frame 268:3146, 390 x 844. Solid accent background, no gradient.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, this.onBack, this.onPersonalData,
      this.onProgram, this.onSecurity, this.onSubscription});
  final VoidCallback? onBack, onPersonalData, onProgram, onSecurity, onSubscription;

  static const personalDataLabel = 'Личные данные';
  static const programLabel = 'Программа';
  static const securityLabel = 'Безопасность';
  static const subscriptionLabel = 'Подписка';

  static const _contentWidth = 285.0;
  static const _contentLeft = 53.0;
  static const _contentTop = 162.0;
  static const _rowGap = 64.0;
  static const _backLeft = 12.0;
  static const _backTop = 30.0;
  static const _backSize = 64.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundAccent,
    body: LayoutBuilder(builder: (context, viewport) {
      return Stack(children: [
        SingleChildScrollView(child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight),
          child: Align(alignment: Alignment.topLeft, child: Padding(
            padding: const EdgeInsets.only(left: _contentLeft, top: _contentTop),
            child: SizedBox(width: _contentWidth,
              key: const Key('settings-content'),
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                SettingsRow(icon: 'assets/icons/account_box.svg',
                  label: personalDataLabel, onTap: onPersonalData),
                const SizedBox(height: _rowGap),
                SettingsRow(icon: 'assets/icons/menu_book.svg',
                  label: programLabel, onTap: onProgram),
                const SizedBox(height: _rowGap),
                SettingsRow(icon: 'assets/icons/beenhere.svg',
                  label: securityLabel, onTap: onSecurity),
                const SizedBox(height: _rowGap),
                SettingsRow(icon: 'assets/icons/request_page.svg',
                  label: subscriptionLabel, onTap: onSubscription),
              ]),
            ),
          )),
        )),
        Positioned(left: _backLeft, top: _backTop, child: Semantics(
          button: true, label: 'Назад',
          child: GestureDetector(
            key: const Key('settings-back'),
            onTap: onBack,
            behavior: HitTestBehavior.opaque,
            child: Container(
              width: _backSize, height: _backSize,
              decoration: const BoxDecoration(
                color: FigmaTokens.colorButtonInverseBgDefault,
                shape: BoxShape.circle,
              ),
              child: const Center(child: AppIcon(AppIconKind.chevronLeft)),
            ),
          ),
        )),
      ]);
    }),
  );
}
