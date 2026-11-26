import 'package:material_ui/material_ui.dart';

import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_skeleton.dart';

/// Whether a change is good news, bad news or just information. Colors the delta; the sign and words
/// of the delta still carry the meaning (status is never color alone).
enum PlTrend { good, bad, neutral }

/// The Playlog stat card (playlogDS COMPONENT-SPECS "StatCard"): a KPI tile. Card fill, 1 dp border,
/// radius 8, padding 16 24, 8 between rows. Label 14/20 semibold muted with an optional 32 dp icon tile;
/// the value in `kpi` (36/40 extra-bold ink-heading, tabular figures); a footer with a bold delta (green
/// text for good, red for bad) and a muted note.
///
/// The value scales down rather than overflow on narrow cards and large text. Screen readers hear the
/// whole card as one item: label, value, delta, note.
///
/// ```dart
/// PlStatCard(label: 'Impressions', value: '1.24M', delta: '+8.2%', trend: PlTrend.good, footer: 'vs last week')
/// ```
class PlStatCard extends StatelessWidget {
  const PlStatCard({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.delta,
    this.deltaSemanticLabel,
    this.trend = PlTrend.neutral,
    this.footer,
    this.loading = false,
  });

  /// Metric name, for example "Impressions".
  final String label;

  /// The figure, already formatted ("1.24M", "98.4%").
  final String value;

  /// 20 dp icon in a 32 dp tile at the right of the label.
  final PlIconData? icon;

  /// Change against the comparison period, for example "+8.2%".
  final String? delta;

  /// Words for [delta] for screen readers, for example "up 8.2 percent". Defaults to [delta].
  final String? deltaSemanticLabel;
  final PlTrend trend;

  /// Unit, period or source, for example "Last 7 days · 25 cities".
  final String? footer;

  /// Replaces the value and footer with skeletons while the figure loads; the label stays.
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final deltaInk = switch (trend) {
      PlTrend.good => c.successText,
      PlTrend.bad => c.dangerText,
      PlTrend.neutral => c.inkMuted,
    };

    final header = Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Text(label, style: PlTypeStyles.label.copyWith(color: c.inkMuted)),
        ),
        if (icon != null) ...[
          const SizedBox(width: PlSpacing.space2),
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: c.surfaceHover, borderRadius: BorderRadius.circular(PlRadius.md)),
            child: Center(child: PlIcon(icon!, color: c.inkHeading)),
          ),
        ],
      ],
    );

    final Widget valueRow = loading
        // Same 40 dp row as the figure, so the card does not jump when the data arrives.
        ? const SizedBox(
            height: 40,
            child: Align(alignment: Alignment.centerLeft, child: PlSkeleton(width: 120, height: 28)),
          )
        : FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Text(
              value,
              maxLines: 1,
              style: PlTypeStyles.kpi.copyWith(color: c.inkHeading, fontFeatures: const [FontFeature.tabularFigures()]),
            ),
          );

    final Widget? footerRow = loading
        ? const Align(alignment: Alignment.centerLeft, child: PlSkeleton(width: 160, height: 12))
        : (delta == null && footer == null)
        ? null
        : Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: PlSpacing.space2,
            children: [
              if (delta != null) Text(delta!, style: PlTypeStyles.captionBold.copyWith(color: deltaInk)),
              if (footer != null) Text(footer!, style: PlTypeStyles.caption.copyWith(color: c.inkMuted)),
            ],
          );

    final card = Container(
      padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space5, vertical: PlSpacing.space4),
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(PlRadius.lg),
        border: Border.all(color: c.border, width: PlStroke.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          header,
          const SizedBox(height: PlSpacing.space2),
          valueRow,
          if (footerRow != null) ...[const SizedBox(height: PlSpacing.space2), footerRow],
        ],
      ),
    );

    if (loading) {
      return PlSkeletonGroup(
        semanticLabel: null,
        child: Semantics(
          container: true,
          label: '$label, loading',
          child: ExcludeSemantics(child: card),
        ),
      );
    }

    // One screen-reader item: "Impressions, 1.24M, up 8.2 percent, vs last week".
    return Semantics(
      container: true,
      label: [label, value, deltaSemanticLabel ?? delta, footer].whereType<String>().join(', '),
      child: ExcludeSemantics(child: card),
    );
  }
}
