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
    this.kind = AppInputKind.email, this.errorText});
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

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late FocusNode _node;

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
    // Frame 227:1974: hint and value are the button role (Inter 18/24, ls .2).
    final label = Theme.of(context).textTheme.labelLarge ?? AppTypography.label;
    final error = widget.errorText != null;
    final valueStyle = label.copyWith(
        color: error ? FigmaTokens.colorTextError : FigmaTokens.colorTextPrimary);
    final hintStyle = label.copyWith(color: FigmaTokens.colorTextSecondary);
    final field = ListenableBuilder(listenable: _node, builder: (context, child) {
      final focused = widget.enabled && _node.hasFocus;
      return Semantics(label: widget.semanticLabel, child: DecoratedBox(
        decoration: AppInputPolicy.decoration(focused: focused, error: error),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: AppInputPolicy.heightFor(widget.kind)),
          // DecoratedBox does not inject border width into the content padding.
          child: Padding(padding: AppInputPolicy.paddingFor(widget.kind), child: Row(children: [
            Expanded(child: TextField(
              controller: widget.controller, focusNode: _node,
              onChanged: widget.onChanged, onSubmitted: widget.onSubmitted,
              enabled: widget.enabled, readOnly: widget.readOnly,
              obscureText: widget.obscureText,
              autocorrect: !widget.obscureText, enableSuggestions: !widget.obscureText,
              keyboardType: widget.keyboardType, textInputAction: widget.textInputAction,
              inputFormatters: widget.inputFormatters,
              maxLines: 1, style: valueStyle, textAlign: TextAlign.start,
              cursorColor: FigmaTokens.colorBorderFocus,
              decoration: InputDecoration.collapsed(
                hintText: widget.hintText, hintStyle: hintStyle,
                border: InputBorder.none, filled: false, enabled: widget.enabled,
              ),
            )),
            if (widget.suffix != null) widget.suffix!,
          ])),
        ),
      ));
    });
    if (!error) return field;
    final helper = Theme.of(context).textTheme.bodyMedium ?? AppTypography.body;
    return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        field,
        const SizedBox(height: AppInputPolicy.errorGap),
        Text(widget.errorText!,
            style: helper.copyWith(color: FigmaTokens.colorTextError)),
      ]);
  }
}
