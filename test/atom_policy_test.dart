// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/foundation/app_control_state.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/buttons/app_button_policy.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';

void main() {
  test('All 32 state combinations follow precedence and focus policy', () {
    final flags = [WidgetState.hovered, WidgetState.pressed, WidgetState.disabled, WidgetState.focused];
    for (var mask = 0; mask < 16; mask++) {
      final states = <WidgetState>{for (var i = 0; i < flags.length; i++) if ((mask & (1 << i)) != 0) flags[i]};
      for (final loading in [false, true]) {
        final resolved = AppControlState.resolve(states, isLoading: loading);
        final expected = loading ? AppControlPhase.loading
            : states.contains(WidgetState.disabled) ? AppControlPhase.disabled
            : states.contains(WidgetState.pressed) ? AppControlPhase.pressed
            : states.contains(WidgetState.hovered) ? AppControlPhase.hovered : AppControlPhase.idle;
        expect(resolved.phase, expected);
        expect(resolved.focused, !resolved.blocked && states.contains(WidgetState.focused));
        for (final variant in AppButtonVariant.values) {
          final palette = AppButtonPolicy.palette(variant, resolved);
          if (resolved.blocked) {
            expect(palette.background, variant == AppButtonVariant.text ? Colors.transparent : FigmaTokens.colorBackgroundDisabled);
          }
        }
      }
    }
  });
  testWidgets('Busy callback is blocked and launch preset has no shadow', (tester) async {
    var calls = 0;
    await tester.pumpWidget(MaterialApp(theme: AppTheme.build(loadFonts: false),
      home: Scaffold(body: AppButton.inverseLaunch(label: 'Вход', onPressed: () => calls++, isLoading: true))));
    expect(tester.widget<TextButton>(find.byType(TextButton)).onPressed, isNull);
    await tester.tap(find.byType(TextButton), warnIfMissed: false);
    expect(calls, 0);
    final box = tester.widget<DecoratedBox>(find.descendant(of: find.byType(AppButton), matching: find.byType(DecoratedBox)).first);
    expect((box.decoration as BoxDecoration).boxShadow, isNull);
  });
  for (final variant in AppTextVariant.values) {
    testWidgets('AppText $variant uses theme and semantic tone', (tester) async {
      await tester.pumpWidget(MaterialApp(theme: AppTheme.build(loadFonts: false),
        home: Scaffold(body: AppText('SayMo', variant: variant, tone: AppTextTone.error))));
      final text = tester.widget<Text>(find.text('SayMo'));
      expect(text.style!.color, FigmaTokens.colorTextError);
      expect(text.textScaler, isNull);
      expect(text.maxLines, isNull);
    });
  }
}
