// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_svg/svg.dart' show SvgPicture;
import '../../core/theme/figma_tokens.dart';
import '../typography/app_text.dart';
import 'help_button.dart';
import 'lesson_node.dart';

/// The lesson map of frame 660:1549, reproduced as absolute art below the
/// counters: the exported path at -129, the heading at 22/74 and the lesson
/// nodes at their exported offsets (frame y minus the map top 475).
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

  /// Frame y minus [top].
  static const activeTop = 71.0;
  static const headingTop = 74.0;
  static const completed1Top = 171.0; // x = 65
  static const completed2Top = 200.0; // x = -10
  static const completed3Top = 279.0; // x = -43
  static const helpTop = 290.0;
  static const lockedTop = 35.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: width, height: height,
    child: ClipRect(child: Stack(clipBehavior: Clip.hardEdge, children: [
      // Path: frame node 660:1632, exported as one SVG (591x443 at -129,-).
      Positioned(left: -129, top: 0,
        child: SvgPicture.asset('assets/icons/home_map_path.svg',
          width: 591, height: 443,
          colorFilter: const ColorFilter.mode(
              FigmaTokens.colorTextPrimary, BlendMode.srcIn))),
      const Positioned(left: 22, top: headingTop,
        child: AppText('Занятия', variant: AppTextVariant.h2,
            textAlign: TextAlign.center)),
      Positioned(left: 65, top: completed1Top,
        child: LessonNode(kind: LessonKind.completed, number: '1',
            onTap: () => onLesson?.call('1'))),
      Positioned(left: -10, top: completed2Top,
        child: LessonNode(kind: LessonKind.completed, number: '2',
            onTap: () => onLesson?.call('2'))),
      Positioned(left: -43, top: completed3Top,
        child: LessonNode(kind: LessonKind.completed, number: '3',
            onTap: () => onLesson?.call('3'))),
      Positioned(left: 171, top: activeTop,
        child: LessonNode(kind: LessonKind.active, number: '4',
            onTap: () => onLesson?.call('4'))),
      Positioned(left: 174, top: helpTop,
        child: HelpButton(onTap: onHelp)),
      // Locked lesson: frame 660:1640 at 185/510 (map-local 185/35).
      Positioned(left: 185, top: lockedTop,
        child: LessonNode(kind: LessonKind.locked, number: '5',
            label: 'Это занятие откроется через Х дней',
            onTap: () => onLesson?.call('5'))),
    ])),
  );
}
