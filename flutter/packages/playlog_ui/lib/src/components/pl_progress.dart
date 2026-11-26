import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// The Playlog progress bar (playlogDS COMPONENT-SPECS "Progress"): a square-cut 8 dp track in
/// surface-sunken with a Playlog Green fill that eases at duration-fast; label (14/20 semibold) on the
/// left and the value (12/16 medium, tabular figures, muted) on the right, 8 dp above the track. The
/// value is always shown.
///
/// Use it only when progress is known; for unknown progress use [PlSpinner].
class PlProgress extends StatelessWidget {
  const PlProgress({super.key, required this.value, this.label, this.valueLabel, this.semanticLabel})
    : assert(value >= 0 && value <= 1, 'value is a fraction from 0 to 1.');

  /// Completed fraction, 0 to 1.
  final double value;

  /// Name of what is progressing, left of the value (for example "Upload").
  final String? label;

  /// Text shown on the right. Defaults to the rounded percentage ("42%"). Use it for "3 of 12 screens".
  final String? valueLabel;

  /// Accessible name when there is no visible [label].
  final String? semanticLabel;

  static const double trackHeight = 8;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final text = valueLabel ?? '${(value * 100).round()}%';

    return Semantics(
      container: true,
      label: label ?? semanticLabel,
      // Screen readers get the percentage, not the free text on the right.
      value: '${(value * 100).round()}%',
      child: ExcludeSemantics(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                if (label != null)
                  Expanded(
                    child: Text(label!, style: PlTypeStyles.label.copyWith(color: c.ink)),
                  )
                else
                  const Spacer(),
                const SizedBox(width: PlSpacing.space3),
                Text(
                  text,
                  style: PlTypeStyles.caption.copyWith(
                    color: c.inkMuted,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ],
            ),
            const SizedBox(height: PlSpacing.space2),
            // Square-cut track: radius 0 (agreed on the web).
            SizedBox(
              height: trackHeight,
              child: ColoredBox(
                color: c.surfaceSunken,
                child: TweenAnimationBuilder<double>(
                  tween: Tween(end: value),
                  duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
                  curve: Curves.easeOut,
                  builder: (context, fraction, _) => Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: FractionallySizedBox(
                      widthFactor: fraction,
                      heightFactor: 1,
                      child: ColoredBox(color: c.accent),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
