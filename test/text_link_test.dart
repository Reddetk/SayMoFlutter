// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 290, child: child))));

/// Inline text action: the frames use it right-aligned (227:1974) and centred
/// (227:2053), so the alignment is part of the molecule, not of the caller.
void main() {
  testWidgets('renders the label as a button and reports taps', (tester) async {
    var taps = 0;
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(host(TextLink(label: 'Забыли пароль?', onTap: () => taps++)));
    expect(find.text('Забыли пароль?'), findsOneWidget);
    expect(tester.getSemantics(find.byKey(const Key('text-link'))).getSemanticsData().flagsCollection.isButton,
        isTrue);
    await tester.tap(find.text('Забыли пароль?'));
    expect(taps, 1);
    handle.dispose();
  });

  testWidgets('aligns to the right edge by default', (tester) async {
    await tester.pumpWidget(host(const TextLink(label: 'Забыли пароль?')));
    final link = tester.getRect(find.text('Забыли пароль?'));
    final area = tester.getRect(find.byType(TextLink));
    expect(link.right, area.right);
  });

  testWidgets('can be centred', (tester) async {
    await tester.pumpWidget(
        host(const TextLink(label: 'Отправить код повторно', alignment: Alignment.center)));
    final link = tester.getRect(find.text('Отправить код повторно'));
    final area = tester.getRect(find.byType(TextLink));
    expect(link.center.dx, closeTo(area.center.dx, 0.5));
  });
  testWidgets('underline is a parameter, not a global style', (tester) async {
    await tester.pumpWidget(host(const TextLink(label: 'Забыли пароль?', underline: true)));
    expect(tester.widget<Text>(find.text('Забыли пароль?')).style!.decoration,
        TextDecoration.underline);
    await tester.pumpWidget(host(const TextLink(label: 'Забыли пароль?')));
    expect(tester.widget<Text>(find.text('Забыли пароль?')).style!.decoration,
        isNot(TextDecoration.underline));
  });
}