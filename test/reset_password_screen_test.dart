// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/auth/reset_password_screen.dart';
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

/// Frame 227:2077, 390x844: content 315 at x=38, top 105; title box 150; two
/// password fields 289x54 with 32 between them, 32 to a 163x56 button.
void main() {
  const title = 'Придумайте новый пароль и введите его дважды';

  testWidgets('renders the frame contents', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen());
    expect(find.text(title), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(2));
    expect(find.text('Сохранить'), findsOneWidget);
    expect(find.byKey(const Key('reset-back')), findsOneWidget);
  });

  testWidgets('content is 315 wide at x=38, top 105', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen());
    final content = tester.getRect(find.byKey(const Key('reset-content')));
    expect(content.width, 315);
    expect(content.left, closeTo(38, 0.5));
    expect(content.top, closeTo(105, 0.5));
  });

  testWidgets('title box is the exported 150', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen());
    final box = tester.getRect(
        find.ancestor(of: find.text(title), matching: find.byType(AppText)));
    expect(box.height, 150);
  });

  testWidgets('fields and button sit on the frame rows: 351, 437, 523', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen());
    final fields = find.byType(AppTextField);
    expect(tester.getRect(fields.at(0)).top, 351);
    expect(tester.getRect(fields.at(1)).top, 437);
    expect(tester.getRect(find.byType(AppButton)).top, 523);
  });

  testWidgets('both fields are obscured and toggle independently', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen());
    final toggles = find.byKey(const Key('password-visibility'));
    expect(toggles, findsNWidgets(2));
    await tester.tap(toggles.at(0));
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).at(0)).obscureText, isFalse);
    expect(tester.widget<TextField>(find.byType(TextField).at(1)).obscureText, isTrue);
  });

  testWidgets('gradient, back and 2x scroll', (tester) async {
    var backs = 0;
    await pumpScreen(tester, ResetPasswordScreen(onBack: () => backs++));
    final box = tester.widget<DecoratedBox>(find.descendant(
        of: find.byKey(const Key('reset-background')),
        matching: find.byType(DecoratedBox)).first);
    final gradient = (box.decoration as BoxDecoration).gradient! as LinearGradient;
    expect(gradient.colors,
        [FigmaTokens.colorBackgroundPrimary, FigmaTokens.colorBackgroundSurface]);
    expect(gradient.stops, const [0.471, 1]);
    final back = tester.getRect(find.byKey(const Key('reset-back')));
    expect(back.left, 34);
    expect(back.top, 32);
    await tester.tap(find.byKey(const Key('reset-back')));
    expect(backs, 1);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const ResetPasswordScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('/reset-password route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/reset-password');
    await tester.pumpAndSettle();
    expect(find.byType(ResetPasswordScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
