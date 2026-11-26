import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 3b: ListItem, TopAppBar, BottomNavBar.
final List<wb.WidgetbookComponent> batch3bComponents = [
  wb.WidgetbookComponent(
    name: 'ListItem',
    useCases: [wb.WidgetbookUseCase(name: 'Variants', builder: (context) => const ListItemMatrix())],
  ),
  wb.WidgetbookComponent(
    name: 'App shell',
    useCases: [wb.WidgetbookUseCase(name: 'TopAppBar and BottomNavBar', builder: (context) => const AppShellDemo())],
  ),
];

class ListItemMatrix extends StatefulWidget {
  const ListItemMatrix({super.key});

  @override
  State<ListItemMatrix> createState() => _ListItemMatrixState();
}

class _ListItemMatrixState extends State<ListItemMatrix> {
  int _selected = 0;
  bool _alerts = true;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: PlSpacing.space4, bottom: PlSpacing.space2),
      child: Text(text, style: PlTypeStyles.eyebrow.copyWith(color: c.inkMuted)),
    );

    return ListView(
      padding: const EdgeInsets.all(PlSpacing.space4),
      children: [
        heading('SELECTABLE (TAP)'),
        PlListGroup(
          children: [
            for (final (i, (icon, label)) in [
              (PlIcons.home, 'Dashboard'),
              (PlIcons.barChart, 'Reports'),
              (PlIcons.tv, 'Screens'),
            ].indexed)
              PlListItem(
                icon: icon,
                title: label,
                selected: i == _selected,
                onTap: () => setState(() => _selected = i),
              ),
          ],
        ),
        heading('SEPARATED, WITH TRAILING'),
        PlListGroup(
          separated: true,
          children: [
            PlListItem(
              icon: PlIcons.monitorPlay,
              title: 'Sudirman Billboard',
              description: 'Roadside · Jakarta',
              trailing: const [PlBadge(label: 'Live', variant: PlBadgeVariant.success, dot: true)],
              showChevron: true,
              onTap: () {},
            ),
            PlListItem(
              icon: PlIcons.monitorPlay,
              title: 'Blok M Station',
              description: 'Transit · Jakarta',
              trailing: const [PlBadge(label: 'Offline', variant: PlBadgeVariant.destructive, dot: true)],
              showChevron: true,
              onTap: () {},
            ),
            PlListItem(
              icon: PlIcons.mailFast,
              title: 'Email alerts',
              description: 'When a screen goes offline',
              trailing: [
                PlSwitch(value: _alerts, semanticLabel: 'Email alerts', onChanged: (v) => setState(() => _alerts = v)),
              ],
            ),
          ],
        ),
        heading('VARIANTS'),
        PlListGroup(
          children: [
            for (final v in PlListItemVariant.values)
              PlListItem(icon: PlIcons.folder, title: 'Variant ${v.name}', description: 'Static row', variant: v),
            const PlListItem(
              icon: PlIcons.folder,
              title: 'Small (sm)',
              size: PlListItemSize.sm,
              variant: PlListItemVariant.outline,
            ),
            PlListItem(icon: PlIcons.folder, title: 'Disabled', enabled: false, onTap: () {}),
          ],
        ),
        heading('WITH MEDIA'),
        PlListItem(
          media: ColoredBox(
            color: c.surfaceBrand,
            child: Center(
              child: Text('JK', style: PlTypeStyles.label.copyWith(color: c.inkOnBrand)),
            ),
          ),
          title: 'Jakarta Roadside',
          description: '42 screens',
          showChevron: true,
          onTap: () {},
        ),
      ],
    );
  }
}

/// A small working app: top app bar, list, bottom nav, and a pushed details screen with a back
/// button. Runs its own material_ui app with the current Playlog theme (navigation needs a Navigator).
class AppShellDemo extends StatelessWidget {
  const AppShellDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(debugShowCheckedModeBanner: false, theme: Theme.of(context), home: const _Shell());
  }
}

class _Shell extends StatefulWidget {
  const _Shell();

  @override
  State<_Shell> createState() => _ShellState();
}

class _ShellState extends State<_Shell> {
  int _tab = 0;

  static const _destinations = [
    PlNavDestination(icon: PlIcons.home, label: 'Home'),
    PlNavDestination(icon: PlIcons.tv, label: 'Screens'),
    PlNavDestination(icon: PlIcons.chatCheck, label: 'Inbox', count: 3),
    PlNavDestination(icon: PlIcons.settings, label: 'Settings'),
  ];

  @override
  Widget build(BuildContext context) {
    final screens = ['Sudirman Billboard', 'Blok M Station', 'Senayan Plaza', 'Kemang Village'];
    return Scaffold(
      appBar: PlTopAppBar(
        title: _destinations[_tab].label,
        actions: [
          PlButton.icon(
            icon: PlIcons.search,
            semanticLabel: 'Search',
            variant: PlButtonVariant.ghost,
            onPressed: () {},
          ),
          PlButton.icon(icon: PlIcons.more, semanticLabel: 'More', variant: PlButtonVariant.ghost, onPressed: () {}),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(PlSpacing.space4),
        children: [
          PlListGroup(
            separated: true,
            children: [
              for (final name in screens)
                PlListItem(
                  icon: PlIcons.monitorPlay,
                  title: name,
                  description: 'Roadside · Jakarta',
                  showChevron: true,
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => Scaffold(
                        appBar: PlTopAppBar(title: name),
                        body: const Padding(
                          padding: EdgeInsets.all(PlSpacing.space4),
                          child: PlCard(title: 'Status', description: 'Updated 2 min ago', child: Text('Online')),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
      bottomNavigationBar: PlBottomNavBar(
        destinations: _destinations,
        selectedIndex: _tab,
        onChanged: (i) => setState(() => _tab = i),
      ),
    );
  }
}
