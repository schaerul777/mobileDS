import 'package:material_ui/material_ui.dart';

import '../components/pl_button.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';

/// Pieces shared by Dialog and BottomSheet (playlogDS COMPONENT-SPECS "Overlays: shared rules",
/// "Sheet", "Dialog", "Drawer").

/// Width below which overlay footers stack their buttons (the web `sm` breakpoint).
const double plStackActionsBelow = 640;

/// The panel look of every floating layer: popover (surface-raised) fill, overlay shadow, no border.
BoxDecoration plOverlayDecoration(PlColors c, BorderRadius radius, {bool shadow = true}) =>
    BoxDecoration(color: c.surfaceRaised, borderRadius: radius, boxShadow: shadow ? c.shadowOverlay : null);

/// Title 16/24 bold ink-heading, description 14/20 muted 4 dp below. Leaves room on the right for
/// the close button when [reserveCloseButton] is set.
class PlOverlayHeader extends StatelessWidget {
  const PlOverlayHeader({super.key, this.title, this.description, this.reserveCloseButton = false});

  final String? title;
  final String? description;
  final bool reserveCloseButton;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return Padding(
      // The close button is 40 dp wide, 16 from the edge; the header is 24 from the edge.
      padding: EdgeInsets.only(right: reserveCloseButton ? PlSpacing.space6 + PlSpacing.space2 : 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (title != null)
            Semantics(
              header: true,
              child: Text(title!, style: PlTypeStyles.h3.copyWith(color: c.inkHeading)),
            ),
          if (title != null && description != null) const SizedBox(height: PlSpacing.space1),
          if (description != null) Text(description!, style: PlTypeStyles.bodySm.copyWith(color: c.inkMuted)),
        ],
      ),
    );
  }
}

/// Close button: Button ghost icon sm with the close glyph. Pops the overlay.
class PlOverlayCloseButton extends StatelessWidget {
  const PlOverlayCloseButton({super.key, this.onPressed});

  /// Defaults to closing the current route.
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return PlButton.icon(
      icon: PlIcons.close,
      semanticLabel: MaterialLocalizations.of(context).closeButtonLabel,
      variant: PlButtonVariant.ghost,
      size: PlButtonSize.sm,
      onPressed: onPressed ?? () => Navigator.of(context).maybePop(),
    );
  }
}

/// Footer actions. Below [plStackActionsBelow] (or when [alwaysStack]) the buttons stack full width
/// with the last one (the main action) on top, as the web `flex-col-reverse`; otherwise they sit in
/// a row aligned right, 8 apart. [equalColumns] shares the row in equal columns (Alert Dialog `sm`).
class PlOverlayActions extends StatelessWidget {
  const PlOverlayActions({super.key, required this.actions, this.alwaysStack = false, this.equalColumns = false});

  final List<Widget> actions;
  final bool alwaysStack;
  final bool equalColumns;

  @override
  Widget build(BuildContext context) {
    if (actions.isEmpty) return const SizedBox.shrink();
    if (equalColumns) {
      return Row(
        children: [
          for (var i = 0; i < actions.length; i++) ...[
            if (i > 0) const SizedBox(width: PlSpacing.space2),
            Expanded(child: actions[i]),
          ],
        ],
      );
    }
    final stack = alwaysStack || MediaQuery.sizeOf(context).width < plStackActionsBelow;
    if (stack) {
      final reversed = actions.reversed.toList();
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < reversed.length; i++) ...[
            if (i > 0) const SizedBox(height: PlSpacing.space2),
            reversed[i],
          ],
        ],
      );
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: PlSpacing.space2), actions[i]],
      ],
    );
  }
}
