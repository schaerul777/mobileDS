import 'package:material_ui/material_ui.dart';

import '../tokens/pl_tokens.g.dart';

/// Avatar sizes: [sm] 24, [md] 32 (web `default`), [lg] 40.
enum PlAvatarSize {
  sm(24, 8),
  md(32, 10),
  lg(40, 12);

  const PlAvatarSize(this.diameter, this.statusDot);

  final double diameter;

  /// Status dot diameter for this size (8 / 10 / 12).
  final double statusDot;
}

/// Presence shown by the status dot, in a status color. Always set a `statusLabel` with it: the dot
/// alone is never the message.
enum PlAvatarStatus { online, away, busy, offline }

/// The Playlog avatar (playlogDS COMPONENT-SPECS "Avatar"): a circle with a photo, or initials on
/// surface-hover in ink-heading (12/16 semibold; 14/20 for [PlAvatarSize.lg]) when there is no photo or
/// it fails to load. An optional status dot sits at the bottom right, ringed in the page background.
///
/// Screen readers hear the name, then the status label.
class PlAvatar extends StatelessWidget {
  const PlAvatar({
    super.key,
    this.name,
    this.image,
    this.size = PlAvatarSize.md,
    this.status,
    this.statusLabel,
    this.semanticLabel,
    this.ringed = false,
  }) : assert(status == null || statusLabel != null, 'A status dot needs a statusLabel for screen readers.'),
       assert(name != null || image != null || semanticLabel != null, 'An avatar needs a name, image or label.');

  /// Full name; its initials are the fallback and it is the accessible name.
  final String? name;
  final ImageProvider? image;
  final PlAvatarSize size;
  final PlAvatarStatus? status;

  /// Screen-reader words for [status], for example "Online".
  final String? statusLabel;

  /// Accessible name when there is no [name].
  final String? semanticLabel;

  /// Draws the page-background ring used inside an [PlAvatarGroup].
  final bool ringed;

  /// "Dewi Lestari" becomes "DL"; one word gives one letter; at most two letters.
  static String initialsOf(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    if (words.isEmpty) return '';
    final first = words.first.characters.first;
    final last = words.length > 1 ? words.last.characters.first : '';
    return (first + last).toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final d = size.diameter;
    const ring = PlStroke.ringSeparatorWidth;
    final lg = size == PlAvatarSize.lg;

    final initials = Container(
      width: d,
      height: d,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: c.surfaceHover, shape: BoxShape.circle),
      child: Text(
        name == null ? '' : initialsOf(name!),
        maxLines: 1,
        style: (lg ? PlTypeStyles.label : PlTypeStyles.captionSemibold).copyWith(color: c.inkHeading),
      ),
    );

    final face = image == null
        ? initials
        : ClipOval(
            child: Image(
              image: image!,
              width: d,
              height: d,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stack) => initials,
            ),
          );

    final statusColor = switch (status) {
      PlAvatarStatus.online => c.success,
      PlAvatarStatus.away => c.warning,
      PlAvatarStatus.busy => c.danger,
      PlAvatarStatus.offline => c.inkMuted,
      null => null,
    };

    final stack = Stack(
      clipBehavior: Clip.none,
      children: [
        if (ringed)
          Positioned(
            left: -ring,
            top: -ring,
            right: -ring,
            bottom: -ring,
            child: DecoratedBox(
              decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
            ),
          ),
        SizedBox.square(dimension: d, child: face),
        if (statusColor != null)
          Positioned(
            // The ring grows outwards: the dot itself ends at the avatar's bottom right corner.
            right: -ring,
            bottom: -ring,
            child: Container(
              width: size.statusDot + ring * 2,
              height: size.statusDot + ring * 2,
              decoration: BoxDecoration(
                color: statusColor,
                shape: BoxShape.circle,
                border: Border.all(color: c.bg, width: ring),
              ),
            ),
          ),
      ],
    );

    final who = name ?? semanticLabel ?? '';
    return Semantics(
      container: true,
      image: true,
      label: status == null ? who : '$who, $statusLabel',
      child: ExcludeSemantics(child: stack),
    );
  }
}

/// Avatars side by side, overlapping by 8 dp, each ringed in the page background. With [max] set, the
/// rest collapse into a "+N" avatar (the web `AvatarGroupCount`).
class PlAvatarGroup extends StatelessWidget {
  const PlAvatarGroup({super.key, required this.avatars, this.max, this.size = PlAvatarSize.md});

  final List<PlAvatar> avatars;

  /// Shows at most this many avatars, then a "+N" count for the rest.
  final int? max;

  /// Applied to every avatar and the count.
  final PlAvatarSize size;

  static const double overlap = 8;

  @override
  Widget build(BuildContext context) {
    final c = PlColors.of(context);
    final limit = max ?? avatars.length;
    final shown = avatars.take(limit).toList();
    final hidden = avatars.length - shown.length;
    final d = size.diameter;

    final children = <Widget>[
      for (final a in shown)
        PlAvatar(
          name: a.name,
          image: a.image,
          semanticLabel: a.semanticLabel,
          status: a.status,
          statusLabel: a.statusLabel,
          size: size,
          ringed: true,
        ),
      if (hidden > 0)
        Semantics(
          container: true,
          label: '$hidden more',
          child: ExcludeSemantics(
            child: SizedBox.square(
              dimension: d,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned(
                    left: -PlStroke.ringSeparatorWidth,
                    top: -PlStroke.ringSeparatorWidth,
                    right: -PlStroke.ringSeparatorWidth,
                    bottom: -PlStroke.ringSeparatorWidth,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: c.bg, shape: BoxShape.circle),
                    ),
                  ),
                  Container(
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: c.surfaceSunken, shape: BoxShape.circle),
                    child: Text('+$hidden', style: PlTypeStyles.captionSemibold.copyWith(color: c.inkMuted)),
                  ),
                ],
              ),
            ),
          ),
        ),
    ];

    return Semantics(
      container: true,
      explicitChildNodes: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < children.length; i++)
            // Each avatar but the last reports a width 8 dp short, so the next one overlaps it; later
            // avatars paint over earlier ones.
            i == children.length - 1
                ? children[i]
                : Align(alignment: Alignment.centerLeft, widthFactor: (d - overlap) / d, child: children[i]),
        ],
      ),
    );
  }
}
