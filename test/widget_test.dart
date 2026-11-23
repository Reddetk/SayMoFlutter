// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/main.dart';

/// Launch is 390x844; the default 800x600 test window would put the buttons of
/// both screens below the fold and make taps miss.
Future<void> pumpApp(WidgetTester tester) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(const SayMoApp(loadFonts: false));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App opens Launch Screen', (tester) async {
    await pumpApp(tester);
    expect(find.text('Вход'), findsOneWidget);
    expect(find.text('Попробовать бесплатно'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Вход on Launch Screen opens the sign-in screen', (tester) async {
    await pumpApp(tester);
    expect(find.byType(SignInScreen), findsNothing);
    await tester.tap(find.text('Вход'));
    await tester.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.text('С возвращением!'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
