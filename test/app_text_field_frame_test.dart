// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_dimensions.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/app_typography.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/inputs/app_input_policy.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';

Widget host(Widget field) => MaterialApp(theme: AppTheme.build(loadFonts: false),
  home: Scaffold(body: Center(child: SizedBox(width: 290, child: field))));

void main() {
  test('input geometry is the frame geometry, not a body-size derivation', () {
    // Frame 227:1974: input 290x54 with 15/30 padding and radius 16.
    expect(AppInputPolicy.padding.horizontal, 60);
    expect(AppInputPolicy.padding.vertical, 30);
    expect(AppInputPolicy.padding.left, 30);
    expect(AppInputPolicy.padding.top, 15);
    expect(AppInputPolicy.minimumHeight, 54);
    final decoration = AppInputPolicy.decoration(focused: false);
    expect(decoration.color, FigmaTokens.colorBackgroundSurfaceRaised);
    expect(decoration.borderRadius, BorderRadius.circular(16));
  });

  test('both input components from the file are reproduced', () {
    // Input/Email (227:1974): 54 high, 15/30 padding.
    expect(AppInputPolicy.heightFor(AppInputKind.email), 54);
    expect(AppInputPolicy.paddingFor(AppInputKind.email).left, 30);
    expect(AppInputPolicy.paddingFor(AppInputKind.email).top, 15);
    // Input/Default (229:2624): 57 high, 16/32 padding.
    expect(AppInputPolicy.heightFor(AppInputKind.standard), 57);
    expect(AppInputPolicy.paddingFor(AppInputKind.standard).left, 32);
    expect(AppInputPolicy.paddingFor(AppInputKind.standard).top, 16);
  });

  testWidgets('the standard variant renders 57 high', (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Введите имя', kind: AppInputKind.standard)));
    expect(tester.getSize(find.byType(AppTextField)).height, 57);
  });

  testWidgets('hint and value use the component typography and colours',
      (tester) async {
    await tester.pumpWidget(host(const AppTextField(hintText: 'Введите email')));
    final field = tester.widget<TextField>(find.byType(TextField));
    final hint = field.decoration!.hintStyle!;
    expect(hint.fontSize, FigmaTokens.fontSizeButton);
    expect(hint.fontWeight, AppTypography.semibold);
    expect(hint.letterSpacing, FigmaTokens.letterSpacingWide);
    expect(hint.color, FigmaTokens.colorTextSecondary);
    // Filled variant 229:2269 paints the value with text/secondary.
    expect(field.style!.color, FigmaTokens.colorTextSecondary);
  });

  testWidgets('error variant paints value and message with text/error',
      (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Введите email', errorText: 'Неверный email')));
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.style!.color, FigmaTokens.colorTextError);
  });

  testWidgets('focus ring and error outline are painted inside the box',
      (tester) async {
    // Figma 227:2149 / 465:6106: strokeAlign INSIDE.
    for (final decoration in [
      AppInputPolicy.decoration(focused: true),
      AppInputPolicy.decoration(focused: true, error: true),
    ]) {
      expect(decoration.border!.top.strokeAlign, BorderSide.strokeAlignInside);
    }
  });

  testWidgets('standard variant uses the Input/Default typography',
      (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Введите имя', kind: AppInputKind.standard)));
    final field = tester.widget<TextField>(find.byType(TextField));
    // 602:1104: Inter 18 / 25.2 (140%) / Bold / tracking 0.
    expect(field.style!.fontSize, 18);
    expect(field.style!.height, 1.4);
    expect(field.style!.fontWeight, AppTypography.bold);
    expect(field.style!.letterSpacing, 0);
    expect(field.decoration!.hintStyle!.fontWeight, AppTypography.bold);
    expect(field.decoration!.hintStyle!.height, 1.4);
  });

  testWidgets('settings variants: personal field is rounded/left, program centred',
      (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Иван', kind: AppInputKind.settings)));
    expect(tester.getSize(find.byType(AppTextField)).height, 51);
    var field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textAlign, TextAlign.start);
    expect(field.style!.fontSize, 16);
    expect(field.style!.fontWeight, AppTypography.medium);
    expect(field.style!.color, FigmaTokens.colorTextPrimary);
    expect(AppInputPolicy.paddingFor(AppInputKind.settings).left, 32);
    expect(AppInputPolicy.radiusFor(AppInputKind.settings), 16);

    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Средний', kind: AppInputKind.settingsCentered)));
    expect(tester.getSize(find.byType(AppTextField)).height, 52);
    field = tester.widget<TextField>(find.byType(TextField));
    expect(field.textAlign, TextAlign.center);
    expect(AppInputPolicy.paddingFor(AppInputKind.settingsCentered), EdgeInsets.zero);
    expect(AppInputPolicy.radiusFor(AppInputKind.settingsCentered), 0);
  });

  testWidgets('suffix sits at the trailing edge and is not stretched', (tester) async {
    await tester.pumpWidget(host(const AppTextField(
      hintText: 'Введите email',
      suffix: SizedBox(key: Key('suffix'), width: 24, height: 24),
    )));
    final rect = tester.getRect(find.byKey(const Key('suffix')));
    final field = tester.getRect(find.byType(AppTextField));
    expect(rect.size, const Size(24, 24));
    expect(field.right - rect.right, AppControlSize.inputPaddingH);
    expect(rect.center.dy, closeTo(field.center.dy, 0.5));
  });

  testWidgets('field is exactly the frame height without a suffix', (tester) async {
    await tester.pumpWidget(host(const AppTextField(hintText: 'Введите email')));
    expect(tester.getSize(find.byType(AppTextField)).height,
        AppControlSize.inputHeight);
  });
}
