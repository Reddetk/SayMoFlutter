// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/home_header.dart';
import '../../design_system/molecules/glass_bar.dart';
import '../../design_system/molecules/info_banner.dart';
import '../../design_system/molecules/lesson_map.dart';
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
      this.onTabChanged, this.onBannerTap, this.onLesson, this.onHelp});
  final HomeTab tab;
  final VoidCallback? onMenu;
  final ValueChanged<HomeTab>? onTabChanged;
  final VoidCallback? onBannerTap;
  final ValueChanged<String>? onLesson;
  final VoidCallback? onHelp;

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
              // The map is absolute art over the flow, as in the frame: it
              // starts at y=475, i.e. 445 below the 30 px content top.
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 816),
                child: Stack(children: [
                Column(key: const Key('home-content'),
                mainAxisSize: MainAxisSize.min, children: [
                HomeHeader(onMenu: onMenu),
                const SizedBox(height: _logoToSwitcher),
                ScreenSwitcher(selected: tab, onChanged: onTabChanged),
                const SizedBox(height: _headerToBanner),
                InfoBanner(text: bannerText, onTap: onBannerTap),
                const SizedBox(height: _bannerToStats),
                const Wrap(alignment: WrapAlignment.center, spacing: AppSpacing.xxxl,
                  runSpacing: AppSpacing.md, children: [
                  StatChip(label: '6/16 занятий выполнено', width: 137),
                  StatChip(label: 'Уровень: средний', width: 103),
                ]),
                const SizedBox(height: AppSpacing.md),
                // Frame 660:1631: the white band the map art sits on.
                Container(height: 320, color: FigmaTokens.colorWhite0),
              ]),
                // Frame 660:1549: the art layer is absolute, top 475.
                Positioned(left: 0, top: LessonMap.top - _contentTop,
                  child: LessonMap(onLesson: onLesson, onHelp: onHelp)),
                // Frame 660:1634: glass strip over the banner, 18/305.
                const Positioned(left: 18, top: 275, child: GlassBar()),
              ])),
            ),
          )),
        ));
      }),
    ),
  );
}
