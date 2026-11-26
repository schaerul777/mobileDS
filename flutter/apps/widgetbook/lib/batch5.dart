import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 5: StatCard, Progress, Skeleton, Empty.
final List<wb.WidgetbookComponent> batch5Components = [
  wb.WidgetbookComponent(
    name: 'StatCard',
    useCases: [wb.WidgetbookUseCase(name: 'Dashboard', builder: (context) => const StatCardDashboard())],
  ),
  wb.WidgetbookComponent(
    name: 'Progress',
    useCases: [wb.WidgetbookUseCase(name: 'Values', builder: (context) => const ProgressDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'Skeleton',
    useCases: [wb.WidgetbookUseCase(name: 'Loading screen', builder: (context) => const SkeletonDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'Empty',
    useCases: [wb.WidgetbookUseCase(name: 'Examples', builder: (context) => const EmptyExamples())],
  ),
];

Widget _page(List<Widget> children) => ListView(
  padding: const EdgeInsets.all(PlSpacing.space4),
  children: [
    for (final child in children) ...[child, const SizedBox(height: PlSpacing.space4)],
  ],
);

Widget _heading(BuildContext context, String text) =>
    Text(text, style: PlTypeStyles.eyebrow.copyWith(color: PlColors.of(context).inkMuted));

class StatCardDashboard extends StatelessWidget {
  const StatCardDashboard({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      const PlStatCard(
        label: 'Impressions',
        value: '1.24M',
        icon: PlIcons.eye,
        delta: '+8.2%',
        deltaSemanticLabel: 'up 8.2 percent',
        trend: PlTrend.good,
        footer: 'vs last week',
      ),
      const PlStatCard(
        label: 'Offline screens',
        value: '7',
        icon: PlIcons.tv,
        delta: '+3',
        deltaSemanticLabel: 'up 3',
        trend: PlTrend.bad,
        footer: 'of 142 screens',
      ),
      const PlStatCard(
        label: 'Average dwell time',
        value: '4m 12s',
        icon: PlIcons.time,
        delta: '0.0%',
        footer: 'No change',
      ),
      const PlStatCard(label: 'Total reach this quarter', value: '12,345,678', footer: 'Q1 to Q3 2026 · 25 cities'),
      _heading(context, 'LOADING'),
      const PlStatCard(label: 'Impressions', value: '', icon: PlIcons.eye, loading: true),
      _heading(context, 'TWO ACROSS (NARROW CARDS)'),
      const Row(
        children: [
          Expanded(
            child: PlStatCard(label: 'Reach', value: '842K', delta: '+2.1%', trend: PlTrend.good),
          ),
          SizedBox(width: PlSpacing.space3),
          Expanded(
            child: PlStatCard(label: 'Frequency', value: '3.4', delta: '-0.2', trend: PlTrend.bad),
          ),
        ],
      ),
    ]);
  }
}

class ProgressDemo extends StatefulWidget {
  const ProgressDemo({super.key});

  @override
  State<ProgressDemo> createState() => _ProgressDemoState();
}

class _ProgressDemoState extends State<ProgressDemo> {
  double _value = 0.42;

  @override
  Widget build(BuildContext context) {
    return _page([
      PlProgress(value: _value, label: 'Upload report'),
      Wrap(
        spacing: PlSpacing.space2,
        children: [
          for (final v in [0.0, 0.25, 0.5, 0.75, 1.0])
            PlButton(
              label: '${(v * 100).round()}%',
              variant: PlButtonVariant.secondary,
              size: PlButtonSize.sm,
              onPressed: () => setState(() => _value = v),
            ),
        ],
      ),
      const PlProgress(value: 0.25, label: 'Screens synced', valueLabel: '3 of 12'),
      const PlProgress(value: 1, label: 'Complete'),
      const PlProgress(value: 0.6, semanticLabel: 'Storage used'),
    ]);
  }
}

class SkeletonDemo extends StatefulWidget {
  const SkeletonDemo({super.key});

  @override
  State<SkeletonDemo> createState() => _SkeletonDemoState();
}

class _SkeletonDemoState extends State<SkeletonDemo> {
  bool _loading = true;

  @override
  Widget build(BuildContext context) {
    return _page([
      PlSwitch(value: _loading, label: 'Loading', onChanged: (v) => setState(() => _loading = v)),
      if (_loading)
        const PlSkeletonGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              PlStatCard(label: 'Impressions', value: '', icon: PlIcons.eye, loading: true),
              SizedBox(height: PlSpacing.space4),
              Row(
                children: [
                  PlSkeleton.circle(size: 40),
                  SizedBox(width: PlSpacing.space3),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        PlSkeleton(width: 160, height: 14),
                        SizedBox(height: PlSpacing.space2),
                        PlSkeleton(width: 100, height: 12),
                      ],
                    ),
                  ),
                ],
              ),
              SizedBox(height: PlSpacing.space4),
              PlSkeleton(height: 12),
              SizedBox(height: PlSpacing.space2),
              PlSkeleton(height: 12),
              SizedBox(height: PlSpacing.space2),
              PlSkeleton(width: 220, height: 12),
            ],
          ),
        )
      else ...[
        const PlStatCard(
          label: 'Impressions',
          value: '1.24M',
          icon: PlIcons.eye,
          delta: '+8.2%',
          trend: PlTrend.good,
          footer: 'vs last week',
        ),
        const PlListItem(
          leading: PlAvatar(name: 'Dewi Lestari'),
          title: 'Dewi Lestari',
          description: 'Campaign manager',
        ),
        const Text('Your weekly report is ready. It covers 42 screens across 5 cities.'),
      ],
    ]);
  }
}

class EmptyExamples extends StatelessWidget {
  const EmptyExamples({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      PlEmpty(
        icon: PlIcons.folder,
        title: 'No campaigns yet',
        description: 'Create your first campaign to start tracking reach across your screens.',
        actions: [
          PlButton(label: 'New campaign', onPressed: () {}),
          PlButton(label: 'Import', variant: PlButtonVariant.outline, onPressed: () {}),
        ],
      ),
      PlCard(
        title: 'Recent reports',
        child: PlEmpty(
          icon: PlIcons.search,
          title: 'No results',
          description: 'Try different keywords or remove a filter.',
          actions: [PlButton(label: 'Clear filters', variant: PlButtonVariant.outline, onPressed: () {})],
        ),
      ),
      const PlEmpty(title: 'Nothing to show', description: 'Title and description only.'),
    ]);
  }
}
