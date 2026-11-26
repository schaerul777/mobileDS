import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../foundation/pl_tap_target.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_spinner.dart';

/// Button variants. Same set as the web `Button` (playlogDS COMPONENT-SPECS), except that the web
/// `default` is [primary] here because `default` is a reserved word in Dart.
enum PlButtonVariant {
  /// Web `default` (Playlog "primary"): primary fill.
  primary,

  /// Surface-hover fill, ink-heading text.
  secondary,

  /// Playlog "secondary": card fill, 1px input edge, ink-heading text.
  outline,

  /// Playlog "quiet": no fill, ink-heading text.
  ghost,

  /// Playlog "danger": solid danger-strong fill.
  destructive,

  /// Text link look, link color, underline when pressed.
  link,
}

/// Button sizes on mobile. [md] is the web `lg` (48), [sm] is the web `default` (40) with a 48 dp
/// touch target (docs/MOBILE-SPECS.md). The web `default` size name is reserved in Dart, so the
/// 48 dp default is called [md].
enum PlButtonSize { sm, md }

/// The Playlog button.
///
/// ```dart
/// PlButton(label: 'Save', onPressed: save)
/// PlButton(label: 'Delete', variant: PlButtonVariant.destructive, leadingIcon: PlIcons.trash, onPressed: delete)
/// PlButton.icon(icon: PlIcons.close, semanticLabel: 'Close', variant: PlButtonVariant.ghost, onPressed: close)
/// ```
class PlButton extends StatelessWidget {
  const PlButton({
    super.key,
    required String this.label,
    required this.onPressed,
    this.variant = PlButtonVariant.primary,
    this.size = PlButtonSize.md,
    this.leadingIcon,
    this.trailingIcon,
    this.expand = false,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
  }) : icon = null,
       semanticLabel = null;

  /// A square icon-only button. [semanticLabel] is required: it is the only name screen readers get.
  const PlButton.icon({
    super.key,
    required PlIconData this.icon,
    required String this.semanticLabel,
    required this.onPressed,
    this.variant = PlButtonVariant.primary,
    this.size = PlButtonSize.md,
    this.loading = false,
    this.focusNode,
    this.autofocus = false,
  }) : label = null,
       leadingIcon = null,
       trailingIcon = null,
       expand = false;

  final String? label;
  final PlIconData? icon;
  final String? semanticLabel;

  /// Null disables the button (40% opacity, not focusable).
  final VoidCallback? onPressed;
  final PlButtonVariant variant;
  final PlButtonSize size;
  final PlIconData? leadingIcon;
  final PlIconData? trailingIcon;

  /// Fill the available width (full-width buttons at the bottom of a screen).
  final bool expand;

  /// Replaces the content with a spinner and ignores presses while work is under way. The button
  /// keeps its size and colors (it is busy, not disabled) and screen readers still hear its label,
  /// as unavailable.
  final bool loading;
  final FocusNode? focusNode;
  final bool autofocus;

  bool get _iconOnly => icon != null;

  /// Pressable: has a handler and is not busy.
  bool get _pressable => onPressed != null && !loading;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final height = size == PlButtonSize.md ? PlSize.controlHeight : PlSize.controlHeightSm;
    final padX = size == PlButtonSize.md ? PlSpacing.space5 : PlSpacing.space4;
    final textStyle = size == PlButtonSize.md ? PlTypeStyles.bodySemibold : PlTypeStyles.label;

    Widget button = PlPressable(
      onPressed: _pressable ? onPressed : null,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, state) {
        final colors = _PlButtonColors.of(variant, c, active: state.active);
        final content = _iconOnly
            ? PlIcon(icon!, color: colors.foreground)
            : _label(textStyle, colors.foreground, underline: variant == PlButtonVariant.link && state.active);

        return PlFocusRing(
          visible: state.focusVisible,
          radius: PlRadius.md,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
            curve: Curves.easeOut,
            constraints: BoxConstraints(minHeight: height, minWidth: _iconOnly ? height : 0),
            width: _iconOnly ? height : null,
            padding: _iconOnly ? EdgeInsets.zero : EdgeInsets.symmetric(horizontal: padX),
            decoration: BoxDecoration(
              color: colors.fill,
              borderRadius: BorderRadius.circular(PlRadius.md),
              // 1px edge on every variant (transparent when not visible), as on the web.
              border: Border.all(color: colors.border, width: PlStroke.borderWidth),
            ),
            // Shrink-wrap: a Container with `alignment` would grow to fill its parent.
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: loading ? _busy(content, colors.foreground) : content,
            ),
          ),
        );
      },
    );

    button = Semantics(
      container: true,
      button: true,
      enabled: _pressable,
      onTap: _pressable ? onPressed : null,
      label: semanticLabel,
      excludeSemantics: _iconOnly,
      child: button,
    );
    // Always wrapped, so enabling or disabling never rebuilds the subtree.
    button = Opacity(opacity: onPressed == null ? PlOpacity.disabled : 1, child: button);
    if (size == PlButtonSize.sm) button = PlTapTarget(child: button);
    if (expand) button = SizedBox(width: double.infinity, child: button);
    return button;
  }

  /// The spinner centred over the hidden content, so the button does not change size while loading.
  /// The hidden content stays in the semantics tree, so the label is still read.
  Widget _busy(Widget content, Color color) => Stack(
    alignment: Alignment.center,
    children: [
      Opacity(opacity: 0, alwaysIncludeSemantics: true, child: content),
      PlSpinner(color: color, semanticLabel: null),
    ],
  );

  Widget _label(TextStyle style, Color color, {required bool underline}) {
    final text = Text(
      label!,
      textAlign: TextAlign.center,
      style: style.copyWith(
        color: color,
        decoration: underline ? TextDecoration.underline : null,
        decorationColor: color,
      ),
    );
    if (leadingIcon == null && trailingIcon == null) return text;
    return Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (leadingIcon != null) ...[PlIcon(leadingIcon!, color: color), const SizedBox(width: PlSpacing.space2)],
        Flexible(child: text),
        if (trailingIcon != null) ...[const SizedBox(width: PlSpacing.space2), PlIcon(trailingIcon!, color: color)],
      ],
    );
  }
}

/// Fill, text and edge per variant (playlogDS COMPONENT-SPECS "Button", hover = pressed on mobile).
class _PlButtonColors {
  const _PlButtonColors(this.fill, this.foreground, this.border);

  final Color fill;
  final Color foreground;
  final Color border;

  static const _none = Color(0x00000000);

  factory _PlButtonColors.of(PlButtonVariant variant, PlColors c, {required bool active}) => switch (variant) {
    PlButtonVariant.primary => _PlButtonColors(active ? c.primaryHover : c.primary, c.onPrimary, _none),
    PlButtonVariant.secondary => _PlButtonColors(active ? c.surfaceSelected : c.surfaceHover, c.inkHeading, _none),
    PlButtonVariant.outline => _PlButtonColors(active ? c.surfaceHover : c.surface, c.inkHeading, c.borderStrong),
    PlButtonVariant.ghost => _PlButtonColors(active ? c.surfaceHover : _none, c.inkHeading, _none),
    PlButtonVariant.destructive => _PlButtonColors(active ? c.destructiveHover : c.dangerStrong, c.onDanger, _none),
    PlButtonVariant.link => _PlButtonColors(_none, c.link, _none),
  };
}
