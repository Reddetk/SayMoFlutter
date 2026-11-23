// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/password_field.dart';
import 'package:saymo_flutter/features/settings/password_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 519:3237: header at 12/30, 298x72 hint at 46/234, three 289x54
/// password fields at 51/338, 51/424, 51/510 and 'Подтвердить' at 102/730.
void main() {
  testWidgets('rows and texts match the frame', (tester) async {
    await pumpScreen(tester, const PasswordScreen());
    expect(find.text('Изменить пароль'), findsOneWidget);
    expect(find.text(PasswordScreen.subtitle), findsOneWidget);
    expect(find.text('Старый пароль'), findsOneWidget);
    expect(find.text('Новый пароль'), findsNWidgets(2));
    expect(tester.getRect(find.byKey(const Key('password-back'))).topLeft,
        const Offset(12, 30));
    expect(tester.getRect(find.text(PasswordScreen.subtitle)).top, 234);
    final fields = find.byType(PasswordField);
    expect(fields, findsNWidgets(3));
    expect(tester.getRect(fields.at(0)).topLeft, const Offset(51, 338));
    expect(tester.getRect(fields.at(0)).size, const Size(289, 54));
    expect(tester.getRect(fields.at(1)).top, 424);
    expect(tester.getRect(fields.at(2)).top, 510);
    final button = tester.getRect(find.byType(InkWell).last);
    expect(button.height, greaterThan(0));
    expect(tester.getRect(find.text('Подтвердить')).top, 746);
  });

  testWidgets('all three fields start obscured', (tester) async {
    await pumpScreen(tester, const PasswordScreen());
    for (final field in tester.widgetList<TextField>(find.byType(TextField))) {
      expect(field.obscureText, isTrue);
    }
  });

  testWidgets('/settings/security/password route opens the screen', (tester) async {
    await pumpScreen(tester, const PasswordScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/security/password');
    await tester.pumpAndSettle();
    expect(find.byType(PasswordScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
