// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_dimensions.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/inputs/app_input_policy.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';

Widget host(Widget field) => MaterialApp(theme: AppTheme.build(loadFonts: false),
  home: Scaffold(body: Center(child: SizedBox(width: 290, child: field))));
BoxDecoration decoration(WidgetTester tester) => tester.widget<DecoratedBox>(
  find.descendant(of: find.byType(AppTextField), matching: find.byType(DecoratedBox)).first,
).decoration as BoxDecoration;

void main() {
  test('input geometry references the frame values', () {
    // Frame 227:1974 pads the input 15/30, not 16/32.
    expect(AppInputPolicy.padding.horizontal, AppControlSize.inputPaddingH * 2);
    expect(AppInputPolicy.padding.vertical, AppControlSize.inputPaddingV * 2);
    expect(AppInputPolicy.decoration(focused: false).color, FigmaTokens.colorBackgroundSurfaceRaised);
    expect(AppInputPolicy.decoration(focused: false).border, isNull);
  });
  testWidgets('Focus border does not move editable content', (tester) async {
    final node = FocusNode();
    await tester.pumpWidget(host(AppTextField(focusNode: node)));
    final before = tester.getRect(find.byType(EditableText));
    expect(decoration(tester).border, isNull);
    node.requestFocus();
    await tester.pump();
    final border = decoration(tester).border as Border;
    expect(border.top.color, FigmaTokens.colorBorderFocus);
    expect(border.top.width, 2);
    expect(border.top.strokeAlign, BorderSide.strokeAlignCenter);
    expect(tester.getRect(find.byType(EditableText)), before);
    node.unfocus();
    await tester.pump();
    expect(decoration(tester).border, isNull);
    await tester.pumpWidget(const SizedBox.shrink());
    node.dispose();
  });
  testWidgets('Real input updates controller and callback', (tester) async {
    final controller = TextEditingController();
    String? value;
    await tester.pumpWidget(host(AppTextField(controller: controller, onChanged: (v) => value = v)));
    await tester.enterText(find.byType(TextField), 'SayMo');
    expect(controller.text, 'SayMo');
    expect(value, 'SayMo');
    await tester.pumpWidget(const SizedBox.shrink());
    controller.dispose();
  });
  testWidgets('Disabled and readOnly are behavioral flags, not invented variants', (tester) async {
    await tester.pumpWidget(host(const AppTextField(enabled: false)));
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
    expect(decoration(tester).border, isNull);
    await tester.pumpWidget(host(const AppTextField(readOnly: true)));
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
    expect(decoration(tester).color, FigmaTokens.colorBackgroundSurfaceRaised);
  });
  testWidgets('Changing external focus nodes does not dispose caller-owned nodes', (tester) async {
    final first = FocusNode();
    final second = FocusNode();
    await tester.pumpWidget(host(AppTextField(focusNode: first)));
    await tester.pumpWidget(host(AppTextField(focusNode: second)));
    first.requestFocus();
    await tester.pump();
    expect(decoration(tester).border, isNull);
    second.requestFocus();
    // Подмена focusNode пересоздаёт подписку внутри виджета: уведомление о
    // фокусе приходит в следующем микротаске, поэтому нужен ещё один кадр.
    await tester.pump();
    await tester.pump();
    expect(decoration(tester).border, isNotNull);
    await tester.pumpWidget(const SizedBox.shrink());
    expect(() => first.addListener(() {}), returnsNormally);
    expect(() => second.addListener(() {}), returnsNormally);
    first.dispose();
    second.dispose();
  });
  testWidgets('Narrow width and large text do not overflow', (tester) async {
    await tester.pumpWidget(MaterialApp(theme: AppTheme.build(loadFonts: false),
      home: const Scaffold(body: MediaQuery(data: MediaQueryData(textScaler: TextScaler.linear(2)),
        child: Center(child: SizedBox(width: 240, child: AppTextField(hintText: 'Введите текст')))))));
    expect(tester.getSize(find.byType(AppTextField)).height, greaterThan(AppInputPolicy.minimumHeight));
    expect(tester.takeException(), isNull);
  });
}
