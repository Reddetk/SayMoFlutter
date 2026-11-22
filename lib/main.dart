// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:saymo_design/saymo_design.dart';
import 'features/launch/launch_screen.dart';

void main() => runApp(const SayMoApp());

class SayMoApp extends StatelessWidget {
  const SayMoApp({super.key, this.loadFonts = true});
  final bool loadFonts;
  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'SayMo', debugShowCheckedModeBanner: false,
    theme: AppTheme.build(loadFonts: loadFonts),
    home: const LaunchScreen(),
  );
}
