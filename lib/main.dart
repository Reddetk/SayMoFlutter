// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:async';

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'design_system/foundation/figma_viewport.dart';
import 'design_system/molecules/screen_switcher.dart' show HomeTab;
import 'features/auth/auth_error_screen.dart';
import 'features/auth/forgot_password_screen.dart';
import 'features/auth/reset_password_screen.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/auth/sign_up_screen.dart';
import 'features/auth/verification_code_screen.dart';
import 'features/home/home_screen.dart';
import 'features/settings/personal_info_screen.dart';
import 'features/settings/difficulty_screen.dart';
import 'features/settings/program_screen.dart';
import 'features/settings/email_screen.dart';
import 'features/loading/loading_screen.dart';
import 'features/settings/info_popup_preview.dart';
import 'features/settings/password_screen.dart';
import 'features/settings/payment_history_screen.dart';
import 'features/settings/plan_change_notice_screen.dart';
import 'features/settings/security_code_screen.dart';
import 'features/settings/security_screen.dart';
import 'features/settings/settings_screen.dart';
import 'features/tutorial/trial_difficulty_screen.dart';
import 'features/tutorial/lesson_completion_screen.dart';
import 'features/tutorial/restart_tutorial_screen.dart';
import 'features/tutorial/submit_answer_screen.dart';
import 'features/tutorial/tutorial_popup_preview.dart';
import 'features/tutorial/trial_lesson_screen.dart';
import 'features/tutorial/tutorial_creative_screen.dart';
import 'features/settings/subscription_change_screen.dart';
import 'features/settings/subscription_choise_screen.dart';
import 'features/settings/subscription_completed_screen.dart';
import 'features/settings/subscription_screen.dart';
import 'features/launch/launch_screen.dart';

void main() => runApp(const SayMoApp());

/// Until the API exists, actions acknowledge the tap instead of staying silent.
void _pending(BuildContext context, String destination) =>
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$destination: пока не подключено.')));

void _to(BuildContext context, String route) => Navigator.of(context).pushNamed(route);
void _back(BuildContext context) => Navigator.of(context).maybePop();
void _say(BuildContext context, String text) =>
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));

class SayMoApp extends StatelessWidget {
  const SayMoApp({super.key, this.loadFonts = true, this.navigatorObservers = const []});
  final bool loadFonts;

  /// Tests read the route stack through this; the app passes none.
  final List<NavigatorObserver> navigatorObservers;

  /// Named routes exist so a screen can be opened directly (web: /#/sign-up)
  /// and be checked natively. The transitions themselves follow the prototype
  /// (`design/figma/derived/flows.json`) and `saymo-documentation/userflow.md`;
  /// `docs/userflows/saymo-flow.md` lists every step and its status.
  static Map<String, WidgetBuilder> _routes() => {
    '/sign-in': (context) => SignInScreen(
      onBack: () => _back(context),
      onSubmit: () => _to(context, '/home'),
      onForgotPassword: () => _to(context, '/forgot-password'),
      // OAuth needs a real client id and redirect URI; until then the frame's
      // Google button can only acknowledge the tap.
      onGoogle: () => _pending(context, 'Вход через Google'),
    ),
    '/sign-up': (context) => SignUpScreen(
      onBack: () => _back(context),
      // Frame 229:2624 is the role step; the prototype continues to the email
      // verification frame (235/236 -> Auth / Verification Code).
      onRoleSelected: (role) => _to(context, '/verification-code'),
    ),
    '/verification-code': (context) => VerificationCodeScreen(
      onBack: () => _back(context),
      // Reset flow: 209 -> Verification Code, 210 -> Reset Password.
      onSubmit: () => _to(context, '/reset-password'),
      onResend: () => _say(context, 'Код отправлен повторно'),
    ),
    '/forgot-password': (context) => ForgotPasswordScreen(
      onBack: () => _back(context),
      onSubmit: () => _to(context, '/verification-code'),
    ),
    '/reset-password': (context) => ResetPasswordScreen(
      onBack: () => _back(context),
      // Documentation: success message, then the user signs in again.
      onSubmit: () => _to(context, '/sign-in'),
    ),
    '/auth-error': (context) => const _AuthErrorRoute(),
    '/trial/lesson-01': (context) => TrialLessonScreen(
      number: 'Занятие №1', runs: trialLessonOne,
      onBack: () => _back(context),
      onHint: () => _pending(context, 'Подсказка'),
      // Frame 264 "Занятие выполнено" -> Trial / Difficulty selection (509:756).
      onUploadDone: () => _to(context, '/trial/difficulty'),
    ),
    '/trial/lesson-02': (context) => TrialLessonScreen(
      number: 'Занятие №2', runs: trialLessonTwo,
      // Frame 531:1295 nudges the body to 23/156.
      bodyLeft: 23, bodyTop: 156,
      onBack: () => _back(context),
      onHint: () => _pending(context, 'Подсказка'),
      // Frame 264 "Занятие выполнено" -> Tutorial / Creative Lesson (509:860).
      onUploadDone: () => _to(context, '/trial/lesson-03'),
    ),
    '/trial/difficulty': (context) => TrialDifficultyScreen(
      onBack: () => _back(context),
      // The documentation branches on the answer (509:756); the frames give one
      // next lesson, so every answer continues to Lesson 02 for now.
      onAnswer: (answer) => _to(context, '/trial/lesson-02'),
    ),
    '/trial/lesson-03': (context) => TutorialCreativeScreen(
      onBack: () => _back(context),
      // Frame 509:954 -> Popup/Buttons (509:957) over the lesson.
      onRegister: () => _to(context, '/sign-up'),
      onLater: () => _to(context, '/'),
    ),
    '/tutorial/creative': (context) => TutorialCreativeScreen(
      onBack: () => _back(context),
      onDone: () => _to(context, '/tutorial/lesson-completion'),
    ),
    '/trial/submit-answer': (context) => SubmitAnswerScreen(
      onBack: () => _back(context),
      // Frame 485:6999: the left arrow goes back to the completion hint, the
      // right one forward to the restart hint.
      onPrevHint: () => _to(context, '/tutorial/lesson-completion'),
      onNextHint: () => _to(context, '/tutorial/restart'),
      onHint: () => _pending(context, 'Подсказка'),
      onAttach: () => _pending(context, 'Загрузка фото'),
    ),
    '/tutorial/lesson-completion': (context) => LessonCompletionScreen(
      onBack: () => _back(context),
      // Frame 485:6878 draws a single right arrow to Submit Answer.
      onNextHint: () => _to(context, '/trial/submit-answer'),
      onHint: () => _pending(context, 'Подсказка'),
      onAttach: () => _pending(context, 'Загрузка фото'),
    ),
    '/tutorial/restart': (context) => RestartTutorialScreen(
      onBack: () => _back(context),
      // Frame 485:7026: back to Submit Answer, forward to the first lesson.
      onPrevHint: () => _to(context, '/trial/submit-answer'),
      onNextHint: () => _to(context, '/trial/lesson-01'),
      onHint: () => _pending(context, 'Подсказка'),
      onAttach: () => _pending(context, 'Загрузка фото'),
    ),
    '/loading': (context) => const LoadingScreen(),
    '/loading/payment': (context) => const _PaymentLoadingRoute(
        next: '/settings/subscription/completed'),
    '/loading/payment/change': (context) => const _PaymentLoadingRoute(
        next: '/settings/subscription/updated'),
    '/popup/default': (context) => const InfoPopupPreview(),
    '/tutorial/popup': (context) => const TutorialPopupPreview(),
    '/settings/security/verification': (context) => SecurityCodeScreen(
      onBack: () => _back(context),
      onConfirm: () {
        _say(context, 'Код принят');
        _back(context);
      },
      onResend: () => _pending(context, 'Код отправлен повторно'),
    ),
    '/settings/security/email': (context) => EmailScreen(
      onBack: () => _back(context),
      // Settings / Security / Email -> Verification Code (prototype edge).
      onConfirm: () => _to(context, '/settings/security/verification'),
    ),
    '/settings/security/password': (context) => PasswordScreen(
      onBack: () => _back(context),
      onConfirm: () => _to(context, '/settings/security/verification'),
    ),
    '/settings/security': (context) => SecurityScreen(
      onBack: () => _back(context),
      onChangeEmail: () => _to(context, '/settings/security/email'),
      onChangePassword: () => _to(context, '/settings/security/password'),
    ),
    // Frame 268:3725: the public plan chooser the home banner opens.
    '/subscription': (context) => SubscriptionChoiseScreen(
      onBack: () => _back(context),
      onConnect: (plan) => _to(context, '/loading/payment'),
    ),
    '/settings/subscription/completed': (context) => SubscriptionCompletedScreen(
      onBack: () => _back(context),
      // Frame 300:4150: the "Тариф активирован!" popup leads home.
      onDone: () => _to(context, '/home'),
    ),
    '/settings/subscription/updated': (context) => PlanChangeNoticeScreen(
      notice: PlanNotice.updated,
      onBack: () => _back(context),
      onDone: () => _to(context, '/home'),
    ),
    '/settings/subscription/upgrade': (context) => PlanChangeNoticeScreen(
      notice: PlanNotice.upgrade,
      onBack: () => _back(context),
      // Payment is an external WebPay page; the app waits on the loading frame,
      // which returns to the "Updated" notice (649:3251).
      onConfirm: () => _to(context, '/loading/payment/change'),
    ),
    '/settings/subscription/downgrade': (context) => PlanChangeNoticeScreen(
      notice: PlanNotice.downgrade,
      onBack: () => _back(context),
      // The downgrade is scheduled: the popup returns to the subscription.
      onDone: () => _to(context, '/settings/subscription'),
    ),
    '/settings/subscription/change': (context) => SubscriptionChangeScreen(
      onBack: () => _back(context),
      // 27 BYN is the current plan, so 53 BYN is the upgrade path.
      onConfirm: (plan) => _to(context, plan == 'Движение вперед'
          ? '/settings/subscription/upgrade'
          : '/settings/subscription/downgrade'),
    ),
    '/settings/subscription/payments': (context) => PaymentHistoryScreen(
      onBack: () => _back(context),
      onHelp: () => _pending(context, 'Помощь'),
    ),
    '/settings/subscription': (context) => SubscriptionScreen(
      onBack: () => _back(context),
      onChangePlan: () => _to(context, '/settings/subscription/change'),
      onPaymentHistory: () => _to(context, '/settings/subscription/payments'),
      // The documentation wants a "cancel until [date]" confirmation, and the
      // frames do not contain it (300:4150 is a plan list), so this step is
      // recorded as a design gap instead of being invented.
      onCancel: () => _pending(context, 'Отмена подписки'),
    ),
    '/settings/difficulty': (context) => DifficultyScreen(
      onBack: () => _back(context),
      onConfirm: () {
        _say(context, 'Уровень изменён');
        _back(context);
      },
    ),
    '/settings/program': (context) => ProgramScreen(
      onBack: () => _back(context),
      onChangeLevel: () => _to(context, '/settings/difficulty'),
    ),
    '/settings/personal/edit': (context) => PersonalInfoScreen(
      editing: true,
      onBack: () => _back(context),
      // Frame 183 -> "Данные обновлены": a toast, then back to the card view.
      onEdit: () {
        _say(context, 'Данные обновлены');
        _back(context);
      },
    ),
    '/settings/personal': (context) => PersonalInfoScreen(
      onBack: () => _back(context),
      onEdit: () => _to(context, '/settings/personal/edit'),
    ),
    '/settings': (context) => SettingsScreen(
      onBack: () => _back(context),
      onPersonalData: () => _to(context, '/settings/personal'),
      onProgram: () => _to(context, '/settings/program'),
      onSecurity: () => _to(context, '/settings/security'),
      onSubscription: () => _to(context, '/settings/subscription'),
    ),
    '/home': (context) => const _HomeRoute(),
    '/home/expired': (context) => const _HomeRoute(expired: true),
  };

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SayMo', debugShowCheckedModeBanner: false,
    theme: AppTheme.build(loadFonts: loadFonts),
    // Frames are 390x844; on narrower phones the frame is scaled instead of
    // clipped (see FigmaViewport).
    builder: (context, child) => FigmaViewport(child: child ?? const SizedBox.shrink()),
    routes: _routes(),
    navigatorObservers: navigatorObservers,
    home: Builder(builder: (context) => LaunchScreen(
      onSignIn: () => _to(context, '/sign-in'),
      // No onboarding role frame exists (229:2661 is not drawn), so the free
      // trial starts at its first exercise.
      onTryFree: () => _to(context, '/trial/lesson-01'),
    )),
  );
}

/// The error frame is pre-filled with demo values. The controllers belong to the
/// route, not to its builder: a controller created in `build` is recreated on
/// every rebuild and never disposed.
class _AuthErrorRoute extends StatefulWidget {
  const _AuthErrorRoute();

  @override
  State<_AuthErrorRoute> createState() => _AuthErrorRouteState();
}

class _AuthErrorRouteState extends State<_AuthErrorRoute> {
  late final TextEditingController _email =
      TextEditingController(text: AuthErrorScreen.demoEmail);
  late final TextEditingController _password =
      TextEditingController(text: AuthErrorScreen.demoPassword);

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthErrorScreen(
    onSubmit: () => _to(context, '/home'),
    onForgotPassword: () => _to(context, '/forgot-password'),
    onGoogle: () => _pending(context, 'Вход через Google'),
    emailController: _email,
    passwordController: _password,
  );
}

/// The home tab switcher is a real control, not a callback stub.
class _HomeRoute extends StatefulWidget {
  const _HomeRoute({this.expired = false});
  final bool expired;

  @override
  State<_HomeRoute> createState() => _HomeRouteState();
}

class _HomeRouteState extends State<_HomeRoute> {
  HomeTab _tab = HomeTab.main;

  @override
  Widget build(BuildContext context) => HomeScreen(
    tab: _tab,
    expired: widget.expired,
    onTabChanged: (tab) => setState(() => _tab = tab),
    onMenu: () => _to(context, '/settings'),
    // 660:1549 / 660:1364: the banner arrow opens Subscription / Choise.
    onBannerTap: () => _to(context, '/subscription'),
    // 660:1549 marks lessons 1-3 as completed, 4 as active and 5 as future:
    // the completed and future nodes answer with the documentation's message,
    // the active one opens the lesson screen.
    onLesson: (id) => switch (id) {
      '1' || '2' || '3' =>
        _say(context, 'Вы с этим уже справились'),
      '4' => _to(context, '/trial/lesson-01'),
      _ => _say(context, 'Этот урок откроется позже'),
    },
    onHelp: () => _pending(context, 'Подсказка'),
  );
}

/// Loading / Payment: the prototype returns to the app after a timeout.
class _PaymentLoadingRoute extends StatefulWidget {
  const _PaymentLoadingRoute({required this.next});
  /// Where the payment lands: 649:3208 -> Completed, 649:3251 -> Updated.
  final String next;

  @override
  State<_PaymentLoadingRoute> createState() => _PaymentLoadingRouteState();
}

class _PaymentLoadingRouteState extends State<_PaymentLoadingRoute> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(milliseconds: 2500), () {
      if (mounted) {
        Navigator.of(context).pushReplacementNamed(widget.next);
      }
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => const LoadingScreen(payment: true);
}
