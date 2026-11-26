import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 4: Spinner (and the loading states), Radio group, Select, Avatar.
final List<wb.WidgetbookComponent> batch4Components = [
  wb.WidgetbookComponent(
    name: 'Spinner',
    useCases: [wb.WidgetbookUseCase(name: 'Loading states', builder: (context) => const LoadingDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'RadioGroup',
    useCases: [wb.WidgetbookUseCase(name: 'States', builder: (context) => const RadioStates())],
  ),
  wb.WidgetbookComponent(
    name: 'Select',
    useCases: [wb.WidgetbookUseCase(name: 'States', builder: (context) => const SelectDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'Avatar',
    useCases: [wb.WidgetbookUseCase(name: 'All avatars', builder: (context) => const AvatarMatrix())],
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

/// Spinner on its own, in buttons and in a snackbar. Runs its own app so the snackbar has a messenger.
class LoadingDemo extends StatelessWidget {
  const LoadingDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Theme.of(context),
      home: const Scaffold(body: _Loading()),
    );
  }
}

class _Loading extends StatefulWidget {
  const _Loading();

  @override
  State<_Loading> createState() => _LoadingState();
}

class _LoadingState extends State<_Loading> {
  bool _saving = false;

  Future<void> _save() async {
    setState(() => _saving = true);
    final loading = showPlSnackbar(context, title: 'Saving report…', status: PlSnackbarStatus.loading);
    await Future<void>.delayed(const Duration(seconds: 2));
    loading.close();
    if (!mounted) return;
    setState(() => _saving = false);
    showPlSnackbar(context, title: 'Report saved', status: PlSnackbarStatus.success);
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return _page([
      _heading(context, 'SPINNER'),
      Row(
        children: [
          const PlSpinner(),
          const SizedBox(width: PlSpacing.space4),
          PlSpinner(size: 32, color: c.primary),
          const SizedBox(width: PlSpacing.space4),
          PlSpinner(size: 16, color: c.inkMuted),
        ],
      ),
      _heading(context, 'BUTTON LOADING (SAME SIZE AS NORMAL)'),
      Wrap(
        spacing: PlSpacing.space2,
        runSpacing: PlSpacing.space2,
        children: [
          for (final v in PlButtonVariant.values) PlButton(label: v.name, variant: v, loading: true, onPressed: () {}),
          PlButton.icon(icon: PlIcons.save, semanticLabel: 'Save', loading: true, onPressed: () {}),
        ],
      ),
      _heading(context, 'TRY IT: SAVE'),
      PlButton(
        label: _saving ? 'Saving…' : 'Save report',
        leadingIcon: PlIcons.save,
        loading: _saving,
        expand: true,
        onPressed: _save,
      ),
    ]);
  }
}

class RadioStates extends StatefulWidget {
  const RadioStates({super.key});

  @override
  State<RadioStates> createState() => _RadioStatesState();
}

class _RadioStatesState extends State<RadioStates> {
  String _repeat = 'weekly';
  String? _plan;

  @override
  Widget build(BuildContext context) {
    return _page([
      PlRadioGroup<String>(
        label: 'Repeat report',
        value: _repeat,
        onChanged: (v) => setState(() => _repeat = v),
        options: const [
          PlRadioOption(value: 'daily', label: 'Daily'),
          PlRadioOption(value: 'weekly', label: 'Weekly', description: 'Every Monday at 08:00'),
          PlRadioOption(value: 'monthly', label: 'Monthly'),
          PlRadioOption(value: 'never', label: 'Never', enabled: false),
        ],
      ),
      PlRadioGroup<String>(
        label: 'Plan (error)',
        value: _plan,
        errorText: 'Choose a plan.',
        onChanged: (v) => setState(() => _plan = v),
        options: const [
          PlRadioOption(value: 'a', label: 'Starter'),
          PlRadioOption(value: 'b', label: 'Team'),
        ],
      ),
      PlRadioGroup<String>(
        label: 'Disabled',
        value: 'a',
        onChanged: null,
        options: const [
          PlRadioOption(value: 'a', label: 'On'),
          PlRadioOption(value: 'b', label: 'Off'),
        ],
      ),
    ]);
  }
}

/// The select opens a bottom sheet, which needs a navigator under the Playlog theme: own app, as the overlays.
class SelectDemo extends StatelessWidget {
  const SelectDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Theme.of(context),
      home: const Scaffold(body: _Selects()),
    );
  }
}

class _Selects extends StatefulWidget {
  const _Selects();

  @override
  State<_Selects> createState() => _SelectsState();
}

class _SelectsState extends State<_Selects> {
  String? _city = 'jkt';
  String? _line;

  static const _cities = [
    PlSelectOption(value: 'jkt', label: 'Jakarta', description: '42 screens', icon: PlIcons.location),
    PlSelectOption(value: 'bdg', label: 'Bandung', description: '18 screens', icon: PlIcons.location),
    PlSelectOption(value: 'sub', label: 'Surabaya', description: '27 screens', icon: PlIcons.location),
    PlSelectOption(value: 'dps', label: 'Denpasar', description: 'Coming soon', icon: PlIcons.location, enabled: false),
  ];

  @override
  Widget build(BuildContext context) {
    return _page([
      PlSelect<String>(
        label: 'City',
        placeholder: 'Choose a city',
        hint: 'Screens shown on the dashboard.',
        value: _city,
        options: _cities,
        onChanged: (v) => setState(() => _city = v),
      ),
      PlSelect<String>(
        label: 'Product line',
        placeholder: 'Choose a line',
        errorText: 'Pick a product line.',
        value: _line,
        options: const [
          PlSelectOption(value: 'roadside', label: 'Roadside'),
          PlSelectOption(value: 'transit', label: 'Transit'),
          PlSelectOption(value: 'place', label: 'Place-based'),
          PlSelectOption(value: 'ambience', label: 'Ambience'),
        ],
        onChanged: (v) => setState(() => _line = v),
      ),
      PlSelect<String>(
        label: 'Small (40)',
        placeholder: 'Choose',
        size: PlSelectSize.sm,
        value: null,
        options: _cities,
        onChanged: (_) {},
      ),
      const PlSelect<String>(
        label: 'Disabled',
        placeholder: 'Not available',
        value: null,
        options: [PlSelectOption(value: 'a', label: 'A')],
        onChanged: null,
      ),
      PlSelect<int>(
        label: 'Long list (scrolls in the sheet)',
        placeholder: 'Pick a screen',
        value: null,
        options: [for (var i = 1; i <= 40; i++) PlSelectOption(value: i, label: 'Screen $i')],
        onChanged: (_) {},
      ),
    ]);
  }
}

class AvatarMatrix extends StatelessWidget {
  const AvatarMatrix({super.key});

  @override
  Widget build(BuildContext context) {
    const people = ['Dewi Lestari', 'Budi Santoso', 'Citra Ayu', 'Eko Putra', 'Fajar Nugroho', 'Gita Permata'];
    return _page([
      _heading(context, 'SIZES'),
      Row(
        children: [
          for (final s in PlAvatarSize.values) ...[
            PlAvatar(name: 'Dewi Lestari', size: s),
            const SizedBox(width: PlSpacing.space3),
          ],
        ],
      ),
      _heading(context, 'STATUS (ALWAYS WITH SCREEN-READER WORDS)'),
      Row(
        children: [
          for (final (status, label) in [
            (PlAvatarStatus.online, 'Online'),
            (PlAvatarStatus.away, 'Away'),
            (PlAvatarStatus.busy, 'Busy'),
            (PlAvatarStatus.offline, 'Offline'),
          ]) ...[
            PlAvatar(name: 'Budi Santoso', size: PlAvatarSize.lg, status: status, statusLabel: label),
            const SizedBox(width: PlSpacing.space4),
          ],
        ],
      ),
      _heading(context, 'PHOTO FALLBACK (IMAGE FAILS TO LOAD)'),
      const PlAvatar(
        name: 'Citra Ayu',
        image: NetworkImage('https://example.invalid/missing.png'),
        size: PlAvatarSize.lg,
      ),
      _heading(context, 'GROUP'),
      PlAvatarGroup(avatars: [for (final p in people.take(4)) PlAvatar(name: p)]),
      PlAvatarGroup(
        max: 3,
        size: PlAvatarSize.lg,
        avatars: [for (final p in people) PlAvatar(name: p)],
      ),
      PlAvatarGroup(
        size: PlAvatarSize.sm,
        avatars: [for (final p in people) PlAvatar(name: p)],
      ),
      _heading(context, 'IN A LIST ROW'),
      PlListItem(
        leading: const PlAvatar(name: 'Dewi Lestari', status: PlAvatarStatus.online, statusLabel: 'Online'),
        title: 'Dewi Lestari',
        description: 'Campaign manager',
        showChevron: true,
        onTap: () {},
      ),
    ]);
  }
}
