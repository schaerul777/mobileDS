import 'package:material_ui/material_ui.dart';

import '../foundation/pl_focus_ring.dart';
import '../foundation/pl_pressable.dart';
import '../icons/pl_icon.dart';
import '../icons/pl_icon_data.dart';
import '../icons/pl_icons.g.dart';
import '../tokens/pl_tokens.g.dart';

/// List item looks, as the web `Item`. The web `default` (transparent) is [plain] here because
/// `default` is reserved in Dart.
enum PlListItemVariant { plain, outline, muted }

/// List item sizes: [md] padding 12 16 (web `default`), [sm] 8 12.
enum PlListItemSize { sm, md }

/// A list row (playlogDS COMPONENT-SPECS "Item"): optional leading icon (20 dp muted) or media
/// (40 dp square, radius 4), title 14/20 semibold, description 12/16 muted (two lines at most),
/// trailing widgets 8 apart. Radius 4, gap 12.
///
/// Static by default. With [onTap] it becomes a button: pressed fill surface-hover, focus ring,
/// at least 48 dp high; [selected] gives surface-selected with ink-heading text.
class PlListItem extends StatelessWidget {
  const PlListItem({
    super.key,
    required this.title,
    this.description,
    this.icon,
    this.media,
    this.leading,
    this.trailing = const [],
    this.showChevron = false,
    this.onTap,
    this.selected = false,
    this.enabled = true,
    this.variant = PlListItemVariant.plain,
    this.size = PlListItemSize.md,
  });

  final String title;
  final String? description;

  /// 20 dp leading icon in muted ink (ink-heading when selected).
  final PlIconData? icon;

  /// Leading media, for example an image or avatar; sized 40 dp square (32 for sm) with radius 4.
  final Widget? media;

  /// Any leading widget, shown as it is (not clipped or resized): use it for a [PlAvatar]. Wins over
  /// [media] and [icon].
  final Widget? leading;

  /// Trailing widgets (badges, switches, buttons), 8 dp apart.
  final List<Widget> trailing;

  /// Adds a chevron-right at the end, for rows that open another screen.
  final bool showChevron;
  final VoidCallback? onTap;
  final bool selected;
  final bool enabled;
  final PlListItemVariant variant;
  final PlListItemSize size;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final interactive = onTap != null;
    final active = enabled && interactive;
    final mediaSize = size == PlListItemSize.md ? 40.0 : 32.0;
    final padding = size == PlListItemSize.md
        ? const EdgeInsets.symmetric(horizontal: PlSpacing.space4, vertical: PlSpacing.space3)
        : const EdgeInsets.symmetric(horizontal: PlSpacing.space3, vertical: PlSpacing.space2);

    Widget row(PlInteraction state) {
      final titleInk = selected ? c.inkHeading : c.ink;
      final Color fill = switch ((selected, state.active, variant)) {
        (true, _, _) => c.surfaceSelected,
        (false, true, _) => c.surfaceHover,
        (false, false, PlListItemVariant.muted) => c.surfaceSunken,
        _ => const Color(0x00000000),
      };
      final ends = [...trailing, if (showChevron) PlIcon(PlIcons.chevronRight, color: c.inkMuted)];

      return PlFocusRing(
        visible: state.focusVisible,
        radius: PlRadius.md,
        child: AnimatedContainer(
          duration: MediaQuery.disableAnimationsOf(context) ? Duration.zero : PlMotion.fast,
          curve: Curves.easeOut,
          constraints: BoxConstraints(minHeight: interactive ? PlSize.minTouchTarget : 0),
          padding: padding,
          decoration: BoxDecoration(
            color: fill,
            borderRadius: BorderRadius.circular(PlRadius.md),
            border: Border.all(
              color: variant == PlListItemVariant.outline ? c.border : const Color(0x00000000),
              width: PlStroke.borderWidth,
            ),
          ),
          child: Row(
            children: [
              if (leading != null) ...[
                leading!,
                const SizedBox(width: PlSpacing.space3),
              ] else if (media != null) ...[
                ClipRRect(
                  borderRadius: BorderRadius.circular(PlRadius.md),
                  child: SizedBox.square(dimension: mediaSize, child: media),
                ),
                const SizedBox(width: PlSpacing.space3),
              ] else if (icon != null) ...[
                PlIcon(icon!, color: selected ? c.inkHeading : c.inkMuted),
                const SizedBox(width: PlSpacing.space3),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title, style: PlTypeStyles.label.copyWith(color: titleInk)),
                    if (description != null)
                      Text(
                        description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: PlTypeStyles.caption.copyWith(color: c.inkMuted),
                      ),
                  ],
                ),
              ),
              for (final end in ends) ...[const SizedBox(width: PlSpacing.space2), end],
            ],
          ),
        ),
      );
    }

    final Widget content = interactive
        ? PlPressable(onPressed: active ? onTap : null, builder: (context, state) => row(state))
        : row(const PlInteraction());

    return Semantics(
      container: true,
      button: interactive,
      selected: interactive ? selected : null,
      enabled: interactive ? enabled : null,
      onTap: active ? onTap : null,
      child: Opacity(opacity: enabled ? 1 : PlOpacity.disabled, child: content),
    );
  }
}

/// A list of [PlListItem]s: 8 dp apart, or separated by a 1 dp border line when [separated]
/// (web ItemGroup and ItemSeparator).
class PlListGroup extends StatelessWidget {
  const PlListGroup({super.key, required this.children, this.separated = false});

  final List<Widget> children;
  final bool separated;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0)
            separated
                ? Divider(height: PlStroke.borderWidth, thickness: PlStroke.borderWidth, color: c.border)
                : const SizedBox(height: PlSpacing.space2),
          children[i],
        ],
      ],
    );
  }
}
