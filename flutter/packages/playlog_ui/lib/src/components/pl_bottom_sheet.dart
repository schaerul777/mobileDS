import 'package:material_ui/material_ui.dart';

import '../foundation/pl_overlay_parts.dart';
import '../tokens/pl_tokens.g.dart';

/// The content of a Playlog bottom sheet (playlogDS COMPONENT-SPECS "Drawer"): handle, optional
/// close button, header (padding 24 24 0), a scrolling body (padding 0 24), and a footer (padding
/// 0 24 24) with full-width stacked buttons; 16 between header, body and footer.
///
/// Show it with [showPlBottomSheet], which adds the panel, scrim, swipe-to-close and motion.
class PlBottomSheet extends StatelessWidget {
  const PlBottomSheet({
    super.key,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.showHandle = true,
    this.showCloseButton = true,
    this.bodyPadding = const EdgeInsets.symmetric(horizontal: PlSpacing.space5),
  });

  final String? title;
  final String? description;

  /// Body; scrolls under the fixed header and footer when the sheet reaches its maximum height.
  final Widget? child;

  /// Footer buttons, main action last (stacked full width, main action on top).
  final List<Widget> actions;

  /// The 40x4 swipe handle (hidden from screen readers).
  final bool showHandle;
  final bool showCloseButton;

  /// Padding around [child]. Default 0 24; wide content such as a calendar uses less so its touch targets stay 48 dp.
  final EdgeInsetsGeometry bodyPadding;

  static const double handleWidth = 40;
  static const double handleHeight = 4;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final hasHeader = title != null || description != null;
    const side = PlSpacing.space5;
    final bottomInset = MediaQuery.viewPaddingOf(context).bottom;

    final sections = <Widget>[
      if (hasHeader)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: side),
          child: PlOverlayHeader(title: title, description: description, reserveCloseButton: showCloseButton),
        ),
      if (child != null)
        Flexible(
          child: SingleChildScrollView(
            padding: bodyPadding,
            child: DefaultTextStyle.merge(
              style: PlTypeStyles.bodySm.copyWith(color: c.ink),
              child: child!,
            ),
          ),
        ),
      if (actions.isNotEmpty)
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: side),
          child: PlOverlayActions(actions: actions, alwaysStack: true),
        ),
    ];

    return Material(
      type: MaterialType.transparency,
      child: Stack(
        children: [
          Padding(
            // 24 above the header; 24 (plus the home indicator area) below the footer.
            padding: EdgeInsets.only(top: side, bottom: side + bottomInset),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < sections.length; i++) ...[
                  if (i > 0) const SizedBox(height: PlSpacing.space4),
                  sections[i],
                ],
              ],
            ),
          ),
          if (showHandle)
            Positioned(
              top: PlSpacing.space2,
              left: 0,
              right: 0,
              child: ExcludeSemantics(
                child: Center(
                  child: Container(
                    width: handleWidth,
                    height: handleHeight,
                    decoration: BoxDecoration(color: c.borderStrong, borderRadius: BorderRadius.circular(PlRadius.sm)),
                  ),
                ),
              ),
            ),
          if (showCloseButton)
            const Positioned(
              top: PlSpacing.space4 - (PlSize.minTouchTarget - PlSize.controlHeightSm) / 2,
              right: PlSpacing.space4 - (PlSize.minTouchTarget - PlSize.controlHeightSm) / 2,
              child: PlOverlayCloseButton(),
            ),
        ],
      ),
    );
  }
}

/// Shows a bottom sheet: full width, radius 8 on the top corners, popover fill, scrim without blur,
/// at most the screen height minus 48. Slides in at duration-slow ease-out; swipe down, the back
/// button or a tap on the scrim closes it. Moves up with the keyboard.
Future<T?> showPlBottomSheet<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool isDismissible = true,
  bool enableDrag = true,
}) {
  final c = PlColors.of(context);
  final reduceMotion = MediaQuery.disableAnimationsOf(context);
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    isDismissible: isDismissible,
    enableDrag: enableDrag,
    showDragHandle: false,
    backgroundColor: c.surfaceRaised,
    barrierColor: c.scrim,
    elevation: 0,
    clipBehavior: Clip.antiAlias,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(PlRadius.lg))),
    sheetAnimationStyle: reduceMotion
        ? AnimationStyle.noAnimation
        : const AnimationStyle(duration: PlMotion.slow, reverseDuration: PlMotion.slow, curve: Curves.easeOut),
    builder: (sheetContext) {
      final media = MediaQuery.of(sheetContext);
      return Padding(
        padding: EdgeInsets.only(bottom: media.viewInsets.bottom),
        child: ConstrainedBox(
          // Maximum height: the screen minus 48 (below the status bar), the body scrolls.
          constraints: BoxConstraints(
            maxHeight: media.size.height - media.viewInsets.bottom - media.viewPadding.top - PlSpacing.space7,
          ),
          child: builder(sheetContext),
        ),
      );
    },
  );
}
