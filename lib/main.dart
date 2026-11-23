// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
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
import 'features/settings/subscription_completed_screen.dart';
import 'features/settings/subscription_screen.dart';
import 'features/launch/launch_screen.dart';

void main() => runApp(const SayMoApp());

/// Until the API exists, actions acknowledge the tap instead of staying silent.
void _pending(BuildContext context, String destination) =>
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$destination: пока не подключено.')));

class SayMoApp extends StatelessWidget {
  const SayMoApp({super.key, this.loadFonts = true});
  final bool loadFonts;

  /// Named routes exist so a screen can be opened directly (web: /#/sign-up)
  /// and be checked natively. Where a frame has no entry point, that is the
  /// only way in until the design adds one.
  static Map<String, WidgetBuilder> _routes() => {
    '/sign-in': (context) => SignInScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSubmit: () => _pending(context, 'Вход'),
      onForgotPassword: () => _pending(context, 'Восстановление пароля'),
      onGoogle: () => _pending(context, 'Вход через Google'),
    ),
    '/sign-up': (context) => SignUpScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onRoleSelected: (role) => _pending(context, 'Роль: ${role.name}'),
    ),
    '/verification-code': (context) => VerificationCodeScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSubmit: () => _pending(context, 'Проверка кода'),
      onResend: () => _pending(context, 'Повторная отправка кода'),
    ),
    '/forgot-password': (context) => ForgotPasswordScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSubmit: () => _pending(context, 'Отправка кода на email'),
    ),
    '/reset-password': (context) => ResetPasswordScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSubmit: () => _pending(context, 'Сохранение пароля'),
    ),
    '/auth-error': (context) => AuthErrorScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onSubmit: () => _pending(context, 'Вход с ошибкой'),
      onGoogle: () => _pending(context, 'Вход через Google'),
      // The exported values, so the route reproduces the frame exactly.
      emailController: TextEditingController(text: AuthErrorScreen.demoEmail),
      passwordController: TextEditingController(text: AuthErrorScreen.demoPassword),
    ),
    '/trial/lesson-01': (context) => TrialLessonScreen(
      number: 'Занятие №1', body: TrialLessonScreen.taskOne,
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/trial/lesson-02': (context) => TrialLessonScreen(
      number: 'Занятие №2', body: TrialLessonScreen.taskTwo,
      bodyLeft: 23, bodyTop: 156,
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/trial/difficulty': (context) => TrialDifficultyScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onAnswer: (answer) => _pending(context, answer),
    ),
    '/tutorial/restart': (context) => RestartTutorialScreen(
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/tutorial/lesson-completion': (context) => LessonCompletionScreen(
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/loading': (context) => const LoadingScreen(),
    '/loading/payment': (context) => const LoadingScreen(payment: true),
    '/popup/default': (context) => const InfoPopupPreview(),
    '/tutorial/popup': (context) => const TutorialPopupPreview(),
    '/trial/submit-answer': (context) => SubmitAnswerScreen(
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/trial/lesson-03': (context) => TutorialCreativeScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onDone: () => _pending(context, 'Занятие завершено'),
    ),
    '/tutorial/creative': (context) => TutorialCreativeScreen(
      onBack: () => Navigator.of(context).maybePop(),
    ),
    '/settings/security/verification': (context) => SecurityCodeScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Код принят'),
      onResend: () => _pending(context, 'Код отправлен повторно'),
    ),
    '/settings/security/email': (context) => EmailScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Смена email'),
    ),
    '/settings/security/password': (context) => PasswordScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Смена пароля'),
    ),
    '/settings/security': (context) => SecurityScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onChangeEmail: () => _pending(context, 'Изменение email'),
      onChangePassword: () => _pending(context, 'Изменение пароля'),
    ),
    '/settings/subscription/completed': (context) => SubscriptionCompletedScreen(
      onDone: () => _pending(context, 'Тариф активен'),
    ),
    '/settings/subscription/updated': (context) => PlanChangeNoticeScreen(
      upgrade: true,
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Тариф обновлён'),
    ),
    '/settings/subscription/upgrade': (context) => PlanChangeNoticeScreen(
      upgrade: true,
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Переход на тариф'),
    ),
    '/settings/subscription/downgrade': (context) => PlanChangeNoticeScreen(
      upgrade: false,
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Переход на тариф'),
    ),
    '/settings/subscription/change': (context) => SubscriptionChangeScreen(
      onPlanSelected: (plan) => _pending(context, 'Тариф: $plan'),
    ),
    '/settings/subscription/payments': (context) => PaymentHistoryScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onHelp: () => _pending(context, 'Помощь'),
    ),
    '/settings/subscription': (context) => SubscriptionScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onChangePlan: () => _pending(context, 'Смена тарифа'),
      onPaymentHistory: () => _pending(context, 'История платежей'),
      onCancel: () => _pending(context, 'Отмена подписки'),
    ),
    '/settings/difficulty': (context) => DifficultyScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onConfirm: () => _pending(context, 'Уровень выбран'),
    ),
    '/settings/program': (context) => ProgramScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onChangeLevel: () => _pending(context, 'Смена уровня'),
    ),
    '/settings/personal/edit': (context) => PersonalInfoScreen(
      editing: true,
      onBack: () => Navigator.of(context).maybePop(),
      onEdit: () => _pending(context, 'Сохранение'),
    ),
    '/settings/personal': (context) => PersonalInfoScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onEdit: () => _pending(context, 'Редактирование'),
    ),
    '/settings': (context) => SettingsScreen(
      onBack: () => Navigator.of(context).maybePop(),
      onPersonalData: () => _pending(context, 'Личные данные'),
      onProgram: () => _pending(context, 'Программа'),
      onSecurity: () => _pending(context, 'Безопасность'),
      onSubscription: () => _pending(context, 'Подписка'),
    ),
    '/home': (context) => HomeScreen(
      onMenu: () => _pending(context, 'Меню'),
      onBannerTap: () => _pending(context, 'Выбор тарифного плана'),
      onTabChanged: (tab) => _pending(context, 'Раздел: ${tab.name}'),
    ),
  };

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SayMo', debugShowCheckedModeBanner: false,
    theme: AppTheme.build(loadFonts: loadFonts),
    routes: _routes(),
    home: Builder(builder: (context) => LaunchScreen(
      onSignIn: () => Navigator.of(context).pushNamed('/sign-in'),
      onTryFree: () => _pending(context, 'Пробный период'),
    )),
  );
}
