import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_choice_row.dart';
import '../tokens/pl_tokens.g.dart';

/// One option of a [PlRadioGroup].
@immutable
class PlRadioOption<T> {
  const PlRadioOption({required this.value, required this.label, this.description, this.enabled = true});

  final T value;
  final String label;
  final String? description;
  final bool enabled;
}

/// The Playlog radio group (playlogDS COMPONENT-SPECS "Radio Group"): a column of options 12 dp
/// apart; each is an 18 dp circle (1.5 dp edge, card fill; checked: primary with a 6 dp
/// primary-foreground dot) with its label 10 dp to the right. The whole row selects.
///
/// Like a native radio group, only the selected option takes part in Tab order; the arrow keys
/// (and D-pad) move the selection. Screen readers get a radio group of mutually exclusive items.
///
/// ```dart
/// PlRadioGroup<String>(
///   label: 'Repeat',
///   value: repeat,
///   onChanged: (v) => setState(() => repeat = v),
///   options: [PlRadioOption(value: 'daily', label: 'Daily'), PlRadioOption(value: 'weekly', label: 'Weekly')],
/// )
/// ```
class PlRadioGroup<T> extends StatefulWidget {
  const PlRadioGroup({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.label,
    this.errorText,
    this.invalid = false,
  }) : assert(options.length > 0, 'PlRadioGroup needs at least one option.');

  final List<PlRadioOption<T>> options;

  /// The selected option's value, or null when nothing is selected yet.
  final T? value;

  /// Null disables the whole group.
  final ValueChanged<T>? onChanged;

  /// Group label above the options (label 14/20 semibold); also the group's accessible name.
  final String? label;

  /// Error below the group in danger-text; also turns every circle's edge danger-text.
  final String? errorText;

  /// Danger edge without a message.
  final bool invalid;

  static const double circleSize = 18;
  static const double dotSize = 6;

  @override
  State<PlRadioGroup<T>> createState() => _PlRadioGroupState<T>();
}

class _PlRadioGroupState<T> extends State<PlRadioGroup<T>> {
  late List<FocusNode> _nodes = _makeNodes();

  List<FocusNode> _makeNodes() => [
    for (var i = 0; i < widget.options.length; i++) FocusNode(debugLabel: 'PlRadioOption $i'),
  ];

  @override
  void didUpdateWidget(PlRadioGroup<T> old) {
    super.didUpdateWidget(old);
    if (old.options.length != widget.options.length) {
      for (final node in _nodes) {
        node.dispose();
      }
      _nodes = _makeNodes();
    }
  }

  @override
  void dispose() {
    for (final node in _nodes) {
      node.dispose();
    }
    super.dispose();
  }

  int get _selectedIndex => widget.options.indexWhere((o) => o.value == widget.value);

  /// Arrow keys: select and focus the next or previous enabled option, wrapping around.
  void _move(int step) {
    final onChanged = widget.onChanged;
    if (onChanged == null) return;
    final count = widget.options.length;
    var from = _nodes.indexWhere((n) => n.hasFocus);
    if (from < 0) from = _selectedIndex;
    for (var i = 1; i <= count; i++) {
      final next = ((from < 0 ? (step > 0 ? -1 : 0) : from) + step * i) % count;
      final option = widget.options[next];
      if (!option.enabled) continue;
      _nodes[next].requestFocus();
      onChanged(option.value);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final selected = _selectedIndex;
    final hasError = widget.errorText != null;
    final onChanged = widget.onChanged;

    final items = <Widget>[];
    for (var i = 0; i < widget.options.length; i++) {
      final option = widget.options[i];
      final isSelected = i == selected;
      // Roving tab stop: with a selection, only that option is reached by Tab.
      _nodes[i].skipTraversal = selected >= 0 && !isSelected;
      if (i > 0) items.add(const SizedBox(height: PlSpacing.space3));
      items.add(
        PlChoiceRow(
          onPressed: onChanged == null || !option.enabled ? null : () => onChanged(option.value),
          label: option.label,
          description: option.description,
          focusNode: _nodes[i],
          controlRadius: PlRadius.full,
          controlTopInset: 1,
          checked: isSelected,
          inMutuallyExclusiveGroup: true,
          control: (context, state) {
            final Color fill = isSelected ? (state.active ? c.primaryHover : c.primary) : c.surface;
            final Color edge;
            if (widget.invalid || hasError) {
              edge = c.dangerText;
            } else if (isSelected) {
              edge = fill;
            } else {
              edge = state.active ? c.ink : c.borderStrong;
            }
            return AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
              curve: Curves.easeOut,
              width: PlRadioGroup.circleSize,
              height: PlRadioGroup.circleSize,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: fill,
                shape: BoxShape.circle,
                border: Border.all(color: edge, width: PlStroke.checkboxBorderWidth),
              ),
              child: isSelected
                  ? Container(
                      width: PlRadioGroup.dotSize,
                      height: PlRadioGroup.dotSize,
                      decoration: BoxDecoration(color: c.onPrimary, shape: BoxShape.circle),
                    )
                  : null,
            );
          },
        ),
      );
    }

    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          Text(widget.label!, style: PlTypeStyles.label.copyWith(color: c.ink)),
          const SizedBox(height: PlSpacing.fieldGap),
        ],
        ...items,
        if (hasError) ...[
          const SizedBox(height: PlSpacing.fieldGap),
          Text(widget.errorText!, style: PlTypeStyles.caption.copyWith(color: c.dangerText)),
        ],
      ],
    );

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowDown): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowRight): () => _move(1),
        const SingleActivator(LogicalKeyboardKey.arrowUp): () => _move(-1),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () => _move(-1),
      },
      child: Semantics(
        role: SemanticsRole.radioGroup,
        container: true,
        explicitChildNodes: true,
        label: widget.label,
        child: column,
      ),
    );
  }
}
