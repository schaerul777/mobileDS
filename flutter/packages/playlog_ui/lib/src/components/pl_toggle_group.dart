import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// Toggle looks, as the web `Toggle`. The web `default` (transparent) is [plain] here.
enum PlToggleVariant { plain, outline }

/// One button of a [PlToggleGroup]: a label, an icon, or both. An icon-only item needs [semanticLabel].
@immutable
class PlToggleItem<T> {
  const PlToggleItem({required this.value, this.label, this.icon, this.semanticLabel, this.enabled = true})
    : assert(
        label != null || (icon != null && semanticLabel != null),
        'An item needs a label, or an icon with a semanticLabel.',
      );

  final T value;
  final String? label;
  final PlIconData? icon;
  final String? semanticLabel;
  final bool enabled;
}

/// A row of toggle buttons (playlogDS COMPONENT-SPECS "Toggle" and "Toggle Group"): choose one view
/// (list or grid) or switch several options on and off (bold, italic). One size: 48 dp high, as the
/// touch target.
///
/// Joined by default ([spacing] 0): one outer radius 4, 1 dp dividers for [PlToggleVariant.outline];
/// with a [spacing] the items are separate. Hover is surface-hover; a pressed (on) item is
/// surface-selected with ink-heading text. In single mode ([multiple] false) tapping an on item turns it off
/// again, as on the web. Left and right arrows move focus between items. Screen readers hear each item as a
/// button that is selected or not.
class PlToggleGroup<T> extends StatelessWidget {
  const PlToggleGroup({
    super.key,
    required this.items,
    required this.selected,
    required this.onChanged,
    this.multiple = false,
    this.variant = PlToggleVariant.outline,
    this.spacing = 0,
    this.expand = false,
    this.semanticLabel,
  }) : assert(items.length > 0, 'PlToggleGroup needs at least one item.');

  final List<PlToggleItem<T>> items;

  /// Values currently on.
  final Set<T> selected;

  /// Null disables the whole group.
  final ValueChanged<Set<T>>? onChanged;

  /// More than one item can be on at once.
  final bool multiple;
  final PlToggleVariant variant;

  /// 0 joins the items; a larger value separates them by that many dp.
  final double spacing;

  /// Shares the available width equally between the items.
  final bool expand;

  /// Names the group for screen readers.
  final String? semanticLabel;

  void _toggle(PlToggleItem<T> item) {
    final onChanged = this.onChanged;
    if (onChanged == null || !item.enabled) return;
    final on = selected.contains(item.value);
    if (multiple) {
      onChanged(on ? ({...selected}..remove(item.value)) : {...selected, item.value});
    } else {
      onChanged(on ? <T>{} : {item.value});
    }
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final joined = spacing == 0;
    final outline = variant == PlToggleVariant.outline;

    Widget cell(int i) {
      final item = items[i];
      final button = _ToggleButton<T>(
        item: item,
        on: selected.contains(item.value),
        enabled: onChanged != null && item.enabled,
        variant: variant,
        // Joined items are clipped by the group's rounded outline; separate ones round themselves.
        radius: joined ? 0 : PlRadius.md,
        onPressed: () => _toggle(item),
      );
      // Hugging items still shrink (labels ellipsize) when the row would be wider than the screen.
      return expand ? Expanded(child: button) : Flexible(child: button);
    }

    final children = <Widget>[
      for (var i = 0; i < items.length; i++) ...[
        if (i > 0)
          joined
              ? (outline ? Container(width: PlStroke.borderWidth, color: c.borderStrong) : const SizedBox.shrink())
              : SizedBox(width: spacing),
        cell(i),
      ],
    ];

    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: children,
    );

    final Widget group = joined
        ? DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(PlRadius.md),
              border: outline ? Border.all(color: c.borderStrong, width: PlStroke.borderWidth) : null,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(PlRadius.md - (outline ? PlStroke.borderWidth : 0)),
              child: IntrinsicHeight(child: row),
            ),
          )
        : IntrinsicHeight(child: row);

    return CallbackShortcuts(
      bindings: {
        const SingleActivator(LogicalKeyboardKey.arrowRight): () =>
            FocusManager.instance.primaryFocus?.focusInDirection(TraversalDirection.right),
        const SingleActivator(LogicalKeyboardKey.arrowLeft): () =>
            FocusManager.instance.primaryFocus?.focusInDirection(TraversalDirection.left),
      },
      child: Semantics(
        container: true,
        explicitChildNodes: true,
        label: semanticLabel,
        // A hugging group is as wide as its items, at the start edge, even in a parent that forces full width.
        child: expand
            ? group
            : Align(alignment: AlignmentDirectional.centerStart, widthFactor: 1, heightFactor: 1, child: group),
      ),
    );
  }
}

class _ToggleButton<T> extends StatelessWidget {
  const _ToggleButton({
    required this.item,
    required this.on,
    required this.enabled,
    required this.variant,
    required this.radius,
    required this.onPressed,
  });

  final PlToggleItem<T> item;
  final bool on;
  final bool enabled;
  final PlToggleVariant variant;
  final double radius;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    // One mobile size: 48 dp high (the web `lg`), which is also the touch target. Side padding 16 so three or four items fit a phone.
    const height = PlSize.controlHeight;
    const padX = PlSpacing.space4;
    final outline = variant == PlToggleVariant.outline;

    Widget button = PlPressable(
      onPressed: enabled ? onPressed : null,
      builder: (context, state) {
        final Color fill;
        if (on) {
          fill = c.surfaceSelected;
        } else if (state.active) {
          fill = c.surfaceHover;
        } else {
          fill = outline ? c.surface : const Color(0x00000000);
        }
        final ink = on || state.active ? c.inkHeading : c.ink;
        return PlFocusRing(
          visible: state.focusVisible,
          radius: radius,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
            curve: Curves.easeOut,
            constraints: const BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(horizontal: padX),
            decoration: BoxDecoration(
              color: fill,
              borderRadius: BorderRadius.circular(radius),
              // Separate outline items carry their own edge; joined ones share the group's.
              border: outline && radius > 0 ? Border.all(color: c.borderStrong, width: PlStroke.borderWidth) : null,
            ),
            child: Center(
              widthFactor: 1,
              heightFactor: 1,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (item.icon != null) PlIcon(item.icon!, color: ink),
                  if (item.icon != null && item.label != null) const SizedBox(width: PlSpacing.space2),
                  if (item.label != null)
                    Flexible(
                      child: Text(
                        item.label!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: PlTypeStyles.label.copyWith(color: ink),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );

    button = Semantics(
      container: true,
      button: true,
      selected: on,
      enabled: enabled,
      label: item.label == null ? item.semanticLabel : null,
      onTap: enabled ? onPressed : null,
      child: button,
    );
    return Opacity(opacity: enabled ? 1 : PlOpacity.disabled, child: button);
  }
}
