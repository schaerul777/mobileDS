import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';

/// One section of a [PlAccordion]: a title and the content shown when it is open.
@immutable
class PlAccordionItem {
  const PlAccordionItem({required this.title, required this.child, this.enabled = true});

  final String title;
  final Widget child;
  final bool enabled;
}

/// The Playlog accordion (playlogDS COMPONENT-SPECS "Accordion"): a stack of sections separated by 1 dp
/// border lines (none above the first or below the last). The trigger fills the width, padding 16 0,
/// 14/20 semibold, ink-heading on hover and press; a 16 dp chevron in muted ink turns 180° when open. The
/// panel is 14/20 muted with 16 dp below it, and opens and closes by animating its height at duration-fast.
///
/// One section is open at a time unless [multiple] is set. Screen readers hear each trigger as a button that
/// is expanded or collapsed; closed content is not reachable.
///
/// ```dart
/// PlAccordion(items: [PlAccordionItem(title: 'How is reach counted?', child: Text('...'))])
/// ```
class PlAccordion extends StatefulWidget {
  const PlAccordion({
    super.key,
    required this.items,
    this.multiple = false,
    this.initiallyOpen = const {},
    this.onChanged,
  });

  final List<PlAccordionItem> items;

  /// Allows more than one section open at once.
  final bool multiple;

  /// Indexes of the sections open at first.
  final Set<int> initiallyOpen;

  /// Called with the indexes of the open sections after each change.
  final ValueChanged<Set<int>>? onChanged;

  @override
  State<PlAccordion> createState() => _PlAccordionState();
}

class _PlAccordionState extends State<PlAccordion> {
  late final Set<int> _open = {...widget.initiallyOpen};

  void _toggle(int index) {
    setState(() {
      if (_open.contains(index)) {
        _open.remove(index);
      } else {
        if (!widget.multiple) _open.clear();
        _open.add(index);
      }
    });
    widget.onChanged?.call({..._open});
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < widget.items.length; i++) ...[
          if (i > 0) Divider(height: PlStroke.borderWidth, thickness: PlStroke.borderWidth, color: c.border),
          _Section(item: widget.items[i], open: _open.contains(i), onToggle: () => _toggle(i)),
        ],
      ],
    );
  }
}

class _Section extends StatefulWidget {
  const _Section({required this.item, required this.open, required this.onToggle});

  final PlAccordionItem item;
  final bool open;
  final VoidCallback onToggle;

  @override
  State<_Section> createState() => _SectionState();
}

class _SectionState extends State<_Section> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: PlMotion.fast,
    value: widget.open ? 1 : 0,
  );

  late final Animation<double> _size = CurvedAnimation(parent: _controller, curve: Curves.easeOut);

  @override
  void didUpdateWidget(_Section old) {
    super.didUpdateWidget(old);
    if (old.open != widget.open) {
      if (MediaQuery.disableAnimationsOf(context)) {
        _controller.value = widget.open ? 1 : 0;
      } else {
        widget.open ? _controller.forward() : _controller.reverse();
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final item = widget.item;
    final enabled = item.enabled;

    final trigger = PlPressable(
      onPressed: enabled ? widget.onToggle : null,
      builder: (context, state) {
        final ink = state.active ? c.inkHeading : c.ink;
        return PlFocusRing(
          visible: state.focusVisible,
          radius: PlRadius.md,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: PlSpacing.space4),
            child: Row(
              children: [
                Expanded(
                  child: Text(item.title, style: PlTypeStyles.label.copyWith(color: ink)),
                ),
                const SizedBox(width: PlSpacing.space3),
                AnimatedRotation(
                  turns: widget.open ? 0.5 : 0,
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
                  curve: Curves.easeOut,
                  child: PlIcon(PlIcons.chevronDown, size: 16, color: c.inkMuted),
                ),
              ],
            ),
          ),
        );
      },
    );

    final panel = AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        // Fully closed: out of the tree, so its content cannot be focused or read.
        if (_controller.isDismissed) return const SizedBox(width: double.infinity);
        return SizeTransition(sizeFactor: _size, alignment: AlignmentDirectional.topStart, child: child);
      },
      child: Padding(
        padding: const EdgeInsets.only(bottom: PlSpacing.space4),
        child: DefaultTextStyle.merge(
          style: PlTypeStyles.bodySm.copyWith(color: c.inkMuted),
          child: item.child,
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : PlOpacity.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Semantics(
            container: true,
            button: true,
            expanded: widget.open,
            enabled: enabled,
            onTap: enabled ? widget.onToggle : null,
            child: trigger,
          ),
          panel,
        ],
      ),
    );
  }
}

/// A 1 dp line in the border color (playlogDS COMPONENT-SPECS "Separator"). Horizontal fills the width;
/// vertical fills the height of its parent. Decorative: hidden from screen readers. No built-in margin.
class PlSeparator extends StatelessWidget {
  const PlSeparator({super.key, this.axis = Axis.horizontal});

  final Axis axis;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return ExcludeSemantics(
      child: axis == Axis.horizontal
          ? SizedBox(
              height: PlStroke.borderWidth,
              width: double.infinity,
              child: ColoredBox(color: c.border),
            )
          : SizedBox(
              width: PlStroke.borderWidth,
              height: double.infinity,
              child: ColoredBox(color: c.border),
            ),
    );
  }
}
