// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/tutorial_popup.dart';

/// Component preview for frame 485:6974.
///
/// `Popup/Tutorial` is a COMPONENT (377x160), not a product screen: the design
/// has no page built from it alone. This route exists so the component can be
/// inspected and captured natively; the screen that uses it is
/// SubmitAnswerScreen.
class TutorialPopupPreview extends StatelessWidget {
  const TutorialPopupPreview({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: const Align(
      alignment: Alignment.topLeft,
      child: const Padding(
        padding: EdgeInsets.only(left: 6, top: 100),
        child: TutorialPopup(text: TutorialPopup.defaultText),
      ),
    ),
  );
}
