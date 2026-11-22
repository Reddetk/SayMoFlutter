// ignore_for_file: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/app_typography.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: child)));

/// Figma text boxes are not their line-height: the forgot-password title is a
/// 74 px box holding a 40 px line. `boxHeight` reproduces the box without
/// touching the type role.
void main() {
  testWidgets('box height wins over the line height', (tester) async {
    await tester.pumpWidget(host(const AppText('Забыли пароль?',
        variant: AppTextVariant.h2, boxHeight: 74)));
    expect(tester.getSize(find.byType(AppText)).height, 74);
  });

  testWidgets('the string stays centred inside the box', (tester) async {
    await tester.pumpWidget(host(const AppText('Забыли пароль?',
        variant: AppTextVariant.h2, boxHeight: 74)));
    final box = tester.getRect(find.byType(AppText));
    final line = tester.getRect(find.text('Забыли пароль?'));
    expect(line.center.dy, closeTo(box.center.dy, 0.5));
  });

  testWidgets('the type role is untouched', (tester) async {
    await tester.pumpWidget(host(const AppText('Забыли пароль?',
        variant: AppTextVariant.h2, boxHeight: 74)));
    final text = tester.widget<Text>(find.text('Забыли пароль?'));
    expect(text.style!.fontSize, FigmaTokens.fontSizeH2);
    expect(text.style!.fontWeight, AppTypography.bold);
    expect(text.style!.height! * text.style!.fontSize!, FigmaTokens.lineHeightH2);
  });

  testWidgets('without the parameter the height is the line height', (tester) async {
    await tester.pumpWidget(host(const AppText('Забыли пароль?', variant: AppTextVariant.h2)));
    expect(tester.getSize(find.byType(AppText)).height, 40);
  });
}
