import 'package:material_ui/material_ui.dart';

/// What a Playlog control is doing right now. Components pick their colors from this.
@immutable
class PlInteraction {
  const PlInteraction({this.pressed = false, this.hovered = false, this.focusVisible = false, this.enabled = true});

  /// Finger or mouse is down on the control.
  final bool pressed;

  /// Pointer is over the control (desktop, web, tablets with a mouse).
  final bool hovered;

  /// Focused from a keyboard or D-pad. Touch focus does not count (docs/MOBILE-SPECS.md).
  final bool focusVisible;

  final bool enabled;

  /// Pressed and hovered share the web hover fill on mobile.
  bool get active => enabled && (pressed || hovered);
}

/// The interaction core shared by Playlog controls: tap, keyboard activation (Enter / Space),
/// focus, hover and press state, the pointer cursor and the disabled state.
///
/// No ripple: Playlog controls give feedback by switching to the pressed fill, as the flat web
/// controls do on hover (docs/MOBILE-SPECS.md).
class PlPressable extends StatefulWidget {
  const PlPressable({
    super.key,
    required this.onPressed,
    required this.builder,
    this.focusNode,
    this.autofocus = false,
  });

  /// Null disables the control.
  final VoidCallback? onPressed;
  final Widget Function(BuildContext context, PlInteraction interaction) builder;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<PlPressable> createState() => _PlPressableState();
}

class _PlPressableState extends State<PlPressable> {
  bool _pressed = false;
  bool _hovered = false;
  bool _focusVisible = false;

  bool get _enabled => widget.onPressed != null;

  late final Map<Type, Action<Intent>> _actions = {
    ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _activate()),
    ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _activate()),
  };

  Object? _activate() {
    widget.onPressed?.call();
    return null;
  }

  void _setPressed(bool value) {
    if (_pressed != value) setState(() => _pressed = value);
  }

  @override
  void didUpdateWidget(PlPressable old) {
    super.didUpdateWidget(old);
    if (!_enabled) {
      _pressed = false;
      _hovered = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final interaction = PlInteraction(
      pressed: _pressed,
      hovered: _hovered,
      focusVisible: _focusVisible && _enabled,
      enabled: _enabled,
    );
    return FocusableActionDetector(
      enabled: _enabled,
      focusNode: widget.focusNode,
      autofocus: widget.autofocus,
      actions: _actions,
      mouseCursor: _enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowFocusHighlight: (v) => setState(() => _focusVisible = v),
      onShowHoverHighlight: (v) => setState(() => _hovered = v),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapUp: _enabled ? (_) => _setPressed(false) : null,
        onTapCancel: _enabled ? () => _setPressed(false) : null,
        onTap: _enabled ? widget.onPressed : null,
        child: widget.builder(context, interaction),
      ),
    );
  }
}
