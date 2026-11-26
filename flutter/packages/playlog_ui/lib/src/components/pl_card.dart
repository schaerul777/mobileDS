import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// Card sizes, as on the web: [md] (web `default`) has 24 dp sides and bottom; [sm] is 16 everywhere
/// for dense panels.
enum PlCardSize { sm, md }

/// The Playlog card (playlogDS COMPONENT-SPECS "Card"): card fill, 1px border, radius 8, flat.
///
/// Optional header (title 16/24 bold ink-heading, description 12/16 muted 2 dp below, actions on
/// the right 16 dp away), then [child], then an optional [footer]. 16 dp at the top and between
/// sections; 24 dp at the sides and bottom (16 for [PlCardSize.sm]).
///
/// ```dart
/// PlCard(
///   title: 'Impressions',
///   description: 'Last 7 days',
///   actions: [PlButton.icon(icon: PlIcons.more, semanticLabel: 'More', variant: PlButtonVariant.ghost, size: PlButtonSize.sm, onPressed: () {})],
///   child: Text('1.2M'),
/// )
/// ```
class PlCard extends StatelessWidget {
  const PlCard({
    super.key,
    this.title,
    this.description,
    this.actions = const [],
    this.child,
    this.footer,
    this.size = PlCardSize.md,
  });

  final String? title;
  final String? description;

  /// Header actions, 8 dp apart, to the right of the title.
  final List<Widget> actions;
  final Widget? child;
  final Widget? footer;
  final PlCardSize size;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    const gap = PlSpacing.space4;
    final side = size == PlCardSize.md ? PlSpacing.space5 : PlSpacing.space4;
    final hasHeader = title != null || description != null || actions.isNotEmpty;

    final sections = <Widget>[if (hasHeader) _header(c), ?child, ?footer];

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: c.surface,
        borderRadius: BorderRadius.circular(PlRadius.lg),
        border: Border.all(color: c.border, width: PlStroke.borderWidth),
      ),
      padding: EdgeInsets.fromLTRB(side, gap, side, side),
      child: DefaultTextStyle.merge(
        style: PlTypeStyles.bodySm.copyWith(color: c.ink),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < sections.length; i++) ...[if (i > 0) const SizedBox(height: gap), sections[i]],
          ],
        ),
      ),
    );
  }

  Widget _header(PlColors c) {
    final text = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null)
          Semantics(
            header: true,
            child: Text(title!, style: PlTypeStyles.h3.copyWith(color: c.inkHeading)),
          ),
        if (title != null && description != null) const SizedBox(height: 2),
        if (description != null) Text(description!, style: PlTypeStyles.caption.copyWith(color: c.inkMuted)),
      ],
    );
    if (actions.isEmpty) return text;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(child: text),
        const SizedBox(width: PlSpacing.space4),
        for (var i = 0; i < actions.length; i++) ...[if (i > 0) const SizedBox(width: PlSpacing.space2), actions[i]],
      ],
    );
  }
}
