import 'dart:ui' show Path, PathFillType;

import 'package:flutter/foundation.dart';

/// One Playlog glyph on a 24x24 grid, generated from playlogDS (see `pl_icons.g.dart`).
///
/// [paths] holds flat command lists: `0 x y` move, `1 x y` line, `2 x1 y1 x2 y2 x y` cubic, `3` close.
/// Filled glyphs paint each path with the even-odd rule; stroke glyphs draw a 2px round stroke.
@immutable
final class PlIconData {
  const PlIconData(this.name, {required this.stroke, required this.paths});

  /// The glyph name, the same as the web `Icon name` prop (for example `chevron-down`).
  final String name;

  /// True for 2px round stroke glyphs, false for filled outlines.
  final bool stroke;

  final List<List<double>> paths;

  /// The grid every glyph is drawn on.
  static const double gridSize = 24;

  /// Builds the [Path]s on the 24x24 grid.
  List<Path> toPaths() => [for (final commands in paths) _build(commands)];

  Path _build(List<double> c) {
    final path = Path()..fillType = stroke ? PathFillType.nonZero : PathFillType.evenOdd;
    var i = 0;
    while (i < c.length) {
      switch (c[i].toInt()) {
        case 0:
          path.moveTo(c[i + 1], c[i + 2]);
          i += 3;
        case 1:
          path.lineTo(c[i + 1], c[i + 2]);
          i += 3;
        case 2:
          path.cubicTo(c[i + 1], c[i + 2], c[i + 3], c[i + 4], c[i + 5], c[i + 6]);
          i += 7;
        case 3:
          path.close();
          i += 1;
        default:
          throw StateError('PlIconData "$name": unknown command ${c[i]} at $i');
      }
    }
    return path;
  }

  @override
  String toString() => 'PlIconData($name)';
}
