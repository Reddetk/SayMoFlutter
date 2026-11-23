// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';

/// The design is a 390x844 mobile frame. Material's default density is
/// platform-dependent (compact on desktop/web, standard on Android), which
/// silently shaves 8 px off every control in the browser. The theme pins the
/// density so the designed 56 px button is 56 on every platform.
void main() {
  test('theme pins the standard visual density', () {
    expect(AppTheme.build(loadFonts: false).visualDensity, VisualDensity.standard);
  });

  testWidgets('a button is 56 high under the app theme', (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: Scaffold(body: Center(child: TextButton(
        onPressed: () {},
        style: TextButton.styleFrom(minimumSize: const Size(0, 56)),
        child: const Text('Вход'),
      ))),
    ));
    expect(tester.getSize(find.byType(TextButton)).height, 56);
  });
}
