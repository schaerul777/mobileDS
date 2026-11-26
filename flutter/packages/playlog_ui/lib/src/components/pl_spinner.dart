import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../icons/pl_icon.dart';
import '../icons/pl_icons.g.dart';

/// The Playlog spinner (playlogDS COMPONENT-SPECS "Spinner"): the `loader` three-quarter arc, 20 dp,
/// in the ambient icon color (or [color]), turning once a second.
///
/// It keeps turning under "remove animations": it is the only loading signal. Announced to
/// screen readers as a status with [semanticLabel] ("Loading").
class PlSpinner extends StatefulWidget {
  const PlSpinner({super.key, this.size, this.color, this.semanticLabel = 'Loading'});

  /// Defaults to the ambient [IconTheme] size, else 20.
  final double? size;

  /// Defaults to the ambient [IconTheme] color.
  final Color? color;

  /// Null makes the spinner decorative (for example inside a button that already says it is busy).
  final String? semanticLabel;

  /// One full turn, as Tailwind `animate-spin`.
  static const Duration turnDuration = Duration(seconds: 1);

  @override
  State<PlSpinner> createState() => _PlSpinnerState();
}

class _PlSpinnerState extends State<PlSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: PlSpinner.turnDuration)
    ..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final spinner = RotationTransition(
      turns: _controller,
      child: PlIcon(PlIcons.loader, size: widget.size, color: widget.color),
    );
    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: spinner);
    // The status role already makes it a polite live region (Flutter rejects both together).
    return Semantics(
      role: SemanticsRole.status,
      label: label,
      child: ExcludeSemantics(child: spinner),
    );
  }
}
