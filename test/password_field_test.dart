// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/password_field.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 289, child: child))));

TextField inner(WidgetTester tester) =>
    tester.widget<TextField>(find.byType(TextField));

/// Password field with the exported eye toggle (frames 227:1974, 227:2077).
/// Extracted because three forms repeat the same field + toggle pair.
void main() {
  testWidgets('starts obscured and toggles, keeping the text', (tester) async {
    final controller = TextEditingController(text: 'secret');
    addTearDown(controller.dispose);
    await tester.pumpWidget(host(PasswordField(controller: controller)));
    expect(inner(tester).obscureText, isTrue);
    await tester.tap(find.byKey(const Key('password-visibility')));
    await tester.pump();
    expect(inner(tester).obscureText, isFalse);
    expect(controller.text, 'secret');
  });

  testWidgets('the toggle is announced as a button and changes label', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(const PasswordField()));
    expect(tester.getSemantics(find.byKey(const Key('password-visibility')))
        .getSemanticsData().flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel('Показать пароль'), findsOneWidget);
    await tester.tap(find.byKey(const Key('password-visibility')));
    await tester.pump();
    expect(find.bySemanticsLabel('Скрыть пароль'), findsOneWidget);
    handle.dispose();
  });

  testWidgets('the toggle paints the exported eye, not a Material glyph', (tester) async {
    await tester.pumpWidget(host(const PasswordField()));
    expect(find.byType(Icon), findsNothing);
    final eye = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(eye.width, 24);
    expect(eye.height, 24);
    expect((eye.bytesLoader as SvgAssetLoader).assetName,
        'assets/icons/visibility_off.svg');
  });

  testWidgets('passes hint, kind and callbacks through to the atom', (tester) async {
    String? typed;
    await tester.pumpWidget(host(PasswordField(
        hintText: 'Новый пароль',
        kind: AppInputKind.email,
        onChanged: (v) => typed = v)));
    expect(find.text('Новый пароль'), findsOneWidget);
    await tester.enterText(find.byType(TextField), '1234');
    expect(typed, '1234');
    expect(tester.getSize(find.byType(AppTextField)).width, 289);
  });
}
