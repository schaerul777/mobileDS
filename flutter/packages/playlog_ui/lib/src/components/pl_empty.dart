import 'package:material_ui/material_ui.dart';

import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';

/// The Playlog empty state (playlogDS COMPONENT-SPECS "Empty"): a centred column with padding 48 24 and
/// no border of its own (place it in a [PlCard] or on the page). An optional 40 dp media tile (radius 4,
/// surface-hover fill, 24 dp ink-heading icon), a title (16/24 bold ink-heading), a description (14/20
/// muted, 4 dp below, at most 384 wide) and centred actions 8 dp apart: the main one a primary
/// `PlButton`, the other an outline one.
///
/// ```dart
/// PlEmpty(
///   icon: PlIcons.folder,
///   title: 'No campaigns yet',
///   description: 'Create your first campaign to start tracking reach.',
///   actions: [PlButton(label: 'New campaign', onPressed: create)],
/// )
/// ```
class PlEmpty extends StatelessWidget {
  const PlEmpty({super.key, required this.title, this.description, this.icon, this.actions = const []});

  final String title;
  final String? description;

  /// 24 dp icon in the media tile.
  final PlIconData? icon;

  /// Buttons under the text, centred and wrapping when they do not fit one row.
  final List<Widget> actions;

  static const double textMaxWidth = 384;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space5, vertical: PlSpacing.space7),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              ExcludeSemantics(
                child: Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: c.surfaceHover, borderRadius: BorderRadius.circular(PlRadius.md)),
                  child: Center(child: PlIcon(icon!, size: 24, color: c.inkHeading)),
                ),
              ),
              const SizedBox(height: PlSpacing.space4),
            ],
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: textMaxWidth),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Semantics(
                    header: true,
                    child: Text(
                      title,
                      textAlign: TextAlign.center,
                      style: PlTypeStyles.h3.copyWith(color: c.inkHeading),
                    ),
                  ),
                  if (description != null) ...[
                    const SizedBox(height: PlSpacing.space1),
                    Text(
                      description!,
                      textAlign: TextAlign.center,
                      style: PlTypeStyles.bodySm.copyWith(color: c.inkMuted),
                    ),
                  ],
                ],
              ),
            ),
            if (actions.isNotEmpty) ...[
              const SizedBox(height: PlSpacing.space4),
              Wrap(
                alignment: WrapAlignment.center,
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: PlSpacing.space2,
                runSpacing: PlSpacing.space2,
                children: actions,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
