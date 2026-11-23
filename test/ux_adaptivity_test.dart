// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/foundation/figma_viewport.dart';
import 'package:saymo_flutter/features/auth/auth_error_screen.dart';
import 'package:saymo_flutter/features/auth/forgot_password_screen.dart';
import 'package:saymo_flutter/features/auth/reset_password_screen.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/features/auth/sign_up_screen.dart';
import 'package:saymo_flutter/features/auth/verification_code_screen.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';
import 'package:saymo_flutter/features/launch/launch_screen.dart';
import 'package:saymo_flutter/features/settings/difficulty_screen.dart';
import 'package:saymo_flutter/features/settings/email_screen.dart';
import 'package:saymo_flutter/features/settings/password_screen.dart';
import 'package:saymo_flutter/features/settings/payment_history_screen.dart';
import 'package:saymo_flutter/features/settings/personal_info_screen.dart';
import 'package:saymo_flutter/features/settings/plan_change_notice_screen.dart';
import 'package:saymo_flutter/features/settings/program_screen.dart';
import 'package:saymo_flutter/features/settings/security_code_screen.dart';
import 'package:saymo_flutter/features/settings/security_screen.dart';
import 'package:saymo_flutter/features/settings/settings_screen.dart';
import 'package:saymo_flutter/features/settings/subscription_change_screen.dart';
import 'package:saymo_flutter/features/settings/subscription_completed_screen.dart';
import 'package:saymo_flutter/features/settings/subscription_screen.dart';
import 'package:saymo_flutter/features/tutorial/lesson_completion_screen.dart';
import 'package:saymo_flutter/features/tutorial/restart_tutorial_screen.dart';
import 'package:saymo_flutter/features/tutorial/submit_answer_screen.dart';
import 'package:saymo_flutter/features/tutorial/trial_difficulty_screen.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_screen.dart';
import 'package:saymo_flutter/features/tutorial/tutorial_creative_screen.dart';

/// UX audit hook 2: the 390x844 frames must stay usable on phone widths.
///
/// The screens are absolute Figma frames, so below 390 they are scaled, not
/// re-flowed ([FigmaViewport]). These tests prove two things: the frame lands
/// exactly on the viewport width, and no screen throws while laying out at the
/// three widths the audit rubric asks for (small phone, the frame, a tablet).
void main() {
  final screens = <String, Widget>{
    '/': LaunchScreen(onSignIn: () {}, onTryFree: () {}),
    '/sign-in': SignInScreen(onSubmit: () {}, onGoogle: () {},
        onForgotPassword: () {}, onBack: () {}),
    '/sign-up': SignUpScreen(onRoleSelected: (_) {}, onBack: () {}),
    '/verification-code': VerificationCodeScreen(onSubmit: () {}, onResend: () {},
        onBack: () {}),
    '/forgot-password': ForgotPasswordScreen(onSubmit: () {}, onBack: () {}),
    '/reset-password': ResetPasswordScreen(onSubmit: () {}, onBack: () {}),
    '/auth-error': AuthErrorScreen(onSubmit: () {}, onGoogle: () {}, onBack: () {}),
    '/home': HomeScreen(onMenu: () {}, onBannerTap: () {}, onLesson: (_) {},
        onHelp: () {}, onTabChanged: (_) {}),
    '/settings': SettingsScreen(onBack: () {}, onPersonalData: () {},
        onProgram: () {}, onSecurity: () {}, onSubscription: () {}),
    '/settings/personal': PersonalInfoScreen(onBack: () {}, onEdit: () {}),
    '/settings/personal/edit': PersonalInfoScreen(
        editing: true, onBack: () {}, onEdit: () {}),
    '/settings/program': ProgramScreen(onBack: () {}, onChangeLevel: () {}),
    '/settings/difficulty': DifficultyScreen(onBack: () {}, onConfirm: () {}),
    '/settings/security': SecurityScreen(onBack: () {}, onChangeEmail: () {},
        onChangePassword: () {}),
    '/settings/security/password': PasswordScreen(onBack: () {}, onConfirm: () {}),
    '/settings/security/email': EmailScreen(onBack: () {}, onConfirm: () {}),
    '/settings/security/verification': SecurityCodeScreen(
        onBack: () {}, onConfirm: () {}, onResend: () {}),
    '/settings/subscription': SubscriptionScreen(onBack: () {},
        onChangePlan: () {}, onPaymentHistory: () {}, onCancel: () {}),
    '/settings/subscription/change': SubscriptionChangeScreen(onPlanSelected: (_) {}),
    '/settings/subscription/payments': PaymentHistoryScreen(
        onBack: () {}, onHelp: () {}),
    '/settings/subscription/upgrade': PlanChangeNoticeScreen(
        upgrade: true, onBack: () {}, onConfirm: () {}),
    '/settings/subscription/downgrade': PlanChangeNoticeScreen(
        upgrade: false, onBack: () {}, onConfirm: () {}),
    '/settings/subscription/completed': SubscriptionCompletedScreen(onDone: () {}),
    '/trial/lesson-01': TrialLessonScreen(number: 'Занятие №1',
        body: TrialLessonScreen.taskOne, onBack: () {}, onHint: () {}),
    '/trial/difficulty': TrialDifficultyScreen(onBack: () {}, onAnswer: (_) {}),
    '/trial/submit-answer': SubmitAnswerScreen(onBack: () {}, onHint: () {}),
    '/trial/lesson-03': TutorialCreativeScreen(onBack: () {}, onDone: () {}),
    '/tutorial/lesson-completion': LessonCompletionScreen(onBack: () {}),
    '/tutorial/restart': RestartTutorialScreen(onBack: () {}),
  };

  const sizes = <String, Size>{
    '320x568': Size(320, 568),
    '390x844': Size(390, 844),
    '768x1024': Size(768, 1024),
  };

  /// The production tree: routes sit inside [FigmaViewport].
  Future<void> pumpRoute(WidgetTester tester, Widget screen, Size size) async {
    tester.view.physicalSize = size;
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      theme: AppTheme.build(loadFonts: false),
      builder: (context, child) => FigmaViewport(child: child ?? const SizedBox.shrink()),
      home: screen,
    ));
    await tester.pump();
  }

  for (final entry in screens.entries) {
    for (final size in sizes.entries) {
      testWidgets('${entry.key} @ ${size.key}: lays out without overflow',
          (tester) async {
        await pumpRoute(tester, entry.value, size.value);
        await tester.pump();
        expect(tester.takeException(), isNull,
            reason: '${entry.key} at ${size.key} throws');
      });
    }
  }

  group('FigmaViewport', () {
    Future<Rect> frameRect(WidgetTester tester, Size size) async {
      await pumpRoute(tester, const SizedBox(key: Key('probe-screen')), size);
      final box = tester.renderObject<RenderBox>(find.byKey(const Key('figma-frame')));
      return MatrixUtils.transformRect(
          box.getTransformTo(null), Offset.zero & box.size);
    }

    testWidgets('320: the 390 frame is scaled to the viewport width', (tester) async {
      final rect = await frameRect(tester, const Size(320, 568));
      expect(rect.width, closeTo(320, 0.5));
      expect(rect.left, closeTo(0, 0.5));
      // 844 * 320/390, the part the outer scroll view can reach.
      expect(rect.height, closeTo(844 * 320 / 390, 0.5));
      expect(tester.takeException(), isNull);
    });

    testWidgets('390: the frame is drawn 1:1', (tester) async {
      await pumpRoute(tester, const SizedBox(key: Key('probe-screen')),
          const Size(390, 844));
      expect(find.byKey(const Key('figma-frame')), findsNothing,
          reason: 'no scaling is applied at the design width');
      final probe = tester.getRect(find.byKey(const Key('probe-screen')));
      expect(probe.width, closeTo(390, 0.5));
    });

    testWidgets('768: the frame is not scaled, the screen stays full-bleed', (tester) async {
      await pumpRoute(tester, const SizedBox(key: Key('probe-screen')),
          const Size(768, 1024));
      expect(find.byKey(const Key('figma-frame')), findsNothing);
      final probe = tester.getRect(find.byKey(const Key('probe-screen')));
      expect(probe.width, closeTo(768, 0.5));
      expect(tester.takeException(), isNull);
    });
  });
}
