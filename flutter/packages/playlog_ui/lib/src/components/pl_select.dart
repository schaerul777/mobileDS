import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_bottom_sheet.dart';
import 'pl_list_item.dart';
import 'pl_text_field.dart' show PlTextFieldSize;

/// One option of a [PlSelect].
@immutable
class PlSelectOption<T> {
  const PlSelectOption({required this.value, required this.label, this.description, this.icon, this.enabled = true});

  final T value;
  final String label;
  final String? description;

  /// 20 dp leading icon in the option list.
  final PlIconData? icon;
  final bool enabled;
}

/// Select sizes: [md] 48 (mobile default), [sm] 40. Same as the text field.
typedef PlSelectSize = PlTextFieldSize;

/// The Playlog select (playlogDS COMPONENT-SPECS "Input and Select"): looks like a text field with a
/// `chevron-down` 10 dp from the right edge and 36 dp of right padding; label above, hint or error
/// below.
///
/// On a phone the options open in a bottom sheet (the mobile form of the web popup): a list of
/// [PlListItem]s, the selected one highlighted with a check. Tap an option to choose it and close.
/// Without an [onChanged] the select is disabled.
///
/// Open the sheet on the same navigator as the select: inside Widgetbook-style shells wrap the app
/// in your own `MaterialApp` (see `showPlBottomSheet`).
class PlSelect<T> extends StatefulWidget {
  const PlSelect({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder,
    this.hint,
    this.errorText,
    this.sheetTitle,
    this.size = PlSelectSize.md,
    this.focusNode,
    this.autofocus = false,
  });

  final List<PlSelectOption<T>> options;

  /// The selected option's value, or null for none (the placeholder shows).
  final T? value;

  /// Null disables the select.
  final ValueChanged<T>? onChanged;
  final String? label;
  final String? placeholder;
  final String? hint;

  /// Error below the field; also turns the edge danger-text.
  final String? errorText;

  /// Title of the options sheet. Defaults to [label], then [placeholder].
  final String? sheetTitle;
  final PlSelectSize size;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<PlSelect<T>> createState() => _PlSelectState<T>();
}

/// Wraps the chosen value so choosing an option whose value is null differs from dismissing the sheet.
class _Picked<T> {
  const _Picked(this.value);
  final T value;
}

class _PlSelectState<T> extends State<PlSelect<T>> {
  bool _open = false;

  bool get _enabled => widget.onChanged != null && widget.options.isNotEmpty;

  PlSelectOption<T>? get _selected {
    for (final o in widget.options) {
      if (o.value == widget.value) return o;
    }
    return null;
  }

  Future<void> _openSheet() async {
    setState(() => _open = true);
    final picked = await showPlBottomSheet<_Picked<T>>(
      context: context,
      builder: (sheetContext) => PlBottomSheet(
        title: widget.sheetTitle ?? widget.label ?? widget.placeholder,
        child: _OptionList<T>(
          options: widget.options,
          value: widget.value,
          onPicked: (v) => Navigator.of(sheetContext).pop(_Picked<T>(v)),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final hasError = widget.errorText != null;
    final selected = _selected;
    final height = widget.size == PlSelectSize.md ? PlSize.controlHeight : PlSize.controlHeightSm;
    final below = widget.errorText ?? widget.hint;

    final trigger = PlPressable(
      onPressed: _enabled ? _openSheet : null,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      builder: (context, state) {
        final edge = hasError ? c.dangerText : (state.hovered || _open ? c.ink : c.borderStrong);
        return PlFocusRing(
          visible: state.focusVisible,
          radius: PlRadius.md,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
            curve: Curves.easeOut,
            constraints: BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(vertical: PlSpacing.space2),
            decoration: BoxDecoration(
              // The fill stays card (surface) in the error state too.
              color: c.surface,
              borderRadius: BorderRadius.circular(PlRadius.md),
              border: Border.all(color: edge, width: PlStroke.borderWidth),
            ),
            child: Row(
              children: [
                const SizedBox(width: PlSpacing.space3),
                Expanded(
                  child: Text(
                    selected?.label ?? widget.placeholder ?? '',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: PlTypeStyles.bodySm.copyWith(color: selected == null ? c.inkMuted : c.ink),
                  ),
                ),
                // 36 dp of right padding: 10 + the 16 dp chevron + 10.
                const SizedBox(width: 10),
                PlIcon(PlIcons.chevronDown, size: 16, color: c.inkMuted),
                const SizedBox(width: 10),
              ],
            ),
          ),
        );
      },
    );

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: PlTypeStyles.label.copyWith(color: c.ink)),
          const SizedBox(height: PlSpacing.fieldGap),
        ],
        Semantics(button: true, enabled: _enabled, onTap: _enabled ? _openSheet : null, child: trigger),
        if (below != null) ...[
          const SizedBox(height: PlSpacing.fieldGap),
          Text(below, style: PlTypeStyles.caption.copyWith(color: hasError ? c.dangerText : c.inkMuted)),
        ],
      ],
    );

    // One screen-reader node: label, current value (or placeholder), then hint or error.
    return Opacity(
      opacity: _enabled ? 1 : PlOpacity.disabled,
      child: MergeSemantics(child: column),
    );
  }
}

class _OptionList<T> extends StatelessWidget {
  const _OptionList({required this.options, required this.value, required this.onPicked});

  final List<PlSelectOption<T>> options;
  final T? value;
  final ValueChanged<T> onPicked;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return PlListGroup(
      children: [
        for (final option in options)
          PlListItem(
            title: option.label,
            description: option.description,
            icon: option.icon,
            enabled: option.enabled,
            selected: option.value == value,
            trailing: [if (option.value == value) PlIcon(PlIcons.check, color: c.inkHeading)],
            onTap: () => onPicked(option.value),
          ),
      ],
    );
  }
}
