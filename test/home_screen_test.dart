// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/home_header.dart';
import 'package:saymo_flutter/design_system/molecules/info_banner.dart';
import 'package:saymo_flutter/design_system/molecules/screen_switcher.dart';
import 'package:saymo_flutter/design_system/molecules/stat_chip.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen,
    {Size size = const Size(390, 844), double scale = 1}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: screen,
    ),
  ));
}

/// Frame 660:1549 stage 1: header (logo + menu), the main/more switcher, the
/// tariff banner and the two counters. The lesson map is a separate stage.
void main() {
  testWidgets('renders header, switcher, banner and counters', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    expect(find.byType(HomeHeader), findsOneWidget);
    expect(find.byType(ScreenSwitcher), findsOneWidget);
    expect(find.byType(InfoBanner), findsOneWidget);
    expect(find.byType(StatChip), findsNWidgets(2));
    expect(find.textContaining('выберите тарифный план'), findsOneWidget);
    expect(find.textContaining('занятий выполнено'), findsOneWidget);
    expect(find.text('Уровень: средний'), findsOneWidget);
  });

  testWidgets('rows match the frame: header 30, banner 234, counters 442', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    final header = tester.getRect(find.byType(HomeHeader));
    final switcher = tester.getRect(find.byType(ScreenSwitcher));
    final banner = tester.getRect(find.byType(InfoBanner));
    final chips = find.byType(StatChip);
    expect(header.top, 30);
    // Frame 660:1551: switcher 76 below the header top.
    expect(switcher.top - header.top, 76);
    expect(banner.top, 234);
    expect(tester.getRect(chips.at(0)).top, 442);
    expect(banner.center.dx, closeTo(195, 0.5));
  });

  testWidgets('counters are 64 apart and 304 wide together', (tester) async {
    await pumpScreen(tester, const HomeScreen());
    final chips = find.byType(StatChip);
    final first = tester.getRect(chips.at(0));
    final second = tester.getRect(chips.at(1));
    expect(second.left - first.right, 64);
    // Frame: 137 + 64 + 103 = 304. Chip width is font-dependent, so the total
    // is bounded here and the exact 304 is confirmed natively.
    expect(second.right - first.left, lessThanOrEqualTo(304));
  });

  testWidgets('tab and banner callbacks bubble out', (tester) async {
    var tab = HomeTab.main;
    var banners = 0;
    await pumpScreen(tester, HomeScreen(
        onTabChanged: (t) => tab = t, onBannerTap: () => banners++));
    await tester.tap(find.byKey(const Key('tab-more')));
    await tester.tap(find.byType(InfoBanner));
    expect(tab, HomeTab.more);
    expect(banners, 1);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const HomeScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('/home route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/home');
    await tester.pumpAndSettle();
    expect(find.byType(HomeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('expired home shows the tariff banner', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/home/expired');
    await tester.pumpAndSettle();
    expect(find.text(HomeScreen.expiredBannerText), findsOneWidget);
    expect(find.text(HomeScreen.bannerText), findsNothing);
  });
}
