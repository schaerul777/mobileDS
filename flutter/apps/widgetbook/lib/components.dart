import 'package:material_ui/material_ui.dart';
import 'package:playlog_ui/playlog_ui.dart';
import 'package:widgetbook/widgetbook.dart' as wb;

import 'batch2.dart';
import 'batch3.dart';
import 'batch3b.dart';
import 'batch4.dart';
import 'batch5.dart';
import 'batch6.dart';
import 'batch7.dart';

/// All components: batch 1 (Button, TextField, Checkbox, Switch) and batch 2 (`batch2.dart`).
final List<wb.WidgetbookNode> components = [
  wb.WidgetbookFolder(
    name: 'Components',
    children: [
      wb.WidgetbookComponent(
        name: 'Button',
        useCases: [
          wb.WidgetbookUseCase(name: 'Playground', builder: _buttonPlayground),
          wb.WidgetbookUseCase(name: 'All variants', builder: (context) => const ButtonMatrix()),
        ],
      ),
      wb.WidgetbookComponent(
        name: 'TextField',
        useCases: [
          wb.WidgetbookUseCase(name: 'Playground', builder: _textFieldPlayground),
          wb.WidgetbookUseCase(name: 'States', builder: (context) => const TextFieldStates()),
        ],
      ),
      wb.WidgetbookComponent(
        name: 'Checkbox',
        useCases: [
          wb.WidgetbookUseCase(
            name: 'States',
            builder: (context) => const ChoiceStates(kind: _Choice.checkbox),
          ),
        ],
      ),
      wb.WidgetbookComponent(
        name: 'Switch',
        useCases: [
          wb.WidgetbookUseCase(
            name: 'States',
            builder: (context) => const ChoiceStates(kind: _Choice.switcher),
          ),
        ],
      ),
      ...batch2Components,
      ...batch3Components,
      ...batch3bComponents,
      ...batch4Components,
      ...batch5Components,
      ...batch6Components,
      ...batch7Components,
    ],
  ),
];

Widget _frame(List<Widget> children) => ListView(
  padding: const EdgeInsets.all(PlSpacing.space4),
  children: [
    for (final child in children) ...[child, const SizedBox(height: PlSpacing.space4)],
  ],
);

Widget _heading(BuildContext context, String text) =>
    Text(text, style: PlTypeStyles.eyebrow.copyWith(color: PlColors.of(context).inkMuted));

Widget _buttonPlayground(BuildContext context) {
  final k = context.knobs;
  final variant = k.object.dropdown(label: 'variant', options: PlButtonVariant.values, labelBuilder: (v) => v.name);
  final size = k.object.segmented(
    label: 'size',
    options: PlButtonSize.values,
    initialOption: PlButtonSize.md,
    labelBuilder: (v) => v.name,
  );
  final label = k.string(label: 'label', initialValue: 'Download report');
  final leading = k.boolean(label: 'leading icon', initialValue: true);
  final disabled = k.boolean(label: 'disabled');
  final iconOnly = k.boolean(label: 'icon only');
  final expand = k.boolean(label: 'expand');
  final onPressed = disabled ? null : () {};

  return _frame([
    Align(
      alignment: Alignment.centerLeft,
      child: iconOnly
          ? PlButton.icon(
              icon: PlIcons.download,
              semanticLabel: label,
              variant: variant,
              size: size,
              onPressed: onPressed,
            )
          : PlButton(
              label: label,
              variant: variant,
              size: size,
              expand: expand,
              leadingIcon: leading ? PlIcons.download : null,
              onPressed: onPressed,
            ),
    ),
  ]);
}

class ButtonMatrix extends StatelessWidget {
  const ButtonMatrix({super.key});

  @override
  Widget build(BuildContext context) {
    return _frame([
      for (final size in PlButtonSize.values) ...[
        _heading(context, 'SIZE ${size.name.toUpperCase()}'),
        Wrap(
          spacing: PlSpacing.space3,
          runSpacing: PlSpacing.space3,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final v in PlButtonVariant.values) PlButton(label: v.name, variant: v, size: size, onPressed: () {}),
            PlButton.icon(icon: PlIcons.plus, semanticLabel: 'Add', size: size, onPressed: () {}),
            PlButton.icon(
              icon: PlIcons.more,
              semanticLabel: 'More',
              variant: PlButtonVariant.outline,
              size: size,
              onPressed: () {},
            ),
          ],
        ),
      ],
      _heading(context, 'DISABLED'),
      Wrap(
        spacing: PlSpacing.space3,
        runSpacing: PlSpacing.space3,
        children: [for (final v in PlButtonVariant.values) PlButton(label: v.name, variant: v, onPressed: null)],
      ),
      _heading(context, 'FULL WIDTH WITH ICON'),
      PlButton(label: 'Continue', trailingIcon: PlIcons.chevronRight, expand: true, onPressed: () {}),
    ]);
  }
}

Widget _textFieldPlayground(BuildContext context) {
  final k = context.knobs;
  final label = k.string(label: 'label', initialValue: 'Campaign name');
  final placeholder = k.string(label: 'placeholder', initialValue: 'Summer launch');
  final hint = k.string(label: 'hint', initialValue: 'Shown on reports.');
  final error = k.boolean(label: 'error');
  final disabled = k.boolean(label: 'disabled');
  final size = k.object.segmented(
    label: 'size',
    options: PlTextFieldSize.values,
    initialOption: PlTextFieldSize.md,
    labelBuilder: (v) => v.name,
  );
  return _frame([
    PlTextField(
      label: label.isEmpty ? null : label,
      placeholder: placeholder.isEmpty ? null : placeholder,
      hint: hint.isEmpty ? null : hint,
      errorText: error ? 'Name is required.' : null,
      enabled: !disabled,
      size: size,
    ),
  ]);
}

class TextFieldStates extends StatelessWidget {
  const TextFieldStates({super.key});

  @override
  Widget build(BuildContext context) {
    return _frame([
      const PlTextField(label: 'Default', placeholder: 'Placeholder', hint: 'Hint below the field.'),
      const PlTextField(label: 'Error', placeholder: 'name@company.com', errorText: 'Enter a valid email.'),
      const PlTextField(label: 'Disabled', placeholder: 'Not editable', enabled: false),
      const PlTextField(label: 'Small (40)', placeholder: 'sm', size: PlTextFieldSize.sm),
      const PlTextField(label: 'Password', placeholder: '••••••••', obscureText: true),
      const PlTextField(label: 'Notes', placeholder: 'Several lines', maxLines: 4),
    ]);
  }
}

enum _Choice { checkbox, switcher }

class ChoiceStates extends StatefulWidget {
  const ChoiceStates({super.key, required this.kind});

  final _Choice kind;

  @override
  State<ChoiceStates> createState() => _ChoiceStatesState();
}

class _ChoiceStatesState extends State<ChoiceStates> {
  final _values = <String, bool>{'a': false, 'b': true, 'c': false, 'd': true};

  Widget _choice(String key, {String? label, String? description, bool invalid = false, bool disabled = false}) {
    final value = _values[key]!;
    void onChanged(bool v) => setState(() => _values[key] = v);
    return switch (widget.kind) {
      _Choice.checkbox => PlCheckbox(
        value: value,
        label: label,
        description: description,
        semanticLabel: label ?? 'Select',
        invalid: invalid,
        onChanged: disabled ? null : onChanged,
      ),
      _Choice.switcher => PlSwitch(
        value: value,
        label: label,
        description: description,
        semanticLabel: label ?? 'Toggle',
        invalid: invalid,
        onChanged: disabled ? null : onChanged,
      ),
    };
  }

  @override
  Widget build(BuildContext context) {
    return _frame([
      _choice('a', label: 'Email me a weekly summary'),
      _choice('b', label: 'Share with my team', description: 'Everyone in Playlog Analytics can see it.'),
      _choice('c', label: 'Accept the terms', invalid: true),
      _choice('d', label: 'Disabled', disabled: true),
      Row(
        children: [
          _choice('a'),
          const SizedBox(width: PlSpacing.space2),
          _heading(context, 'NO LABEL (48 DP TARGET)'),
        ],
      ),
      if (widget.kind == _Choice.switcher)
        PlSwitch(
          value: _values['b']!,
          size: PlSwitchSize.sm,
          label: 'Small switch',
          onChanged: (v) => setState(() => _values['b'] = v),
        ),
    ]);
  }
}
