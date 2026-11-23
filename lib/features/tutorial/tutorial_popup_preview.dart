// Component preview for frame 485:6974.
//
// `Popup/Tutorial` is a COMPONENT (377x160), not a product screen: the design
// has no page built from it alone. This route exists so the component can be
// inspected and captured natively; the screen that uses it is
// SubmitAnswerScreen.
//
// The tree is written without const on purpose: the preview is a scratch
// surface and the analyzer's const hints flip back and forth with every edit.
// ignore_for_file: prefer_const_constructors, prefer_const_literals_to_create_immutables

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/tutorial_popup.dart';

class TutorialPopupPreview extends StatelessWidget {
  const TutorialPopupPreview({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 6, top: 100),
        child: const TutorialPopup(text: TutorialPopup.defaultText),
      ),
    ),
  );
}
