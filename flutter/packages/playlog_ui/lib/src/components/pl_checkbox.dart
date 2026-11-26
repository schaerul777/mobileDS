import 'package:material_ui/material_ui.dart';

import '../foundation/pl_choice_row.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';

/// The Playlog checkbox (playlogDS COMPONENT-SPECS "Checkbox"): 18 dp box, radius 2, 1.5 dp edge;
/// checked fills with primary and shows the check glyph. The label and the whole row are tappable.
///
/// ```dart
/// PlCheckbox(value: agreed, onChanged: (v) => setState(() => agreed = v), label: 'I agree')
/// ```
class PlCheckbox extends StatelessWidget {
  const PlCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.semanticLabel,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
  }) : assert(label != null || semanticLabel != null, 'A checkbox needs a label or a semanticLabel.');

  final bool value;

  /// Null disables the checkbox.
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? description;
  final String? semanticLabel;

  /// Error state: the edge becomes danger-text, also when checked.
  final bool invalid;
  final FocusNode? focusNode;
  final bool autofocus;

  static const double boxSize = 18;
  static const double checkSize = 14;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return PlChoiceRow(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      label: label,
      description: description,
      semanticLabel: semanticLabel,
      controlRadius: PlRadius.sm,
      // The box sits 1 dp below the label's first line (20 dp line, 18 dp box).
      controlTopInset: 1,
      focusNode: focusNode,
      autofocus: autofocus,
      checked: value,
      control: (context, state) {
        final Color fill;
        final Color edge;
        if (value) {
          fill = state.active ? c.primaryHover : c.primary;
          edge = invalid ? c.dangerText : fill;
        } else {
          fill = c.surface;
          edge = invalid ? c.dangerText : (state.active ? c.ink : c.borderStrong);
        }
        return AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
          curve: Curves.easeOut,
          width: boxSize,
          height: boxSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(PlRadius.sm),
            border: Border.all(color: edge, width: PlStroke.checkboxBorderWidth),
          ),
          child: value ? PlIcon(PlIcons.check, size: checkSize, color: c.onPrimary) : null,
        );
      },
    );
  }
}
