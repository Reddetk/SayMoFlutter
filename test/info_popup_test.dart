// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/info_popup.dart';
import 'package:saymo_flutter/features/settings/info_popup_preview.dart';
import 'package:saymo_flutter/main.dart';

/// Frame 604:1619 is an INSTANCE of `Popup/Default` (331x160), not a page. The
/// molecule is pinned to the node from the snapshot and has a preview route.
void main() {
  testWidgets('molecule matches the exported popup 604:1619', (tester) async {
    final page = jsonDecode(
        File('design/figma/raw/saymo.page-page-2.json').readAsStringSync());
    Map<String, dynamic>? findNode(dynamic node) {
      if (node is! Map) return null;
      if (node['id'] == '604:1619') return node.cast<String, dynamic>();
      for (final child in (node['children'] as List? ?? const [])) {
        final hit = findNode(child);
        if (hit != null) return hit;
      }
      return null;
    }

    Map<String, dynamic>? node;
    for (final n in (page['nodes'] as List)) {
      node = findNode(n);
      if (node != null) break;
    }
    expect(node, isNotNull, reason: 'popup 604:1619 is in the snapshot');
    expect((node!['w'] as num).toDouble(), InfoPopup.width);
    expect((node['h'] as num).toDouble(), InfoPopup.height);

    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: const Align(alignment: Alignment.topLeft,
        child: InfoPopup(text: InfoPopupPreview.text)),
    ));
    expect(tester.getSize(find.byType(InfoPopup)), const Size(331, 160));
    expect(tester.getRect(find.text(InfoPopupPreview.text)).topLeft,
        const Offset(24, 32));
    expect(tester.getSize(find.text(InfoPopupPreview.text)),
        const Size(283, 96));
  });

  testWidgets('/popup/default route renders the component', (tester) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/popup/default');
    await tester.pumpAndSettle();
    expect(find.byType(InfoPopupPreview), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
