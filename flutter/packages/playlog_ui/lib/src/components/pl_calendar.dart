import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_button.dart';

/// A span of days. [end] is null while only the first end has been picked.
@immutable
class PlDateRange {
  const PlDateRange(this.start, [this.end]);

  final DateTime start;
  final DateTime? end;

  bool get isComplete => end != null;

  @override
  bool operator ==(Object other) => other is PlDateRange && other.start == start && other.end == end;

  @override
  int get hashCode => Object.hash(start, end);

  @override
  String toString() => 'PlDateRange($start, $end)';
}

DateTime _day(DateTime d) => DateTime(d.year, d.month, d.day);
DateTime _firstOfMonth(DateTime d) => DateTime(d.year, d.month);
bool _same(DateTime? a, DateTime? b) => a != null && b != null && a.year == b.year && a.month == b.month && a.day == b.day;
int _daysInMonth(int year, int month) => DateTime(year, month + 1, 0).day;

/// The Playlog calendar (playlogDS COMPONENT-SPECS "Calendar"): one month with a header (month and year, previous
/// and next arrows), a weekday row and a grid of days. It has no fill or border of its own; it sits in a bottom
/// sheet ([PlDatePicker]) or a card.
///
/// - [PlCalendar.single] picks one day, [PlCalendar.range] a span: the first tap sets the start, the second the end
///   (an earlier second tap swaps them), a tap on a finished range starts a new one.
/// - A day is 40 dp square inside a 48 dp high touch cell that shares the width equally. Selected days are primary
///   (Green in dark mode), today has a 1 dp primary edge and semibold text, range middles are surface-selected and
///   join into one band, outside days are muted and stay tappable, disabled days are at 40%.
/// - Keyboard: arrows move by day and week, Page Up and Page Down by month (with Shift by year), Home and End to
///   the start and end of the week, Enter and Space select. Only one day is a Tab stop; the arrows move between days
///   and across months. Screen readers hear every day as a button with its full date, selected and today.
/// - Weeks start on Monday ([weekStartsOn]). Month names, weekday letters and the arrow names come from
///   `MaterialLocalizations`. Week numbers and month and year dropdowns are not built.
///
/// ```dart
/// PlCalendar.single(selected: date, onChanged: (d) => setState(() => date = d))
/// ```
class PlCalendar extends StatefulWidget {
  const PlCalendar.single({
    super.key,
    this.selected,
    required ValueChanged<DateTime>? onChanged,
    this.initialMonth,
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.weekStartsOn = DateTime.monday,
    this.fixedWeeks = false,
    this.today,
  }) : selectedRange = null,
       onRangeChanged = null,
       onSingleChanged = onChanged,
       isRange = false;

  const PlCalendar.range({
    super.key,
    this.selectedRange,
    required ValueChanged<PlDateRange>? onChanged,
    this.initialMonth,
    this.minDate,
    this.maxDate,
    this.isDateDisabled,
    this.weekStartsOn = DateTime.monday,
    this.fixedWeeks = false,
    this.today,
  }) : selected = null,
       onSingleChanged = null,
       onRangeChanged = onChanged,
       isRange = true;

  final DateTime? selected;
  final PlDateRange? selectedRange;
  final ValueChanged<DateTime>? onSingleChanged;
  final ValueChanged<PlDateRange>? onRangeChanged;
  final bool isRange;

  /// The month shown first. Defaults to the selected day (or range start), then today.
  final DateTime? initialMonth;

  /// Days before [minDate] or after [maxDate] are disabled and the month arrows stop there.
  final DateTime? minDate;
  final DateTime? maxDate;

  /// Disables any other day (booked dates, weekends).
  final bool Function(DateTime date)? isDateDisabled;

  /// First column: [DateTime.monday] (default) to [DateTime.sunday].
  final int weekStartsOn;

  /// Always six rows, so a sheet does not change height from month to month.
  final bool fixedWeeks;

  /// Overrides "today" (tests).
  final DateTime? today;

  static const double dayBox = 40;
  static const double rowHeight = PlSize.minTouchTarget;

  @override
  State<PlCalendar> createState() => _PlCalendarState();
}

class _PlCalendarState extends State<PlCalendar> {
  late DateTime _month;
  DateTime? _focusDate;
  final List<FocusNode> _nodes = [for (var i = 0; i < 42; i++) FocusNode(debugLabel: 'PlCalendar day $i')];

  DateTime get _today => _day(widget.today ?? DateTime.now());
  bool get _interactive => widget.isRange ? widget.onRangeChanged != null : widget.onSingleChanged != null;

  @override
  void initState() {
    super.initState();
    final seed = widget.initialMonth ?? (widget.isRange ? widget.selectedRange?.start : widget.selected) ?? _today;
    _month = _clampMonth(_firstOfMonth(seed));
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  DateTime _clampMonth(DateTime m) {
    final min = widget.minDate == null ? null : _firstOfMonth(widget.minDate!);
    final max = widget.maxDate == null ? null : _firstOfMonth(widget.maxDate!);
    if (min != null && m.isBefore(min)) return min;
    if (max != null && m.isAfter(max)) return max;
    return m;
  }

  bool _enabled(DateTime d) {
    if (!_interactive) return false;
    if (widget.minDate != null && d.isBefore(_day(widget.minDate!))) return false;
    if (widget.maxDate != null && d.isAfter(_day(widget.maxDate!))) return false;
    return !(widget.isDateDisabled?.call(d) ?? false);
  }

  DateTime _gridStart(DateTime month) {
    final offset = (month.weekday - widget.weekStartsOn + 7) % 7;
    return DateTime(month.year, month.month, 1 - offset);
  }

  int _rows(DateTime month) {
    if (widget.fixedWeeks) return 6;
    final offset = (month.weekday - widget.weekStartsOn + 7) % 7;
    return ((offset + _daysInMonth(month.year, month.month)) / 7).ceil();
  }

  DateTime _at(DateTime gridStart, int i) => DateTime(gridStart.year, gridStart.month, gridStart.day + i);

  /// The one day that is a Tab stop: the focused day, else the selected one, else today, else the first enabled day.
  DateTime? _tabStop(DateTime gridStart, int count) {
    bool inGrid(DateTime d) => !d.isBefore(gridStart) && d.isBefore(_at(gridStart, count));
    final candidates = [
      _focusDate,
      widget.isRange ? widget.selectedRange?.start : widget.selected,
      _today,
    ];
    for (final d in candidates) {
      if (d != null && inGrid(d) && d.month == _month.month && _enabled(d)) return d;
    }
    for (var i = 0; i < count; i++) {
      final d = _at(gridStart, i);
      if (d.month == _month.month && _enabled(d)) return d;
    }
    return null;
  }

  void _showMonth(DateTime month) => setState(() => _month = _clampMonth(_firstOfMonth(month)));

  void _pick(DateTime date) {
    if (!_enabled(date)) return;
    if (date.month != _month.month || date.year != _month.year) _month = _firstOfMonth(date);
    _focusDate = date;
    if (!widget.isRange) {
      widget.onSingleChanged?.call(date);
    } else {
      final r = widget.selectedRange;
      final PlDateRange next;
      if (r == null || r.end != null) {
        next = PlDateRange(date);
      } else if (date.isBefore(r.start)) {
        next = PlDateRange(date, r.start);
      } else {
        next = PlDateRange(r.start, date);
      }
      widget.onRangeChanged?.call(next);
    }
    setState(() {});
  }

  /// Moves keyboard focus to [target] (showing its month), skipping disabled days when stepping by [step] days.
  void _moveFocus(DateTime target, int step) {
    var t = target;
    for (var i = 0; i < 400 && !_enabled(t); i++) {
      if (step == 0) return;
      t = DateTime(t.year, t.month, t.day + step);
      if (widget.minDate != null && t.isBefore(_day(widget.minDate!))) return;
      if (widget.maxDate != null && t.isAfter(_day(widget.maxDate!))) return;
    }
    if (!_enabled(t)) return;
    setState(() {
      _focusDate = t;
      _month = _firstOfMonth(t);
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final index = t.difference(_gridStart(_month)).inDays;
      if (index >= 0 && index < 42) _nodes[index].requestFocus();
    });
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event, TextDirection direction) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final gridStart = _gridStart(_month);
    final index = _nodes.indexWhere((n) => n.hasFocus);
    if (index < 0) return KeyEventResult.ignored;
    final d = _at(gridStart, index);
    final key = event.logicalKey;
    final rtl = direction == TextDirection.rtl;
    final shift = HardwareKeyboard.instance.isShiftPressed;
    DateTime? target;
    var step = 0;
    if (key == LogicalKeyboardKey.arrowLeft) {
      step = rtl ? 1 : -1;
    } else if (key == LogicalKeyboardKey.arrowRight) {
      step = rtl ? -1 : 1;
    } else if (key == LogicalKeyboardKey.arrowUp) {
      step = -7;
    } else if (key == LogicalKeyboardKey.arrowDown) {
      step = 7;
    } else if (key == LogicalKeyboardKey.home) {
      target = DateTime(d.year, d.month, d.day - (index % 7));
    } else if (key == LogicalKeyboardKey.end) {
      target = DateTime(d.year, d.month, d.day + (6 - index % 7));
    } else if (key == LogicalKeyboardKey.pageUp || key == LogicalKeyboardKey.pageDown) {
      final sign = key == LogicalKeyboardKey.pageUp ? -1 : 1;
      final months = shift ? 12 * sign : sign;
      final m = DateTime(d.year, d.month + months);
      target = DateTime(m.year, m.month, d.day.clamp(1, _daysInMonth(m.year, m.month)));
    } else {
      return KeyEventResult.ignored;
    }
    if (step != 0) target = DateTime(d.year, d.month, d.day + step);
    _moveFocus(target!, step);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final loc = MaterialLocalizations.of(context);
    final direction = Directionality.of(context);
    final rtl = direction == TextDirection.rtl;
    final gridStart = _gridStart(_month);
    final rows = _rows(_month);
    final count = rows * 7;
    final tabStop = _tabStop(gridStart, count);
    final min = widget.minDate == null ? null : _firstOfMonth(widget.minDate!);
    final max = widget.maxDate == null ? null : _firstOfMonth(widget.maxDate!);
    final canPrev = min == null || _month.isAfter(min);
    final canNext = max == null || _month.isBefore(max);

    final header = Row(
      children: [
        PlButton.icon(
          icon: rtl ? PlIcons.chevronRight : PlIcons.chevronLeft,
          semanticLabel: loc.previousMonthTooltip,
          variant: PlButtonVariant.ghost,
          size: PlButtonSize.sm,
          onPressed: canPrev ? () => _showMonth(DateTime(_month.year, _month.month - 1)) : null,
        ),
        Expanded(
          child: Center(
            child: Semantics(
              header: true,
              liveRegion: true,
              child: Text(loc.formatMonthYear(_month), style: PlTypeStyles.label.copyWith(color: c.ink)),
            ),
          ),
        ),
        PlButton.icon(
          icon: rtl ? PlIcons.chevronLeft : PlIcons.chevronRight,
          semanticLabel: loc.nextMonthTooltip,
          variant: PlButtonVariant.ghost,
          size: PlButtonSize.sm,
          onPressed: canNext ? () => _showMonth(DateTime(_month.year, _month.month + 1)) : null,
        ),
      ],
    );

    final weekdays = ExcludeSemantics(
      child: SizedBox(
        height: PlSize.controlHeightSm - 8,
        child: Row(
          children: [
            for (var col = 0; col < 7; col++)
              Expanded(
                child: Center(
                  child: Text(
                    loc.narrowWeekdays[(widget.weekStartsOn + col) % 7],
                    style: PlTypeStyles.caption.copyWith(color: c.inkMuted, fontWeight: FontWeight.w500),
                  ),
                ),
              ),
          ],
        ),
      ),
    );

    final grid = Focus(
      canRequestFocus: false,
      skipTraversal: true,
      onKeyEvent: (node, event) => _onKey(node, event, direction),
      child: Column(
        children: [
          for (var row = 0; row < rows; row++)
            SizedBox(
              height: PlCalendar.rowHeight,
              child: Row(
                children: [
                  for (var col = 0; col < 7; col++)
                    Expanded(child: _dayCell(context, c, loc, gridStart, row * 7 + col, col, tabStop)),
                ],
              ),
            ),
        ],
      ),
    );

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [header, weekdays, grid],
    );
  }

  Widget _dayCell(
    BuildContext context,
    PlColors c,
    MaterialLocalizations loc,
    DateTime gridStart,
    int index,
    int col,
    DateTime? tabStop,
  ) {
    final date = _at(gridStart, index);
    final node = _nodes[index];
    node.skipTraversal = !_same(date, tabStop);
    final enabled = _enabled(date);
    final isToday = _same(date, _today);
    final outside = date.month != _month.month;

    final r = widget.selectedRange;
    final isStart = widget.isRange ? _same(r?.start, date) : false;
    final isEnd = widget.isRange ? _same(r?.end, date) : false;
    final isMiddle =
        widget.isRange && r?.end != null && date.isAfter(r!.start) && date.isBefore(r.end!);
    final single = !widget.isRange && _same(widget.selected, date);
    final filled = single || isStart || isEnd;
    // A start with no end yet looks like a single selected day.
    final inRange = (isStart && r?.end != null) || isEnd || isMiddle;
    final selected = filled || isMiddle;

    final label = loc.formatFullDate(date) + (isToday ? ', ${loc.currentDateLabel}' : '');

    return Semantics(
      container: true,
      button: true,
      selected: selected,
      enabled: enabled,
      label: label,
      onTap: enabled ? () => _pick(date) : null,
      child: ExcludeSemantics(
        child: PlPressable(
          focusNode: node,
          onPressed: enabled ? () => _pick(date) : null,
          builder: (context, state) {
            final Color fill;
            if (filled) {
              fill = c.primary;
            } else if (isMiddle) {
              fill = c.surfaceSelected;
            } else if (state.active) {
              fill = c.surfaceHover;
            } else {
              fill = const Color(0x00000000);
            }
            final Color ink;
            if (filled) {
              ink = c.onPrimary;
            } else if (isMiddle) {
              ink = c.inkHeading;
            } else {
              ink = outside ? c.inkMuted : c.ink;
            }
            const radius = Radius.circular(PlRadius.md);
            final BorderRadiusDirectional borderRadius;
            if (inRange) {
              // The band is continuous: square where it joins, rounded at its ends and at the row edges.
              borderRadius = BorderRadiusDirectional.horizontal(
                start: (isStart || col == 0) ? radius : Radius.zero,
                end: (isEnd || col == 6) ? radius : Radius.zero,
              );
            } else {
              borderRadius = const BorderRadiusDirectional.all(radius);
            }
            final style = PlTypeStyles.bodySm.copyWith(
              color: ink,
              fontWeight: isToday ? FontWeight.w600 : FontWeight.w400,
              fontFeatures: const [FontFeature.tabularFigures()],
            );
            return SizedBox(
              height: PlCalendar.rowHeight,
              child: Center(
                child: PlFocusRing(
                  visible: state.focusVisible,
                  radius: PlRadius.md,
                  child: Opacity(
                    opacity: enabled ? 1 : PlOpacity.disabled,
                    child: Container(
                      height: PlCalendar.dayBox,
                      width: inRange ? double.infinity : PlCalendar.dayBox,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: fill,
                        borderRadius: borderRadius,
                        border: isToday && !filled ? Border.all(color: c.primary, width: PlStroke.borderWidth) : null,
                      ),
                      child: Text('${date.day}', style: style),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
