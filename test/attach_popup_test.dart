// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/tutorial/attach_popup.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(407, 408));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 264 (509:755): 407x408, six 98 px slots from 32/84, the 64 px close
/// circle at 311/8 and the 246x56 action at 81/332.
void main() {
  testWidgets('popup keeps the frame geometry', (tester) async {
    await pumpScreen(tester, const AttachPopup());
    expect(tester.getSize(find.byType(AttachPopup)), const Size(407, 408));
    final close = tester.getRect(find.byKey(const Key('attach-close')));
    expect(close.topLeft, const Offset(311, 8));
    expect(close.size, const Size(64, 64));
    expect(tester.getRect(find.byKey(const Key('attach-slot-0'))).topLeft,
        const Offset(32, 84));
    expect(tester.getSize(find.byKey(const Key('attach-slot-0'))),
        const Size(98, 98));
    expect(tester.getRect(find.byKey(const Key('attach-slot-5'))).topLeft,
        const Offset(277, 206.5));
    expect(tester.getRect(find.text(AttachPopup.doneLabel)).topLeft,
        const Offset(113, 348));
  });

  testWidgets('close and done report taps', (tester) async {
    var closed = 0, done = 0;
    await pumpScreen(tester, AttachPopup(
        onClose: () => closed++, onDone: () => done++));
    await tester.tap(find.byKey(const Key('attach-close')));
    await tester.tap(find.text(AttachPopup.doneLabel));
    expect(closed, 1);
    expect(done, 1);
  });
}
