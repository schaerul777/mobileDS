import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// One destination in a [PlBottomNavBar]: a Playlog icon and a short label (one word).
@immutable
class PlNavDestination {
  const PlNavDestination({required this.icon, required this.label, this.count});

  final PlIconData icon;
  final String label;

  /// Count badge on the icon (for example unread items). Hidden when null or 0.
  final int? count;
}

/// The Playlog bottom navigation bar (mobile only, no web spec; values in docs/MOBILE-SPECS.md
/// are proposed). The phone counterpart of the web Sidebar:
///
/// - 64 dp high above the home indicator, card (surface) fill, 1 dp border on top.
/// - 3 to 5 destinations sharing the width: 20 dp icon over a 12/16 label.
/// - Inactive: muted ink. Active: ink-heading icon and label, and a surface-selected tile behind
///   the icon (56x32, radius 4: the Sidebar's active fill, square-cut).
/// - Count badge as the Sidebar's: 12/16 bold, padding 0 6, radius 2, primary fill.
///
/// Screen readers get a tab bar of tabs with the selected state.
class PlBottomNavBar extends StatelessWidget {
  const PlBottomNavBar({super.key, required this.destinations, required this.selectedIndex, required this.onChanged})
    : assert(destinations.length >= 2 && destinations.length <= 5, 'Use 2 to 5 destinations.');

  final List<PlNavDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onChanged;

  static const double barHeight = 64;
  static const Size indicatorSize = Size(56, 32);

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.surface,
        border: Border(
          top: BorderSide(color: c.border, width: PlStroke.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.only(top: PlStroke.borderWidth),
          child: Semantics(
            role: SemanticsRole.tabBar,
            explicitChildNodes: true,
            child: Row(
              // Each item sets its own 64 dp minimum; stretch would fill the whole Scaffold slot.
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                for (var i = 0; i < destinations.length; i++)
                  Expanded(
                    child: _NavItem(
                      destination: destinations[i],
                      selected: i == selectedIndex,
                      onPressed: () => onChanged(i),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({required this.destination, required this.selected, required this.onPressed});

  final PlNavDestination destination;
  final bool selected;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final count = destination.count ?? 0;
    final duration = MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast;

    return Semantics(
      role: SemanticsRole.tab,
      container: true,
      selected: selected,
      onTap: onPressed,
      // The visible badge is excluded below; read the count with the label instead.
      value: count > 0 ? '$count' : null,
      child: PlPressable(
        onPressed: onPressed,
        builder: (context, state) {
          final ink = selected || state.active ? c.inkHeading : c.inkMuted;
          final tile = selected ? c.surfaceSelected : (state.active ? c.surfaceHover : const Color(0x00000000));
          // At least 64 dp high, content centred, without growing to fill the parent.
          return ConstrainedBox(
            constraints: const BoxConstraints(minHeight: PlBottomNavBar.barHeight),
            child: Center(
              heightFactor: 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  PlFocusRing(
                    visible: state.focusVisible,
                    radius: PlRadius.md,
                    child: Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AnimatedContainer(
                          duration: duration,
                          curve: Curves.easeOut,
                          width: PlBottomNavBar.indicatorSize.width,
                          height: PlBottomNavBar.indicatorSize.height,
                          decoration: BoxDecoration(color: tile, borderRadius: BorderRadius.circular(PlRadius.md)),
                          child: Center(child: PlIcon(destination.icon, color: ink)),
                        ),
                        if (count > 0)
                          Positioned(
                            left: PlBottomNavBar.indicatorSize.width / 2 + PlSpacing.space1,
                            top: -PlSpacing.space1,
                            child: ExcludeSemantics(
                              child: Container(
                                padding: const EdgeInsets.symmetric(horizontal: PlSpacing.fieldGap),
                                decoration: BoxDecoration(
                                  color: c.primary,
                                  borderRadius: BorderRadius.circular(PlRadius.sm),
                                ),
                                child: Text(
                                  count > 99 ? '99+' : '$count',
                                  style: PlTypeStyles.captionBold.copyWith(color: c.onPrimary),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: PlSpacing.space1),
                  Text(
                    destination.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: (selected ? PlTypeStyles.captionBold : PlTypeStyles.caption).copyWith(color: ink),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
