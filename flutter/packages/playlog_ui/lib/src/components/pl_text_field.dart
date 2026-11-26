import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../tokens/pl_tokens.g.dart';

/// Text field sizes: [md] 48 high (mobile default), [sm] 40 (the web default).
enum PlTextFieldSize { sm, md }

/// The Playlog text field (web `Input` inside a `Field`): optional label above, the field, and a
/// hint or error below (playlogDS COMPONENT-SPECS "Input and Select").
///
/// The focus ring shows whenever the field has focus, also on touch: like browsers do for text
/// inputs, it marks where typing goes (docs/MOBILE-SPECS.md).
class PlTextField extends StatefulWidget {
  const PlTextField({
    super.key,
    this.label,
    this.placeholder,
    this.hint,
    this.errorText,
    this.controller,
    this.focusNode,
    this.onChanged,
    this.onSubmitted,
    this.keyboardType,
    this.textInputAction,
    this.textCapitalization = TextCapitalization.none,
    this.autofillHints,
    this.inputFormatters,
    this.obscureText = false,
    this.autocorrect = true,
    this.enabled = true,
    this.readOnly = false,
    this.autofocus = false,
    this.maxLines = 1,
    this.multiline = false,
    this.size = PlTextFieldSize.md,
  });

  /// Label above the field (label 14/20 semibold). Also the field's accessible name.
  final String? label;

  /// Placeholder inside the empty field (muted).
  final String? placeholder;

  /// Help text below the field. Hidden while [errorText] is shown.
  final String? hint;

  /// Error below the field; also turns the edge to danger-text.
  final String? errorText;

  final TextEditingController? controller;
  final FocusNode? focusNode;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final TextCapitalization textCapitalization;
  final Iterable<String>? autofillHints;
  final List<TextInputFormatter>? inputFormatters;
  final bool obscureText;
  final bool autocorrect;
  final bool enabled;
  final bool readOnly;
  final bool autofocus;
  final int? maxLines;

  /// A textarea (playlogDS "Textarea"): at least 80 dp high, grows with its content, text starts at the
  /// top, and the keyboard offers a new-line key. Overrides [maxLines].
  final bool multiline;
  final PlTextFieldSize size;

  @override
  State<PlTextField> createState() => _PlTextFieldState();
}

class _PlTextFieldState extends State<PlTextField> {
  FocusNode? _ownFocusNode;
  FocusNode get _focusNode => widget.focusNode ?? (_ownFocusNode ??= FocusNode());
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_onFocusChange);
  }

  @override
  void didUpdateWidget(PlTextField old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      (old.focusNode ?? _ownFocusNode)?.removeListener(_onFocusChange);
      _focusNode.addListener(_onFocusChange);
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _ownFocusNode?.dispose();
    super.dispose();
  }

  void _onFocusChange() => setState(() {});

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final hasError = widget.errorText != null;
    final focused = _focusNode.hasFocus && widget.enabled;
    final height = widget.multiline
        ? 80.0
        : (widget.size == PlTextFieldSize.md ? PlSize.controlHeight : PlSize.controlHeightSm);
    final edge = hasError ? c.dangerText : (_hovered && widget.enabled ? c.ink : c.borderStrong);
    final below = widget.errorText ?? widget.hint;

    final field = MouseRegion(
      cursor: widget.enabled ? SystemMouseCursors.text : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _hovered = true),
      onExit: (_) => setState(() => _hovered = false),
      child: PlFocusRing(
        visible: focused,
        radius: PlRadius.md,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
          curve: Curves.easeOut,
          constraints: BoxConstraints(minHeight: height),
          padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space3, vertical: PlSpacing.space2),
          decoration: BoxDecoration(
            // The fill stays card (surface) in the error state too.
            color: c.surface,
            borderRadius: BorderRadius.circular(PlRadius.md),
            border: Border.all(color: edge, width: PlStroke.borderWidth),
          ),
          // material_ui's TextField needs a Material ancestor; a transparent one adds nothing visible.
          // Centre the text vertically inside the minimum height without growing to fill the parent.
          child: Align(
            alignment: widget.multiline ? Alignment.topLeft : Alignment.centerLeft,
            heightFactor: 1,
            child: Material(
              type: MaterialType.transparency,
              child: TextField(
                controller: widget.controller,
                focusNode: _focusNode,
                onChanged: widget.onChanged,
                onSubmitted: widget.onSubmitted,
                keyboardType: widget.multiline ? TextInputType.multiline : widget.keyboardType,
                textInputAction: widget.multiline
                    ? (widget.textInputAction ?? TextInputAction.newline)
                    : widget.textInputAction,
                textCapitalization: widget.textCapitalization,
                autofillHints: widget.autofillHints,
                inputFormatters: widget.inputFormatters,
                obscureText: widget.obscureText,
                autocorrect: widget.autocorrect,
                enabled: widget.enabled,
                readOnly: widget.readOnly,
                autofocus: widget.autofocus,
                maxLines: widget.multiline ? null : (widget.obscureText ? 1 : widget.maxLines),
                style: PlTypeStyles.bodySm.copyWith(color: c.ink),
                cursorColor: c.primary,
                cursorWidth: PlStroke.focusRingWidth,
                decoration: InputDecoration.collapsed(
                  hintText: widget.placeholder,
                  hintStyle: PlTypeStyles.bodySm.copyWith(color: c.inkMuted),
                ),
              ),
            ),
          ),
        ),
      ),
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: PlTypeStyles.label.copyWith(color: c.ink)),
          const SizedBox(height: PlSpacing.fieldGap),
        ],
        field,
        if (below != null) ...[
          const SizedBox(height: PlSpacing.fieldGap),
          Text(below, style: PlTypeStyles.caption.copyWith(color: hasError ? c.dangerText : c.inkMuted)),
        ],
      ],
    );

    // One screen-reader node: label, value, then hint or error.
    final merged = MergeSemantics(child: column);
    // Always wrapped, so enabling or disabling never rebuilds the field.
    return Opacity(opacity: widget.enabled ? 1 : PlOpacity.disabled, child: merged);
  }
}
