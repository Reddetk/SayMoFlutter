// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/tutorial_popup.dart';

/// Frame 485:6974 is a COMPONENT (`Popup/Tutorial`), not a screen. This test
/// pins the molecule to the numbers exported for that component, so the
/// component is covered even though no product page uses it alone.
const WIDTH = 377.0;
const HEIGHT = 160.0;

void main() {
  testWidgets('molecule matches the exported component 485:6974', (tester) async {
    final page = jsonDecode(
        File('design/figma/raw/saymo.page-page-2.json').readAsStringSync());
    Map<String, dynamic>? findNode(dynamic node) {
      if (node is! Map) return null;
      if (node['id'] == '485:6974') return node.cast<String, dynamic>();
      for (final child in (node['children'] as List? ?? const [])) {
        final hit = findNode(child);
        if (hit != null) return hit;
      }
      return null;
    }

    Map<String, dynamic>? component;
    for (final node in (page['nodes'] as List)) {
      component = findNode(node);
      if (component != null) break;
    }
    expect(component, isNotNull, reason: 'component 485:6974 is in the snapshot');
    expect(component!['type'], 'COMPONENT');
    expect((component['w'] as num).toDouble(), WIDTH);
    expect((component['h'] as num).toDouble(), HEIGHT);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Align(alignment: Alignment.topLeft,
        child: TutorialPopup(text: TutorialPopup.defaultText)),
    ));
    expect(tester.getSize(find.byType(TutorialPopup)),
        const Size(377, 160));
    expect(tester.getSize(find.text(TutorialPopup.defaultText)),
        const Size(221, 96));
  });
}
