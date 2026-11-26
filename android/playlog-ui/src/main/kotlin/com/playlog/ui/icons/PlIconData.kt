package com.playlog.ui.icons

import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Path
import androidx.compose.ui.graphics.PathFillType

/**
 * One Playlog glyph on a 24x24 grid, generated from playlogDS (see PlIcons.kt).
 *
 * Each entry of [data] is a comma-separated command list: `0 x y` move, `1 x y` line,
 * `2 x1 y1 x2 y2 x y` cubic, `3` close. Filled glyphs paint each path with the even-odd rule;
 * stroke glyphs draw a 2px round stroke.
 */
@Immutable
class PlIconData(
    /** The glyph name, the same as the web `Icon name` prop (for example `chevron-down`). */
    val name: String,
    /** True for 2px round stroke glyphs, false for filled outlines. */
    val stroke: Boolean,
    private val data: List<String>,
) {
    /** Parsed once, on first use. */
    val commands: List<FloatArray> by lazy {
        data.map { path -> path.split(',').map { it.trim().toFloat() }.toFloatArray() }
    }

    /** Builds the paths on the 24x24 grid. */
    fun toPaths(): List<Path> = commands.map(::build)

    private fun build(c: FloatArray): Path {
        val path = Path().apply { fillType = if (stroke) PathFillType.NonZero else PathFillType.EvenOdd }
        var i = 0
        while (i < c.size) {
            when (c[i].toInt()) {
                0 -> { path.moveTo(c[i + 1], c[i + 2]); i += 3 }
                1 -> { path.lineTo(c[i + 1], c[i + 2]); i += 3 }
                2 -> { path.cubicTo(c[i + 1], c[i + 2], c[i + 3], c[i + 4], c[i + 5], c[i + 6]); i += 7 }
                3 -> { path.close(); i += 1 }
                else -> error("PlIconData \"$name\": unknown command ${c[i]} at $i")
            }
        }
        return path
    }

    override fun toString() = "PlIconData($name)"

    companion object {
        /** The grid every glyph is drawn on. */
        const val GRID_SIZE = 24f
    }
}
