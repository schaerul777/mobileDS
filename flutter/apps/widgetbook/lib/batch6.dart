import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Batch 6: Slider, Toggle group, Accordion, Separator, plus the checkbox indeterminate and textarea additions.
final List<wb.WidgetbookComponent> batch6Components = [
  wb.WidgetbookComponent(
    name: 'Slider',
    useCases: [wb.WidgetbookUseCase(name: 'Single and range', builder: (context) => const SliderDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'ToggleGroup',
    useCases: [wb.WidgetbookUseCase(name: 'Variants', builder: (context) => const ToggleGroupDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'Accordion',
    useCases: [wb.WidgetbookUseCase(name: 'FAQ', builder: (context) => const AccordionDemo())],
  ),
  wb.WidgetbookComponent(
    name: 'Forms',
    useCases: [wb.WidgetbookUseCase(name: 'Select all and textarea', builder: (context) => const FormsDemo())],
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

class SliderDemo extends StatefulWidget {
  const SliderDemo({super.key});

  @override
  State<SliderDemo> createState() => _SliderDemoState();
}

class _SliderDemoState extends State<SliderDemo> {
  double _budget = 250;
  double _volume = 0.4;
  RangeValues _price = const RangeValues(200, 800);

  @override
  Widget build(BuildContext context) {
    return _page([
      PlSlider(
        label: 'Daily budget',
        showValue: true,
        value: _budget,
        min: 0,
        max: 1000,
        step: 10,
        valueFormatter: (v) => 'Rp ${v.round()}K',
        onChanged: (v) => setState(() => _budget = v),
      ),
      PlRangeSlider(
        label: 'Price range',
        showValue: true,
        values: _price,
        min: 0,
        max: 1000,
        step: 50,
        thumbLabels: const ['Minimum price', 'Maximum price'],
        valueFormatter: (v) => '${v.round()}K',
        onChanged: (v) => setState(() => _price = v),
      ),
      PlSlider(value: _volume, semanticLabel: 'Volume', onChanged: (v) => setState(() => _volume = v)),
      const PlSlider(label: 'Disabled', showValue: true, value: 0.6, onChanged: null),
      _heading(context, 'AT THE ENDS THE THUMB STAYS INSIDE THE TRACK'),
      PlSlider(value: 0, onChanged: (_) {}, semanticLabel: 'At minimum'),
      PlSlider(value: 1, onChanged: (_) {}, semanticLabel: 'At maximum'),
    ]);
  }
}

class ToggleGroupDemo extends StatefulWidget {
  const ToggleGroupDemo({super.key});

  @override
  State<ToggleGroupDemo> createState() => _ToggleGroupDemoState();
}

class _ToggleGroupDemoState extends State<ToggleGroupDemo> {
  Set<String> _view = {'list'};
  Set<String> _format = {'bold'};
  Set<String> _range = {'week'};

  @override
  Widget build(BuildContext context) {
    return _page([
      _heading(context, 'SINGLE, OUTLINE, JOINED'),
      PlToggleGroup<String>(
        semanticLabel: 'View',
        selected: _view,
        onChanged: (s) => setState(() => _view = s),
        items: const [
          PlToggleItem(value: 'list', label: 'List', icon: PlIcons.clipboard),
          PlToggleItem(value: 'grid', label: 'Grid', icon: PlIcons.browser),
          PlToggleItem(value: 'map', label: 'Map', icon: PlIcons.location),
        ],
      ),
      _heading(context, 'MULTIPLE, ICON ONLY'),
      PlToggleGroup<String>(
        semanticLabel: 'Formatting',
        multiple: true,
        selected: _format,
        onChanged: (s) => setState(() => _format = s),
        items: const [
          PlToggleItem(value: 'bold', icon: PlIcons.star, semanticLabel: 'Bold'),
          PlToggleItem(value: 'italic', icon: PlIcons.edit, semanticLabel: 'Italic'),
          PlToggleItem(value: 'link', icon: PlIcons.globe, semanticLabel: 'Link'),
        ],
      ),
      _heading(context, 'PLAIN, EXPANDED'),
      PlToggleGroup<String>(
        semanticLabel: 'Range',
        variant: PlToggleVariant.plain,
        expand: true,
        selected: _range,
        onChanged: (s) => setState(() => _range = s),
        items: const [
          PlToggleItem(value: 'day', label: 'Day'),
          PlToggleItem(value: 'week', label: 'Week'),
          PlToggleItem(value: 'month', label: 'Month'),
        ],
      ),
      _heading(context, 'SEPARATE ITEMS (SPACING 8)'),
      PlToggleGroup<String>(
        semanticLabel: 'Range, separate',
        spacing: 8,
        selected: _range,
        onChanged: (s) => setState(() => _range = s),
        items: const [
          PlToggleItem(value: 'day', label: 'Day'),
          PlToggleItem(value: 'week', label: 'Week'),
          PlToggleItem(value: 'month', label: 'Month', enabled: false),
        ],
      ),
    ]);
  }
}

class AccordionDemo extends StatelessWidget {
  const AccordionDemo({super.key});

  @override
  Widget build(BuildContext context) {
    return _page([
      const PlAccordion(
        initiallyOpen: {0},
        items: [
          PlAccordionItem(
            title: 'How is reach counted?',
            child: Text('Reach is the number of unique devices seen within range of a screen while it was playing.'),
          ),
          PlAccordionItem(
            title: 'How often is data updated?',
            child: Text('Every 15 minutes. Late data from offline screens is added when they reconnect.'),
          ),
          PlAccordionItem(
            title: 'Can I export a report?',
            child: Text('Yes. Open any report and choose Export to get a CSV or a PDF.'),
          ),
          PlAccordionItem(title: 'Archived question', child: Text('Hidden.'), enabled: false),
        ],
      ),
      _heading(context, 'MULTIPLE OPEN, WITH SEPARATOR'),
      const PlSeparator(),
      const PlAccordion(
        multiple: true,
        initiallyOpen: {0, 1},
        items: [
          PlAccordionItem(title: 'Delivery', child: Text('Screens refresh at midnight.')),
          PlAccordionItem(title: 'Billing', child: Text('Invoices are sent on the 1st.')),
        ],
      ),
    ]);
  }
}

class FormsDemo extends StatefulWidget {
  const FormsDemo({super.key});

  @override
  State<FormsDemo> createState() => _FormsDemoState();
}

class _FormsDemoState extends State<FormsDemo> {
  final Map<String, bool> _screens = {'Sudirman Billboard': true, 'Blok M Station': false, 'Senayan Plaza': true};

  @override
  Widget build(BuildContext context) {
    final all = _screens.values.every((v) => v);
    final none = _screens.values.every((v) => !v);
    return _page([
      PlCheckbox(
        value: all,
        indeterminate: !all && !none,
        label: 'Select all screens',
        onChanged: (v) => setState(() => _screens.updateAll((_, _) => v)),
      ),
      for (final entry in _screens.entries)
        Padding(
          padding: const EdgeInsets.only(left: PlSpacing.space6),
          child: PlCheckbox(
            value: entry.value,
            label: entry.key,
            onChanged: (v) => setState(() => _screens[entry.key] = v),
          ),
        ),
      const PlSeparator(),
      const PlTextField(
        label: 'Notes',
        placeholder: 'Anything the team should know?',
        hint: 'Grows as you type.',
        multiline: true,
      ),
      const PlTextField(label: 'Notes (error)', multiline: true, errorText: 'Add at least one sentence.'),
    ]);
  }
}
