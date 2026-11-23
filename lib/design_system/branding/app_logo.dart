import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../assets/app_assets.dart';

/// Original Figma paths: 649:1370, version 2405765569926770769.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, required this.width});
  final double width;
  static const double aspectRatio = 336.40484619140625 / 288.46282958984375;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    AppAssets.launchLogo,
    width: width, height: width / aspectRatio, semanticsLabel: 'SayMo',
  );
}
