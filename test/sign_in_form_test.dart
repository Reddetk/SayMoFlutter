// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_dimensions.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/sign_in_form.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 318, child: child))));

TextField fieldWith(WidgetTester tester, String hint) => tester.widget<TextField>(
    find.descendant(of: find.byType(AppTextField), matching: find.byType(TextField))
        .at(hint == 'Введите email' ? 0 : 1));

/// Frame 227:1974: two 290x54 inputs, "Забыли пароль?", then primary "Вход"
/// and a 318-wide secondary button, gaps 32 and 96.
void main() {
  testWidgets('composes the frame contents', (tester) async {
    await tester.pumpWidget(host(const SignInForm()));
    expect(find.byType(AppTextField), findsNWidgets(2));
    expect(find.text('Введите email'), findsOneWidget);
    expect(find.text('Введите пароль'), findsOneWidget);
    expect(find.text('Забыли пароль?'), findsOneWidget);
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Войти через Google аккаунт'), findsOneWidget);
  });

  testWidgets('password starts obscured and the toggle reveals it', (tester) async {
    await tester.pumpWidget(host(const SignInForm()));
    expect(fieldWith(tester, 'Введите пароль').obscureText, isTrue);
    await tester.tap(find.byKey(const Key('password-visibility')));
    await tester.pump();
    expect(fieldWith(tester, 'Введите пароль').obscureText, isFalse);
    await tester.tap(find.byKey(const Key('password-visibility')));
    await tester.pump();
    expect(fieldWith(tester, 'Введите пароль').obscureText, isTrue);
  });

  testWidgets('the toggle is announced as a button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const SignInForm()));
    final node = tester.getSemantics(find.byKey(const Key('password-visibility')));
    expect(node.getSemanticsData().flagsCollection.isButton, isTrue);
    expect(node.label, 'Показать пароль');
    handle.dispose();
  });

  testWidgets('every control reports its own callback', (tester) async {
    var submits = 0, forgot = 0, google = 0;
    await tester.pumpWidget(host(SignInForm(
      onSubmit: () => submits++,
      onForgotPassword: () => forgot++,
      onGoogle: () => google++,
    )));
    await tester.tap(find.text('Забыли пароль?'));
    await tester.tap(find.byType(TextButton).at(0));
    await tester.tap(find.byType(TextButton).at(1));
    await tester.pump();
    expect(forgot, 1);
    expect(submits, 1);
    expect(google, 1);
  });

  testWidgets('typed values leave the form through callbacks', (tester) async {
    String? email, password;
    await tester.pumpWidget(host(SignInForm(
      onEmailChanged: (v) => email = v,
      onPasswordChanged: (v) => password = v,
    )));
    await tester.enterText(find.byType(TextField).at(0), 'me@saymo.app');
    await tester.enterText(find.byType(TextField).at(1), 'secret');
    expect(email, 'me@saymo.app');
    expect(password, 'secret');
  });

  testWidgets('widths follow the frame: secondary fills 318, primary hugs', (tester) async {
    await tester.pumpWidget(host(const SignInForm()));
    final secondary = tester.getSize(find.byType(TextButton).at(1));
    expect(secondary.width, 318);
    // Height is asserted as a floor: the test font (Ahem) is wider than Inter
    // and wraps the long Google label.
    expect(secondary.height, greaterThanOrEqualTo(AppControlSize.buttonHeight));
    final primary = tester.getSize(find.byType(TextButton).at(0));
    expect(primary.width, lessThan(318));
    expect(primary.height, greaterThanOrEqualTo(AppControlSize.buttonHeight));
  });

  testWidgets('gaps and link placement match the frame', (tester) async {
    await tester.pumpWidget(host(const SignInForm()));
    final form = tester.getRect(find.byType(SignInForm));
    final email = tester.getRect(find.byType(AppTextField).at(0));
    final password = tester.getRect(find.byType(AppTextField).at(1));
    // The link is a 31 px box (frame 227:1974) around a 24 px line.
    final link = tester.getRect(find.byType(TextLink));
    final primary = tester.getRect(find.byType(TextButton).at(0));
    final secondary = tester.getRect(find.byType(TextButton).at(1));

    // Frame numbers, as literals: 32 between fields, 20 to the link, 96 before
    // the buttons, 32 between them.
    expect(password.top - email.bottom, 32);
    expect(link.top - password.bottom, 20);
    expect(link.height, 31);
    expect(primary.top - link.bottom, 96);
    expect(secondary.top - primary.bottom, 32);
    // Fields are 290 wide inside the 318 form, i.e. inset by 14 each side.
    expect(email.width, 290);
    expect(email.left - form.left, 14);
    expect(link.right, form.right - 14);
  });

  testWidgets('a long label stays on a single line, as in the frame', (tester) async {
    await tester.pumpWidget(host(const SignInForm()));
    final secondary = find.byType(TextButton).at(1);
    // frame 227:1974: the Google button is 318x56 with one line of text.
    expect(tester.getSize(secondary).height, AppControlSize.buttonHeight);
  });

  testWidgets('narrow width and 2x text do not overflow', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Scaffold(body: MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(2)),
        // The screen scrolls; the form itself may be taller than the viewport.
        child: SingleChildScrollView(
            child: Center(child: SizedBox(width: 240, child: SignInForm()))),
      )),
    ));
    expect(tester.takeException(), isNull);
  });
}
