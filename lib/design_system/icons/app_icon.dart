import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'app_icon_tokens.dart';
export 'app_icon_tokens.dart' show AppIconKind, AppIconTone;

/// Noninteractive icon atom. Interaction belongs in an external control.
class AppIcon extends StatelessWidget {
  const AppIcon(this.kind, {super.key, this.size = AppIconTokens.frameHeight,
    this.tone = AppIconTone.primary, this.semanticsLabel}) : assert(size > 0);
  final AppIconKind kind;
  // Height of the frame; aspect ratio and vector stroke scale together.
  final double size;
  final AppIconTone tone;
  final String? semanticsLabel;
  @override
  Widget build(BuildContext context) => SvgPicture.asset(
    AppIconTokens.asset(kind),
    width: AppIconTokens.width(kind) * size / AppIconTokens.frameHeight,
    height: size,
    colorFilter: ColorFilter.mode(AppIconTokens.color(tone), BlendMode.srcIn),
    semanticsLabel: semanticsLabel,
    excludeFromSemantics: semanticsLabel == null,
  );
}
