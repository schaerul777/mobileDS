package com.playlog.ui.components

import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.border
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.offset
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.draw.drawBehind
import androidx.compose.ui.graphics.painter.Painter
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.layout.layout
import androidx.compose.ui.semantics.clearAndSetSemantics
import androidx.compose.ui.semantics.contentDescription
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import com.playlog.ui.theme.PlaylogTheme
import com.playlog.ui.tokens.PlStroke
import com.playlog.ui.tokens.PlTypeStyles

/** Avatar sizes: [Sm] 24, [Md] 32 (web `default`), [Lg] 40; each has its status dot diameter (8 / 10 / 12). */
enum class PlAvatarSize(val diameter: Dp, val statusDot: Dp) {
    Sm(24.dp, 8.dp),
    Md(32.dp, 10.dp),
    Lg(40.dp, 12.dp),
}

/** Presence shown by the status dot, in a status color. Always set a `statusLabel` with it. */
enum class PlAvatarStatus { Online, Away, Busy, Offline }

/** "Dewi Lestari" becomes "DL"; one word gives one letter; at most two letters. */
fun plInitials(name: String): String {
    val words = name.trim().split(Regex("\\s+")).filter { it.isNotEmpty() }
    if (words.isEmpty()) return ""
    val first = words.first().first().toString()
    val last = if (words.size > 1) words.last().first().toString() else ""
    return (first + last).uppercase()
}

/**
 * The Playlog avatar (playlogDS COMPONENT-SPECS "Avatar"): a circle with a photo ([image]) or, without one, the initials
 * of [name] on surface-hover in ink-heading (12/16 semibold; 14/20 for [PlAvatarSize.Lg]). An optional status dot sits
 * at the bottom right, ringed in the page background.
 *
 * Screen readers hear the name, then the [statusLabel] (required with a [status]: the dot alone is never the message).
 * To show a photo that may fail to load, switch between the photo and no photo yourself, using your image loader's state.
 */
@Composable
fun PlAvatar(
    modifier: Modifier = Modifier,
    name: String? = null,
    image: Painter? = null,
    size: PlAvatarSize = PlAvatarSize.Md,
    status: PlAvatarStatus? = null,
    statusLabel: String? = null,
    contentDescription: String? = null,
    ringed: Boolean = false,
) {
    require(status == null || statusLabel != null) { "A status dot needs a statusLabel for screen readers." }
    require(name != null || image != null || contentDescription != null) { "An avatar needs a name, image or label." }
    val c = PlaylogTheme.colors
    val ring = PlStroke.ringSeparatorWidth
    val statusColor = when (status) {
        PlAvatarStatus.Online -> c.success
        PlAvatarStatus.Away -> c.warning
        PlAvatarStatus.Busy -> c.danger
        PlAvatarStatus.Offline -> c.inkMuted
        null -> null
    }
    val who = name ?: contentDescription.orEmpty()

    Box(
        modifier
            .then(if (ringed) Modifier.drawBehind { drawCircle(c.bg, radius = this.size.minDimension / 2 + ring.toPx()) } else Modifier)
            .size(size.diameter)
            // One node: the name and the status words; the pieces below are decorative.
            .clearAndSetSemantics { this.contentDescription = if (status == null) who else "$who, $statusLabel" },
    ) {
        if (image != null) {
            Image(image, contentDescription = null, contentScale = ContentScale.Crop, modifier = Modifier.size(size.diameter).clip(CircleShape))
        } else {
            Box(Modifier.size(size.diameter).background(c.surfaceHover, CircleShape), contentAlignment = Alignment.Center) {
                Text(
                    plInitials(name.orEmpty()),
                    style = if (size == PlAvatarSize.Lg) PlTypeStyles.label else PlTypeStyles.captionSemibold,
                    color = c.inkHeading,
                    maxLines = 1,
                )
            }
        }
        if (statusColor != null) {
            // The ring grows outwards: the dot itself ends at the avatar's bottom right corner.
            Box(
                Modifier
                    .align(Alignment.BottomEnd)
                    .offset(x = ring, y = ring)
                    .size(size.statusDot + ring * 2)
                    .background(statusColor, CircleShape)
                    .border(ring, c.bg, CircleShape),
            )
        }
    }
}

/**
 * Avatars side by side, overlapping by 8 dp, each ringed in the page background. With [max] set, the rest collapse into a
 * "+N" avatar (the web `AvatarGroupCount`). The overlap hides part of the previous avatar's initials, as on the web.
 */
@Composable
fun PlAvatarGroup(
    modifier: Modifier = Modifier,
    size: PlAvatarSize = PlAvatarSize.Md,
    max: Int? = null,
    avatars: List<PlAvatarData>,
) {
    val c = PlaylogTheme.colors
    val limit = max ?: avatars.size
    val shown = avatars.take(limit)
    val hidden = avatars.size - shown.size
    val overlap = 8.dp

    Row(modifier) {
        shown.forEachIndexed { i, a ->
            val last = i == shown.lastIndex && hidden == 0
            PlAvatar(
                modifier = if (last) Modifier else Modifier.overlapBy(overlap),
                name = a.name,
                image = a.image,
                size = size,
                status = a.status,
                statusLabel = a.statusLabel,
                contentDescription = a.contentDescription,
                ringed = true,
            )
        }
        if (hidden > 0) {
            Box(
                Modifier
                    .drawBehind { drawCircle(c.bg, radius = this.size.minDimension / 2 + PlStroke.ringSeparatorWidth.toPx()) }
                    .size(size.diameter)
                    .background(c.surfaceSunken, CircleShape)
                    .clearAndSetSemantics { contentDescription = "$hidden more" },
                contentAlignment = Alignment.Center,
            ) { Text("+$hidden", style = PlTypeStyles.captionSemibold, color = c.inkMuted, maxLines = 1) }
        }
    }
}

/** The data of one avatar inside a [PlAvatarGroup]. */
data class PlAvatarData(
    val name: String? = null,
    val image: Painter? = null,
    val status: PlAvatarStatus? = null,
    val statusLabel: String? = null,
    val contentDescription: String? = null,
)

/** Reports a width [by] short of the real one, so the next sibling overlaps this one. */
private fun Modifier.overlapBy(by: Dp): Modifier = layout { measurable, constraints ->
    val placeable = measurable.measure(constraints)
    layout(placeable.width - by.roundToPx(), placeable.height) { placeable.place(0, 0) }
}
