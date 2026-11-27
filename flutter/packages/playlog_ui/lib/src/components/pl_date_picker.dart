import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_bottom_sheet.dart';
import 'pl_button.dart';
import 'pl_calendar.dart';
import 'pl_text_field.dart' show PlTextFieldSize;

/// Date picker sizes: [md] 48 (mobile default), [sm] 40. Same as the text field.
typedef PlDatePickerSize = PlTextFieldSize;

const _months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];

/// `19 Nov 2026`: day, short English month, year. Pass `formatDate` for another language or layout.
String plFormatDate(DateTime d) => '${d.day} ${_months[d.month - 1]} ${d.year}';

/// A one-tap range for [PlDateRangePicker], such as "Last 7 days".
@immutable
class PlDateRangePreset {
  const PlDateRangePreset({required this.label, required this.range});

  final String label;

  /// Computed when the preset is tapped, so "Today" is today at that moment.
  final PlDateRange Function() range;

  /// Today, Last 7 days, Last 30 days and This month (the web `getDefaultDateRangePresets`).
  static List<PlDateRangePreset> defaults() {
    DateTime today() {
      final n = DateTime.now();
      return DateTime(n.year, n.month, n.day);
    }

    return [
      PlDateRangePreset(label: 'Today', range: () => PlDateRange(today(), today())),
      PlDateRangePreset(
        label: 'Last 7 days',
        range: () {
          final t = today();
          return PlDateRange(DateTime(t.year, t.month, t.day - 6), t);
        },
      ),
      PlDateRangePreset(
        label: 'Last 30 days',
        range: () {
          final t = today();
          return PlDateRange(DateTime(t.year, t.month, t.day - 29), t);
        },
      ),
      PlDateRangePreset(
        label: 'This month',
        range: () {
          final t = today();
          return PlDateRange(DateTime(t.year, t.month), DateTime(t.year, t.month + 1, 0));
        },
      ),
    ];
  }
}

/// The Playlog date picker (playlogDS COMPONENT-SPECS "Date Picker"): looks like a text field with a `calendar`
/// icon at the end; label above, hint or error below. It is a button, not typeable.
///
/// On a phone the calendar opens in a bottom sheet (the mobile form of the web popover). Tapping a day chooses it and
/// closes the sheet; swiping down, the back button or the scrim close it without a change. With [clearable] a
/// ghost close button clears a chosen date. Without [onChanged] the picker is disabled.
///
/// Open the sheet on the same navigator as the picker (see `showPlBottomSheet`).
///
/// ```dart
/// PlDatePicker(label: 'Start date', value: date, onChanged: (d) => setState(() => date = d))
/// ```
class PlDatePicker extends StatefulWidget {
  const PlDatePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder = 'Select date',
    this.hint,
    this.errorText,
    this.sheetTitle,
    this.size = PlDatePickerSize.md,
    this.clearable = false,
    this.clearLabel = 'Clear date',
    this.formatDate,
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.weekStartsOn = DateTime.monday,
    this.focusNode,
    this.autofocus = false,
  });

  final DateTime? value;

  /// Called with the chosen day, or null when cleared. Null disables the picker.
  final ValueChanged<DateTime?>? onChanged;
  final String? label;
  final String placeholder;
  final String? hint;
  final String? errorText;

  /// Title of the sheet. Defaults to [label], then [placeholder].
  final String? sheetTitle;
  final PlDatePickerSize size;
  final bool clearable;

  /// Accessible name of the clear button.
  final String clearLabel;

  /// Text for the chosen day. Defaults to [plFormatDate].
  final String Function(DateTime date)? formatDate;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int weekStartsOn;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<PlDatePicker> createState() => _PlDatePickerState();
}

class _PlDatePickerState extends State<PlDatePicker> {
  bool _open = false;

  Future<void> _openSheet() async {
    setState(() => _open = true);
    final picked = await showPlBottomSheet<_Picked<DateTime>>(
      context: context,
      builder: (sheetContext) => PlBottomSheet(
        title: widget.sheetTitle ?? widget.label ?? widget.placeholder,
        bodyPadding: _calendarPadding,
        child: PlCalendar.single(
          selected: widget.value,
          fixedWeeks: true,
          minDate: widget.minDate,
          maxDate: widget.maxDate,
          isDateDisabled: widget.isDateDisabled,
          weekStartsOn: widget.weekStartsOn,
          onChanged: (d) => Navigator.of(sheetContext).pop(_Picked(d)),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final format = widget.formatDate ?? plFormatDate;
    return _PickerField(
      label: widget.label,
      hint: widget.hint,
      errorText: widget.errorText,
      placeholder: widget.placeholder,
      text: value == null ? null : format(value),
      size: widget.size,
      enabled: widget.onChanged != null,
      open: _open,
      onOpen: _openSheet,
      onClear: widget.clearable && value != null ? () => widget.onChanged?.call(null) : null,
      clearLabel: widget.clearLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
  }
}

/// The Playlog date range picker: the same field and sheet as [PlDatePicker], with a range calendar. The value
/// reads `19 Nov 2026 – 26 Nov 2026`, one date while only the first end is picked. The sheet closes once both
/// ends are chosen; closing it earlier keeps the old value. Optional [presets] (Today, Last 7 days) show as a row
/// of buttons above the calendar and apply at once.
class PlDateRangePicker extends StatefulWidget {
  const PlDateRangePicker({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.placeholder = 'Select dates',
    this.hint,
    this.errorText,
    this.sheetTitle,
    this.size = PlDatePickerSize.md,
    this.clearable = false,
    this.clearLabel = 'Clear dates',
    this.formatDate,
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.weekStartsOn = DateTime.monday,
    this.presets = const [],
    this.focusNode,
    this.autofocus = false,
  });

  final PlDateRange? value;

  /// Called with the chosen range, or null when cleared. Null disables the picker.
  final ValueChanged<PlDateRange?>? onChanged;
  final String? label;
  final String placeholder;
  final String? hint;
  final String? errorText;
  final String? sheetTitle;
  final PlDatePickerSize size;
  final bool clearable;
  final String clearLabel;
  final String Function(DateTime date)? formatDate;
  final DateTime? minDate;
  final DateTime? maxDate;
  final bool Function(DateTime date)? isDateDisabled;
  final int weekStartsOn;
  final List<PlDateRangePreset> presets;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<PlDateRangePicker> createState() => _PlDateRangePickerState();
}

class _PlDateRangePickerState extends State<PlDateRangePicker> {
  bool _open = false;

  Future<void> _openSheet() async {
    setState(() => _open = true);
    PlDateRange? draft = widget.value;
    final picked = await showPlBottomSheet<_Picked<PlDateRange>>(
      context: context,
      builder: (sheetContext) => StatefulBuilder(
        builder: (context, setSheetState) => PlBottomSheet(
          title: widget.sheetTitle ?? widget.label ?? widget.placeholder,
          bodyPadding: _calendarPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (widget.presets.isNotEmpty)
                Padding(
                  padding: const EdgeInsets.fromLTRB(
                    PlSpacing.space3,
                    0,
                    PlSpacing.space3,
                    PlSpacing.space2,
                  ),
                  child: Wrap(
                    spacing: PlSpacing.space2,
                    runSpacing: PlSpacing.space2,
                    children: [
                      for (final preset in widget.presets)
                        PlButton(
                          label: preset.label,
                          variant: PlButtonVariant.outline,
                          size: PlButtonSize.sm,
                          onPressed: () => Navigator.of(sheetContext).pop(_Picked(preset.range())),
                        ),
                    ],
                  ),
                ),
              PlCalendar.range(
                selectedRange: draft,
                fixedWeeks: true,
                minDate: widget.minDate,
                maxDate: widget.maxDate,
                isDateDisabled: widget.isDateDisabled,
                weekStartsOn: widget.weekStartsOn,
                onChanged: (r) {
                  if (r.isComplete) {
                    Navigator.of(sheetContext).pop(_Picked(r));
                  } else {
                    setSheetState(() => draft = r);
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _open = false);
    if (picked != null) widget.onChanged?.call(picked.value);
  }

  @override
  Widget build(BuildContext context) {
    final value = widget.value;
    final format = widget.formatDate ?? plFormatDate;
    String? text;
    if (value != null) {
      text = value.end == null ? format(value.start) : '${format(value.start)} – ${format(value.end!)}';
    }
    return _PickerField(
      label: widget.label,
      hint: widget.hint,
      errorText: widget.errorText,
      placeholder: widget.placeholder,
      text: text,
      size: widget.size,
      enabled: widget.onChanged != null,
      open: _open,
      onOpen: _openSheet,
      onClear: widget.clearable && value != null ? () => widget.onChanged?.call(null) : null,
      clearLabel: widget.clearLabel,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
    );
  }
}

/// Side padding of the calendar in the sheet: with the day cells sharing the width, 8 dp keeps them 48 dp wide on a 360 dp phone.
const _calendarPadding = EdgeInsets.symmetric(horizontal: PlSpacing.space2);

/// Wraps the chosen value so a pick differs from dismissing the sheet.
class _Picked<T> {
  const _Picked(this.value);
  final T value;
}

/// The input-look button shared by both pickers.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.hint,
    required this.errorText,
    required this.placeholder,
    required this.text,
    required this.size,
    required this.enabled,
    required this.open,
    required this.onOpen,
    required this.onClear,
    required this.clearLabel,
    required this.focusNode,
    required this.autofocus,
  });

  final String? label;
  final String? hint;
  final String? errorText;
  final String placeholder;
  final String? text;
  final PlDatePickerSize size;
  final bool enabled;
  final bool open;
  final VoidCallback onOpen;
  final VoidCallback? onClear;
  final String clearLabel;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final hasError = errorText != null;
    final height = size == PlDatePickerSize.md ? PlSize.controlHeight : PlSize.controlHeightSm;
    final below = errorText ?? hint;

    final field = PlPressable(
      onPressed: enabled ? onOpen : null,
      focusNode: focusNode,
      autofocus: autofocus,
      builder: (context, state) {
        final edge = hasError ? c.dangerText : (state.hovered || open ? c.ink : c.borderStrong);
        return PlFocusRing(
          visible: state.focusVisible,
          radius: PlRadius.md,
          child: AnimatedContainer(
            duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
            curve: Curves.easeOut,
            constraints: BoxConstraints(minHeight: height),
            padding: const EdgeInsets.symmetric(vertical: PlSpacing.space2),
            decoration: BoxDecoration(
              color: c.surface,
              borderRadius: BorderRadius.circular(PlRadius.md),
              border: Border.all(color: edge, width: PlStroke.borderWidth),
            ),
            child: Row(
              children: [
                const SizedBox(width: PlSpacing.space3),
                Expanded(
                  child: Text(
                    text ?? placeholder,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: PlTypeStyles.bodySm.copyWith(color: text == null ? c.inkMuted : c.ink),
                  ),
                ),
                // Room for the clear button, which sits on top of the field.
                if (onClear != null) const SizedBox(width: PlSize.minTouchTarget),
                const SizedBox(width: PlSpacing.space2),
                PlIcon(PlIcons.calendar, size: 16, color: c.inkMuted),
                const SizedBox(width: PlSpacing.space3),
              ],
            ),
          ),
        );
      },
    );

    // The field is one button for screen readers: label, value (or placeholder), then hint or error. The clear
    // button is its own item.
    final semanticField = Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: [if (label != null) label!, text ?? placeholder, if (below != null) below].join(', '),
      onTap: enabled ? onOpen : null,
      child: ExcludeSemantics(child: field),
    );

    final stacked = Stack(
      alignment: AlignmentDirectional.centerEnd,
      children: [
        semanticField,
        if (onClear != null)
          PositionedDirectional(
            end: PlSpacing.space3 + 16 + PlSpacing.space2,
            top: 0,
            bottom: 0,
            child: Center(
              child: PlButton.icon(
                icon: PlIcons.close,
                semanticLabel: clearLabel,
                variant: PlButtonVariant.ghost,
                size: PlButtonSize.sm,
                onPressed: enabled ? onClear : null,
              ),
            ),
          ),
      ],
    );

    return Opacity(
      opacity: enabled ? 1 : PlOpacity.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (label != null) ...[
            ExcludeSemantics(child: Text(label!, style: PlTypeStyles.label.copyWith(color: c.ink))),
            const SizedBox(height: PlSpacing.fieldGap),
          ],
          stacked,
          if (below != null) ...[
            const SizedBox(height: PlSpacing.fieldGap),
            ExcludeSemantics(
              child: Text(below, style: PlTypeStyles.caption.copyWith(color: hasError ? c.dangerText : c.inkMuted)),
            ),
          ],
        ],
      ),
    );
  }
}
