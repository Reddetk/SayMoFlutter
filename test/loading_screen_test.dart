// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/app_spinner.dart';
import 'package:saymo_flutter/features/loading/loading_screen.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frames 645:1163 and 649:3208: 390x844 accent background, spinner 104x104 at
/// 143/370.
void main() {
  testWidgets('spinner is 104 and its highlight walks the ring', (tester) async {
    await pumpScreen(tester, const LoadingScreen());
    final spinner = tester.getRect(find.byType(AppSpinner));
    expect(spinner.topLeft, const Offset(143, 370));
    expect(spinner.size, const Size(104, 104));
    final state = tester.state<AppSpinnerState>(find.byType(AppSpinner));
    final first = state.active;
    await tester.pump(const Duration(milliseconds: 130));
    final second = state.active;
    expect(second, isNot(first), reason: 'the highlighted segment must move');
    await tester.pump(const Duration(milliseconds: 130));
    expect(state.active, isNot(second));
  });

  testWidgets('both loading frames share the layout', (tester) async {
    await pumpScreen(tester, const LoadingScreen(payment: true, animate: false));
    expect(tester.getRect(find.byType(AppSpinner)).topLeft,
        const Offset(143, 370));
    final scaffold = tester.widget<Scaffold>(find.byType(Scaffold));
    expect(scaffold.backgroundColor, const Color(0xFFCEE0C8));
    // 649:3208: the payment state has a 293x32 caption at 49/245.
    expect(find.text(LoadingScreen.paymentLabel), findsOneWidget);
    final caption = tester.getRect(find.text(LoadingScreen.paymentLabel));
    expect(caption.top, 245);
    expect(caption.left, closeTo(49, 0.5));
    expect(tester.widget<Text>(find.text(LoadingScreen.paymentLabel)).style!.fontSize, 24);
  });

  testWidgets('plain loading has no caption', (tester) async {
    await pumpScreen(tester, const LoadingScreen(animate: false));
    expect(find.text(LoadingScreen.paymentLabel), findsNothing);
  });

  testWidgets('spinner has eight rays', (tester) async {
    await pumpScreen(tester, const LoadingScreen(animate: false));
    final rays = find.descendant(
        of: find.byType(AppSpinner), matching: find.byType(DecoratedBox));
    expect(rays, findsNWidgets(8));
  });

}
