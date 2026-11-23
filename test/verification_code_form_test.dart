// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/verification_code_form.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 289, child: child))));

/// Frame 227:2053: field 289x54 with the https icon, 32 to the primary button,
/// 20 to the resend link, which is centred.
void main() {
  testWidgets('renders the code field, the button and the resend link', (tester) async {
    await tester.pumpWidget(host(const VerificationCodeForm()));
    expect(find.text('Код'), findsOneWidget);
    expect(find.text('Подтвердить'), findsOneWidget);
    expect(find.text('Отправить код повторно'), findsOneWidget);
  });

  testWidgets('the https icon sits in the field suffix at 24x24', (tester) async {
    await tester.pumpWidget(host(const VerificationCodeForm()));
    final icon = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(icon.width, 24);
    expect(icon.height, 24);
    final iconRect = tester.getRect(find.byType(SvgPicture));
    final field = tester.getRect(find.byType(AppTextField));
    expect(field.right - iconRect.right, 30);
    expect(iconRect.center.dy, closeTo(field.center.dy, 0.5));
  });

  testWidgets('gaps and sizes match the frame', (tester) async {
    await tester.pumpWidget(host(const VerificationCodeForm()));
    final field = tester.getRect(find.byType(AppTextField));
    final button = tester.getRect(find.byType(AppButton));
    final link = tester.getRect(find.text('Отправить код повторно'));
    expect(field.width, 289);
    expect(field.height, 54);
    expect(button.top - field.bottom, 32);
    expect(button.height, 56);
    expect(button.width, lessThan(289));
    expect(link.top - button.bottom, 20);
    expect(link.center.dx, closeTo(field.center.dx, 0.5));
  });

  testWidgets('callbacks report submit, resend and typing', (tester) async {
    var submits = 0, resends = 0;
    String? typed;
    await tester.pumpWidget(host(VerificationCodeForm(
      onSubmit: () => submits++,
      onResend: () => resends++,
      onChanged: (v) => typed = v,
    )));
    await tester.enterText(find.byType(TextField), '123456');
    expect(typed, '123456');
    await tester.tap(find.text('Подтвердить'));
    await tester.pump();
    expect(submits, 1);
    await tester.tap(find.text('Отправить код повторно'));
    await tester.pump();
    expect(resends, 1);
  });
}
