// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/app_typography.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';

Widget host(Widget field) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 289, child: field))));

BoxDecoration decoration(WidgetTester tester) => tester
    .widget<DecoratedBox>(find.descendant(
        of: find.byType(AppTextField), matching: find.byType(DecoratedBox)).first)
    .decoration as BoxDecoration;

/// Frame 227:2013: the error input is 86 high (54 field + 8 gap + 24 helper),
/// with a 2 px `colorBorderError` outline, an error-coloured value and 16/24
/// helper text.
void main() {
  testWidgets('error field is 86 high and outlines itself in red', (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Введите email', errorText: 'Неверный email')));
    expect(tester.getSize(find.byType(AppTextField)).height, 86);
    final border = decoration(tester).border as Border;
    expect(border.top.color, FigmaTokens.colorBorderError);
    expect(border.top.width, 2);
  });

  testWidgets('the helper text is 16/24 under an 8 px gap', (tester) async {
    await tester.pumpWidget(host(const AppTextField(
        hintText: 'Введите email', errorText: 'Неверный email')));
    final helper = tester.getRect(find.text('Неверный email'));
    final field = tester.getRect(find.byType(AppTextField));
    expect(helper.top - (field.top + 54), 8);
    expect(helper.height, 24);
    final style = tester.widget<Text>(find.text('Неверный email')).style!;
    expect(style.fontSize, FigmaTokens.fontSizeBody);
    expect(style.fontWeight, AppTypography.regular);
    expect(style.color, FigmaTokens.colorTextError);
  });

  testWidgets('the value itself turns red', (tester) async {
    final controller = TextEditingController(text: 'pupkin@gmail.com');
    addTearDown(controller.dispose);
    await tester.pumpWidget(host(AppTextField(
        controller: controller, hintText: 'Введите email',
        errorText: 'Неверный email')));
    expect(tester.widget<TextField>(find.byType(TextField)).style!.color,
        FigmaTokens.colorTextError);
    expect(tester.widget<TextField>(find.byType(TextField)).style!.fontSize,
        FigmaTokens.fontSizeButton);
  });

  testWidgets('error wins over focus, and clears when the text goes away', (tester) async {
    final node = FocusNode();
    addTearDown(node.dispose);
    await tester.pumpWidget(host(AppTextField(
        focusNode: node, hintText: 'Введите email', errorText: 'Неверный email')));
    node.requestFocus();
    await tester.pump();
    final border = decoration(tester).border as Border;
    expect(border.top.color, FigmaTokens.colorBorderError);
    await tester.pumpWidget(host(const AppTextField(hintText: 'Введите email')));
    expect(decoration(tester).border, isNull);
    expect(find.text('Неверный email'), findsNothing);
    expect(tester.getSize(find.byType(AppTextField)).height, 54);
  });
}
