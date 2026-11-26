import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 2 components: Badge, Card, Tabs, Alert.
final List<wb.WidgetbookComponent> batch2Components = [
  wb.WidgetbookComponent(
    name: 'Badge',
    useCases: [wb.WidgetbookUseCase(name: 'All variants', builder: (context) => const BadgeMatrix())],
  ),
  wb.WidgetbookComponent(
    name: 'Card',
    useCases: [wb.WidgetbookUseCase(name: 'Examples', builder: (context) => const CardExamples())],
  ),
  wb.WidgetbookComponent(
    name: 'Tabs',
    useCases: [
      wb.WidgetbookUseCase(
        name: 'Playground',
        builder: (context) => TabsDemo(
          variant: context.knobs.object.segmented(
            label: 'variant',
            options: PlTabsVariant.values,
            initialOption: PlTabsVariant.line,
            labelBuilder: (v) => v.name,
          ),
          withCounts: context.knobs.boolean(label: 'counts', initialValue: true),
        ),
      ),
    ],
  ),
  wb.WidgetbookComponent(
    name: 'Alert',
    useCases: [wb.WidgetbookUseCase(name: 'All variants', builder: (context) => const AlertMatrix())],
  ),
];

Widget _page(List<Widget> children) => ListView(
  padding: const EdgeInsets.all(PlSpacing.space4),
  children: [
    for (final child in children) ...[child, const SizedBox(height: PlSpacing.space4)],
  ],
);

class BadgeMatrix extends StatelessWidget {
  const BadgeMatrix({super.key});

  @override
  Widget build(BuildContext context) {
    Widget row(List<Widget> badges) => Wrap(spacing: PlSpacing.space2, runSpacing: PlSpacing.space2, children: badges);
    return _page([
      row([for (final v in PlBadgeVariant.values) PlBadge(label: v.name, variant: v)]),
      row([
        const PlBadge(label: 'Live', variant: PlBadgeVariant.success, dot: true),
        const PlBadge(label: 'Paused', variant: PlBadgeVariant.warning, dot: true),
        const PlBadge(label: 'Failed', variant: PlBadgeVariant.destructive, dot: true),
        const PlBadge(label: 'Draft', variant: PlBadgeVariant.secondary, dot: true),
      ]),
      row([
        const PlBadge(label: 'Scheduled', variant: PlBadgeVariant.info, icon: PlIcons.calendar),
        const PlBadge(label: 'Top performer', variant: PlBadgeVariant.accent, icon: PlIcons.trophy),
      ]),
    ]);
  }
}

class CardExamples extends StatelessWidget {
  const CardExamples({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return _page([
      PlCard(
        title: 'Impressions',
        description: 'Last 7 days',
        actions: [
          PlButton.icon(
            icon: PlIcons.more,
            semanticLabel: 'More options',
            variant: PlButtonVariant.ghost,
            size: PlButtonSize.sm,
            onPressed: () {},
          ),
        ],
        footer: Row(
          children: [
            const PlBadge(label: '+12%', variant: PlBadgeVariant.success, icon: PlIcons.trendUp),
            const SizedBox(width: PlSpacing.space2),
            Expanded(
              child: Text('vs previous week', style: PlTypeStyles.caption.copyWith(color: c.inkMuted)),
            ),
          ],
        ),
        child: Text('1.24M', style: PlTypeStyles.kpi.copyWith(color: c.inkHeading)),
      ),
      PlCard(
        title: 'Roadside campaign',
        description: 'Jakarta · 42 screens',
        footer: Row(
          children: [
            Expanded(
              child: PlButton(
                label: 'Details',
                variant: PlButtonVariant.outline,
                size: PlButtonSize.sm,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: PlSpacing.space3),
            Expanded(
              child: PlButton(label: 'Edit', size: PlButtonSize.sm, onPressed: () {}),
            ),
          ],
        ),
        child: const Text('Runs Monday to Sunday, 06:00 to 22:00. Creative approved on 24 November.'),
      ),
      const PlCard(size: PlCardSize.sm, title: 'Small card', child: Text('16 dp on every side, for dense panels.')),
    ]);
  }
}

class TabsDemo extends StatefulWidget {
  const TabsDemo({super.key, required this.variant, required this.withCounts});

  final PlTabsVariant variant;
  final bool withCounts;

  @override
  State<TabsDemo> createState() => _TabsDemoState();
}

class _TabsDemoState extends State<TabsDemo> {
  int _selected = 0;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final segmented = widget.variant == PlTabsVariant.segmented;
    final tabs = [
      PlTab(label: 'Overview', count: widget.withCounts && !segmented ? 4 : null),
      PlTab(label: 'Campaigns', count: widget.withCounts && !segmented ? 12 : null),
      PlTab(label: 'Screens', count: widget.withCounts && !segmented ? 42 : null),
      if (!segmented) const PlTab(label: 'Reports'),
      if (!segmented) const PlTab(label: 'Archived', enabled: false),
    ];
    return _page([
      PlTabs(
        variant: widget.variant,
        tabs: tabs,
        selectedIndex: _selected.clamp(0, tabs.length - 1),
        onChanged: (i) => setState(() => _selected = i),
      ),
      Text(
        'Content for "${tabs[_selected.clamp(0, tabs.length - 1)].label}"',
        style: PlTypeStyles.body.copyWith(color: c.ink),
      ),
    ]);
  }
}

class AlertMatrix extends StatelessWidget {
  const AlertMatrix({super.key});

  static const _icons = {
    PlAlertVariant.neutral: PlIcons.info,
    PlAlertVariant.destructive: PlIcons.alertCircle,
    PlAlertVariant.info: PlIcons.info,
    PlAlertVariant.success: PlIcons.check,
    PlAlertVariant.warning: PlIcons.warning,
  };

  @override
  Widget build(BuildContext context) {
    return _page([
      for (final v in PlAlertVariant.values)
        PlAlert(
          variant: v,
          icon: _icons[v],
          title: '${v.name[0].toUpperCase()}${v.name.substring(1)} alert',
          description: 'Your weekly report is ready. It covers 42 screens.',
        ),
      PlAlert(
        variant: PlAlertVariant.info,
        icon: PlIcons.info,
        title: 'With a dismiss action',
        description: 'The action sits top right.',
        action: PlButton.icon(
          icon: PlIcons.close,
          semanticLabel: 'Dismiss',
          variant: PlButtonVariant.ghost,
          size: PlButtonSize.sm,
          onPressed: () {},
        ),
      ),
      const PlAlert(description: 'Description only, no title or icon.'),
    ]);
  }
}
