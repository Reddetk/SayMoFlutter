// ignore_for_file: deprecated_member_use
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/features/settings/plan_change_notice_screen.dart';
import 'package:saymo_flutter/main.dart';

Future<void> pumpScreen(WidgetTester tester, Widget screen) async {
  await tester.binding.setSurfaceSize(const Size(390, 844));
  addTearDown(() => tester.binding.setSurfaceSize(null));
  await tester.pumpWidget(MaterialApp(
    theme: AppTheme.build(loadFonts: false),
    home: screen,
  ));
}

/// Frame 604:1938 ("… / Upgrade / Updated") is the upgrade notice with the same
/// 281x160 text block at 55/298 and the same 187x56 action at 102/490.
void main() {
  testWidgets('the notice text is the exported string', (tester) async {
    final page = jsonDecode(
        File('design/figma/raw/saymo.page-page-2.json').readAsStringSync());
    Map<String, dynamic>? findNode(dynamic node) {
      if (node is! Map) return null;
      if (node['id'] == '604:1938') return node.cast<String, dynamic>();
      for (final child in (node['children'] as List? ?? const [])) {
        final hit = findNode(child);
        if (hit != null) return hit;
      }
      return null;
    }

    String? text;
    void walk(dynamic node) {
      if (node is! Map) return;
      final t = node['text'];
      if (t is Map && (t['characters'] as String?)?.contains('Новый тариф') == true) {
        text = t['characters'] as String;
      }
      for (final child in (node['children'] as List? ?? const [])) {
        walk(child);
      }
    }

    Map<String, dynamic>? frame;
    for (final node in (page['nodes'] as List)) {
      frame = findNode(node);
      if (frame != null) break;
    }
    expect(frame, isNotNull, reason: 'frame 604:1938 is in the snapshot');
    walk(frame);
    expect(text, PlanChangeNoticeScreen.upgradeText,
        reason: 'the screen must render the exported characters');

    await pumpScreen(tester, const PlanChangeNoticeScreen(
        notice: PlanNotice.updated));
    expect(tester.getRect(find.text(PlanChangeNoticeScreen.upgradeText)).top, 298);
    expect(tester.getRect(find.byType(TextButton)).top, 490);
  });

  testWidgets('/settings/subscription/updated route opens the notice', (tester) async {
    await pumpScreen(tester, const PlanChangeNoticeScreen(
        notice: PlanNotice.updated));
    await tester.pumpWidget(const SayMoApp(loadFonts: false));
    await tester.pumpAndSettle();
    tester.state<NavigatorState>(find.byType(Navigator))
        .pushNamed('/settings/subscription/updated');
    await tester.pumpAndSettle();
    expect(find.byType(PlanChangeNoticeScreen), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
