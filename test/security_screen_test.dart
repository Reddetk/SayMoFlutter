// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/info_banner.dart';
import 'package:saymo_flutter/features/settings/security_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 519:3205: header at 12/30, two 249x76 dark banners at 71/298 and
/// 71/438 with 64 between them.
void main() {
  testWidgets('rows and banners match the frame', (tester) async {
    await pumpScreen(tester, const SecurityScreen());
    expect(find.text('Безопасность'), findsOneWidget);
    expect(find.text('Изменить email'), findsOneWidget);
    expect(find.text('Изменить пароль'), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('security-back'))).topLeft,
        const Offset(12, 30));
    final banners = find.byType(InfoBanner);
    expect(banners, findsNWidgets(2));
    expect(tester.getRect(banners.at(0)).topLeft, const Offset(70.5, 298));
    expect(tester.getRect(banners.at(0)).size, const Size(249, 76));
    expect(tester.getRect(banners.at(1)).top, 438);
  });

  testWidgets('banner taps report their own action', (tester) async {
    var email = 0, password = 0;
    await pumpScreen(tester, SecurityScreen(
        onChangeEmail: () => email++, onChangePassword: () => password++));
    await tester.tap(find.text('Изменить email'));
    await tester.tap(find.text('Изменить пароль'));
    expect(email, 1);
    expect(password, 1);
  });

  testWidgets('/settings/security route opens the screen', (tester) async {
    await pumpScreen(tester, const SecurityScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/security');
    await tester.pumpAndSettle();
    expect(find.byType(SecurityScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
