// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/sign_in_screen.dart';
import 'features/launch/launch_screen.dart';

void main() => runApp(const SayMoApp());

/// Until the API exists, actions acknowledge the tap instead of staying silent.
void _pending(BuildContext context, String destination) =>
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('$destination: пока не подключено.')));

class SayMoApp extends StatelessWidget {
  const SayMoApp({super.key, this.loadFonts = true});
  final bool loadFonts;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SayMo', debugShowCheckedModeBanner: false,
    theme: AppTheme.build(loadFonts: loadFonts),
    home: Builder(builder: (context) => LaunchScreen(
      onSignIn: () => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => SignInScreen(
          onBack: () => Navigator.of(context).maybePop(),
          onSubmit: () => _pending(context, 'Вход'),
          onForgotPassword: () => _pending(context, 'Восстановление пароля'),
          onGoogle: () => _pending(context, 'Вход через Google'),
        ),
      )),
      onTryFree: () => _pending(context, 'Пробный период'),
    )),
  );
}
