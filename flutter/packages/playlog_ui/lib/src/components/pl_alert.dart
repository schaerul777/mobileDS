import 'package:material_ui/material_ui.dart';

import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// Alert variants, as on the web `Alert`. The web `default` is [neutral] here because `default` is
/// reserved in Dart.
enum PlAlertVariant {
  /// Card fill, 1px border, foreground text.
  neutral,

  /// Danger: danger-surface fill, danger-text words.
  destructive,
  info,
  success,
  warning,
}

/// An inline message (playlogDS COMPONENT-SPECS "Alert"): padding 12 16, radius 4, 14/20 text with a
/// bold title, optional 20 dp icon aligned to the top, 12 dp from the text. Status variants use the
/// *-surface fill with *-text words.
///
/// Announced to screen readers when it appears (live region). For a transient message, use a
/// Snackbar (batch 3) instead.
class PlAlert extends StatelessWidget {
  const PlAlert({
    super.key,
    this.title,
    this.description,
    this.icon,
    this.action,
    this.variant = PlAlertVariant.neutral,
  }) : assert(title != null || description != null, 'PlAlert needs a title or a description.');

  final String? title;
  final String? description;
  final PlIconData? icon;

  /// A trailing control, for example a ghost `PlButton.icon` to dismiss.
  final Widget? action;
  final PlAlertVariant variant;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    const clear = Color(0x00000000);
    final (fill, ink, edge) = switch (variant) {
      PlAlertVariant.neutral => (c.surface, c.ink, c.border),
      PlAlertVariant.destructive => (c.dangerSurface, c.dangerText, clear),
      PlAlertVariant.info => (c.infoSurface, c.infoText, clear),
      PlAlertVariant.success => (c.successSurface, c.successText, clear),
      PlAlertVariant.warning => (c.warningSurface, c.warningText, clear),
    };

    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null) Text(title!, style: PlTypeStyles.bodySmBold.copyWith(color: ink)),
        if (title != null && description != null) const SizedBox(height: 2),
        if (description != null) Text(description!, style: PlTypeStyles.bodySm.copyWith(color: ink)),
      ],
    );

    return Semantics(
      container: true,
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space4, vertical: PlSpacing.space3),
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(PlRadius.md),
          border: Border.all(color: edge, width: PlStroke.borderWidth),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (icon != null) ...[PlIcon(icon!, color: ink), const SizedBox(width: PlSpacing.space3)],
            Expanded(child: text),
            if (action != null) ...[
              const SizedBox(width: PlSpacing.space2),
              // Top-aligned; a 48 dp action makes the alert taller rather than overlapping its edge.
              action!,
            ],
          ],
        ),
      ),
    );
  }
}
