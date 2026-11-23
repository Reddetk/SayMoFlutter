// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';
import 'help_button.dart';
import 'lesson_node.dart';
import '../assets/app_assets.dart';

/// The lesson map of frame 660:1549, reproduced as absolute art below the
/// counters: the exported path at -129, the heading at 22/74 and the lesson
/// circles at their exported offsets (frame y minus the map top 475).
///
/// The map is 390x371: the frame's art continues to y=846, so anything below
/// that is clipped, exactly like the screen.
class LessonMap extends StatelessWidget {
  const LessonMap({super.key, this.onLesson, this.onHelp});
  final ValueChanged<String>? onLesson;
  final VoidCallback? onHelp;

  static const width = 390.0;
  static const height = 371.0;
  /// Frame offset of the map art top within the screen.
  static const top = 475.0;

  /// Circle offsets: frame node ids 660:1637 (1), 660:1638 (2), 660:1639 (3),
  /// 660:1635 (4, 193) and 660:1640 (5, 68).
  static const activeLeft = 171.0, activeTop = 71.0;
  static const headingTop = 74.0;
  static const lesson1Left = -8.0, lesson1Top = 279.0;
  static const lesson2Left = 25.0, lesson2Top = 200.0;
  static const lesson3Left = 100.0, lesson3Top = 171.0;
  static const lockedLeft = 330.0, lockedTop = 35.0;
  static const helpLeft = 174.0, helpTop = 290.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width, height: height,
    child: ClipRect(child: Stack(clipBehavior: Clip.hardEdge, children: [
      // Path: frame node 660:1632, exported as one 390x372 SVG whose path keeps
      // the frame coordinates (-129..462), so it is drawn at the map origin
      // without scaling.
      Positioned(left: 0, top: 0,
        child: SvgPicture.asset(AppAssets.homeMapPath,
          width: 390, height: 372,
          colorFilter: const ColorFilter.mode(
              FigmaTokens.colorTextPrimary, BlendMode.srcIn))),
      const Positioned(left: 22, top: headingTop,
        child: AppText('Занятия', variant: AppTextVariant.h2,
            textAlign: TextAlign.center)),
      Positioned(left: lesson3Left, top: lesson3Top,
        child: LessonNode(kind: LessonKind.completed, number: '3',
            onTap: () => onLesson?.call('3'))),
      Positioned(left: lesson2Left, top: lesson2Top,
        child: LessonNode(kind: LessonKind.completed, number: '2',
            onTap: () => onLesson?.call('2'))),
      Positioned(left: lesson1Left, top: lesson1Top,
        child: LessonNode(kind: LessonKind.completed, number: '1',
            onTap: () => onLesson?.call('1'))),
      Positioned(left: activeLeft, top: activeTop,
        child: LessonNode(kind: LessonKind.active, number: '4',
            onTap: () => onLesson?.call('4'))),
      Positioned(left: helpLeft, top: helpTop,
        child: HelpButton(onTap: onHelp)),
      // Locked lesson: frame 660:1640 circle at 330/510 (map-local 330/35).
      Positioned(left: lockedLeft, top: lockedTop,
        child: LessonNode(kind: LessonKind.locked, number: '5',
            label: 'Это занятие откроется через Х дней',
            onTap: () => onLesson?.call('5'))),
    ])),
  );
}
