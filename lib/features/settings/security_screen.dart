// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/info_banner.dart';
import '../../design_system/molecules/settings_header.dart';
import '../../design_system/typography/app_text.dart';

/// Final Figma frame 519:3205, 390 x 844.
class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key, this.onBack, this.onChangeEmail,
      this.onChangePassword});
  final VoidCallback? onBack, onChangeEmail, onChangePassword;

  static const title = 'Безопасность';
  static const emailLabel = 'Изменить email';
  static const passwordLabel = 'Изменить пароль';

  static const _left = 12.0;
  static const _width = 366.0;
  static const _bannerWidth = 249.0;
  static const _bannerHeight = 76.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('security-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: SingleChildScrollView(child: Padding(
        padding: const EdgeInsets.only(left: _left, top: 30),
        child: SizedBox(width: _width, child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisSize: MainAxisSize.min, children: [
          SettingsHeader(onTap: onBack, buttonKey: const Key('security-back')),
          const SizedBox(height: AppSpacing.xl),
          const AppText(title, variant: AppTextVariant.h2,
              textAlign: TextAlign.center, boxHeight: 44),
          const SizedBox(height: AppSpacing.s128),
          InfoBanner(text: emailLabel, onTap: onChangeEmail,
            width: _bannerWidth, height: _bannerHeight),
          const SizedBox(height: AppSpacing.xxxl),
          InfoBanner(text: passwordLabel, onTap: onChangePassword,
            width: _bannerWidth, height: _bannerHeight),
          const SizedBox(height: 100),
        ])),
      )),
    ),
  );
}
