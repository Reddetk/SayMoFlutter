// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_design/saymo_design.dart';
import 'package:saymo_flutter/features/launch/launch_screen.dart';

/// The screen stays in the app: it composes atoms but owns the launch flow, so
/// its test belongs here, not in the package.
void main() {
  testWidgets('launch callbacks work and large text stays scrollable', (tester) async {
    var signIns = 0;
    var trials = 0;
    await tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(loadFonts: false),
        home: MediaQuery(
            data: const MediaQueryData(textScaler: TextScaler.linear(2)),
            child: LaunchScreen(
                onSignIn: () => signIns++, onTryFree: () => trials++))));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Вход'));
    await tester.tap(find.text('Вход'));
    await tester.ensureVisible(find.text('Попробовать бесплатно'));
    await tester.tap(find.text('Попробовать бесплатно'));
    expect(signIns, 1);
    expect(trials, 1);
    expect(tester.takeException(), isNull);
  });
}
