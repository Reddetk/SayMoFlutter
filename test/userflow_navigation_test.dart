// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:saymo_flutter/design_system/buttons/app_button.dart';
import 'package:saymo_flutter/design_system/molecules/lesson_controls.dart';
import 'package:saymo_flutter/design_system/molecules/screen_switcher.dart';
import 'package:saymo_flutter/features/auth/forgot_password_screen.dart';
import 'package:saymo_flutter/features/auth/reset_password_screen.dart';
import 'package:saymo_flutter/features/auth/sign_in_screen.dart';
import 'package:saymo_flutter/features/auth/verification_code_screen.dart';
import 'package:saymo_flutter/features/home/home_screen.dart';
import 'package:saymo_flutter/features/settings/difficulty_screen.dart';
import 'package:saymo_flutter/features/settings/password_screen.dart';
import 'package:saymo_flutter/features/settings/personal_info_screen.dart';
import 'package:saymo_flutter/features/settings/program_screen.dart';
import 'package:saymo_flutter/features/settings/security_code_screen.dart';
import 'package:saymo_flutter/features/settings/security_screen.dart';
import 'package:saymo_flutter/features/settings/subscription_change_screen.dart';
import 'package:saymo_flutter/features/settings/subscription_screen.dart';
import 'package:saymo_flutter/features/tutorial/trial_finished_popup.dart';
import 'package:saymo_flutter/features/tutorial/trial_lesson_screen.dart';
import 'package:saymo_flutter/main.dart';

/// Records the route stack so a test can assert where a tap actually lands.
class RouteSpy extends NavigatorObserver {
  final List<String> stack = [];
  String? get current => stack.isEmpty ? null : stack.last;

  @override
  void didPush(Route<dynamic> route, Route<dynamic>? previousRoute) {
    stack.add(route.settings.name ?? '?');
  }

  @override
  void didPop(Route<dynamic> route, Route<dynamic>? previousRoute) {
    if (stack.isNotEmpty) stack.removeLast();
  }

  @override
  void didReplace({Route<dynamic>? newRoute, Route<dynamic>? oldRoute}) {
    if (stack.isNotEmpty) stack.removeLast();
    stack.add(newRoute?.settings.name ?? '?');
  }
}

/// The transitions themselves: every documented step must reach its screen.
///
/// Source of truth: `design/figma/derived/flows.json` (prototype edges) and
/// `saymo-documentation/userflow.md`, mapped in `docs/userflows/saymo-flow.md`.
void main() {
  late RouteSpy spy;

  Future<void> pumpApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    spy = RouteSpy();
    await tester.pumpWidget(SayMoApp(loadFonts: false, navigatorObservers: [spy]));
    await tester.pump(const Duration(milliseconds: 300));
  }

  /// Previous routes stay in the tree, so the visible copy is the last match.
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
  }

  testWidgets('launch: sign in opens the auth screen', (tester) async {
    await pumpApp(tester);
    expect(spy.current, '/');
    await tapText(tester, 'Вход');
    expect(spy.current, '/sign-in');
    expect(find.byType(SignInScreen), findsOneWidget);
  });

  testWidgets('launch: the free trial starts at the first exercise',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Попробовать бесплатно');
    expect(spy.current, '/trial/lesson-01');
    expect(find.byType(TrialLessonScreen), findsOneWidget);
  });

  testWidgets('sign in -> forgot -> code -> reset -> sign in', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Забыли пароль?');
    expect(spy.current, '/forgot-password');
    expect(find.byType(ForgotPasswordScreen), findsOneWidget);

    await tapText(tester, 'Отправить код');
    expect(spy.current, '/verification-code');
    expect(find.byType(VerificationCodeScreen), findsOneWidget);

    await tapText(tester, 'Подтвердить');
    expect(spy.current, '/reset-password');
    expect(find.byType(ResetPasswordScreen), findsOneWidget);

    await tapText(tester, 'Сохранить');
    expect(spy.current, '/sign-in');
    expect(spy.stack, ['/', '/sign-in', '/forgot-password',
        '/verification-code', '/reset-password', '/sign-in']);
  });

  testWidgets('sign in submits to home', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');
    expect(spy.current, '/home');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('home: tabs switch without leaving the screen', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');

    await tester.tap(find.byKey(const Key('tab-more')));
    await tester.pump();
    expect(tester.widget<ScreenSwitcher>(find.byType(ScreenSwitcher)).selected,
        HomeTab.more);
    expect(spy.current, '/home');
  });

  testWidgets('home: menu -> settings -> personal -> edit -> back',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');

    await tester.tap(find.byKey(const Key('home-menu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/settings');

    await tapText(tester, 'Личные данные');
    expect(spy.current, '/settings/personal');
    expect(find.byType(PersonalInfoScreen), findsOneWidget);

    await tapText(tester, 'Редактировать');
    expect(spy.current, '/settings/personal/edit');
    expect(tester.widget<PersonalInfoScreen>(find.byType(PersonalInfoScreen).last)
        .editing, isTrue);

    await tester.tap(find.byKey(const Key('personal-back')).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/settings/personal');
  });

  testWidgets('settings: program -> difficulty', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');
    await tester.tap(find.byKey(const Key('home-menu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tapText(tester, 'Программа');
    expect(spy.current, '/settings/program');
    expect(find.byType(ProgramScreen), findsOneWidget);

    await tapText(tester, 'Изменить');
    expect(spy.current, '/settings/difficulty');
    expect(find.byType(DifficultyScreen), findsOneWidget);
  });

  testWidgets('settings: security -> password -> verification', (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');
    await tester.tap(find.byKey(const Key('home-menu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tapText(tester, 'Безопасность');
    expect(spy.current, '/settings/security');
    expect(find.byType(SecurityScreen), findsOneWidget);

    await tapText(tester, 'Изменить пароль');
    expect(spy.current, '/settings/security/password');
    expect(find.byType(PasswordScreen), findsOneWidget);

    await tapText(tester, 'Подтвердить');
    expect(spy.current, '/settings/security/verification');
    expect(find.byType(SecurityCodeScreen), findsOneWidget);
  });

  testWidgets('subscription: plan -> upgrade -> payment -> notice',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');
    await tester.tap(find.byKey(const Key('home-menu')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    await tapText(tester, 'Подписка');
    expect(spy.current, '/settings/subscription');
    expect(find.byType(SubscriptionScreen), findsOneWidget);

    await tapText(tester, 'Сменить тариф');
    expect(spy.current, '/settings/subscription/change');
    expect(find.byType(SubscriptionChangeScreen), findsOneWidget);

    // The frame preselects nothing: pick the 53 BYN card, then the action.
    await tapText(tester, 'Движение вперед');
    expect(spy.current, '/settings/subscription/change');
    await tapText(tester, SubscriptionChangeScreen.confirmLabel);
    expect(spy.current, '/settings/subscription/upgrade');

    await tapText(tester, 'Подтвердить');
    expect(spy.current, '/loading/payment/change');

    await tester.pump(const Duration(milliseconds: 2600));
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/settings/subscription/updated');
  });

  testWidgets('home: completed and locked lessons answer, the active one opens',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Вход');
    await tapText(tester, 'Вход');

    await tester.tap(find.text('3'));
    await tester.pump();
    expect(spy.current, '/home');
    // ScaffoldMessenger shows the bar on every registered Scaffold, including
    // the inactive routes below, so more than one copy is in the tree.
    expect(find.text('Вы с этим уже справились'), findsWidgets);

    await tester.tap(find.text('4'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/trial/lesson-01');
  });

  testWidgets('trial: paperclip popup -> difficulty -> lesson 02 -> creative',
      (tester) async {
    await pumpApp(tester);
    await tapText(tester, 'Попробовать бесплатно');
    expect(spy.current, '/trial/lesson-01');

    // The paperclip grows into the action and the sheet rises from the bottom.
    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byKey(const Key('attach-popup')), findsOneWidget);
    expect(find.text(LessonAttachButton.doneLabel), findsWidgets);
    expect(spy.current, '/trial/lesson-01');

    // Frame 485:7083 navigates to Trial / Difficulty selection.
    await tester.tap(find.widgetWithText(AppButton, LessonAttachButton.doneLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/trial/difficulty');

    await tester.tap(find.byType(AppButton).last);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/trial/lesson-02');

    // Lesson 02 upload -> Tutorial / Creative Lesson (509:836).
    await tester.tap(find.byKey(const Key('lesson-attach')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(find.widgetWithText(AppButton, LessonAttachButton.doneLabel));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    expect(spy.current, '/trial/lesson-03');

    // Frame 509:954 opens Popup/Buttons over the lesson.
    await tapText(tester, 'Занятие выполнено');
    expect(spy.current, '/trial/lesson-03');
    expect(find.text(TrialFinishedPopup.title), findsOneWidget);
    expect(find.text('Регистрация'), findsOneWidget);

    await tapText(tester, 'Регистрация');
    expect(spy.current, '/sign-up');
  });
}
