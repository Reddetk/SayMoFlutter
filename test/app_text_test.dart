// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';

Future<void> pumpText(WidgetTester tester, Widget text) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: Scaffold(body: Align(alignment: Alignment.topLeft, child: text)),
  ));
}

/// `boxHeight` is the exported Figma box, and Figma boxes are often shorter
/// than their own line stack (509:756 is a 69 px box holding two 40 px lines).
/// The text paints outside the box; it must not be clipped by it.
void main() {
  const title = 'Насколько сложным было занятие?';

  testWidgets('a two-line title paints past its short box', (tester) async {
    await pumpText(tester, const SizedBox(width: 320, child: AppText(
        title, variant: AppTextVariant.h2,
        textAlign: TextAlign.center, maxLines: 2, boxHeight: 69)));

    final box = tester.getRect(find.byType(AppText));
    expect(box.height, 69);

    // The second line is laid out below the exported box: its glyph boxes reach
    // past 69, which is what used to be cut off.
    final paragraph = tester.renderObject<RenderParagraph>(find.text(title));
    final boxes = paragraph.getBoxesForSelection(
        const TextSelection(baseOffset: 0, extentOffset: title.length));
    expect(boxes.length, greaterThan(1));
    expect(boxes.last.bottom, greaterThan(69));

    // Nothing clips the overflow: the stack paints it outside the box.
    final stack = tester.widget<Stack>(find.descendant(
        of: find.byType(AppText), matching: find.byType(Stack)).first);
    expect(stack.clipBehavior, Clip.none);
  });
}
