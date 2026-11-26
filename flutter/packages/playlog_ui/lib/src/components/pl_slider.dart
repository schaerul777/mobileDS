import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../tokens/pl_tokens.g.dart';

/// The Playlog slider (playlogDS COMPONENT-SPECS "Slider"): a square 8 dp track in surface-sunken with a
/// primary range (Dark Blue; Green in dark mode), and a 20 dp square-cut thumb (radius 4, card fill, 2 dp
/// primary edge; surface-hover while hovered). The thumb stays inside the track. The range eases at
/// duration-fast, but follows the thumb exactly while dragging.
///
/// Mobile: the thumb's touch target is 48 dp (web 40), a tap on the track moves the nearest thumb there,
/// and an optional row above shows the label (14/20 semibold) and the value (12/16 medium, tabular).
/// Keyboard: arrows move one step, Page Up and Page Down a large step, Home and End jump to the ends.
/// Screen readers get a slider per thumb with increase and decrease actions.
///
/// ```dart
/// PlSlider(label: 'Budget', value: budget, min: 0, max: 1000, step: 10, onChanged: (v) => setState(() => budget = v))
/// ```
class PlSlider extends StatelessWidget {
  const PlSlider({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.step,
    this.largeStep,
    this.label,
    this.showValue = false,
    this.valueFormatter,
    this.semanticLabel,
  }) : assert(max > min, 'max must be greater than min.');

  final double value;

  /// Null disables the slider (40% opacity).
  final ValueChanged<double>? onChanged;
  final double min;
  final double max;

  /// Snaps values to multiples of this from [min]. Defaults to 1/100 of the range.
  final double? step;

  /// Page Up / Page Down size. Defaults to ten steps.
  final double? largeStep;

  /// Name above the track; also the accessible name.
  final String? label;

  /// Shows the value on the right above the track. The row above also appears when there is a [label].
  final bool showValue;

  /// Text for a value in the row above and for screen readers. Defaults to the number with trailing zeros removed.
  final String Function(double value)? valueFormatter;

  /// Accessible name when there is no visible [label].
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return _PlSliderCore(
      values: [value],
      onChanged: onChanged == null ? null : (v) => onChanged!(v[0]),
      min: min,
      max: max,
      step: step,
      largeStep: largeStep,
      label: label,
      showValue: showValue,
      valueFormatter: valueFormatter,
      thumbLabels: [label ?? semanticLabel ?? 'Slider'],
      range: false,
    );
  }
}

/// A slider with two thumbs for a range (for example a price filter). The thumbs cannot cross. Each
/// thumb is named for screen readers ([thumbLabels], default "Minimum" and "Maximum").
class PlRangeSlider extends StatelessWidget {
  const PlRangeSlider({
    super.key,
    required this.values,
    required this.onChanged,
    this.min = 0,
    this.max = 1,
    this.step,
    this.largeStep,
    this.label,
    this.showValue = false,
    this.valueFormatter,
    this.thumbLabels = const ['Minimum', 'Maximum'],
  }) : assert(max > min, 'max must be greater than min.');

  final RangeValues values;

  /// Null disables the slider.
  final ValueChanged<RangeValues>? onChanged;
  final double min;
  final double max;
  final double? step;
  final double? largeStep;
  final String? label;
  final bool showValue;
  final String Function(double value)? valueFormatter;

  /// Accessible names of the lower and upper thumb.
  final List<String> thumbLabels;

  @override
  Widget build(BuildContext context) {
    return _PlSliderCore(
      values: [values.start, values.end],
      onChanged: onChanged == null ? null : (v) => onChanged!(RangeValues(v[0], v[1])),
      min: min,
      max: max,
      step: step,
      largeStep: largeStep,
      label: label,
      showValue: showValue,
      valueFormatter: valueFormatter,
      thumbLabels: thumbLabels,
      range: true,
    );
  }
}

class _PlSliderCore extends StatefulWidget {
  const _PlSliderCore({
    required this.values,
    required this.onChanged,
    required this.min,
    required this.max,
    required this.step,
    required this.largeStep,
    required this.label,
    required this.showValue,
    required this.valueFormatter,
    required this.thumbLabels,
    required this.range,
  });

  final List<double> values;
  final ValueChanged<List<double>>? onChanged;
  final double min;
  final double max;
  final double? step;
  final double? largeStep;
  final String? label;
  final bool showValue;
  final String Function(double)? valueFormatter;
  final List<String> thumbLabels;
  final bool range;

  @override
  State<_PlSliderCore> createState() => _PlSliderCoreState();
}

class _PlSliderCoreState extends State<_PlSliderCore> {
  static const double thumbSize = 20;
  static const double hitSize = 48;
  static const double trackHeight = 8;

  /// The thumb being dragged (set once the drag starts).
  int? _dragging;

  /// The thumb a pointer went down on, and how far from that thumb's centre it landed (so grabbing a thumb
  /// off-centre does not make it jump).
  int _grab = 0;
  double _grabOffset = 0;
  late final List<FocusNode> _nodes = [for (var i = 0; i < 2; i++) FocusNode(debugLabel: 'PlSlider thumb $i')];
  final List<bool> _focusVisible = [false, false];
  final List<bool> _hovered = [false, false];

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  double get _step => widget.step ?? (widget.max - widget.min) / 100;
  double get _largeStep => widget.largeStep ?? _step * 10;
  bool get _enabled => widget.onChanged != null;

  String _format(double v) {
    final f = widget.valueFormatter;
    if (f != null) return f(v);
    final text = v.toStringAsFixed(2);
    return text.replaceFirst(RegExp(r'\.?0+$'), '');
  }

  double _snap(double v) {
    final steps = ((v - widget.min) / _step).round();
    return (widget.min + steps * _step).clamp(widget.min, widget.max);
  }

  double _fraction(double v) => ((v - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);

  /// Thumb centre x for a value: the thumb stays inside the track, so centres run from 10 to width - 10.
  double _x(double v, double width) => thumbSize / 2 + _fraction(v) * (width - thumbSize);

  double _valueAt(double dx, double width) {
    final f = ((dx - thumbSize / 2) / (width - thumbSize)).clamp(0.0, 1.0);
    return _snap(widget.min + f * (widget.max - widget.min));
  }

  /// Sets thumb [i] to [v], keeping the thumbs in order (they cannot cross).
  void _set(int i, double v) {
    final values = List<double>.of(widget.values);
    var next = v.clamp(widget.min, widget.max);
    if (widget.range) {
      next = i == 0 ? math.min(next, values[1]) : math.max(next, values[0]);
    }
    if (next == values[i]) return;
    values[i] = next;
    widget.onChanged?.call(values);
  }

  int _nearest(double dx, double width) {
    if (!widget.range) return 0;
    final a = _x(widget.values[0], width);
    final b = _x(widget.values[1], width);
    final da = (dx - a).abs();
    final db = (dx - b).abs();
    if (da == db) return dx < a ? 0 : 1; // thumbs on top of each other: pick by direction
    return da < db ? 0 : 1;
  }

  /// Pointer down: remember which thumb it is for. Done on the raw pointer, not on tap or drag callbacks, which
  /// are delayed or start later at the position where the drag was recognised.
  void _down(double dx, double width) {
    if (!_enabled) return;
    _grab = _nearest(dx, width);
    final centre = _x(widget.values[_grab], width);
    _grabOffset = (dx - centre).abs() <= hitSize / 2 ? dx - centre : 0;
  }

  void _dragTo(double dx, double width) {
    if (!_enabled) return;
    _dragging = _grab;
    _set(_grab, _valueAt(dx - _grabOffset, width));
    setState(() {});
  }

  /// A tap that lands on the track (not on a thumb) moves the nearest thumb there.
  void _tapTrack(double dx, double width) {
    if (!_enabled) return;
    if ((dx - _x(widget.values[_grab], width)).abs() <= thumbSize / 2) return;
    _set(_grab, _valueAt(dx, width));
  }

  KeyEventResult _onKey(int i, KeyEvent event, TextDirection direction) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    final rtl = direction == TextDirection.rtl;
    final current = widget.values[i];
    double? next;
    if (key == LogicalKeyboardKey.arrowRight) {
      next = current + (rtl ? -_step : _step);
    } else if (key == LogicalKeyboardKey.arrowUp) {
      next = current + _step;
    } else if (key == LogicalKeyboardKey.arrowLeft) {
      next = current + (rtl ? _step : -_step);
    } else if (key == LogicalKeyboardKey.arrowDown) {
      next = current - _step;
    } else if (key == LogicalKeyboardKey.pageUp) {
      next = current + _largeStep;
    } else if (key == LogicalKeyboardKey.pageDown) {
      next = current - _largeStep;
    } else if (key == LogicalKeyboardKey.home) {
      next = widget.min;
    } else if (key == LogicalKeyboardKey.end) {
      next = widget.max;
    }
    if (next == null) return KeyEventResult.ignored;
    _set(i, _snap(next));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final direction = Directionality.of(context);
    final animate = !MediaQuery.disableAnimationsOf(context);
    final values = widget.values;
    final text = widget.range ? '${_format(values[0])} – ${_format(values[1])}' : _format(values[0]);

    final track = LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final duration = _dragging != null || !animate ? Duration.zero : PlMotion.fast;
        final fillStart = widget.range ? _x(values[0], width) : 0.0;
        final fillEnd = _x(values[widget.range ? 1 : 0], width);

        final thumbs = <Widget>[
          for (var i = 0; i < values.length; i++)
            AnimatedPositioned(
              duration: duration,
              curve: Curves.easeOut,
              left: _x(values[i], width) - hitSize / 2,
              top: 0,
              width: hitSize,
              height: hitSize,
              child: _buildThumb(i, c, direction),
            ),
        ];

        return Listener(
          onPointerDown: (e) => _down(e.localPosition.dx, width),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapUp: _enabled ? (d) => _tapTrack(d.localPosition.dx, width) : null,
            onHorizontalDragStart: _enabled ? (d) => _dragTo(d.localPosition.dx, width) : null,
            onHorizontalDragUpdate: _enabled ? (d) => _dragTo(d.localPosition.dx, width) : null,
            onHorizontalDragEnd: (_) => setState(() => _dragging = null),
            onHorizontalDragCancel: () => setState(() => _dragging = null),
            child: SizedBox(
              height: hitSize,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: 0,
                    right: 0,
                    top: (hitSize - trackHeight) / 2,
                    height: trackHeight,
                    child: ColoredBox(color: c.surfaceSunken),
                  ),
                  AnimatedPositioned(
                    duration: duration,
                    curve: Curves.easeOut,
                    left: fillStart,
                    width: math.max(0, fillEnd - fillStart),
                    top: (hitSize - trackHeight) / 2,
                    height: trackHeight,
                    child: ColoredBox(color: c.primary),
                  ),
                  ...thumbs,
                ],
              ),
            ),
          ),
        );
      },
    );

    final showRow = widget.label != null || widget.showValue;
    final column = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showRow)
          Padding(
            padding: const EdgeInsets.only(bottom: PlSpacing.space1),
            child: ExcludeSemantics(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (widget.label != null)
                    Expanded(
                      child: Text(widget.label!, style: PlTypeStyles.label.copyWith(color: c.ink)),
                    )
                  else
                    const Spacer(),
                  if (widget.showValue) ...[
                    const SizedBox(width: PlSpacing.space3),
                    Text(
                      text,
                      textAlign: TextAlign.end,
                      style: PlTypeStyles.caption.copyWith(
                        color: c.inkMuted,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        track,
      ],
    );

    return Opacity(opacity: _enabled ? 1 : PlOpacity.disabled, child: column);
  }

  Widget _buildThumb(int i, PlColors c, TextDirection direction) {
    final value = widget.values[i];
    final canIncrease = value < widget.max;
    final canDecrease = value > widget.min;
    final active = _hovered[i] || _dragging == i;

    final visual = PlFocusRing(
      visible: _focusVisible[i],
      radius: PlRadius.md,
      child: Container(
        width: thumbSize,
        height: thumbSize,
        decoration: BoxDecoration(
          color: active && _enabled ? c.surfaceHover : c.surface,
          borderRadius: BorderRadius.circular(PlRadius.md),
          border: Border.all(color: c.primary, width: 2),
        ),
      ),
    );

    return Semantics(
      container: true,
      slider: true,
      enabled: _enabled,
      label: widget.thumbLabels.length > i ? widget.thumbLabels[i] : null,
      value: _format(value),
      increasedValue: canIncrease ? _format(_snap(value + _step)) : null,
      decreasedValue: canDecrease ? _format(_snap(value - _step)) : null,
      onIncrease: _enabled && canIncrease ? () => _set(i, _snap(value + _step)) : null,
      onDecrease: _enabled && canDecrease ? () => _set(i, _snap(value - _step)) : null,
      child: ExcludeSemantics(
        // Not a tab stop itself: it only receives the key events of the thumb's own focus node below.
        child: Focus(
          canRequestFocus: false,
          skipTraversal: true,
          onKeyEvent: (node, event) => _onKey(i, event, direction),
          child: FocusableActionDetector(
            enabled: _enabled,
            focusNode: _nodes[i],
            mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
            onShowFocusHighlight: (v) => setState(() => _focusVisible[i] = v),
            onShowHoverHighlight: (v) => setState(() => _hovered[i] = v),
            child: Center(child: visual),
          ),
        ),
      ),
    );
  }
}
