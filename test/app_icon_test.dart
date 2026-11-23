import 'dart:io';
import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/figma_tokens.dart';
import 'package:saymo_flutter/design_system/icons/app_icon.dart';
import 'package:saymo_flutter/design_system/icons/app_icon_tokens.dart';

void main() {
  // The two chevron components differ only by stroke: auth 2, the rest 3.
  final strokeWidth = <AppIconKind, int>{
    AppIconKind.menu: 3,
    AppIconKind.close: 3,
    AppIconKind.chevronLeft: 3,
    AppIconKind.chevronLeftThin: 2,
  };
  for (final kind in AppIconKind.values) {
    test('SVG $kind excludes the component-set border', () {
      final svg = File(AppIconTokens.asset(kind)).readAsStringSync();
      expect(svg, isNot(contains('#9747FF')));
      expect(svg, isNot(contains('<rect')));
      expect(svg, contains('stroke-width="${strokeWidth[kind]}"'));
    });
    testWidgets('$kind preserves frame ratio and applies a token color', (tester) async {
      await tester.pumpWidget(Directionality(textDirection: TextDirection.ltr,
        child: Center(child: AppIcon(kind, tone: AppIconTone.inverse, semanticsLabel: 'Иконка'))));
      await tester.pumpAndSettle();
      final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
      expect(picture.width, AppIconTokens.width(kind));
      expect(picture.height, AppIconTokens.frameHeight);
      expect(picture.colorFilter, const ColorFilter.mode(FigmaTokens.colorTextInverse, BlendMode.srcIn));
      expect(picture.semanticsLabel, 'Иконка');
      expect(tester.takeException(), isNull);
    });
  }
  testWidgets('Decorative icon is excluded from semantics and scales uniformly', (tester) async {
    await tester.pumpWidget(const Directionality(textDirection: TextDirection.ltr,
      child: Center(child: AppIcon(AppIconKind.chevronLeft, size: AppIconTokens.frameHeight * 2))));
    await tester.pumpAndSettle();
    final picture = tester.widget<SvgPicture>(find.byType(SvgPicture));
    expect(picture.width, AppIconTokens.chevronFrameWidth * 2);
    expect(picture.height, AppIconTokens.frameHeight * 2);
    expect(picture.excludeFromSemantics, isTrue);
  });
}
