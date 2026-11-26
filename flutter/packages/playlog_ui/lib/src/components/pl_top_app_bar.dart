import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';
import 'pl_button.dart';

/// The Playlog top app bar (mobile only, no web spec; values in docs/MOBILE-SPECS.md are proposed).
///
/// 56 dp high below the status bar, page-ground fill with a 1 dp border underneath, title
/// 20/28 bold ink-heading (subheadline) left-aligned, a back button when the route can go back,
/// and ghost icon actions on the right. Use it as `Scaffold.appBar`.
class PlTopAppBar extends StatelessWidget implements PreferredSizeWidget {
  const PlTopAppBar({
    super.key,
    required this.title,
    this.leading,
    this.actions = const [],
    this.automaticallyImplyLeading = true,
    this.centerTitle = false,
  });

  final String title;

  /// Replaces the automatic back button.
  final Widget? leading;

  /// Usually `PlButton.icon(variant: PlButtonVariant.ghost, ...)`, at most three.
  final List<Widget> actions;

  /// Shows a back button when the current route can be popped and [leading] is null.
  final bool automaticallyImplyLeading;

  /// Left-aligned on both platforms by default (one Playlog look); set for a centred title.
  final bool centerTitle;

  static const double barHeight = 56;

  @override
  Size get preferredSize => const Size.fromHeight(barHeight + PlStroke.borderWidth);

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final canPop = ModalRoute.of(context)?.canPop ?? false;
    final lead =
        leading ??
        (automaticallyImplyLeading && canPop
            ? PlButton.icon(
                icon: PlIcons.chevronLeft,
                semanticLabel: MaterialLocalizations.of(context).backButtonTooltip,
                variant: PlButtonVariant.ghost,
                onPressed: () => Navigator.of(context).maybePop(),
              )
            : null);

    final titleText = Semantics(
      header: true,
      namesRoute: true,
      child: Text(
        title,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        textAlign: centerTitle ? TextAlign.center : TextAlign.start,
        style: PlTypeStyles.subheadline.copyWith(color: c.inkHeading),
      ),
    );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      // Status bar icons follow the theme: dark icons on the light ground, light on dark.
      value: dark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.bg,
          border: Border(
            bottom: BorderSide(color: c.border, width: PlStroke.borderWidth),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.only(bottom: PlStroke.borderWidth),
            child: SizedBox(
              height: barHeight,
              child: Padding(
                // 4 dp from the edges: 48 dp icon buttons then sit 16 dp from the screen edge visually.
                padding: const EdgeInsets.symmetric(horizontal: PlSpacing.space1),
                child: NavigationToolbar(
                  leading: lead,
                  middle: Padding(
                    padding: EdgeInsets.only(left: lead == null && !centerTitle ? PlSpacing.space3 : 0),
                    child: titleText,
                  ),
                  trailing: actions.isEmpty ? null : Row(mainAxisSize: MainAxisSize.min, children: actions),
                  centerMiddle: centerTitle,
                  middleSpacing: PlSpacing.space1,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
