// Component preview for frame 604:1619 (`Popup/Default`).
//
// The frame is an INSTANCE of a component (331x160), not a product page, so it
// is covered by a contract test against the snapshot plus this preview route.
// ignore_for_file: prefer_const_constructors

// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/figma_tokens.dart';
import '../../design_system/molecules/info_popup.dart';

class InfoPopupPreview extends StatelessWidget {
  const InfoPopupPreview({super.key});

  static const text = 'Данные для входа\nизменены. Пожалуйста,\nвойдите снова';

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: FigmaTokens.colorBackgroundPrimary,
    body: Align(
      alignment: Alignment.topLeft,
      child: Padding(
        padding: const EdgeInsets.only(left: 30, top: 100),
        child: const InfoPopup(text: text),
      ),
    ),
  );
}
