import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 3a: Dialog, BottomSheet, Snackbar.
final List<wb.WidgetbookComponent> batch3Components = [
  wb.WidgetbookComponent(
    name: 'Overlays',
    useCases: [wb.WidgetbookUseCase(name: 'All overlays', builder: (context) => const OverlaysDemo())],
  ),
];

/// Overlays open on a Navigator above the page, so this page runs its own (material_ui) app with
/// the current Playlog theme: dialogs, sheets and snackbars then get the theme, localizations,
/// navigator and messenger they need. Dialogs pass `useRootNavigator: false` so they open on this
/// app's navigator rather than Widgetbook's.
class OverlaysDemo extends StatelessWidget {
  const OverlaysDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: Theme.of(context),
      home: const Scaffold(body: _OverlayButtons()),
    );
  }
}

class _OverlayButtons extends StatelessWidget {
  const _OverlayButtons();

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    Widget heading(String text) => Padding(
      padding: const EdgeInsets.only(top: PlSpacing.space3),
      child: Text(text, style: PlTypeStyles.eyebrow.copyWith(color: c.inkMuted)),
    );

    return ListView(
      padding: const EdgeInsets.all(PlSpacing.space4),
      children: [
        heading('DIALOG'),
        PlButton(
          label: 'Rename report',
          variant: PlButtonVariant.outline,
          expand: true,
          onPressed: () => showPlDialog<void>(
            context: context,
            // Widgetbook's own navigator is the root here, outside the Playlog theme.
            useRootNavigator: false,
            builder: (dialogContext) => PlDialog(
              title: 'Rename report',
              description: 'The new name shows on the dashboard and in exports.',
              actions: [
                PlButton(
                  label: 'Cancel',
                  variant: PlButtonVariant.outline,
                  onPressed: () => Navigator.pop(dialogContext),
                ),
                PlButton(label: 'Save', onPressed: () => Navigator.pop(dialogContext)),
              ],
              child: const PlTextField(label: 'Report name', placeholder: 'Weekly reach'),
            ),
          ),
        ),
        heading('ALERT DIALOG'),
        PlButton(
          label: 'Delete campaign',
          variant: PlButtonVariant.destructive,
          leadingIcon: PlIcons.trash,
          expand: true,
          onPressed: () async {
            final confirmed = await showPlAlertDialog(
              context: context,
              useRootNavigator: false,
              title: 'Delete campaign?',
              description: 'This removes the campaign from 42 screens. You cannot undo this.',
              actionLabel: 'Delete',
              destructive: true,
              icon: PlIcons.trash,
            );
            if (confirmed == true && context.mounted) {
              showPlSnackbar(context, title: 'Campaign deleted', status: PlSnackbarStatus.success);
            }
          },
        ),
        heading('BOTTOM SHEET'),
        PlButton(
          label: 'Filter screens',
          variant: PlButtonVariant.outline,
          leadingIcon: PlIcons.settings,
          expand: true,
          onPressed: () => showPlBottomSheet<void>(context: context, builder: (sheetContext) => const _FilterSheet()),
        ),
        heading('SNACKBAR'),
        Wrap(
          spacing: PlSpacing.space2,
          runSpacing: PlSpacing.space2,
          children: [
            for (final status in PlSnackbarStatus.values)
              PlButton(
                label: status.name,
                variant: PlButtonVariant.secondary,
                size: PlButtonSize.sm,
                onPressed: () {
                  final snackbar = showPlSnackbar(
                    context,
                    title: switch (status) {
                      PlSnackbarStatus.none => 'Link copied',
                      PlSnackbarStatus.success => 'Report saved',
                      PlSnackbarStatus.info => 'New data available',
                      PlSnackbarStatus.warning => 'Screen offline',
                      PlSnackbarStatus.error => 'Upload failed',
                      PlSnackbarStatus.loading => 'Saving report…',
                    },
                    description: status == PlSnackbarStatus.none ? null : 'Jakarta Roadside · 2 min ago',
                    status: status,
                  );
                  // A loading snackbar stays until closed; the demo closes it after 3 s.
                  if (status == PlSnackbarStatus.loading)
                    Future<void>.delayed(const Duration(seconds: 3), snackbar.close);
                },
              ),
            PlButton(
              label: 'with action',
              variant: PlButtonVariant.secondary,
              size: PlButtonSize.sm,
              onPressed: () => showPlSnackbar(
                context,
                title: 'Campaign archived',
                actionLabel: 'Undo',
                onAction: () {},
                showCloseButton: true,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _FilterSheet extends StatefulWidget {
  const _FilterSheet();

  @override
  State<_FilterSheet> createState() => _FilterSheetState();
}

class _FilterSheetState extends State<_FilterSheet> {
  final _lines = {'Roadside': true, 'Transit': true, 'Place-based': false, 'Ambience': false};
  bool _onlineOnly = true;

  @override
  Widget build(BuildContext context) {
    return PlBottomSheet(
      title: 'Filter screens',
      description: 'Choose which screens the dashboard shows.',
      actions: [
        PlButton(label: 'Reset', variant: PlButtonVariant.outline, onPressed: () => Navigator.pop(context)),
        PlButton(label: 'Apply', onPressed: () => Navigator.pop(context)),
      ],
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final entry in _lines.entries)
            PlCheckbox(value: entry.value, label: entry.key, onChanged: (v) => setState(() => _lines[entry.key] = v)),
          PlSwitch(value: _onlineOnly, label: 'Online screens only', onChanged: (v) => setState(() => _onlineOnly = v)),
        ],
      ),
    );
  }
}
