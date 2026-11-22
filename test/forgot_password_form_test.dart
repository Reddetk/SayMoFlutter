// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/forgot_password_form.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 289, child: child))));

/// Frame 227:2064: email field 289x54 with the message icon, 32 to a 201x56
/// primary button; no link, unlike the sign-in and verification forms.
void main() {
  testWidgets('renders the email field and the send button', (tester) async {
    await tester.pumpWidget(host(const ForgotPasswordForm()));
    expect(find.text('Введите email'), findsOneWidget);
    expect(find.text('Отправить код'), findsOneWidget);
    expect(find.byType(AppTextField), findsOneWidget);
  });

  testWidgets('message icon sits in the suffix at 24x24', (tester) async {
    await tester.pumpWidget(host(const ForgotPasswordForm()));
    final icon = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(icon.width, 24);
    expect(icon.height, 24);
    final iconRect = tester.getRect(find.byType(SvgPicture));
    final field = tester.getRect(find.byType(AppTextField));
    expect(field.right - iconRect.right, 30);
    expect(iconRect.center.dy, closeTo(field.center.dy, 0.5));
  });

  testWidgets('gaps and sizes match the frame', (tester) async {
    await tester.pumpWidget(host(const ForgotPasswordForm()));
    final field = tester.getRect(find.byType(AppTextField));
    final button = tester.getRect(find.byType(AppButton));
    expect(field.width, 289);
    expect(field.height, 54);
    expect(button.top - field.bottom, 32);
    expect(button.height, 56);
    // Hug width: 137 px of text + 64 of padding = 201 with Inter. The test font
    // is wider than the form, so the button fills 289 there; the exact hug is
    // checked natively. What holds either way: it is centred on the field.
    expect(button.width, lessThanOrEqualTo(289));
    expect(button.center.dx, closeTo(field.center.dx, 0.5));
  });

  testWidgets('typing and submit report their callbacks', (tester) async {
    String? typed;
    var submits = 0;
    await tester.pumpWidget(host(ForgotPasswordForm(
        onEmailChanged: (v) => typed = v, onSubmit: () => submits++)));
    await tester.enterText(find.byType(TextField), 'me@saymo.app');
    expect(typed, 'me@saymo.app');
    await tester.tap(find.byType(AppButton));
    await tester.pump();
    expect(submits, 1);
  });
}
