import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// Pulses every [PlSkeleton] below it in step (Tailwind `animate-pulse`: 2 s, 100% to 50% and back).
/// Wrap a whole loading screen in one, and it also names the region for screen readers.
///
/// Without a group a [PlSkeleton] pulses on its own clock.
class PlSkeletonGroup extends StatefulWidget {
  const PlSkeletonGroup({super.key, required this.child, this.semanticLabel = 'Loading'});

  final Widget child;

  /// Announced once for the whole region (the skeletons themselves are decorative). Null leaves the
  /// region silent, for example when a spinner or text already says it is loading.
  final String? semanticLabel;

  @override
  State<PlSkeletonGroup> createState() => _PlSkeletonGroupState();
}

class _PlSkeletonGroupState extends State<PlSkeletonGroup> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: _pulse);

  static const Duration _pulse = Duration(seconds: 2);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // "Remove animations": the skeletons stay still at full strength.
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scope = _PlSkeletonClock(animation: _controller, child: widget.child);
    final label = widget.semanticLabel;
    if (label == null) return ExcludeSemantics(child: scope);
    return Semantics(
      role: SemanticsRole.status,
      label: label,
      child: ExcludeSemantics(child: scope),
    );
  }
}

class _PlSkeletonClock extends InheritedNotifier<Animation<double>> {
  const _PlSkeletonClock({required Animation<double> animation, required super.child}) : super(notifier: animation);

  static Animation<double>? maybeOf(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<_PlSkeletonClock>()?.notifier;
}

/// A loading placeholder (playlogDS COMPONENT-SPECS "Skeleton"): a surface-sunken block, radius 4,
/// pulsing between full and half strength. Still when the system asks to remove animations.
///
/// Decorative: put the loading region in a [PlSkeletonGroup] (one announcement, one shared pulse).
class PlSkeleton extends StatelessWidget {
  const PlSkeleton({super.key, this.width, this.height = 16, this.radius = PlRadius.md}) : circle = false;

  /// A round placeholder, for avatars.
  const PlSkeleton.circle({super.key, required double size}) : width = size, height = size, radius = 0, circle = true;

  /// Null fills the available width.
  final double? width;
  final double height;
  final double radius;
  final bool circle;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final block = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: c.surfaceSunken,
        shape: circle ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circle ? null : BorderRadius.circular(radius),
      ),
    );
    final clock = _PlSkeletonClock.maybeOf(context);
    final Widget body = clock == null ? _OwnPulse(child: block) : _Pulse(animation: clock, child: block);
    return ExcludeSemantics(child: body);
  }
}

/// pulse keyframes: opacity 1 at 0% and 100%, 0.5 at 50%, each half eased with cubic-bezier(.4, 0, .6, 1).
class _Pulse extends AnimatedWidget {
  const _Pulse({required Animation<double> animation, required this.child}) : super(listenable: animation);

  final Widget child;

  static const Cubic _ease = Cubic(0.4, 0, 0.6, 1);

  @override
  Widget build(BuildContext context) {
    final t = (listenable as Animation<double>).value;
    final half = t < 0.5 ? t * 2 : (1 - t) * 2;
    return Opacity(opacity: 1 - 0.5 * _ease.transform(half), child: child);
  }
}

/// A skeleton outside any group runs its own pulse.
class _OwnPulse extends StatelessWidget {
  const _OwnPulse({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => PlSkeletonGroup(semanticLabel: null, child: _GroupChild(child: child));
}

class _GroupChild extends StatelessWidget {
  const _GroupChild({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final clock = _PlSkeletonClock.maybeOf(context)!;
    return _Pulse(animation: clock, child: child);
  }
}
