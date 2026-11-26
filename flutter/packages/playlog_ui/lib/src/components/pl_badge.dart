import 'package:material_ui/material_ui.dart';

import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// Badge variants, as on the web `Badge`. The web `default` (Playlog "Brand") is [brand] here
/// because `default` is a reserved word in Dart. Web `ghost` and `link` are interactive styles and
/// are not part of the mobile badge.
enum PlBadgeVariant {
  /// Web `default`: surface-brand fill, ink-on-brand text.
  brand,

  /// Playlog "Neutral": muted fill, foreground text, 1px border.
  secondary,

  /// Danger: danger-surface fill, danger-text words.
  destructive,
  info,
  success,
  warning,

  /// Surface-accent (Playlog Green) fill, ink-on-accent text.
  accent,

  /// Transparent with a 1px border.
  outline,
}

/// A small status label (playlogDS COMPONENT-SPECS "Badge"): 22 high, padding 0 8, radius 2,
/// 12/16 semibold, never wraps. Optional 6 dp status dot or 12 dp icon in the text color.
///
/// Status is always color plus a word: keep [label] meaningful ("Live", "Paused"), not just a color.
class PlBadge extends StatelessWidget {
  const PlBadge({super.key, required this.label, this.variant = PlBadgeVariant.brand, this.dot = false, this.icon});

  final String label;
  final PlBadgeVariant variant;

  /// Shows a 6 dp dot in the text color before the label.
  final bool dot;

  /// Shows a 12 dp icon before the label (ignored when [dot] is set).
  final PlIconData? icon;

  static const double height = 22;
  static const double dotSize = 6;
  static const double iconSize = 12;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    const clear = Color(0x00000000);
    final (fill, ink, edge) = switch (variant) {
      PlBadgeVariant.brand => (c.surfaceBrand, c.inkOnBrand, clear),
      PlBadgeVariant.secondary => (c.surfaceSunken, c.ink, c.border),
      PlBadgeVariant.destructive => (c.dangerSurface, c.dangerText, clear),
      PlBadgeVariant.info => (c.infoSurface, c.infoText, clear),
      PlBadgeVariant.success => (c.successSurface, c.successText, clear),
      PlBadgeVariant.warning => (c.warningSurface, c.warningText, clear),
      PlBadgeVariant.accent => (c.surfaceAccent, c.inkOnAccent, clear),
      PlBadgeVariant.outline => (clear, c.ink, c.border),
    };

    final Widget? lead = dot
        ? Container(
            width: dotSize,
            height: dotSize,
            decoration: BoxDecoration(color: ink, shape: BoxShape.circle),
          )
        : (icon != null ? PlIcon(icon!, size: iconSize, color: ink) : null);

    return Container(
      constraints: const BoxConstraints(minHeight: height),
      padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space2),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(PlRadius.sm),
        border: Border.all(color: edge, width: PlStroke.borderWidth),
      ),
      // Centred vertically in the 22 dp minimum without growing to fill the parent.
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (lead != null) ...[lead, const SizedBox(width: PlSpacing.fieldGap)],
            Text(label, maxLines: 1, softWrap: false, style: PlTypeStyles.captionSemibold.copyWith(color: ink)),
          ],
        ),
      ),
    );
  }
}
