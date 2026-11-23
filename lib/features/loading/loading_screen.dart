// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/app_spinner.dart';

/// Frames 645:1163 (Loading) and 649:3208 (Loading / Payment): the accent
/// background and the 104x104 spinner at 143/370.
class LoadingScreen extends StatelessWidget {
  const LoadingScreen({super.key, this.payment = false, this.animate = true});
  final bool payment;
  final bool animate;

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundAccent,
    body: SizedBox(width: 390, height: 844, child: Stack(children: [
      Positioned(left: 143, top: 370, child: AppSpinner(animate: animate)),
    ])),
  );
}
