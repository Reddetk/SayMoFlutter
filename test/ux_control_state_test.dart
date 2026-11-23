// ignore_for_file: deprecated_member_use
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/features/settings/password_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';

/// UX audit hook 3: an action without a handler must look and behave disabled,
/// not swallow the tap silently; a focused field must show the focus affordance.
void main() {
  Widget host(Widget child) => MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: Scaffold(body: Center(child: child)));

  testWidgets('button without a handler is disabled', (tester) async {
    await tester.pumpWidget(host(
        const AppButton(label: 'Вход', onPressed: null)));
    final textButton = tester.widget<TextButton>(find.byType(TextButton));
    expect(textButton.onPressed, isNull);

    final material = tester.widget<Material>(find.descendant(
        of: find.byType(TextButton), matching: find.byType(Material)).first);
    expect(material.color, FigmaTokens.colorBackgroundDisabled);

    await tester.tap(find.byType(TextButton));
    await tester.pump();
    expect(tester.takeException(), isNull);
  });

  testWidgets('focused field draws the focus outline', (tester) async {
    await tester.pumpWidget(host(const SizedBox(
        width: 290, child: AppTextField(hintText: 'Введите email'))));
    await tester.tap(find.byType(TextField));
    await tester.pump();

    final bordered = find.descendant(
      of: find.byType(AppTextField),
      matching: find.byWidgetPredicate((widget) {
        final decoration = widget is DecoratedBox ? widget.decoration : null;
        return decoration is BoxDecoration && decoration.border != null;
      }),
    );
    expect(bordered, findsOneWidget);
    final decoration = tester.widget<DecoratedBox>(bordered).decoration as BoxDecoration;
    expect(decoration.border!.top.color, FigmaTokens.colorBorderFocus);
  });

  testWidgets('sign-in asks for the email keyboard and autofill', (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(loadFonts: false),
        home: const SignInScreen()));
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(2));

    expect(fields[0].keyboardType, TextInputType.emailAddress);
    expect(fields[0].autocorrect, isFalse);
    expect(fields[0].autofillHints, contains(AutofillHints.email));
    expect(fields[0].textInputAction, TextInputAction.next);

    expect(fields[1].obscureText, isTrue);
    expect(fields[1].autofillHints, contains(AutofillHints.password));
    expect(fields[1].textInputAction, TextInputAction.done);
    expect(find.byKey(const Key('password-visibility')), findsOneWidget);
  });

  testWidgets('password change offers old, new and repeated autofill',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(loadFonts: false),
        home: const PasswordScreen()));
    final fields = tester.widgetList<TextField>(find.byType(TextField)).toList();
    expect(fields, hasLength(3));
    expect(fields[0].autofillHints, contains(AutofillHints.password));
    expect(fields[1].autofillHints, contains(AutofillHints.newPassword));
    expect(fields[2].autofillHints, contains(AutofillHints.newPassword));
  });
}
