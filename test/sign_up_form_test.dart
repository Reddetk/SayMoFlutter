// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/sign_up_form.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 296, child: child))));

/// Frame 229:2624: two 290x57 inputs with 32 between them, 96 to the h3
/// caption, 32 to a 180-wide stack of two 56-high role buttons.
void main() {
  testWidgets('composes fields, caption and two roles', (tester) async {
    await tester.pumpWidget(host(const SignUpForm()));
    expect(find.byType(AppTextField), findsNWidgets(2));
    expect(find.text('Введите имя'), findsOneWidget);
    expect(find.text('Введите фамилию'), findsOneWidget);
    expect(find.text('Продолжить как:'), findsOneWidget);
    expect(find.text('Пациент'), findsOneWidget);
    expect(find.text('Родственник'), findsOneWidget);
  });

  testWidgets('caption is the h3 role and left aligned', (tester) async {
    await tester.pumpWidget(host(const SignUpForm()));
    final caption = tester.widget<Text>(find.text('Продолжить как:'));
    expect(caption.style!.fontSize, 24);
    expect(caption.style!.height! * caption.style!.fontSize!, 32);
    expect(caption.textAlign, TextAlign.start);
  });

  testWidgets('gaps and sizes match the frame', (tester) async {
    await tester.pumpWidget(host(const SignUpForm()));
    final first = tester.getRect(find.byType(AppTextField).at(0));
    final second = tester.getRect(find.byType(AppTextField).at(1));
    final caption = tester.getRect(find.text('Продолжить как:'));
    final patient = tester.getRect(find.byType(AppButton).at(0));
    final relative = tester.getRect(find.byType(AppButton).at(1));

    expect(first.width, 290);
    expect(second.top - first.bottom, 32);
    expect(caption.top - second.bottom, 96);
    expect(patient.top - caption.bottom, 32);
    expect(patient.size, const Size(180, 56));
    expect(relative.size, const Size(180, 56));
    expect(relative.top - patient.bottom, 24);
  });

  testWidgets('role taps report the chosen role', (tester) async {
    final roles = <SignUpRole>[];
    await tester.pumpWidget(host(SignUpForm(onRoleSelected: roles.add)));
    await tester.tap(find.text('Пациент'));
    await tester.tap(find.text('Родственник'));
    await tester.pump();
    expect(roles, [SignUpRole.patient, SignUpRole.relative]);
  });

  testWidgets('field edits leave through callbacks', (tester) async {
    String? first, last;
    await tester.pumpWidget(host(SignUpForm(
      onFirstNameChanged: (v) => first = v,
      onLastNameChanged: (v) => last = v,
    )));
    await tester.enterText(find.byType(TextField).at(0), 'Анна');
    await tester.enterText(find.byType(TextField).at(1), 'Петрова');
    expect(first, 'Анна');
    expect(last, 'Петрова');
  });
}
