// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_dimensions.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/core/theme/app_typography.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/molecules/auth_intro.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';

Widget host(Widget child) => MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Center(child: SizedBox(width: 318, child: child))));

/// Frame 227:1974: wordmark 304x67 Onest Bold 64/72 above the title, gap 64.
void main() {
  testWidgets('wordmark is the h1 role with the exported characters', (tester) async {
    await tester.pumpWidget(host(const AuthIntro(title: 'С возвращением!')));
    final wordmark = tester.widget<Text>(find.text('SAY   MO.'));
    expect(wordmark.style!.fontSize, FigmaTokens.fontSizeH1);
    expect(wordmark.style!.fontFamily, AppTypography.onest);
    expect(wordmark.style!.fontWeight, AppTypography.bold);
    expect(wordmark.style!.letterSpacing, FigmaTokens.letterSpacingNormal);
  });

  testWidgets('title is the h2 role, centred', (tester) async {
    await tester.pumpWidget(host(const AuthIntro(title: 'С возвращением!')));
    final title = tester.widget<Text>(find.text('С возвращением!'));
    expect(title.style!.fontSize, FigmaTokens.fontSizeH2);
    expect(title.style!.letterSpacing, FigmaTokens.letterSpacingTight);
    expect(title.textAlign, TextAlign.center);
  });

  testWidgets('wordmark carries the exported mark', (tester) async {
    await tester.pumpWidget(host(const AuthIntro(title: 'С возвращением!')));
    final box = tester.getRect(
        find.ancestor(of: find.text('SAY   MO.'), matching: find.byType(AppText)));
    final mark = tester.getRect(find.byType(SvgPicture));
    // Frame 227:1974: the Exclude vector sits at +122,+9 inside the 304x67 group.
    expect(mark.size, const Size(58, 51));
    expect(mark.left - box.left, closeTo(122, 0.5));
    expect(mark.top - box.top, closeTo(9, 0.5));
  });

  testWidgets('gap between wordmark and title is the exported 64', (tester) async {
    await tester.pumpWidget(host(const AuthIntro(title: 'С возвращением!')));
    final wordmark = tester.getRect(find.text('SAY   MO.'));
    final title = tester.getRect(find.text('С возвращением!'));
    expect(title.top - wordmark.bottom, AppSpacing.xxxl);
  });

  testWidgets('a 296 column does not clip the 304 wordmark', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Scaffold(body: Center(child: SizedBox(
          width: 296, child: AuthIntro(title: 'Регистрация')))),
    ));
    final wordmark = tester.getRect(find.byKey(const Key('auth-wordmark')));
    // OverflowBox keeps the exported 304 and centres it in the 296 column.
    expect(wordmark.width, 304);
    expect(wordmark.center.dx, closeTo(195, 0.5));
  });
}
