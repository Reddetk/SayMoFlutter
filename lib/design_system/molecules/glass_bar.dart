// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'dart:ui' show ImageFilter;
// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_glass.dart';


/// Translucent strip with a blur, exported as frame 660:1634 (355x35 at 18/305,
/// fill #618599 at 35% with a 4 px GLASS effect).
class GlassBar extends StatelessWidget {
  const GlassBar({super.key});

  static const width = 355.0;
  static const height = 35.0;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(AppGlass.radius),
    child: SizedBox(width: width, height: height, child: Stack(children: [
      Positioned.fill(child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: AppGlass.blur, sigmaY: AppGlass.blur),
        child: const SizedBox.expand(),
      )),
      const Positioned.fill(child: DecoratedBox(
        key: Key('glass-tint'),
        decoration: BoxDecoration(color: AppGlass.barColor),
      )),
    ])),
  );
}

