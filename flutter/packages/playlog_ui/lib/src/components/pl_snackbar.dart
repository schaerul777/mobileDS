import 'package:material_ui/material_ui.dart';

import '../foundation/pl_overlay_parts.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_button.dart';
import 'pl_spinner.dart';

/// Snackbar status, shown as an icon in the matching *-text color plus the words of the title
/// (playlogDS COMPONENT-SPECS "Toast"). [error] uses the danger colors. [loading] shows a spinner and
/// stays until closed (see [showPlSnackbar]).
enum PlSnackbarStatus { none, success, info, warning, error, loading }

/// How long a snackbar stays, as the web toast.
const Duration plSnackbarDuration = Duration(seconds: 6);

/// Width from which the snackbar stops spanning the screen and keeps the web toast width (tablets).
const double plSnackbarFixedWidthFrom = 600;

/// The Playlog snackbar panel (the web Toast on a phone): popover fill, overlay shadow, radius 4,
/// padding 12 16, gap 12; title 14/20 bold, description 14/20 muted; optional `sm` action button and
/// close button. Show it with [showPlSnackbar].
class PlSnackbar extends StatelessWidget {
  const PlSnackbar({
    super.key,
    required this.title,
    this.description,
    this.status = PlSnackbarStatus.none,
    this.actionLabel,
    this.onAction,
    this.onClose,
  });

  final String title;
  final String? description;
  final PlSnackbarStatus status;
  final String? actionLabel;
  final VoidCallback? onAction;

  /// Shows a close button when set.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final (icon, ink) = switch (status) {
      PlSnackbarStatus.none || PlSnackbarStatus.loading => (null, c.ink),
      PlSnackbarStatus.success => (PlIcons.check, c.successText),
      PlSnackbarStatus.info => (PlIcons.info, c.infoText),
      PlSnackbarStatus.warning => (PlIcons.warning, c.warningText),
      PlSnackbarStatus.error => (PlIcons.alertCircle, c.dangerText),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space4, vertical: PlSpacing.space3),
      decoration: plOverlayDecoration(c, BorderRadius.circular(PlRadius.md)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (icon != null) ...[PlIcon(icon, color: ink), const SizedBox(width: PlSpacing.space3)],
          if (status == PlSnackbarStatus.loading) ...[
            PlSpinner(color: c.ink, semanticLabel: null),
            const SizedBox(width: PlSpacing.space3),
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: PlTypeStyles.bodySmBold.copyWith(color: c.ink)),
                if (description != null) Text(description!, style: PlTypeStyles.bodySm.copyWith(color: c.inkMuted)),
              ],
            ),
          ),
          if (actionLabel != null && onAction != null) ...[
            const SizedBox(width: PlSpacing.space3),
            PlButton(label: actionLabel!, size: PlButtonSize.sm, onPressed: onAction),
          ],
          if (onClose != null) ...[const SizedBox(width: PlSpacing.space1), PlOverlayCloseButton(onPressed: onClose)],
        ],
      ),
    );
  }
}

/// Shows a Playlog snackbar at the bottom of the screen for [duration] (6 s). A [PlSnackbarStatus.loading]
/// snackbar stays until you close it: keep the returned controller, call `close()` when the work is
/// done and show the result (success or error) in a new snackbar. On phones it spans
/// the width with 16 dp gutters; from 600 dp wide it keeps the 360 dp toast width. Uses the app's
/// [ScaffoldMessenger]: snackbars queue, can be swiped away, and are announced to screen readers.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showPlSnackbar(
  BuildContext context, {
  required String title,
  String? description,
  PlSnackbarStatus status = PlSnackbarStatus.none,
  String? actionLabel,
  VoidCallback? onAction,
  bool showCloseButton = false,
  Duration duration = plSnackbarDuration,
}) {
  final messenger = ScaffoldMessenger.of(context);
  final wide = MediaQuery.sizeOf(context).width >= plSnackbarFixedWidthFrom;
  return messenger.showSnackBar(
    SnackBar(
      content: PlSnackbar(
        title: title,
        description: description,
        status: status,
        actionLabel: actionLabel,
        onAction: onAction == null
            ? null
            : () {
                messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.action);
                onAction();
              },
        onClose: showCloseButton ? () => messenger.hideCurrentSnackBar(reason: SnackBarClosedReason.dismiss) : null,
      ),
      duration: duration,
      persist: status == PlSnackbarStatus.loading,
      behavior: SnackBarBehavior.floating,
      backgroundColor: const Color(0x00000000),
      elevation: 0,
      padding: EdgeInsets.zero,
      // Our panel draws its own shape and shadow; do not clip the shadow.
      clipBehavior: Clip.none,
      shape: const RoundedRectangleBorder(),
      width: wide ? 360 : null,
      margin: wide ? null : const EdgeInsets.fromLTRB(PlSpacing.space4, 0, PlSpacing.space4, PlSpacing.space4),
    ),
  );
}
