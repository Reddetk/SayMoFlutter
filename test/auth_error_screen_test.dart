// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';
import 'package:saymo_flutter/features/auth/auth_error_screen.dart';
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

/// Frame 227:2013, 390x844: sign-in layout with both fields in the error state.
void main() {
  testWidgets('renders both errors and the frame texts', (tester) async {
    await pumpScreen(tester, const AuthErrorScreen());
    expect(find.text('С возвращением!'), findsOneWidget);
    expect(find.text('Неверный email'), findsOneWidget);
    expect(find.text('Неверный пароль'), findsOneWidget);
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Войти через Google аккаунт'), findsOneWidget);
  });

  testWidgets('content is 318 at x=36, top 61.5', (tester) async {
    await pumpScreen(tester, const AuthErrorScreen());
    final content = tester.getRect(find.byKey(const Key('auth-error-content')));
    expect(content.width, 318);
    expect(content.left, closeTo(36, 0.5));
    expect(content.top, closeTo(61.5, 0.5));
  });

  testWidgets('rows match the frame: fields 287.5/405.5, link 511.5, buttons 638.5/726.5',
      (tester) async {
    await pumpScreen(tester, const AuthErrorScreen());
    final fields = find.byType(AppTextField);
    expect(tester.getRect(fields.at(0)).top, 287.5);
    expect(tester.getRect(fields.at(1)).top, 405.5);
    expect(tester.getRect(find.byType(TextLink)).top, 511.5);
    final buttons = find.byType(AppButton);
    expect(tester.getRect(buttons.at(0)).top, 638.5);
    expect(tester.getRect(buttons.at(1)).top, 726.5);
  });

  testWidgets('2x text scrolls instead of overflowing', (tester) async {
    await pumpScreen(tester, const AuthErrorScreen(), scale: 2);
    expect(tester.takeException(), isNull);
    expect(find.byType(SingleChildScrollView), findsOneWidget);
  });

  testWidgets('/auth-error route opens the screen', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator)).pushNamed('/auth-error');
    await tester.pumpAndSettle();
    expect(find.byType(AuthErrorScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
