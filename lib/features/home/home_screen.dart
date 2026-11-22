// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/home_header.dart';
import '../../design_system/molecules/info_banner.dart';
import '../../design_system/molecules/screen_switcher.dart';
import '../../design_system/molecules/stat_chip.dart';

/// Home, stage 1 of frame 660:1549 (390x844): header, tab switcher, tariff
/// banner and the two counters.
///
/// The lesson map below (path vector 660:1632, active/completed lesson nodes)
/// is a separate stage: it needs the exported path and the lesson molecules,
/// and is tracked in docs/plans/home-new-user.md.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, this.tab = HomeTab.main, this.onMenu,
      this.onTabChanged, this.onBannerTap});
  final HomeTab tab;
  final VoidCallback? onMenu;
  final ValueChanged<HomeTab>? onTabChanged;
  final VoidCallback? onBannerTap;

  static const bannerText = 'Чтобы начать заниматься, \nвыберите тарифный план';

  static const _contentTop = 30.0;
  static const _maxWidth = 390.0;
  static const _headerToBanner = AppSpacing.xxxl;   // 64
  static const _bannerToStats = AppSpacing.s128;    // 128
  static const _logoToSwitcher = 12.0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: DecoratedBox(
      key: const Key('home-background'),
      decoration: const BoxDecoration(gradient: LinearGradient(
        begin: Alignment.topCenter, end: Alignment.bottomCenter,
        colors: [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface],
        stops: [0.471, 1],
      )),
      child: LayoutBuilder(builder: (context, viewport) {
        return SingleChildScrollView(child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: viewport.maxHeight),
          child: Align(alignment: Alignment.topCenter, child: Padding(
            padding: const EdgeInsets.only(top: _contentTop),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxWidth),
              child: Column(key: const Key('home-content'),
                mainAxisSize: MainAxisSize.min, children: [
                HomeHeader(onMenu: onMenu),
                const SizedBox(height: _logoToSwitcher),
                ScreenSwitcher(selected: tab, onChanged: onTabChanged),
                const SizedBox(height: _headerToBanner),
                InfoBanner(text: bannerText, onTap: onBannerTap),
                const SizedBox(height: _bannerToStats),
                const Wrap(alignment: WrapAlignment.center, spacing: 64,
                  runSpacing: 16, children: [
                  StatChip(label: '6/16 занятий выполнено', width: 137),
                  StatChip(label: 'Уровень: средний', width: 103),
                ]),
              ]),
            ),
          )),
        ));
      }),
    ),
  );
}
