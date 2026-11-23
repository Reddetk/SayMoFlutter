// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/core/theme/app_theme.dart';
import 'package:saymo_flutter/design_system/molecules/text_link.dart';
import 'package:saymo_flutter/features/auth/auth_error_screen.dart';
import 'package:saymo_flutter/features/auth/forgot_password_screen.dart';
import 'package:saymo_flutter/features/auth/reset_password_screen.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/features/auth/sign_up_screen.dart';
import 'package:saymo_flutter/features/auth/verification_code_screen.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';
import 'package:saymo_flutter/features/launch/launch_screen.dart';
import 'package:saymo_flutter/features/loading/loading_screen.dart';
import 'package:saymo_flutter/features/settings/difficulty_screen.dart';
import 'package:saymo_flutter/features/settings/email_screen.dart';
import 'package:saymo_flutter/features/settings/info_popup_preview.dart';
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
import 'package:saymo_flutter/features/tutorial/tutorial_popup_preview.dart';

/// UX audit hook 1: a control a thumb is supposed to hit is at least 44x44.
///
/// Inline text links are the one exception: the frames draw them as a 31 px
/// text line, and WCAG 2.2 AA (2.5.8, Target Size) asks 24x24 for them, not 44.
/// Growing the line to 44 would move every element below it and break the
/// 1:1 layout, so the rule follows the standard instead of inventing one.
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
    '/popup/default': const InfoPopupPreview(),
    '/tutorial/popup': const TutorialPopupPreview(),
    '/loading': const LoadingScreen(animate: false),
  };

  // Screens whose whole body is a state, not a control surface.
  const noControls = {'/loading'};

  for (final entry in screens.entries) {
    testWidgets('${entry.key}: tappable controls are at least 44x44', (tester) async {
      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(MaterialApp(
        theme: AppTheme.build(loadFonts: false),
        home: entry.value,
      ));
      await tester.pump();

      final tappables = <Element>[
        ...find.byType(TextButton).evaluate(),
        ...find.byType(InkWell).evaluate(),
        ...find.byType(GestureDetector).evaluate(),
        ...find.byType(IconButton).evaluate(),
      ];
      if (!noControls.contains(entry.key)) {
        expect(tappables, isNotEmpty, reason: '${entry.key} has no controls at all');
      }

      final tooSmall = <String>[];
      for (final element in tappables) {
        final render = element.renderObject;
        if (render is! RenderBox || !render.hasSize) continue;
        // A text link is measured by the WCAG 2.2 AA minimum, a control by 44.
        final link = element.findAncestorWidgetOfExactType<TextLink>() != null ||
            element.widget is TextLink;
        final minWidth = link ? 24.0 : 44.0;
        final minHeight = link ? 24.0 : 44.0;
        final size = render.size;
        if (size.width + 0.01 < minWidth || size.height + 0.01 < minHeight) {
          tooSmall.add('${element.widget.runtimeType} '
              '${size.width.toStringAsFixed(0)}x${size.height.toStringAsFixed(0)}'
              '${link ? ' (link)' : ''}');
        }
      }
      expect(tooSmall, isEmpty,
          reason: '${entry.key}: controls under 44x44 (links 24x24): $tooSmall');
    });
  }
}
