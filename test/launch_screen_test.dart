// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/branding/app_logo.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/features/launch/launch_screen.dart';

/// Frame 227:1922: logotype 336.4x288.5 at 27/98, description 259x87 at 65/450,
/// actions 287x136 at 51/601. The old column derived its gaps from the rendered
/// text (63.54 and 61.4), so any font change moved the buttons.
void main() {
  testWidgets('launch blocks sit on the frame offsets', (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const LaunchScreen(),
    ));
    await tester.pump();

    final logo = tester.getRect(find.byType(AppLogo));
    expect(logo.top, 98);
    expect(logo.left, closeTo(27, 0.5));
    expect(logo.width, closeTo(336.4, 0.5));

    final description = tester.getRect(
        find.ancestor(of: find.text(LaunchScreen.description), matching: find.byType(SizedBox)).first);
    expect(description.top, 450);
    expect(description.left, 65);
    expect(description.size, const Size(259, 87));

    final buttons = tester.getRect(find.byType(LaunchActions));
    expect(buttons.top, 601);
    expect(buttons.height, 136);
    expect(buttons.left, closeTo(51.5, 0.5));
    expect(tester.getRect(find.byType(AppButton).first).height, 56);
  });
}
