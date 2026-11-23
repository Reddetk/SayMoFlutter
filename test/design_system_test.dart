// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/launch/launch_screen.dart';

Widget host(Widget child) => MaterialApp(theme: AppTheme.build(loadFonts: false),
  home: Scaffold(body: Center(child: SizedBox(width: 300, child: child))));

void main() {
  test('Audited tokens match export corrections', () {
    expect(FigmaTokens.colorGreen300, const Color(0xFFAAC2AC));
    expect(FigmaTokens.spacing5, 20);
    expect(FigmaTokens.spacing11, 256);
    expect(FigmaTokens.radiusFull, 9999);
    expect(FigmaTokens.colorButtonSecondaryBgHover, FigmaTokens.colorGreen300);
  });
  for (final variant in AppButtonVariant.values) {
    testWidgets('$variant callback and states', (tester) async {
      var calls = 0;
      await tester.pumpWidget(host(AppButton(label: 'Продолжить',
        onPressed: () => calls++, variant: variant)));
      final b = tester.widget<TextButton>(find.byType(TextButton));
      final colors = [FigmaTokens.colorButtonBgHover,
        FigmaTokens.colorButtonSecondaryBgHover,
        FigmaTokens.colorButtonInverseBgHover, Colors.transparent,
        FigmaTokens.colorTextPrimary];
      expect(b.style!.backgroundColor!.resolve({WidgetState.hovered}), colors[variant.index]);
      expect(b.style!.backgroundColor!.resolve({WidgetState.pressed}), colors[variant.index]);
      expect(b.style!.side!.resolve({WidgetState.focused})!.color, FigmaTokens.colorBorderFocus);
      await tester.tap(find.text('Продолжить'));
      expect(calls, 1);
    });
  }
  testWidgets('Disabled and loading block taps', (tester) async {
    await tester.pumpWidget(host(const AppButton(label: 'Войти', onPressed: null)));
    expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
    await tester.pumpWidget(host(AppButton(label: 'Войти', onPressed: () {}, isLoading: true)));
    expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
  });
  testWidgets('Launch callbacks and scrollable large text', (tester) async {
    var signIns = 0;
    var trials = 0;
    await tester.pumpWidget(MaterialApp(theme: AppTheme.build(loadFonts: false),
      home: MediaQuery(data: const MediaQueryData(textScaler: TextScaler.linear(2)),
        child: LaunchScreen(onSignIn: () => signIns++, onTryFree: () => trials++))));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Вход'));
    await tester.tap(find.text('Вход'));
    await tester.ensureVisible(find.text('Попробовать бесплатно'));
    await tester.tap(find.text('Попробовать бесплатно'));
    expect(signIns, 1);
    expect(trials, 1);
    expect(tester.takeException(), isNull);
  });
}
