// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/auth/sign_up_screen.dart';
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

/// Frame 229:2624, 390x844: gradient, back at 34/32, content 296 wide at top 84.
void main() {
  testWidgets('renders the frame contents', (tester) async {
    await pumpScreen(tester, const SignUpScreen());
    expect(find.text('SAY   MO.'), findsOneWidget);
    expect(find.text('Добро пожаловать!'), findsOneWidget);
    expect(find.text('Продолжить как:'), findsOneWidget);
    expect(find.byKey(const Key('sign-up-back')), findsOneWidget);
  });

  testWidgets('content is 296 wide at top 84, centred', (tester) async {
    await pumpScreen(tester, const SignUpScreen());
    final content = tester.getRect(find.byKey(const Key('sign-up-content')));
    expect(content.width, 296);
    expect(content.top, closeTo(84, 0.5));
    expect(content.center.dx, closeTo(195, 0.5));
  });

  testWidgets('gradient is the same exported two-stop gradient', (tester) async {
    await pumpScreen(tester, const SignUpScreen());
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('sign-up-background')),
        matching: find.byType(DecoratedBox)).first);
    final gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors, [
      FigmaTokens.colorBackgroundPrimary,
      FigmaTokens.colorBackgroundSurface,
    ]);
    expect(gradient.stops, const [0.471, 1]);
  });

  testWidgets('back sits at 34/32 and reports taps', (tester) async {
    var backs = 0;
    await pumpScreen(tester, SignUpScreen(onBack: () => backs++));
    final back = tester.getRect(find.byKey(const Key('sign-up-back')));
    expect(back.left, 34);
    expect(back.top, 32);
    await tester.tap(find.byKey(const Key('sign-up-back')));
    expect(backs, 1);
  });

  testWidgets('role buttons sit on the frame rows: 625 and 705', (tester) async {
    await pumpScreen(tester, const SignUpScreen());
    // Frame 229:2624: the wordmark box is 67, not the 72 of the h1 line.
    expect(tester.getRect(find.byType(AppButton).at(0)).top, 625);
    expect(tester.getRect(find.byType(AppButton).at(1)).top, 705);
  });

  testWidgets('title stays on one line, as the frame shows', (tester) async {
    await pumpScreen(tester, const SignUpScreen());
    // Frame 229:2624 puts the 302-wide title in one 40 px line; a wrap would
    // push the role buttons 40 px down.
    expect(tester.getSize(find.text('Добро пожаловать!')).height, 40);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const SignUpScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('role callbacks bubble out of the screen', (tester) async {
    final roles = <SignUpRole>[];
    await pumpScreen(tester, SignUpScreen(onRoleSelected: roles.add));
    await tester.tap(find.text('Пациент'));
    await tester.pump();
    expect(roles, [SignUpRole.patient]);
  });

  testWidgets('/sign-up route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsNothing);
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/sign-up');
    await tester.pumpAndSettle();
    expect(find.byType(SignUpScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('/sign-in route opens the screen too', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/sign-in');
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
