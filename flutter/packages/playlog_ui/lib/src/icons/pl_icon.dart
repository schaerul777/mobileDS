import 'package:flutter/widgets.dart';

import '../tokens/pl_tokens.g.dart';
import 'pl_icon_data.dart';

/// Draws a Playlog glyph. The only icon source for Playlog components (no Material Icons).
///
/// Size defaults to the ambient [IconTheme] size, else [PlSize.iconSize] (20).
/// Color defaults to the ambient [IconTheme] color.
/// Without [semanticLabel] the icon is decorative and hidden from screen readers.
class PlIcon extends StatelessWidget {
  const PlIcon(this.icon, {super.key, this.size, this.color, this.semanticLabel});

  final PlIconData icon;
  final double? size;
  final Color? color;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final iconTheme = IconTheme.of(context);
    final resolvedSize = size ?? iconTheme.size ?? PlSize.iconSize;
    var resolvedColor = color ?? iconTheme.color ?? const Color(0xFF000000);
    final opacity = iconTheme.opacity;
    if (opacity != null && opacity != 1.0) {
      resolvedColor = resolvedColor.withValues(alpha: resolvedColor.a * opacity);
    }

    final glyph = SizedBox.square(
      dimension: resolvedSize,
      child: CustomPaint(painter: _PlIconPainter(icon, resolvedColor)),
    );

    if (semanticLabel == null) return ExcludeSemantics(child: glyph);
    return Semantics(
      label: semanticLabel,
      image: true,
      child: ExcludeSemantics(child: glyph),
    );
  }
}

class _PlIconPainter extends CustomPainter {
  _PlIconPainter(this.icon, this.color);

  final PlIconData icon;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.shortestSide / PlIconData.gridSize;
    canvas
      ..save()
      ..scale(scale);
    final paint = Paint()
      ..color = color
      ..isAntiAlias = true;
    if (icon.stroke) {
      paint
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
    }
    for (final path in icon.toPaths()) {
      canvas.drawPath(path, paint);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_PlIconPainter old) => old.icon != icon || old.color != color;
}
