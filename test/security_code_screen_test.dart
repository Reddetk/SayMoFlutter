// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';
import 'package:saymo_flutter/features/settings/security_code_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 519:3690: header at 12/30, three-line title in a 160 box at 38/126,
/// code field 289x54 at 51/350, 'Подтвердить' 187x56 at 102/436, resend link at
/// 85/512 centred in 220.
void main() {
  testWidgets('rows and texts match the frame', (tester) async {
    await pumpScreen(tester, const SecurityCodeScreen());
    expect(find.text(SecurityCodeScreen.title), findsOneWidget);
    expect(find.text('Код'), findsOneWidget);
    expect(find.text('Подтвердить'), findsOneWidget);
    expect(find.text('Отправить код повторно'), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('security-code-back'))).topLeft,
        const Offset(12, 30));
    final field = tester.getRect(find.byType(AppTextField));
    expect(field.topLeft, const Offset(51, 350));
    expect(field.size, const Size(289, 54));
    expect(tester.getRect(find.text('Подтвердить')).top, 452);
    final link = tester.getRect(find.byType(TextLink));
    expect(link.top, 512);
    expect(link.width, 220);
    expect(tester.getRect(find.text('Отправить код повторно')).center.dx,
        closeTo(link.center.dx, 0.5));
  });

  testWidgets('callbacks report confirm and resend', (tester) async {
    var confirms = 0, resends = 0;
    await pumpScreen(tester, SecurityCodeScreen(
        onConfirm: () => confirms++, onResend: () => resends++));
    await tester.tap(find.text('Подтвердить'));
    await tester.tap(find.text('Отправить код повторно'));
    expect(confirms, 1);
    expect(resends, 1);
  });

  testWidgets('/settings/security/verification route opens the screen', (tester) async {
    await pumpScreen(tester, const SecurityCodeScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/security/verification');
    await tester.pumpAndSettle();
    expect(find.byType(SecurityCodeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
