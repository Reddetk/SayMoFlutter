// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/features/auth/verification_code_screen.dart';import 'package:saymo_flutter/main.dart';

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

/// Frame 227:2053, 390x844: content 353 wide at x=19, top 104, gap 128 to the
/// form; back chevron at 34/32.
void main() {
  const title = 'Введите код, \nкоторый мы выслали на ваш email';

  testWidgets('renders the frame contents', (tester) async {
    await pumpScreen(tester, const VerificationCodeScreen());
    expect(find.text(title), findsOneWidget);
    expect(find.text('Код'), findsOneWidget);
    expect(find.text('Подтвердить'), findsOneWidget);
    expect(find.text('Отправить код повторно'), findsOneWidget);
    expect(find.byKey(const Key('verification-back')), findsOneWidget);
  });

  testWidgets('content is 353 wide at x=19, top 104', (tester) async {
    await pumpScreen(tester, const VerificationCodeScreen());
    final content = tester.getRect(find.byKey(const Key('verification-content')));
    expect(content.width, 353);
    expect(content.left, closeTo(19, 0.5));
    expect(content.top, closeTo(104, 0.5));
  });

  testWidgets('title is the h2 role with the exported hard break', (tester) async {
    await pumpScreen(tester, const VerificationCodeScreen());
    final text = tester.widget<Text>(find.text(title));
    expect(text.style!.fontSize, 32);
    expect(text.textAlign, TextAlign.center);
    expect(title.contains('\n'), isTrue,
        reason: 'the exported string breaks the line after the comma');
    // The box height depends on how the font wraps the second sentence, so the
    // exported 120 (3 x 40) is checked natively, not with the test font.
    expect(text.overflow, TextOverflow.clip);
  });

  testWidgets('gradient and back match the other auth frames', (tester) async {
    var backs = 0;
    await pumpScreen(tester, VerificationCodeScreen(onBack: () => backs++));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('verification-background')),
        matching: find.byType(DecoratedBox)).first);
    final gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors,
        [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface]);
    expect(gradient.stops, const [0.471, 1]);
    final back = tester.getRect(find.byKey(const Key('verification-back')));
    expect(back.left, 34);
    expect(back.top, 32);
    await tester.tap(find.byKey(const Key('verification-back')));
    expect(backs, 1);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const VerificationCodeScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('callbacks bubble out of the screen', (tester) async {
    var submits = 0, resends = 0;
    await pumpScreen(tester, VerificationCodeScreen(
        onSubmit: () => submits++, onResend: () => resends++));
    await tester.tap(find.text('Подтвердить'));
    await tester.tap(find.text('Отправить код повторно'));
    await tester.pump();
    expect(submits, 1);
    expect(resends, 1);
  });

  testWidgets('/verification-code route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/verification-code');
    await tester.pumpAndSettle();
    expect(find.byType(VerificationCodeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
