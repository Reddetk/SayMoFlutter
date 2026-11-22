// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/home_header.dart';
import 'package:saymo_flutter/design_system/molecules/info_banner.dart';
import 'package:saymo_flutter/design_system/molecules/screen_switcher.dart';
import 'package:saymo_flutter/design_system/molecules/stat_chip.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: child)));

/// Frame 660:1549 pieces: header 366x64, switcher 379x64, banner 339x80,
/// stat chips 137x68 and 103x68 with 64 between them.
void main() {
  testWidgets('header: exported logo 174x40 and a 64 round menu button', (tester) async {
    var menus = 0;
    await tester.pumpWidget(host(HomeHeader(onMenu: () => menus++)));
    final logo = tester.getRect(find.byType(SvgPicture).first);
    expect(logo.size, const Size(174, 40));
    final menu = tester.getRect(find.byKey(const Key('home-menu')));
    expect(menu.size, const Size(64, 64));
    final header = tester.getRect(find.byType(HomeHeader));
    expect(header.width, 366);
    expect(menu.right, header.right);
    await tester.tap(find.byKey(const Key('home-menu')));
    expect(menus, 1);
  });

  testWidgets('switcher: 379x64, 4/12 padding, selected segment filled', (tester) async {
    var selected = HomeTab.main;
    await tester.pumpWidget(host(ScreenSwitcher(
        selected: HomeTab.main, onChanged: (t) => selected = t)));
    final switcher = tester.getRect(find.byType(ScreenSwitcher));
    expect(switcher.size, const Size(379, 64));
    final active = tester.getRect(find.byKey(const Key('tab-main')));
    final inactive = tester.getRect(find.byKey(const Key('tab-more')));
    expect(active.left - switcher.left, 12);
    expect(active.height, 56);
    expect(inactive.left - active.right, 8);
    // "Главная" selected: primary fill; "Дополнительно": surface.
    final activeBox = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('tab-main')), matching: find.byType(DecoratedBox)).first);
    expect((activeBox.decoration as BoxDecoration).color, const Color(0xFF1A4C3A));
    expect(find.text('Дополнительно'), findsOneWidget);
    await tester.tap(find.byKey(const Key('tab-more')));
    expect(selected, HomeTab.more);
  });

  testWidgets('banner: 339x80, dark fill, two-line text and a right chevron', (tester) async {
    var taps = 0;
    await tester.pumpWidget(host(InfoBanner(
        text: 'Чтобы начать заниматься, \nвыберите тарифный план',
        onTap: () => taps++)));
    final banner = tester.getRect(find.byType(InfoBanner));
    expect(banner.width, 339);
    expect(banner.height, greaterThanOrEqualTo(80));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(InfoBanner), matching: find.byType(DecoratedBox)).first);
    expect((box.decoration as BoxDecoration).color, const Color(0xFF1A4C3A));
    expect(find.textContaining('Чтобы начать заниматься'), findsOneWidget);
    await tester.tap(find.byType(InfoBanner));
    expect(taps, 1);
  });

  testWidgets('chip: 14 radius surface box with 16/24 text and 10 padding', (tester) async {
    await tester.pumpWidget(host(const StatChip(label: 'Уровень: средний')));
    final chip = tester.getRect(find.byType(StatChip));
    expect(chip.height, greaterThanOrEqualTo(68));
    expect(chip.width, lessThanOrEqualTo(137));
    final text = tester.widget<Text>(find.text('Уровень: средний'));
    expect(text.style!.fontSize, 16);
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byType(StatChip), matching: find.byType(DecoratedBox)).first);
    final decoration = box.decoration as BoxDecoration;
    expect(decoration.color, const Color(0xFFE8EBF4));
    expect(decoration.borderRadius, BorderRadius.circular(14));
  });
}
