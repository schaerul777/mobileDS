import 'package:material_ui/material_ui.dart';

import '../foundation/pl_choice_row.dart';
import '../tokens/pl_tokens.g.dart';

/// Switch sizes, as on the web: [md] 36x20 track (web `default`), [sm] 28x16.
enum PlSwitchSize { sm, md }

/// The Playlog switch (playlogDS COMPONENT-SPECS "Switch"): fully rounded track, thumb inset 2 dp.
/// Off: input track, card thumb. On: primary track, primary-foreground thumb.
///
/// ```dart
/// PlSwitch(value: notify, onChanged: (v) => setState(() => notify = v), label: 'Notifications')
/// ```
class PlSwitch extends StatelessWidget {
  const PlSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.description,
    this.semanticLabel,
    this.size = PlSwitchSize.md,
    this.invalid = false,
    this.focusNode,
    this.autofocus = false,
  }) : assert(label != null || semanticLabel != null, 'A switch needs a label or a semanticLabel.');

  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;
  final String? label;
  final String? description;
  final String? semanticLabel;
  final PlSwitchSize size;

  /// Error state: 1 dp danger-text edge on the track.
  final bool invalid;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final md = size == PlSwitchSize.md;
    final trackWidth = md ? 36.0 : 28.0;
    final trackHeight = md ? 20.0 : 16.0;
    final thumb = md ? 16.0 : 12.0;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast;

    return PlChoiceRow(
      onPressed: onChanged == null ? null : () => onChanged!(!value),
      label: label,
      description: description,
      semanticLabel: semanticLabel,
      controlRadius: PlRadius.full,
      controlTopInset: (20 - trackHeight) / 2,
      focusNode: focusNode,
      autofocus: autofocus,
      toggled: value,
      control: (context, state) {
        final track = value
            ? (state.active ? c.primaryHover : c.primary)
            : (state.active ? c.inkMuted : c.borderStrong);
        return AnimatedContainer(
          duration: duration,
          curve: Curves.easeOut,
          width: trackWidth,
          height: trackHeight,
          // 1 dp edge + 1 dp padding = the 2 dp inset of the spec.
          padding: const EdgeInsets.all(1),
          decoration: BoxDecoration(
            color: track,
            borderRadius: BorderRadius.circular(PlRadius.full),
            border: Border.all(color: invalid ? c.dangerText : const Color(0x00000000), width: PlStroke.borderWidth),
          ),
          child: AnimatedAlign(
            duration: duration,
            curve: Curves.easeOut,
            alignment: value
                ? AlignmentDirectional.centerEnd.resolve(Directionality.of(context))
                : AlignmentDirectional.centerStart.resolve(Directionality.of(context)),
            child: AnimatedContainer(
              duration: duration,
              width: thumb,
              height: thumb,
              decoration: BoxDecoration(color: value ? c.onPrimary : c.surface, shape: BoxShape.circle),
            ),
          ),
        );
      },
    );
  }
}
