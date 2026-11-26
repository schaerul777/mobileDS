import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// Draws the Playlog focus ring around [child]: 2px solid `focus-ring`, 2px outside the control,
/// following its corner radius (the web `outline` with `outline-offset`). Does not change layout.
class PlFocusRing extends StatelessWidget {
  const PlFocusRing({super.key, required this.visible, required this.radius, required this.child});

  final bool visible;

  /// Corner radius of the control itself; the ring adds the offset and width.
  final double radius;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    const outset = PlStroke.focusRingOffset + PlStroke.focusRingWidth;
    // Always the same Stack, so showing the ring never rebuilds the child (a TextField would
    // otherwise lose its keyboard connection the moment it gains focus).
    return Stack(
      // Passthrough: the control gets exactly the constraints it would get without the ring.
      fit: StackFit.passthrough,
      clipBehavior: Clip.none,
      children: [
        child,
        if (visible)
          Positioned(
            left: -outset,
            top: -outset,
            right: -outset,
            bottom: -outset,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: PlColors.of(context).focusRing, width: PlStroke.focusRingWidth),
                  borderRadius: BorderRadius.circular(radius + outset),
                ),
              ),
            ),
          ),
      ],
    );
  }
}
