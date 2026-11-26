import 'package:flutter/semantics.dart' show SemanticsRole;
import 'package:material_ui/material_ui.dart';

import '../foundation/pl_overlay_parts.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_button.dart';

/// The Playlog dialog panel (playlogDS COMPONENT-SPECS "Dialog"): centred, full width minus 16 dp
/// on each side up to [maxWidth], radius 8, padding 24, 16 between header, body and footer, popover
/// fill with the overlay shadow. Show it with [showPlDialog].
class PlDialog extends StatelessWidget {
  const PlDialog({
    super.key,
    this.title,
    this.description,
    this.child,
    this.actions = const [],
    this.showCloseButton = true,
    this.maxWidth = 512,
    this.equalColumnActions = false,
    this.media,
    this.isAlert = false,
  });

  final String? title;
  final String? description;

  /// Body; scrolls when the dialog is taller than the screen.
  final Widget? child;

  /// Footer buttons, main action last. Stacked full width on phones (main action on top).
  final List<Widget> actions;
  final bool showCloseButton;

  /// 512 for dialogs; alert dialogs use 448.
  final double maxWidth;

  /// Footer buttons share the row in equal columns (alert dialogs on phones).
  final bool equalColumnActions;

  /// Optional media tile above the title (alert dialogs).
  final Widget? media;

  /// Announces the panel as an alert dialog rather than a dialog.
  final bool isAlert;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final hasHeader = title != null || description != null;
    final sections = <Widget>[
      ?media,
      if (hasHeader) PlOverlayHeader(title: title, description: description, reserveCloseButton: showCloseButton),
      if (child != null)
        Flexible(
          child: SingleChildScrollView(
            child: DefaultTextStyle.merge(
              style: PlTypeStyles.bodySm.copyWith(color: c.ink),
              child: child!,
            ),
          ),
        ),
      if (actions.isNotEmpty) PlOverlayActions(actions: actions, equalColumns: equalColumnActions),
    ];

    return Semantics(
      role: isAlert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      label: title,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: maxWidth),
        child: Container(
          decoration: plOverlayDecoration(c, BorderRadius.circular(PlRadius.lg)),
          child: Material(
            type: MaterialType.transparency,
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.all(PlSpacing.space5),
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
                if (showCloseButton)
                  // 16 from the top and right edges of the 40 dp button (it keeps a 48 dp tap target).
                  const Positioned(
                    top: PlSpacing.space4 - (PlSize.minTouchTarget - PlSize.controlHeightSm) / 2,
                    right: PlSpacing.space4 - (PlSize.minTouchTarget - PlSize.controlHeightSm) / 2,
                    child: PlOverlayCloseButton(),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Shows [builder]'s dialog over the page: scrim (no blur), fade at duration-fast, no zoom.
/// Like Material dialogs it opens on the root navigator; pass `useRootNavigator: false` when the
/// Playlog theme only wraps a nested navigator (for example one navigator per tab).
/// The back button, Escape and (when [barrierDismissible]) a tap on the scrim close it. Focus stays
/// inside while it is open and returns when it closes.
Future<T?> showPlDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
  bool useRootNavigator = true,
}) {
  final c = PlColors.of(context);
  return showGeneralDialog<T>(
    context: context,
    useRootNavigator: useRootNavigator,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: c.scrim,
    transitionDuration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
    transitionBuilder: (context, animation, _, child) => FadeTransition(
      opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
      child: child,
    ),
    pageBuilder: (dialogContext, _, _) => SafeArea(
      child: AnimatedPadding(
        // Move up out of the way of the keyboard.
        padding: MediaQuery.viewInsetsOf(dialogContext) + const EdgeInsets.all(PlSpacing.space4),
        duration: PlMotion.fast,
        curve: Curves.easeOut,
        child: Center(child: builder(dialogContext)),
      ),
    ),
  );
}

/// An alert dialog (playlogDS COMPONENT-SPECS "Alert Dialog"): asks to confirm an action.
/// Max width 448, no close button, a tap on the scrim does not close it; the back button and Escape
/// cancel. Cancel is an outline button; the action is primary, or destructive when [destructive].
/// On phones the two buttons share the row in equal columns.
///
/// Returns true when the action was chosen, false or null otherwise.
Future<bool?> showPlAlertDialog({
  required BuildContext context,
  required String title,
  String? description,
  required String actionLabel,
  String? cancelLabel,
  bool destructive = false,
  PlIconData? icon,
  bool useRootNavigator = true,
}) {
  return showPlDialog<bool>(
    context: context,
    barrierDismissible: false,
    useRootNavigator: useRootNavigator,
    builder: (context) {
      final c = PlColors.of(context);
      final narrow = MediaQuery.sizeOf(context).width < plStackActionsBelow;
      // The scrim does not close an alert dialog, so Flutter does not map Escape to close it either.
      // The spec says Escape cancels: handle the dismiss intent here (focus starts on the action).
      return Actions(
        actions: <Type, Action<Intent>>{
          DismissIntent: CallbackAction<DismissIntent>(onInvoke: (_) => Navigator.of(context).maybePop()),
        },
        child: PlDialog(
          isAlert: true,
          title: title,
          description: description,
          maxWidth: 448,
          showCloseButton: false,
          equalColumnActions: narrow,
          media: icon == null
              ? null
              : Align(
                  alignment: AlignmentDirectional.centerStart,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(color: c.surfaceHover, borderRadius: BorderRadius.circular(PlRadius.md)),
                    child: Center(child: PlIcon(icon, color: c.inkHeading)),
                  ),
                ),
          actions: [
            PlButton(
              label: cancelLabel ?? MaterialLocalizations.of(context).cancelButtonLabel,
              variant: PlButtonVariant.outline,
              onPressed: () => Navigator.of(context).pop(false),
            ),
            PlButton(
              label: actionLabel,
              variant: destructive ? PlButtonVariant.destructive : PlButtonVariant.primary,
              autofocus: true,
              onPressed: () => Navigator.of(context).pop(true),
            ),
          ],
        ),
      );
    },
  );
}
