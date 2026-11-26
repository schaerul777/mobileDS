import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// Tab list styles, as on the web `TabsList`. The web `default` (segmented list on surface-sunken)
/// is [segmented] here because `default` is reserved in Dart; [line] is the COMPONENT-SPECS tab row.
enum PlTabsVariant { segmented, line }

/// One tab: a short Title Case label (one or two words), with an optional count pill or icon.
@immutable
class PlTab {
  const PlTab({required this.label, this.count, this.icon, this.enabled = true});

  final String label;

  /// Shown in a small pill after the label (line tabs).
  final int? count;

  /// 16 dp icon before the label.
  final PlIconData? icon;
  final bool enabled;
}

/// The Playlog tab list. Controlled: pass [selectedIndex] and update it in [onChanged]; show the
/// matching content yourself (or drive a PageView for swipeable tabs).
///
/// - [PlTabsVariant.line]: 1px border under the row, 24 dp between tabs, 2 dp ink-heading underline
///   on the active tab (not Playlog Green). Scrolls sideways when the tabs do not fit.
/// - [PlTabsVariant.segmented]: tabs share the width inside a surface-sunken track.
///
/// Every tab is at least 48 dp high (touch target). Screen readers get a tab bar with tabs.
class PlTabs extends StatelessWidget {
  const PlTabs({
    super.key,
    required this.tabs,
    required this.selectedIndex,
    required this.onChanged,
    this.variant = PlTabsVariant.line,
  }) : assert(tabs.length > 0, 'PlTabs needs at least one tab.');

  final List<PlTab> tabs;
  final int selectedIndex;
  final ValueChanged<int> onChanged;
  final PlTabsVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return switch (variant) {
      PlTabsVariant.line => _line(c),
      PlTabsVariant.segmented => _segmented(c),
    };
  }

  Widget _line(PlColors c) {
    final row = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < tabs.length; i++) ...[
          if (i > 0) const SizedBox(width: PlSpacing.space5),
          _LineTab(tab: tabs[i], selected: i == selectedIndex, onPressed: () => onChanged(i)),
        ],
      ],
    );
    return DecoratedBox(
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: c.border, width: PlStroke.borderWidth),
        ),
      ),
      // Tabs sit above the 1px row border; the active underline then overlaps it (web: bottom -1px).
      child: Padding(
        padding: const EdgeInsets.only(bottom: PlStroke.borderWidth),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          // The underline sits on the row border (bottom -1px), so it must not be clipped.
          clipBehavior: Clip.none,
          child: Semantics(role: SemanticsRole.tabBar, explicitChildNodes: true, child: row),
        ),
      ),
    );
  }

  Widget _segmented(PlColors c) {
    return Container(
      constraints: const BoxConstraints(minHeight: PlSize.controlHeight),
      padding: const EdgeInsets.all(PlSpacing.space1),
      decoration: BoxDecoration(color: c.surfaceSunken, borderRadius: BorderRadius.circular(PlRadius.md)),
      child: Semantics(
        role: SemanticsRole.tabBar,
        explicitChildNodes: true,
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: _SegmentTab(tab: tabs[i], selected: i == selectedIndex, onPressed: () => onChanged(i)),
              ),
          ],
        ),
      ),
    );
  }
}

/// Semantics, disabled opacity and the pressable shared by both tab styles.
Widget _tabShell({
  required PlTab tab,
  required bool selected,
  required VoidCallback onPressed,
  required double ringRadius,
  required Widget Function(BuildContext, PlInteraction) builder,
}) {
  final enabled = tab.enabled;
  return Semantics(
    role: SemanticsRole.tab,
    container: true,
    selected: selected,
    enabled: enabled,
    onTap: enabled ? onPressed : null,
    child: Opacity(
      opacity: enabled ? 1 : PlOpacity.disabled,
      child: PlPressable(
        onPressed: enabled ? onPressed : null,
        builder: (context, state) =>
            PlFocusRing(visible: state.focusVisible, radius: ringRadius, child: builder(context, state)),
      ),
    ),
  );
}

Widget _tabLabel(PlTab tab, Color color, {Widget? trailing}) {
  return Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      if (tab.icon != null) ...[PlIcon(tab.icon!, size: 16, color: color), const SizedBox(width: PlSpacing.fieldGap)],
      Flexible(
        child: Text(tab.label, maxLines: 1, softWrap: false, style: PlTypeStyles.label.copyWith(color: color)),
      ),
      if (trailing != null) ...[const SizedBox(width: PlSpacing.fieldGap), trailing],
    ],
  );
}

class _LineTab extends StatelessWidget {
  const _LineTab({required this.tab, required this.selected, required this.onPressed});

  final PlTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast;
    return _tabShell(
      tab: tab,
      selected: selected,
      onPressed: onPressed,
      ringRadius: PlRadius.none,
      builder: (context, state) {
        final ink = selected || state.active ? c.inkHeading : c.inkMuted;
        final pill = tab.count == null
            ? null
            : Container(
                padding: const EdgeInsets.symmetric(horizontal: PlSpacing.fieldGap),
                decoration: BoxDecoration(
                  color: selected ? c.surfaceSelected : c.surfaceSunken,
                  borderRadius: BorderRadius.circular(PlRadius.sm),
                ),
                child: Text(
                  '${tab.count}',
                  style: PlTypeStyles.caption.copyWith(color: selected ? c.inkHeading : c.inkMuted),
                ),
              );
        return Stack(
          clipBehavior: Clip.none,
          children: [
            ConstrainedBox(
              // Spec padding 10 0 12 gives 42; mobile tabs are 48 for the touch target.
              constraints: const BoxConstraints(minHeight: PlSize.minTouchTarget),
              child: Padding(
                padding: const EdgeInsets.only(top: 10, bottom: 12),
                child: Center(widthFactor: 1, heightFactor: 1, child: _tabLabel(tab, ink, trailing: pill)),
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: -PlStroke.borderWidth,
              height: 2,
              child: AnimatedOpacity(
                opacity: selected ? 1 : 0,
                duration: duration,
                curve: Curves.easeOut,
                child: ColoredBox(color: c.inkHeading),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _SegmentTab extends StatelessWidget {
  const _SegmentTab({required this.tab, required this.selected, required this.onPressed});

  final PlTab tab;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return _tabShell(
      tab: tab,
      selected: selected,
      onPressed: onPressed,
      ringRadius: PlRadius.sm,
      builder: (context, state) => AnimatedContainer(
        duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
        curve: Curves.easeOut,
        constraints: const BoxConstraints(minHeight: PlSize.controlHeightSm),
        padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space3),
        decoration: BoxDecoration(
          color: selected ? c.surfaceSelected : const Color(0x00000000),
          borderRadius: BorderRadius.circular(PlRadius.sm),
        ),
        child: Center(
          widthFactor: 1,
          heightFactor: 1,
          child: _tabLabel(tab, selected || state.active ? c.inkHeading : c.inkMuted),
        ),
      ),
    );
  }
}
