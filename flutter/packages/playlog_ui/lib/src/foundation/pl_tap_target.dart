import 'dart:math' as math;

import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/pl_tokens.g.dart';

/// Gives a visually small control (a 40 dp button, a checkbox, a switch) a touch target of at
/// least [minSize] (48 dp by default). Taps in the extra space go to the control, as with
/// Material's padded tap target.
class PlTapTarget extends SingleChildRenderObjectWidget {
  const PlTapTarget({super.key, this.minSize = const Size.square(PlSize.minTouchTarget), required Widget super.child});

  final Size minSize;

  @override
  RenderObject createRenderObject(BuildContext context) => _RenderPlTapTarget(minSize);

  @override
  void updateRenderObject(BuildContext context, _RenderPlTapTarget renderObject) => renderObject.minSize = minSize;
}

class _RenderPlTapTarget extends RenderShiftedBox {
  _RenderPlTapTarget(this._minSize) : super(null);

  Size _minSize;
  set minSize(Size value) {
    if (_minSize == value) return;
    _minSize = value;
    markNeedsLayout();
  }

  Size _expand(Size childSize) =>
      Size(math.max(childSize.width, _minSize.width), math.max(childSize.height, _minSize.height));

  @override
  double computeMinIntrinsicWidth(double height) => math.max(child?.getMinIntrinsicWidth(height) ?? 0, _minSize.width);
  @override
  double computeMaxIntrinsicWidth(double height) => math.max(child?.getMaxIntrinsicWidth(height) ?? 0, _minSize.width);
  @override
  double computeMinIntrinsicHeight(double width) => math.max(child?.getMinIntrinsicHeight(width) ?? 0, _minSize.height);
  @override
  double computeMaxIntrinsicHeight(double width) => math.max(child?.getMaxIntrinsicHeight(width) ?? 0, _minSize.height);

  @override
  Size computeDryLayout(BoxConstraints constraints) {
    final childSize = child?.getDryLayout(constraints) ?? Size.zero;
    return constraints.constrain(_expand(childSize));
  }

  @override
  void performLayout() {
    final child = this.child;
    if (child == null) {
      size = constraints.constrain(_minSize);
      return;
    }
    // Constraints pass through unchanged (as Material's padded tap target): a button given a tight
    // width (Expanded, SizedBox) fills it in every size; only the extra hit area is added.
    child.layout(constraints, parentUsesSize: true);
    size = constraints.constrain(_expand(child.size));
    (child.parentData! as BoxParentData).offset = Alignment.center.alongOffset(size - child.size as Offset);
  }

  @override
  bool hitTest(BoxHitTestResult result, {required Offset position}) {
    if (super.hitTest(result, position: position)) return true;
    final child = this.child;
    if (child == null || !size.contains(position)) return false;
    // Redirect a tap in the padding to the centre of the control.
    final center = child.size.center(Offset.zero);
    return result.addWithRawTransform(
      transform: MatrixUtils.forceToPoint(center),
      position: center,
      hitTest: (result, position) => child.hitTest(result, position: center),
    );
  }
}
