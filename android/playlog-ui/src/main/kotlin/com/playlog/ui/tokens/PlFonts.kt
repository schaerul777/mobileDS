package com.playlog.ui.tokens

import androidx.compose.ui.text.font.Font
import androidx.compose.ui.text.font.FontFamily
import androidx.compose.ui.text.font.FontStyle
import androidx.compose.ui.text.font.FontVariation
import androidx.compose.ui.text.font.FontWeight
import com.playlog.ui.R

/**
 * The Playlog font families, bundled in res/font (variable fonts, SIL Open Font License,
 * see assets/licenses/fonts-OFL.txt). Each weight the type scale uses maps to the font's wght axis.
 * Reddit Sans for all UI, Reddit Mono for code, Funnel Display only inside logos.
 */
object PlFontFamilies {
    private val weights = listOf(300, 400, 500, 600, 700, 800)

    private fun variable(resId: Int, style: FontStyle = FontStyle.Normal) = weights.map { w ->
        Font(
            resId = resId,
            weight = FontWeight(w),
            style = style,
            variationSettings = FontVariation.Settings(FontVariation.weight(w)),
        )
    }

    val sans = FontFamily(variable(R.font.reddit_sans_variable) + variable(R.font.reddit_sans_variable_italic, FontStyle.Italic))
    val mono = FontFamily(variable(R.font.reddit_mono_variable))
    val logo = FontFamily(variable(R.font.funnel_display_variable))
}
