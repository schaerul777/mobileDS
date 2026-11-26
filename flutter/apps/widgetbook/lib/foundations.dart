import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

/// Foundations: tokens as they render on the device (colors, type, icons, spacing and radius).
final List<wb.WidgetbookNode> foundations = [
  wb.WidgetbookFolder(
    name: 'Foundations',
    children: [
      wb.WidgetbookComponent(
        name: 'Colors',
        useCases: [wb.WidgetbookUseCase(name: 'Semantic', builder: (context) => const ColorsPage())],
      ),
      wb.WidgetbookComponent(
        name: 'Typography',
        useCases: [wb.WidgetbookUseCase(name: 'Text styles', builder: (context) => const TypographyPage())],
      ),
      wb.WidgetbookComponent(
        name: 'Icons',
        useCases: [
          wb.WidgetbookUseCase(
            name: 'All glyphs',
            builder: (context) => IconsPage(
              size: context.knobs.double.slider(label: 'Size', initialValue: PlSize.iconSize, min: 16, max: 48),
            ),
          ),
        ],
      ),
      wb.WidgetbookComponent(
        name: 'Spacing and radius',
        useCases: [wb.WidgetbookUseCase(name: 'Scale', builder: (context) => const SpacingPage())],
      ),
    ],
  ),
];

class _Page extends StatelessWidget {
  const _Page({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(
      padding: const EdgeInsets.all(PlSpacing.space4),
      children: [
        Text(title, style: text.headlineMedium),
        const SizedBox(height: PlSpacing.space4),
        ...children,
      ],
    );
  }
}

class ColorsPage extends StatelessWidget {
  const ColorsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final text = Theme.of(context).textTheme;
    return _Page(
      title: 'Semantic colors',
      children: [
        for (final entry in c.byName.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: PlSpacing.space2),
            child: Row(
              children: [
                Container(
                  width: PlSize.minTouchTarget,
                  height: PlSize.minTouchTarget,
                  decoration: BoxDecoration(
                    color: entry.value,
                    borderRadius: BorderRadius.circular(PlRadius.md),
                    border: Border.all(color: c.border, width: PlStroke.borderWidth),
                  ),
                ),
                const SizedBox(width: PlSpacing.space3),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(entry.key, style: text.titleSmall),
                      Text(_hex(entry.value), style: PlTypeStyles.codeSm.copyWith(color: c.inkMuted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  static String _hex(Color color) {
    final argb = color.toARGB32().toRadixString(16).padLeft(8, '0').toUpperCase();
    return argb.startsWith('FF') ? '#${argb.substring(2)}' : '#${argb.substring(2)} @ ${(color.a * 100).round()}%';
  }
}

class TypographyPage extends StatelessWidget {
  const TypographyPage({super.key});

  static const _styles = <String, TextStyle>{
    'display': PlTypeStyles.display,
    'headline': PlTypeStyles.headline,
    'h1': PlTypeStyles.h1,
    'h2': PlTypeStyles.h2,
    'subheadline': PlTypeStyles.subheadline,
    'h3': PlTypeStyles.h3,
    'body-lg': PlTypeStyles.bodyLg,
    'body': PlTypeStyles.body,
    'body-sm': PlTypeStyles.bodySm,
    'label': PlTypeStyles.label,
    'label-sm': PlTypeStyles.labelSm,
    'caption': PlTypeStyles.caption,
    'eyebrow': PlTypeStyles.eyebrow,
    'kpi': PlTypeStyles.kpi,
    'kpi-sm': PlTypeStyles.kpiSm,
    'code': PlTypeStyles.code,
    'line-product': PlTypeStyles.lineProduct,
  };

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return _Page(
      title: 'Text styles',
      children: [
        for (final MapEntry(key: name, value: style) in _styles.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: PlSpacing.space4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$name  ${style.fontSize!.round()}/${(style.fontSize! * style.height!).round()}  ${style.fontWeight!.value}',
                  style: PlTypeStyles.caption.copyWith(color: c.inkMuted),
                ),
                Text('Playlog analytics 2026', style: style.copyWith(color: c.ink)),
              ],
            ),
          ),
      ],
    );
  }
}

class IconsPage extends StatelessWidget {
  const IconsPage({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return _Page(
      title: '${PlIcons.values.length} icons',
      children: [
        Wrap(
          spacing: PlSpacing.space2,
          runSpacing: PlSpacing.space2,
          children: [
            for (final icon in PlIcons.values)
              SizedBox(
                width: 88,
                child: Column(
                  children: [
                    SizedBox.square(
                      dimension: 48,
                      child: Center(
                        child: PlIcon(icon, size: size, semanticLabel: icon.name),
                      ),
                    ),
                    Text(
                      icon.name,
                      textAlign: TextAlign.center,
                      style: PlTypeStyles.caption.copyWith(color: c.inkMuted),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class SpacingPage extends StatelessWidget {
  const SpacingPage({super.key});

  static const _spacing = <String, double>{
    'space-1': PlSpacing.space1,
    'space-2': PlSpacing.space2,
    'space-3': PlSpacing.space3,
    'space-4': PlSpacing.space4,
    'space-5': PlSpacing.space5,
    'space-6': PlSpacing.space6,
    'space-7': PlSpacing.space7,
    'space-8': PlSpacing.space8,
  };

  static const _radius = <String, double>{
    'radius-sm (badges, checkboxes)': PlRadius.sm,
    'radius-md (controls, menus)': PlRadius.md,
    'radius-lg (cards, dialogs)': PlRadius.lg,
  };

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final text = Theme.of(context).textTheme;
    return _Page(
      title: 'Spacing and radius',
      children: [
        for (final MapEntry(key: name, value: v) in _spacing.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: PlSpacing.space2),
            child: Row(
              children: [
                SizedBox(width: 96, child: Text('$name  ${v.round()}', style: text.bodySmall)),
                Container(width: v, height: PlSpacing.space4, color: c.primary),
              ],
            ),
          ),
        const SizedBox(height: PlSpacing.space5),
        for (final MapEntry(key: name, value: r) in _radius.entries)
          Padding(
            padding: const EdgeInsets.only(bottom: PlSpacing.space3),
            child: Row(
              children: [
                Container(
                  width: 64,
                  height: PlSize.controlHeight,
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(r),
                    border: Border.all(color: c.borderStrong, width: PlStroke.borderWidth),
                  ),
                ),
                const SizedBox(width: PlSpacing.space3),
                Expanded(child: Text('$name  ${r.round()}', style: text.bodyMedium)),
              ],
            ),
          ),
      ],
    );
  }
}
