// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/password_field.dart';
import 'package:saymo_flutter/features/settings/email_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 519:3275: header at 12/30, two email fields and one password field
/// 289x54 at 51/266, 51/352, 51/438, 'Подтвердить' 187x56 at 102/730.
void main() {
  testWidgets('rows, hints and field kinds match the frame', (tester) async {
    await pumpScreen(tester, const EmailScreen());
    expect(find.text('Изменить email'), findsOneWidget);
    expect(find.text(EmailScreen.oldEmailHint), findsOneWidget);
    expect(find.text(EmailScreen.newEmailHint), findsOneWidget);
    expect(find.text(EmailScreen.passwordHint), findsOneWidget);
    expect(tester.getRect(find.byKey(const Key('email-back'))).topLeft,
        const Offset(12, 30));
    // PasswordField wraps an AppTextField, so pick the two non-obscured email
    // atoms instead of counting all of them.
    final emails = find.byWidgetPredicate(
        (w) => w is AppTextField && !w.obscureText);
    expect(emails, findsNWidgets(2));
    expect(tester.getRect(emails.at(0)).topLeft, const Offset(51, 266));
    expect(tester.getRect(emails.at(0)).size, const Size(289, 54));
    expect(tester.getRect(emails.at(1)).top, 352);
    final password = tester.getRect(find.byType(PasswordField));
    expect(password.topLeft, const Offset(51, 438));
    expect(tester.getRect(find.text('Подтвердить')).top, 746);
  });

  testWidgets('only the password field is obscured', (tester) async {
    await pumpScreen(tester, const EmailScreen());
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields[0].obscureText, isFalse);
    expect(fields[1].obscureText, isFalse);
    expect(fields[2].obscureText, isTrue);
  });

  testWidgets('/settings/security/email route opens the screen', (tester) async {
    await pumpScreen(tester, const EmailScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/security/email');
    await tester.pumpAndSettle();
    expect(find.byType(EmailScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
