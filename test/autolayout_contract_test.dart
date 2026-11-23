// ignore_for_file: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/icons/app_icon.dart';
import 'package:saymo_flutter/design_system/inputs/app_text_field.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';
import 'package:saymo_flutter/design_system/typography/app_text.dart';
import 'package:saymo_flutter/features/auth/forgot_password_screen.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/features/auth/sign_up_screen.dart';
import 'package:saymo_flutter/features/auth/verification_code_screen.dart';

/// Executable auto-layout contract: every number below is read from the Figma
/// snapshot, not typed by hand. A change that moves a gap, a fixed width, an
/// exported text box or an alignment fails here together with the node id that
/// owns the number.
///
/// Rows are asserted absolutely only where the boxes above them are fixed:
/// Sign In, Sign Up and Forgot Password. The Verification Code title wraps by
/// sentence, so its rows are asserted through the gaps (128/32/20), which is
/// what the frame's auto-layout actually specifies.
void main() {
  final pages = [
    jsonDecode(File('design/figma/raw/saymo.page-page-2.json').readAsStringSync()),
  ];

  Map<String, dynamic> node(String id) {
    for (final page in pages) {
      final stack = <Map<String, dynamic>>[...page['nodes']];
      while (stack.isNotEmpty) {
        final n = stack.removeLast();
        if (n['id'] == id) return n;
        final children = n['children'] as List?;
        if (children != null) {
          stack.addAll(children.cast<Map<String, dynamic>>());
        }
      }
    }
    throw StateError('node $id is not in the snapshot');
  }

  Map<String, dynamic> layout(String id) =>
      node(id)['layout'] as Map<String, dynamic>;
  double num_(Map<String, dynamic> n, String key) => (n[key] as num).toDouble();
  double relX(String id, String frame) => num_(node(id), 'x') - num_(node(frame), 'x');
  double relY(String id, String frame) => num_(node(id), 'y') - num_(node(frame), 'y');
  double gap(String id) => num_(layout(id), 'gap');
  Size sizeOf(String id) => Size(num_(node(id), 'w'), num_(node(id), 'h'));

  Future<void> pump(WidgetTester tester, Widget screen) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      home: MediaQuery(
        data: const MediaQueryData(size: Size(390, 844)),
        child: screen,
      ),
    ));
  }

  Rect boxOf(WidgetTester tester, String text) => tester.getRect(
      find.ancestor(of: find.text(text), matching: find.byType(AppText)));

  void expectContent(WidgetTester tester, String frame, String contentId, Key key) {
    final content = tester.getRect(find.byKey(key));
    expect(content.width, num_(node(contentId), 'w'), reason: '$contentId FIXED width');
    expect(content.left, closeTo(relX(contentId, frame), 0.5), reason: '$contentId x');
    expect(content.top, closeTo(relY(contentId, frame), 0.5), reason: '$contentId y');
  }

  void expectBack(WidgetTester tester, String frame, String backId, Key key) {
    // The keyed box is the touch target (44 wide); the glyph keeps the exported
    // 42x44 frame and its position.
    final hit = tester.getRect(find.byKey(key));
    expect(hit.size.width, greaterThanOrEqualTo(44));
    expect(hit.size.height, greaterThanOrEqualTo(44));
    final glyph = tester.getRect(find.descendant(
        of: find.byKey(key), matching: find.byType(AppIcon)));
    expect(glyph.size, sizeOf(backId));
    expect(glyph.topLeft, Offset(relX(backId, frame), relY(backId, frame)));
  }

  testWidgets('227:2053 verification: content 353@19/104, gaps 128/32/20',
      (tester) async {
    await pump(tester, const VerificationCodeScreen());
    expectContent(tester, '227:2053', '458:5823', const Key('verification-content'));

    final title = tester.getRect(find.text(VerificationCodeScreen.title));
    final field = tester.getRect(find.byType(AppTextField));
    final button = tester.getRect(find.byType(AppButton));
    final link = tester.getRect(find.byType(TextLink));

    expect(title.top, relY('227:2060', '227:2053'));
    // 458:5823 gap 128: title -> form.
    expect(field.top - title.bottom, gap('458:5823'));
    expect(field.size, sizeOf('229:2393'));
    // 229:2758 gap 32: field -> button.
    expect(button.top - field.bottom, gap('229:2758'));
    expect(button.height, num_(node('229:2389'), 'h'));
    // 229:2761 gap 20: button -> link; the exported link box is 31 high.
    expect(link.top - button.bottom, gap('229:2761'));
    expect(link.height, num_(node('229:2386'), 'h'));
    // Both form frames are centre-aligned; the content column too.
    expect(link.center.dx, closeTo(field.center.dx, 0.5));
    expect(button.center.dx, closeTo(field.center.dx, 0.5));
    expect(tester.getRect(find.byKey(const Key('verification-content'))).center.dx,
        closeTo(field.center.dx, 0.5));

    expectBack(tester, '227:2053', '227:2054', const Key('verification-back'));
  });

  testWidgets('227:1974 sign in: content 318@36/94, rows 320/406/480/607/695',
      (tester) async {
    await pump(tester, SignInScreen(onSubmit: () {}, onGoogle: () {}));
    expectContent(tester, '227:1974', '458:5778', const Key('sign-in-content'));

    final wordmark = boxOf(tester, 'SAY   MO.');
    final title = boxOf(tester, 'С возвращением!');
    final email = tester.getRect(find.byType(AppTextField).at(0));
    final password = tester.getRect(find.byType(AppTextField).at(1));
    final link = tester.getRect(find.byType(TextLink));
    final primary = tester.getRect(find.byType(AppButton).at(0));
    final secondary = tester.getRect(find.byType(AppButton).at(1));

    // Exported boxes: wordmark 67, title 31, link 31.
    expect(wordmark.height, num_(node('458:5686'), 'h'));
    expect(title.height, num_(node('227:2002'), 'h'));
    expect(link.height, num_(node('229:2362'), 'h'));
    // 458:5778 gap 64: wordmark -> title.
    expect(title.top - wordmark.bottom, gap('458:5778'));
    // 458:5777 gap 64: title -> form.
    expect(email.top - title.bottom, gap('458:5777'));
    // 229:2729 gap 32: email -> password.
    expect(password.top - email.bottom, gap('229:2729'));
    expect(email.size, sizeOf('229:2730'));
    // 458:5773 gap 20, counter=MAX: password -> link; link on the right.
    expect(link.top - password.bottom, gap('458:5773'));
    expect(link.right, closeTo(email.right, 0.5));
    // 458:5774 gap 96: link -> buttons; 458:5687 gap 32: primary -> secondary.
    expect(primary.top - link.bottom, gap('458:5774'));
    expect(secondary.top - primary.bottom, gap('458:5687'));
    expect(primary.width, lessThanOrEqualTo(email.width));
    expect(primary.center.dx, closeTo(email.center.dx, 0.5));
    expect(secondary.width, num_(node('458:5778'), 'w'));
    expect(secondary.height, num_(node('419:5427'), 'h'));
    // With the exported boxes reproduced, the rows are the frame rows.
    expect(email.top, relY('229:2730', '227:1974'));
    expect(password.top, relY('229:2731', '227:1974'));
    expect(link.top, relY('229:2362', '227:1974'));
    expect(primary.top, relY('229:2360', '227:1974'));
    expect(secondary.top, relY('419:5427', '227:1974'));

    expectBack(tester, '227:1974', '731:1017', const Key('sign-in-back'));
  });

  testWidgets('229:2624 sign up: content 296@47/84, rows 319/408/561/625/705',
      (tester) async {
    await pump(tester, const SignUpScreen());
    expectContent(tester, '229:2624', '458:5835', const Key('sign-up-content'));

    final wordmark = boxOf(tester, 'SAY   MO.');
    final title = boxOf(tester, 'Добро пожаловать!');
    final first = tester.getRect(find.byType(AppTextField).at(0));
    final second = tester.getRect(find.byType(AppTextField).at(1));
    final caption = tester.getRect(find.text('Продолжить как:'));
    final patient = tester.getRect(find.byType(AppButton).at(0));
    final relative = tester.getRect(find.byType(AppButton).at(1));

    expect(wordmark.height, num_(node('458:5827'), 'h'));
    // 458:5833 gap 64: wordmark -> title; 458:5832 gap 64: title -> fields.
    expect(title.top - wordmark.bottom, gap('458:5833'));
    expect(first.top - title.bottom, gap('458:5832'));
    // 229:2647 gap 32: first name -> last name.
    expect(second.top - first.bottom, gap('229:2647'));
    expect(first.size, sizeOf('731:1003'));
    // 458:5834 gap 96: fields -> caption; 458:5835 gap 32: caption -> roles.
    expect(caption.top - second.bottom, gap('458:5834'));
    expect(patient.top - caption.bottom, gap('458:5835'));
    // 229:2727 gap 24: patient -> relative, both 180 wide.
    expect(relative.top - patient.bottom, gap('229:2727'));
    expect(patient.size, Size(num_(node('229:2727'), 'w'), num_(node('229:2723'), 'h')));
    expect(caption.left, closeTo(relX('229:2654', '229:2624'), 0.5));
    expect(patient.center.dx, closeTo(
        relX('229:2727', '229:2624') + num_(node('229:2727'), 'w') / 2, 0.5));
    // With the wordmark box at 67, the rows are the frame rows.
    expect(first.top, relY('731:1003', '229:2624'));
    expect(second.top, relY('731:1005', '229:2624'));
    expect(caption.top, relY('229:2654', '229:2624'));
    expect(patient.top, relY('229:2723', '229:2624'));
    expect(relative.top, relY('229:2725', '229:2624'));

    expectBack(tester, '229:2624', '731:1020', const Key('sign-up-back'));
  });

  testWidgets('227:2064 forgot password: content 320@35/154, title box 74, rows 356/442',
      (tester) async {
    await pump(tester, const ForgotPasswordScreen());
    expectContent(tester, '227:2064', '458:5822', const Key('forgot-content'));

    final title = boxOf(tester, 'Забыли пароль?');
    final field = tester.getRect(find.byType(AppTextField));
    final button = tester.getRect(find.byType(AppButton));

    // 227:2071 is a 74 px box around the 40 px h2 line.
    expect(title.height, num_(node('227:2071'), 'h'));
    // 458:5822 gap 128: title -> form; 229:2757 gap 32: field -> button.
    expect(field.top - title.bottom, gap('458:5822'));
    expect(field.size, sizeOf('229:2365'));
    expect(button.top - field.bottom, gap('229:2757'));
    expect(button.height, num_(node('229:2567'), 'h'));
    expect(button.center.dx, closeTo(field.center.dx, 0.5));
    // The 74 px box puts the rows on the frame rows.
    expect(field.top, relY('229:2365', '227:2064'));
    expect(button.top, relY('229:2567', '227:2064'));

    expectBack(tester, '227:2064', '227:2072', const Key('forgot-back'));
  });
}
