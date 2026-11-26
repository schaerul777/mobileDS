// Generates the Flutter (Dart) and Compose (Kotlin) token files from tokens/tokens.json (synced from playlogDS)
// and tokens/mobile.json (mobile-only values).
// Usage: node tokens/generate.mjs           write the files
//        node tokens/generate.mjs --check   fail if the files on disk are out of date (CI)
import { readFileSync, writeFileSync, mkdirSync, existsSync } from "node:fs"
import { dirname, join, relative } from "node:path"
import { fileURLToPath } from "node:url"
import { normalizePath } from "./svg-path.mjs"

const here = dirname(fileURLToPath(import.meta.url))
const root = join(here, "..")
const read = (f) => JSON.parse(readFileSync(join(here, f), "utf8"))
const tokens = read("tokens.json")
const mobile = read("mobile.json")
const source = existsSync(join(here, "SOURCE.json")) ? read("SOURCE.json") : {}
const sourceRef = source.commit ? `playlogDS @ ${source.commit.slice(0, 7)}` : "playlogDS (unknown commit)"

const OUT = {
  dart: "flutter/packages/playlog_ui/lib/src/tokens/pl_tokens.g.dart",
  dartIcons: "flutter/packages/playlog_ui/lib/src/icons/pl_icons.g.dart",
  kotlin: "android/playlog-ui/src/main/kotlin/com/playlog/ui/tokens/PlTokens.kt",
  kotlinIcons: "android/playlog-ui/src/main/kotlin/com/playlog/ui/icons/PlIcons.kt",
}

// Web-only sizes that make no sense on a phone. Everything else in tokens.json is carried over.
const WEB_ONLY_SIZES = new Set(["content-max", "sidebar-width"])

// ---------- helpers ----------
const fail = (msg) => {
  console.error(`tokens:build: ${msg}`)
  process.exit(1)
}
const camel = (s) => s.replace(/-([a-z0-9])/g, (_, c) => c.toUpperCase())
const strip = (name, prefix, fallback) => {
  const rest = name.startsWith(prefix) ? name.slice(prefix.length) : name
  if (/^\d/.test(rest)) return fallback(rest)
  return camel(rest)
}
const px = (v) => {
  const n = parseFloat(String(v))
  if (Number.isNaN(n)) fail(`not a number: ${v}`)
  return n
}
const num = (n) => (Number.isInteger(n) ? String(n) : String(+n.toFixed(4)))
const ms = (v) => px(v) // "150ms" -> 150

const palette = tokens.palette
const resolveRef = (v) => {
  const m = String(v).match(/^\{(.+)\}$/)
  if (!m) return v
  if (!(m[1] in palette)) fail(`unknown palette reference ${v}`)
  return palette[m[1]]
}
// "#rrggbb" | "#rgb" | "rgba(r, g, b, a)" -> 0xAARRGGBB as hex string
const argb = (value) => {
  const v = String(resolveRef(value)).trim()
  const hex2 = (n) => Math.round(n).toString(16).padStart(2, "0").toUpperCase()
  let m = v.match(/^#([0-9a-f]{6})$/i)
  if (m) return `0xFF${m[1].toUpperCase()}`
  m = v.match(/^#([0-9a-f]{3})$/i)
  if (m) return `0xFF${[...m[1]].map((c) => (c + c).toUpperCase()).join("")}`
  m = v.match(/^rgba?\(\s*(\d+)\s*,\s*(\d+)\s*,\s*(\d+)\s*(?:,\s*([\d.]+)\s*)?\)$/i)
  if (m) return `0x${hex2((m[4] === undefined ? 1 : parseFloat(m[4])) * 255)}${hex2(+m[1])}${hex2(+m[2])}${hex2(+m[3])}`
  fail(`cannot parse color "${value}"`)
}
// "0 8px 24px 0 rgba(...)" -> { x, y, blur, spread, color }
const shadow = (value) => {
  const m = String(value).trim().match(/^(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?\s+(-?[\d.]+)(?:px)?\s+(.+)$/)
  if (!m) fail(`cannot parse shadow "${value}"`)
  return { x: +m[1], y: +m[2], blur: +m[3], spread: +m[4], color: argb(m[5]) }
}

// ---------- collect ----------
const paletteEntries = [
  ...Object.entries(palette),
  ...Object.entries(tokens.productLines ?? {}),
].map(([k, v]) => [camel(k), argb(v)])

const lightKeys = Object.keys(tokens.color.light)
const darkKeys = Object.keys(tokens.color.dark)
const missing = lightKeys.filter((k) => !darkKeys.includes(k)).concat(darkKeys.filter((k) => !lightKeys.includes(k)))
if (missing.length) fail(`color.light and color.dark differ: ${missing.join(", ")}`)
const colorNames = lightKeys.map((k) => [k, camel(k)])
const shadowNames = Object.keys(tokens.shadow).map((k) => [k, "shadow" + camel("-" + k)])

const withoutNotes = (o = {}) => Object.entries(o).filter(([k]) => !k.startsWith("_"))
const spacing = [...withoutNotes(tokens.spacing), ...withoutNotes(mobile.spacing)].map(([k, v]) => [camel(k), px(v)])
const radius = Object.entries(tokens.radius).map(([k, v]) => [strip(k, "radius-", (r) => (r === "0" ? "none" : `r${r}`)), px(v)])
const sizes = Object.fromEntries([...withoutNotes(tokens.size), ...withoutNotes(mobile.size)])
const size = Object.entries(sizes)
  .filter(([k]) => !WEB_ONLY_SIZES.has(k))
  .map(([k, v]) => [camel(k), px(v)])
const stroke = Object.entries(tokens.stroke).map(([k, v]) => [camel(k), px(v)])
const opacity = Object.entries(tokens.opacity).map(([k, v]) => [strip(k, "opacity-", (r) => `o${r}`), +v])
const motion = Object.entries(tokens.motion).map(([k, v]) => [strip(k, "duration-", (r) => `d${r}`), ms(v)])

const families = { sans: "RedditSans", logo: "FunnelDisplay", mono: "RedditMono" }
const typeStyles = [
  ...Object.entries(tokens.type.styles),
  ...Object.entries(tokens.figmaOnly?.textStyles ?? {}),
].map(([k, s]) => {
  if (!(s.family in families)) fail(`type style ${k}: unknown family ${s.family}`)
  const size = px(s.fontSize)
  const lh = px(s.lineHeight)
  const em = s.letterSpacing === undefined ? undefined : parseFloat(s.letterSpacing)
  return { name: camel(k), token: k, family: s.family, size, lh, weight: +s.fontWeight, em, upper: s.textTransform === "uppercase" }
})

const header = (comment) =>
  [
    `${comment} GENERATED by tokens/generate.mjs from tokens/tokens.json (${sourceRef}) and tokens/mobile.json.`,
    `${comment} Do not edit by hand. Change tokens in playlogDS, then run: npm run tokens:sync && npm run tokens:build`,
  ].join("\n")

// ---------- Dart ----------
const dartShadow = (s) =>
  `BoxShadow(color: Color(${s.color}), offset: Offset(${num(s.x)}, ${num(s.y)}), blurRadius: ${num(s.blur)}, spreadRadius: ${num(s.spread)})`
const dartConsts = (cls, doc, entries, type, fmt = num) =>
  [`/// ${doc}`, `abstract final class ${cls} {`, ...entries.map(([n, v]) => `  static const ${type} ${n} = ${fmt(v)};`), `}`].join("\n")
const dartColorsInstance = (mode) =>
  [
    `  static const PlColors ${mode} = PlColors(`,
    ...colorNames.map(([k, n]) => `    ${n}: Color(${argb(tokens.color[mode][k])}),`),
    ...shadowNames.map(([k, n]) => `    ${n}: [${dartShadow(shadow(tokens.shadow[k][mode]))}],`),
    `  );`,
  ].join("\n")
const allColorFields = [...colorNames.map(([, n]) => [n, "Color"]), ...shadowNames.map(([, n]) => [n, "List<BoxShadow>"])]

const dart = `${header("//")}
// dart format off
// ignore_for_file: public_member_api_docs

import 'package:material_ui/material_ui.dart';

/// Raw Playlog palette and product-line colors.
/// Components must not use these directly: use the semantic [PlColors].
abstract final class PlPalette {
${paletteEntries.map(([n, v]) => `  static const Color ${n} = Color(${v});`).join("\n")}
}

/// Semantic colors and mode-dependent shadows, light and dark.
/// Read them with \`PlColors.of(context)\`.
@immutable
class PlColors extends ThemeExtension<PlColors> {
  const PlColors({
${allColorFields.map(([n]) => `    required this.${n},`).join("\n")}
  });

${allColorFields.map(([n, t]) => `  final ${t} ${n};`).join("\n")}

${dartColorsInstance("light")}

${dartColorsInstance("dark")}

  /// The Playlog colors of the nearest theme. The app must be wrapped in \`PlaylogTheme\`.
  static PlColors of(BuildContext context) {
    final colors = Theme.of(context).extension<PlColors>();
    assert(colors != null, 'PlColors not found. Build the theme with PlaylogTheme.light() / PlaylogTheme.dark().');
    return colors ?? light;
  }

  /// Every semantic color by its token name (as in tokens.json), for the playground and tests.
  Map<String, Color> get byName => {
${colorNames.map(([k, n]) => `        '${k}': ${n},`).join("\n")}
      };

  @override
  PlColors copyWith({
${allColorFields.map(([n, t]) => `    ${t}? ${n},`).join("\n")}
  }) {
    return PlColors(
${allColorFields.map(([n]) => `      ${n}: ${n} ?? this.${n},`).join("\n")}
    );
  }

  @override
  PlColors lerp(ThemeExtension<PlColors>? other, double t) {
    if (other is! PlColors) return this;
    return PlColors(
${allColorFields
  .map(([n, t]) => (t === "Color" ? `      ${n}: Color.lerp(${n}, other.${n}, t)!,` : `      ${n}: BoxShadow.lerpList(${n}, other.${n}, t)!,`))
  .join("\n")}
    );
  }
}

${dartConsts("PlSpacing", "Spacing steps (4 dp grid). fieldGap and choiceGap come from tokens/mobile.json.", spacing, "double")}

${dartConsts("PlRadius", "Corner radii: sm 2 (badges, checkboxes), md 4 (controls, menus), lg 8 (cards, dialogs).", radius, "double")}

${dartConsts("PlSize", "Sizes. controlHeight, controlHeightSm and minTouchTarget are mobile values (tokens/mobile.json).", size, "double")}

${dartConsts("PlStroke", "Border and focus-ring widths.", stroke, "double")}

${dartConsts("PlOpacity", "Opacities.", opacity, "double")}

${dartConsts("PlMotion", "Durations.", motion, "Duration", (v) => `Duration(milliseconds: ${num(v)})`)}

/// Font family names as declared in playlog_ui's pubspec.yaml.
abstract final class PlFontFamily {
  static const String package = 'playlog_ui';
${Object.entries(families).map(([k, v]) => `  static const String ${k} = '${v}';`).join("\n")}
}

/// Playlog text styles. Line height is exact (height = lineHeight / fontSize, even leading).
/// Letter spacing is converted from em to logical pixels.
abstract final class PlTypeStyles {
${typeStyles
  .map((s) => {
    const parts = [
      `fontFamily: PlFontFamily.${s.family}`,
      `package: PlFontFamily.package`,
      `fontSize: ${num(s.size)}`,
      `height: ${num(s.lh / s.size)}`,
      `leadingDistribution: TextLeadingDistribution.even`,
      `fontWeight: FontWeight.w${s.weight}`,
      `fontVariations: [FontVariation('wght', ${s.weight})]`,
    ]
    if (s.em !== undefined) parts.push(`letterSpacing: ${num(s.em * s.size)}`)
    const note = s.upper ? `  /// ${s.token}: ${s.size}/${s.lh}. Uppercase the text yourself (Flutter has no text-transform).\n` : `  /// ${s.token}: ${s.size}/${s.lh}, weight ${s.weight}.\n`
    return `${note}  static const TextStyle ${s.name} = TextStyle(${parts.join(", ")});`
  })
  .join("\n")}
}
`

// ---------- Kotlin ----------
const kt = num
const ktFloat = (n) => `${num(n)}f`
const ktColorFields = [...colorNames.map(([, n]) => [n, "Color"]), ...shadowNames.map(([, n]) => [n, "PlShadow"])]
const ktShadow = (s) => `PlShadow(${kt(s.x)}.dp, ${kt(s.y)}.dp, ${kt(s.blur)}.dp, ${kt(s.spread)}.dp, Color(${s.color}))`
const ktColorsInstance = (name, mode) =>
  [
    `val ${name} = PlColors(`,
    ...colorNames.map(([k, n]) => `    ${n} = Color(${argb(tokens.color[mode][k])}),`),
    ...shadowNames.map(([k, n]) => `    ${n} = ${ktShadow(shadow(tokens.shadow[k][mode]))},`),
    `)`,
  ].join("\n")
const ktObject = (name, doc, entries, fmt) => [`/** ${doc} */`, `object ${name} {`, ...entries.map(([n, v]) => `    ${fmt(n, v)}`), `}`].join("\n")
const dp = (n, v) => `val ${n} = ${num(v)}.dp`
const ktEm = (em) => (em < 0 ? `(${num(em)}).em` : `${num(em)}.em`)

const kotlin = `${header("//")}
// PlFontFamilies (the Reddit Sans / Funnel Display / Reddit Mono FontFamily objects) is hand-written in PlFonts.kt.
@file:Suppress("unused")

package com.playlog.ui.tokens

import androidx.compose.runtime.Immutable
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.LineHeightStyle
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp
import androidx.compose.ui.unit.em
import androidx.compose.ui.unit.sp

/** Raw Playlog palette and product-line colors. Components use [PlColors] instead. */
object PlPalette {
${paletteEntries.map(([n, v]) => `    val ${n} = Color(${v})`).join("\n")}
}

@Immutable
data class PlShadow(val offsetX: Dp, val offsetY: Dp, val blur: Dp, val spread: Dp, val color: Color)

/** Semantic colors and mode-dependent shadows. */
@Immutable
data class PlColors(
${ktColorFields.map(([n, t]) => `    val ${n}: ${t},`).join("\n")}
)

${ktColorsInstance("PlLightColors", "light")}

${ktColorsInstance("PlDarkColors", "dark")}

${ktObject("PlSpacing", "Spacing steps (4 dp grid).", spacing, dp)}

${ktObject("PlRadius", "Corner radii: sm 2, md 4, lg 8.", radius, dp)}

${ktObject("PlSize", "Sizes. controlHeight, controlHeightSm and minTouchTarget are mobile values.", size, dp)}

${ktObject("PlStroke", "Border and focus-ring widths.", stroke, dp)}

${ktObject("PlOpacity", "Opacities.", opacity, (n, v) => `const val ${n} = ${ktFloat(v)}`)}

${ktObject("PlMotion", "Durations in milliseconds.", motion, (n, v) => `const val ${n}Millis = ${num(v)}`)}

/** Line height split evenly above and below the text (Flutter: TextLeadingDistribution.even). */
val PlLineHeightStyle = LineHeightStyle(alignment = LineHeightStyle.Alignment.Center, trim = LineHeightStyle.Trim.None)

/** Playlog text styles. */
object PlTypeStyles {
${typeStyles
  .map((s) => {
    const parts = [
      `fontFamily = PlFontFamilies.${s.family}`,
      `fontSize = ${num(s.size)}.sp`,
      `lineHeight = ${num(s.lh)}.sp`,
      `fontWeight = FontWeight(${s.weight})`,
      `lineHeightStyle = PlLineHeightStyle`,
    ]
    if (s.em !== undefined) parts.push(`letterSpacing = ${ktEm(s.em)}`)
    return `    /** ${s.token}: ${s.size}/${s.lh}, weight ${s.weight}.${s.upper ? " Uppercase the text yourself." : ""} */\n    val ${s.name} = TextStyle(${parts.join(", ")})`
  })
  .join("\n")}
}
`

// ---------- icons ----------
// Reads the `export const name = { ... } as const` objects from the synced icon files (playlogDS).
const readIconObject = (file, exportName) => {
  const src = readFileSync(join(here, file), "utf8")
  const m = src.match(new RegExp(`export const ${exportName} = (\\{[\\s\\S]*?\\n\\}) as const`))
  if (!m) fail(`${file}: export ${exportName} not found`)
  const json = m[1]
    .replace(/^\s*\/\/.*$/gm, "") // line comments
    .replace(/,(\s*[}\]])/g, "$1") // trailing commas
  return JSON.parse(json)
}
const filledIcons = readIconObject("icon-data.ts", "iconPaths")
const strokeIcons = {
  ...readIconObject("icon-data.ts", "strokeIconPaths"),
  ...readIconObject("extra-icons.ts", "extraStrokeIconPaths"),
}
const dup = Object.keys(filledIcons).filter((k) => k in strokeIcons)
if (dup.length) fail(`icon names used twice: ${dup.join(", ")}`)

// Flat command list: 0 = moveTo(x, y), 1 = lineTo(x, y), 2 = cubicTo(x1, y1, x2, y2, x, y), 3 = close.
const OPS = { M: 0, L: 1, C: 2, Z: 3 }
const encode = (d) =>
  normalizePath(d)
    .flatMap(([c, ...args]) => [OPS[c], ...args.map((v) => +v.toFixed(3))])
    .map((v) => num(v))
    .join(", ")
const dartReserved = new Set(["switch", "case", "default", "class", "new", "is", "in", "do", "if", "for", "return"])
const iconId = (name) => {
  const id = camel(name)
  return dartReserved.has(id) ? `${id}Icon` : id
}
const icons = [
  ...Object.entries(filledIcons).map(([name, paths]) => ({ name, stroke: false, paths })),
  ...Object.entries(strokeIcons).map(([name, d]) => ({ name, stroke: true, paths: [d] })),
].sort((a, b) => a.name.localeCompare(b.name))

const dartIcons = `${header("//")}
// dart format off
// Icons from playlogDS packages/tokens/icons (icon-data.ts and extra-icons.ts), on a 24x24 grid.

import 'pl_icon_data.dart';

/// Every Playlog glyph. Draw one with \`PlIcon(PlIcons.search)\`.
abstract final class PlIcons {
${icons
  .map(
    (ic) =>
      `  /// ${ic.name} (${ic.stroke ? "2px round stroke" : "filled, even-odd"})\n  static const PlIconData ${iconId(ic.name)} = PlIconData('${ic.name}', stroke: ${ic.stroke}, paths: [${ic.paths
        .map((d) => `[${encode(d)}]`)
        .join(", ")}]);`,
  )
  .join("\n")}

  /// All glyphs, sorted by name (for the playground and tests).
  static const List<PlIconData> values = [${icons.map((ic) => iconId(ic.name)).join(", ")}];
}
`

const pascal = (name) => name.replace(/(^|-)([a-z0-9])/g, (_, __, ch) => ch.toUpperCase())
const kotlinIcons = `${header("//")}
// Icons from playlogDS packages/tokens/icons, on a 24x24 grid. Path data is kept as strings (constants,
// not bytecode, so the class stays under the JVM's 64 KB initializer limit) and parsed on first use.
// Commands: 0 x y move, 1 x y line, 2 x1 y1 x2 y2 x y cubic, 3 close.

package com.playlog.ui.icons

/** Every Playlog glyph. Draw one with \`PlIcon(PlIcons.Search, contentDescription = null)\`. */
object PlIcons {
${icons
  .map(
    (ic) =>
      `    /** ${ic.name} (${ic.stroke ? "2px round stroke" : "filled, even-odd"}) */\n    val ${pascal(ic.name)} = PlIconData("${ic.name}", stroke = ${ic.stroke}, data = listOf(${ic.paths.map((d) => `"${encode(d)}"`).join(", ")}))`,
  )
  .join("\n")}

    /** All glyphs, sorted by name (for the catalog and tests). */
    val values: List<PlIconData> = listOf(${icons.map((ic) => pascal(ic.name)).join(", ")})
}
`

// ---------- write or check ----------
const outputs = { [OUT.dart]: dart, [OUT.dartIcons]: dartIcons, [OUT.kotlin]: kotlin, [OUT.kotlinIcons]: kotlinIcons }
const check = process.argv.includes("--check")
const stale = []
for (const [file, content] of Object.entries(outputs)) {
  const path = join(root, file)
  if (check) {
    if (!existsSync(path) || readFileSync(path, "utf8") !== content) stale.push(file)
    continue
  }
  mkdirSync(dirname(path), { recursive: true })
  writeFileSync(path, content)
}
if (check) {
  if (stale.length) {
    console.error(`tokens:check: out of date:\n${stale.map((f) => `  - ${f}`).join("\n")}\nRun: npm run tokens:build`)
    process.exit(1)
  }
  console.log(`tokens:check: generated files are up to date (${sourceRef})`)
} else {
  console.log(
    `tokens:build: ${colorNames.length} colors x 2 modes, ${paletteEntries.length} palette, ${typeStyles.length} text styles, ${icons.length} icons ->${Object.keys(outputs)
      .map((f) => relative(root, join(root, f)))
      .join(", ")}`,
  )
}
