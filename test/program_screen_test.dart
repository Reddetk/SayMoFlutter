// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/settings_input_card.dart';
import 'package:saymo_flutter/features/settings/program_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 509:3052: header 366x132 at 12/30, subtitle box 262x64 at 64/226,
/// level card 300x142 at 45/354, 'Изменить' 154x56 at 118/730.
void main() {
  testWidgets('rows match the frame', (tester) async {
    await pumpScreen(tester, const ProgramScreen());
    expect(find.text('Программа'), findsOneWidget);
    final back = tester.getRect(find.byKey(const Key('program-back')));
    expect(back.topLeft, const Offset(12, 30));
    final subtitle = tester.getRect(find.text(ProgramScreen.subtitle));
    expect(subtitle.top, 226);
    final card = tester.getRect(find.byType(SettingsInputCard));
    expect(card.topLeft, const Offset(45, 354));
    // Frame 509:3079: 300x140 with a 52-high field.
    expect(card.size, const Size(300, 140));
    expect(find.text('Средний'), findsOneWidget);
    final button = tester.getRect(find.byType(AppButton));
    expect(button.topLeft, const Offset(118, 730));
  });

  testWidgets('subtitle is the 262x64 box, h3 and text/secondary',
      (tester) async {
    await pumpScreen(tester, const ProgramScreen());
    final box = tester.getRect(find.ancestor(
        of: find.text(ProgramScreen.subtitle),
        matching: find.byType(SizedBox)).first);
    expect(box.width, 262);
    expect(box.height, 64);
    // Frame 509:3083: Inter Bold 24/32, secondary colour, two lines that fit.
    final text = tester.widget<Text>(find.text(ProgramScreen.subtitle));
    expect(text.style!.fontSize, 24);
    expect(text.style!.fontFamily, 'Inter');
    expect(text.style!.color, FigmaTokens.colorTextSecondary);
    expect(text.maxLines, 2);
  });

  testWidgets('/settings/program route opens the screen', (tester) async {
    await pumpScreen(tester, const ProgramScreen());
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/program');
    await tester.pumpAndSettle();
    expect(find.byType(ProgramScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
