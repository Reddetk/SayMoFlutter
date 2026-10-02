import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/theme/app_typography.dart';
import '../../core/theme/figma_tokens.dart';
import 'app_input_policy.dart';

/// Single-line input atom. Supply bounded width (Expanded when inside a Row).
/// No validation message, fixed domain icon or screen-specific behavior.
class AppTextField extends StatefulWidget {
  const AppTextField({super.key, this.controller, this.focusNode,
    this.onChanged, this.onSubmitted, this.hintText, this.semanticLabel,
    this.enabled = true, this.readOnly = false, this.obscureText = false,
    this.keyboardType, this.textInputAction, this.inputFormatters});
  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged, onSubmitted;
  final String? hintText, semanticLabel;
  final bool enabled, readOnly, obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final List<TextInputFormatter>? inputFormatters;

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
    // The export's empty TextSpan has no font metrics. Body is the existing
    // project default, not a claimed Figma text style for this component.
    final style = (Theme.of(context).textTheme.bodyMedium ?? AppTypography.body)
        .copyWith(color: FigmaTokens.colorTextPrimary);
    return ListenableBuilder(listenable: _node, builder: (context, child) {
      final focused = widget.enabled && _node.hasFocus;
      return Semantics(label: widget.semanticLabel, child: DecoratedBox(
        decoration: AppInputPolicy.decoration(focused: focused),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: AppInputPolicy.minimumHeight),
          // DecoratedBox does not inject border width into the content padding.
          child: Padding(padding: AppInputPolicy.padding, child: TextField(
            controller: widget.controller, focusNode: _node,
            onChanged: widget.onChanged, onSubmitted: widget.onSubmitted,
            enabled: widget.enabled, readOnly: widget.readOnly,
            obscureText: widget.obscureText,
            autocorrect: !widget.obscureText, enableSuggestions: !widget.obscureText,
            keyboardType: widget.keyboardType, textInputAction: widget.textInputAction,
            inputFormatters: widget.inputFormatters,
            maxLines: 1, style: style, textAlign: TextAlign.start,
            cursorColor: FigmaTokens.colorBorderFocus,
            decoration: InputDecoration.collapsed(
              hintText: widget.hintText, hintStyle: style,
              border: InputBorder.none, filled: false, enabled: widget.enabled,
            ),
          )),
        ),
      ));
    });
  }
}
