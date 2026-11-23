// ignore: deprecated_member_use (material_ui is not in SDK 3.50)
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import 'app_input_policy.dart';
export 'app_input_policy.dart' show AppInputKind;

/// Single-line input atom. Supply bounded width (Expanded when inside a Row).
/// No validation message, fixed domain icon or screen-specific behavior.
/// `suffix` is the trailing 24x24 slot the design puts inside the field.
class AppTextField extends StatefulWidget {
  const AppTextField({super.key, this.controller, this.focusNode,
    this.onChanged, this.onSubmitted, this.hintText, this.semanticLabel,
    this.enabled = true, this.readOnly = false, this.obscureText = false,
    this.keyboardType, this.textInputAction, this.inputFormatters, this.suffix,
    this.kind = AppInputKind.email, this.errorText, this.autofillHints,
    this.suffixWidth = 24});
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final String? hintText, semanticLabel;
  final bool enabled, readOnly, obscureText;
  /// Which exported input component this field reproduces.
  final AppInputKind kind;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;

  /// Trailing control, laid out at 24x24 by its own size.
  final Widget? suffix;

  /// Error message under the field. When set, the field keeps the error outline
  /// and the value turns error-coloured; the message adds 8 + 24 px to the atom
  /// (frame 227:2013).
  final String? errorText;

  /// Hints for the platform autofill service (iOS/Android password managers).
  /// Meaningful inside an [AutofillGroup].
  final Iterable<String>? autofillHints;

  /// Width the row reserves for [suffix]. The eye passes its 44 px touch size.
  final double suffixWidth;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _node;

  double get _paddingRight => AppInputPolicy.paddingFor(widget.kind).right;

  @override
  void initState() {
    super.initState();
    _node = widget.focusNode ?? FocusNode();
  }
  @override
  void didUpdateWidget(covariant AppTextField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      if (oldWidget.focusNode == null) _node.dispose();
      _node = widget.focusNode ?? FocusNode();
    }
  }
  @override
  void dispose() {
    if (widget.focusNode == null) _node.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final error = widget.errorText != null;
    final valueStyle = AppInputPolicy.typography(widget.kind,
        color: AppInputPolicy.valueColor(widget.kind, error: error));
    final hintStyle = AppInputPolicy.typography(widget.kind,
        color: FigmaTokens.colorTextSecondary);
    final field = ListenableBuilder(listenable: _node, builder: (context, child) {
      final focused = widget.enabled && _node.hasFocus;
      final row = Padding(
          padding: AppInputPolicy.paddingFor(widget.kind), child: Row(children: [
        Expanded(child: TextField(
          controller: widget.controller, focusNode: _node,
          onChanged: widget.onChanged, onSubmitted: widget.onSubmitted,
          enabled: widget.enabled, readOnly: widget.readOnly,
          obscureText: widget.obscureText,
          autocorrect: !widget.obscureText && widget.keyboardType != TextInputType.emailAddress,
          enableSuggestions: !widget.obscureText,
          autofillHints: widget.autofillHints,
          textCapitalization: TextCapitalization.none,
          keyboardType: widget.keyboardType, textInputAction: widget.textInputAction,
          inputFormatters: widget.inputFormatters,
          maxLines: 1, style: valueStyle,
          // Frame 227:2013 draws the masked value as eight U+25CF bullets at
          // 18 px; Material's default U+2022 dot is half that size.
          obscuringCharacter: '●',
          textAlign: AppInputPolicy.textAlignFor(widget.kind),
          cursorColor: FigmaTokens.colorBorderFocus,
          decoration: InputDecoration.collapsed(
            hintText: widget.hintText, hintStyle: hintStyle,
            border: InputBorder.none, filled: false, enabled: widget.enabled,
          ),
        )),
        // The trailing control is overlaid, not laid out in this row: the
        // eye needs a 44 px touch target, and a 44 px row child would grow
        // the 54 px field to 74. The row only reserves its width.
        if (widget.suffix != null) SizedBox(width: widget.suffixWidth),
      ]));
      // The settings field is a fixed 51 px frame with a 22.4 line and no
      // vertical inset, so the frame height cannot come from the padding; the
      // text fields keep growing with the system text scale instead.
      final sized = AppInputPolicy.isFixedHeight(widget.kind)
          ? SizedBox(height: AppInputPolicy.heightFor(widget.kind),
              child: Center(child: row))
          : ConstrainedBox(
              constraints: BoxConstraints(
                  minHeight: AppInputPolicy.heightFor(widget.kind)),
              child: row);
      final padded = DecoratedBox(
        decoration: AppInputPolicy.decoration(focused: focused, error: error,
            radius: AppInputPolicy.radiusFor(widget.kind)),
        child: sized,
      );
      if (widget.suffix == null) return Semantics(label: widget.semanticLabel, child: padded);
      return Semantics(label: widget.semanticLabel, child: Stack(children: [
        padded,
        Positioned(right: _paddingRight, top: 0, bottom: 0,
          child: Align(alignment: Alignment.centerRight, widthFactor: 1,
            child: widget.suffix!)),
      ]));
    });
    if (!error) return field;
    final helper = AppTypography.body;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        const SizedBox(height: AppInputPolicy.errorGap),
        Text(widget.errorText!,
            style: helper.copyWith(color: FigmaTokens.colorTextError)),
      ]);
  }
}
