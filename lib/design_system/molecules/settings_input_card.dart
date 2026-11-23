// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import '../../core/theme/app_dimensions.dart';
import '../../core/theme/figma_tokens.dart';
import '../inputs/app_text_field.dart';
import '../typography/app_text.dart';

/// Settings input group: an accent card with a label and a white field.
///
/// Frame 509:2937 (`Input/Settings` 602:992): a 304x139 accent card (300x140 on
/// the program frame), radius 4, padding 16, 24 between the label (24/32
/// headline) and the white field (card width - 32, 51 high, radius 16).
///
/// The field is the same atom as every other input, through
/// [AppInputKind.settings]; before, this molecule drew its own [TextField],
/// with its own focus, error and typography.
class SettingsInputCard extends StatefulWidget {
  const SettingsInputCard({super.key, required this.label, this.value, this.width = 304,
      this.fieldHeight = 51, this.fieldKind = AppInputKind.settings,
      this.cardRadius = 0, this.controller,
      this.onChanged});
  final String label;
  /// Frame width: 304 on the view screen, 300 on the edit and program screens.
  final double width;
  /// 51 on 509:2937, 54 on 509:3052; the card is 88 + fieldHeight high.
  final double fieldHeight;
  final String? value;
  final TextEditingController? controller;
  final ValueChanged<String>? onChanged;

  /// settings is the rounded, left-aligned field of the personal card;
  /// settingsCentered is the square, centred field of the program card.
  final AppInputKind fieldKind;

  /// 0 on the personal card (square box), 20 on the program card (509:3079).
  final double cardRadius;

  static const defaultWidth = 304.0;

  /// The white field spans the card minus its 16 px padding (602:993).
  static double fieldWidthFor(double cardWidth) => cardWidth - 2 * AppSpacing.md;

  @override
  State<SettingsInputCard> createState() => _SettingsInputCardState();
}

class _SettingsInputCardState extends State<SettingsInputCard> {
  /// Owned only when the caller does not bring a controller; the view screens
  /// pass a value, not a controller, so the card has to hold the text itself.
  TextEditingController? _owned;

  TextEditingController get _controller => widget.controller ?? _owned!;

  bool get _editable => widget.controller != null || widget.onChanged != null;

  @override
  void initState() {
    super.initState();
    if (widget.controller == null) {
      _owned = TextEditingController(text: widget.value ?? '');
    }
  }

  @override
  void didUpdateWidget(covariant SettingsInputCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.controller != oldWidget.controller) {
      _owned?.dispose();
      _owned = widget.controller == null
          ? TextEditingController(text: widget.value ?? '')
          : null;
    } else if (_owned != null && widget.value != null && widget.value != _owned!.text) {
      _owned!.text = widget.value!;
    }
  }

  @override
  void dispose() {
    _owned?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Container(
    width: widget.width, height: 88 + widget.fieldHeight,
    // Frame 509:3079: the accent card is radius 20, not the 4 of the component
    // set's older variant.
    decoration: BoxDecoration(
      color: FigmaTokens.colorBackgroundAccent,
      borderRadius: BorderRadius.circular(widget.cardRadius),
    ),
    padding: const EdgeInsets.all(AppSpacing.md),
    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      AppText(widget.label, variant: AppTextVariant.h3,
          maxLines: 1, softWrap: false, overflow: TextOverflow.visible),
      const SizedBox(height: AppSpacing.lg),
      SizedBox(
        width: SettingsInputCard.fieldWidthFor(widget.width),
        height: widget.fieldHeight,
        key: const Key('settings-input-field'),
        child: AppTextField(
          kind: widget.fieldKind,
          controller: _controller,
          readOnly: !_editable,
          onChanged: widget.onChanged,
        ),
      ),
    ]),
  );
}
