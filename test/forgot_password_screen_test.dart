// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/features/auth/forgot_password_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen,
    {Size size = const Size(390, 844), double scale = 1}) async {
  await tester.binding.setSurfaceSize(size);
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: MediaQuery(
      data: MediaQueryData(size: size, textScaler: TextScaler.linear(scale)),
      child: screen,
    ),
  ));
}

/// Frame 227:2064, 390x844: content 320 wide at x=35, top 154; back at 34/32.
void main() {
  testWidgets('renders the frame contents', (tester) async {
    await pumpScreen(tester, const ForgotPasswordScreen());
    expect(find.text('Забыли пароль?'), findsOneWidget);
    expect(find.text('Введите email'), findsOneWidget);
    expect(find.text('Отправить код'), findsOneWidget);
    expect(find.byKey(const Key('forgot-back')), findsOneWidget);
  });

  testWidgets('content is 320 wide at x=35, top 154', (tester) async {
    await pumpScreen(tester, const ForgotPasswordScreen());
    final content = tester.getRect(find.byKey(const Key('forgot-content')));
    expect(content.width, 320);
    expect(content.left, closeTo(35, 0.5));
    expect(content.top, closeTo(154, 0.5));
  });

  testWidgets('field and button sit on the frame rows: 356 and 442', (tester) async {
    await pumpScreen(tester, const ForgotPasswordScreen());
    // Frame 227:2064: the title box is 74 while the h2 line is 40.
    expect(tester.getRect(find.byType(AppTextField)).top, 356);
    expect(tester.getRect(find.byType(AppButton)).top, 442);
  });

  testWidgets('title is the h2 role, centred', (tester) async {
    await pumpScreen(tester, const ForgotPasswordScreen());
    final title = tester.widget<Text>(find.text('Забыли пароль?'));
    expect(title.style!.fontSize, 32);
    expect(title.textAlign, TextAlign.center);
  });

  testWidgets('gradient and back match the other auth frames', (tester) async {
    var backs = 0;
    await pumpScreen(tester, ForgotPasswordScreen(onBack: () => backs++));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('forgot-background')),
        matching: find.byType(DecoratedBox)).first);
    final gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors,
        [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface]);
    expect(gradient.stops, const [0.471, 1]);
    final back = tester.getRect(find.byKey(const Key('forgot-back')));
    expect(back.left, 34);
    expect(back.top, 32);
    await tester.tap(find.byKey(const Key('forgot-back')));
    expect(backs, 1);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const ForgotPasswordScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('submit bubbles out of the screen', (tester) async {
    var submits = 0;
    await pumpScreen(tester, ForgotPasswordScreen(onSubmit: () => submits++));
    await tester.tap(find.text('Отправить код'));
    await tester.pump();
    expect(submits, 1);
  });

  testWidgets('/forgot-password route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/forgot-password');
    await tester.pumpAndSettle();
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
