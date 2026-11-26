import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';
import 'pl_focus_ring.dart';
import 'pl_pressable.dart';
import 'pl_tap_target.dart';

/// Shared layout and behaviour for Checkbox and Switch: the control, then the label (and an
/// optional description) 10 dp to the right. The whole row is one tap target of at least 48 dp
/// and one screen-reader node. Without a label the control alone gets a 48 dp tap target.
class PlChoiceRow extends StatelessWidget {
  const PlChoiceRow({
    super.key,
    required this.onPressed,
    required this.control,
    required this.controlRadius,
    this.checked,
    this.toggled,
    this.inMutuallyExclusiveGroup,
    this.mixed,
    this.label,
    this.description,
    this.semanticLabel,
    this.controlTopInset = 0,
    this.focusNode,
    this.autofocus = false,
  });

  final VoidCallback? onPressed;

  /// Builds the box or track for the current interaction state.
  final Widget Function(BuildContext context, PlInteraction state) control;

  /// Corner radius of the control, for the focus ring.
  final double controlRadius;

  /// Checkbox state for screen readers.
  final bool? checked;

  /// Switch state for screen readers.
  final bool? toggled;

  /// Radio item: only one item of the group is checked.
  final bool? inMutuallyExclusiveGroup;

  /// Checkbox in the mixed (indeterminate) state; [checked] is then ignored.
  final bool? mixed;

  final String? label;
  final String? description;

  /// Accessible name when there is no visible [label].
  final String? semanticLabel;

  /// Moves the control down so it lines up with the label's first line.
  final double controlTopInset;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final enabled = onPressed != null;

    Widget row = PlPressable(
      onPressed: onPressed,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, state) {
        final control = PlFocusRing(
          visible: state.focusVisible,
          radius: controlRadius,
          child: this.control(context, state),
        );
        if (label == null) return control;
        return ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PlSize.minTouchTarget),
          child: Row(
            // One line: centre the control. Two lines: align it with the label's first line.
            crossAxisAlignment: description == null ? CrossAxisAlignment.center : CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.only(top: description == null ? 0 : PlSpacing.space2 + controlTopInset),
                child: control,
              ),
              const SizedBox(width: PlSpacing.choiceGap),
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: PlSpacing.space2),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(label!, style: PlTypeStyles.bodySm.copyWith(color: c.ink)),
                      if (description != null)
                        Text(description!, style: PlTypeStyles.caption.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (label == null) row = PlTapTarget(child: row);
    row = Semantics(
      container: true,
      enabled: enabled,
      onTap: onPressed,
      label: label == null ? semanticLabel : null,
      checked: mixed == true ? null : checked,
      mixed: mixed,
      inMutuallyExclusiveGroup: inMutuallyExclusiveGroup,
      toggled: toggled,
      child: row,
    );
    return Opacity(opacity: enabled ? 1 : PlOpacity.disabled, child: row);
  }
}
