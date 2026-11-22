// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';

/// Home header: the exported SAYMO logo and the round menu button.
///
/// Frame 660:1549: 366x64 row, logo 174x40 on the left, a 64x64 white circle
/// holding the 44x44 burger on the right.
class HomeHeader extends StatelessWidget {
  const HomeHeader({super.key, this.onMenu});
  final VoidCallback? onMenu;

  static const rowWidth = 366.0;
  static const rowHeight = 64.0;
  static const logoWidth = 174.0;
  static const logoHeight = 40.0;
  static const buttonSize = 64.0;
  static const iconSize = 44.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: rowWidth, height: rowHeight,
    child: Row(children: [
      SvgPicture.asset('assets/icons/logo_saymo_type.svg',
        width: logoWidth, height: logoHeight,
        colorFilter: const ColorFilter.mode(
            FigmaTokens.colorTextPrimary, BlendMode.srcIn)),
      const Spacer(),
      Semantics(button: true, label: 'Меню', onTap: onMenu,
        child: GestureDetector(
          key: const Key('home-menu'),
          onTap: onMenu,
          behavior: HitTestBehavior.opaque,
          child: Container(
            width: buttonSize, height: buttonSize,
            decoration: const BoxDecoration(
              color: FigmaTokens.colorButtonInverseBgDefault,
              shape: BoxShape.circle,
            ),
            child: Center(child: SvgPicture.asset(
              'assets/icons/linear_burger_menu_1.svg',
              width: iconSize, height: iconSize,
              colorFilter: const ColorFilter.mode(
                  FigmaTokens.colorButtonBgDefault, BlendMode.srcIn),
            )),
          ),
        ),
      ),
    ]),
  );
}
