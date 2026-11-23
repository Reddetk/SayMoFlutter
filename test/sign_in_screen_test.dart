// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/auth_intro.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';

/// The frame is 390x844, so the tests set the surface instead of trusting the
/// default 800x600 test window.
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

/// Frame 227:1974, 390x844: gradient background, back chevron at 34/32,
/// content column 318 wide starting at top 94.
void main() {
  testWidgets('renders the frame contents', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    expect(find.text('SAY   MO.'), findsOneWidget);
    expect(find.text('С возвращением!'), findsOneWidget);
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Войти через Google аккаунт'), findsOneWidget);
    expect(find.byKey(const Key('sign-in-back')), findsOneWidget);
  });

  testWidgets('background is the exported two-stop gradient', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('sign-in-background')),
        matching: find.byType(DecoratedBox)).first);
    final gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [
      FigmaTokens.colorBackgroundPrimary,
      FigmaTokens.colorBackgroundSurface,
    ]);
    expect(gradient.stops, const [0.471, 1]);
    expect(gradient.begin, Alignment.topCenter);
    expect(gradient.end, Alignment.bottomCenter);
  });

  testWidgets('content is 318 wide, starts at 94 and is centred in 390', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    final content = tester.getRect(find.byKey(const Key('sign-in-content')));
    expect(content.width, 318);
    expect(content.center.dx, closeTo(195, 0.5));
    expect(content.top, closeTo(94, 0.5));
  });

  testWidgets('controls sit on the frame rows: primary 607, secondary 695', (tester) async {
    await pumpScreen(tester, SignInScreen(onSubmit: () {}, onGoogle: () {}));
    // Frame 227:1974: wordmark box 67, title box 31, link box 31.
    final primary = tester.getRect(find.byType(AppButton).at(0));
    final secondary = tester.getRect(find.byType(AppButton).at(1));
    expect(primary.top, 607);
    expect(secondary.top, 695);
  });

  testWidgets('content keeps 318 on a wide window instead of stretching', (tester) async {
    await pumpScreen(tester, const SignInScreen(), size: const Size(900, 900));
    expect(tester.getSize(find.byKey(const Key('sign-in-content'))).width, 318);
    expect(tester.takeException(), isNull);
  });

  testWidgets('back button sits at the frame position and reports taps', (tester) async {
    var backs = 0;
    await pumpScreen(tester, SignInScreen(onBack: () => backs++));
    final back = tester.getRect(find.byKey(const Key('sign-in-back')));
    expect(back.left, 34);
    expect(back.top, 32);
    await tester.tap(find.byKey(const Key('sign-in-back')));
    expect(backs, 1);
  });

  testWidgets('screen scrolls instead of overflowing at 2x text', (tester) async {
    await pumpScreen(tester, const SignInScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
    await tester.drag(find.byType(SingleChildScrollView), const Offset(0, -300));
    await tester.pumpAndSettle();
    expect(find.text('Войти через Google аккаунт'), findsOneWidget);
  });

  testWidgets('wordmark and title keep their exported boxes', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    // Frame 227:1974: wordmark box 67 (line 72), title box 31 (line 40). The
    // box wins, so the widget is 67 and the glyphs paint at their own size.
    Rect boxOf(String text) => tester.getRect(
        find.ancestor(of: find.text(text), matching: find.byType(AppText)));
    expect(boxOf('SAY   MO.').height, AuthIntro.wordmarkBoxHeight);
    expect(boxOf('С возвращением!').height, 31);
  });

  testWidgets('buttons use the enabled palette when handlers exist', (tester) async {
    await pumpScreen(tester, SignInScreen(onSubmit: () {}, onGoogle: () {}));
    final primary = tester.widget<TextButton>(find.byType(TextButton).at(0));
    final secondary = tester.widget<TextButton>(find.byType(TextButton).at(1));
    expect(primary.style!.backgroundColor!.resolve({}),
        FigmaTokens.colorButtonBgDefault);
    expect(secondary.style!.backgroundColor!.resolve({}),
        FigmaTokens.colorButtonSecondaryBgDefault);
  });

  testWidgets('without handlers the same buttons render disabled', (tester) async {
    await pumpScreen(tester, const SignInScreen());
    final primary = tester.widget<TextButton>(find.byType(TextButton).at(0));
    expect(primary.style!.backgroundColor!.resolve({WidgetState.disabled}),
        FigmaTokens.colorBackgroundDisabled);
  });

  testWidgets('form callbacks bubble to the screen callbacks', (tester) async {
    var submits = 0, google = 0, forgot = 0;
    await pumpScreen(tester, SignInScreen(
      onSubmit: () => submits++,
      onGoogle: () => google++,
      onForgotPassword: () => forgot++,
    ));
    // Tap the atoms, not their glyphs: an overflowing label centre is not a
    // reliable hit target, while the button box is.
    // The test font (Ahem) is wider than Inter, so the column is taller than
    // the 844 viewport here and the last button needs a scroll.
    for (final target in [
      find.text('Забыли пароль?'),
      find.byType(AppButton).at(0),
      find.byType(AppButton).at(1),
    ]) {
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      await tester.tap(target);
      await tester.pump();
    }
    expect(forgot, 1);
    expect(submits, 1);
    expect(google, 1);
  });
}
