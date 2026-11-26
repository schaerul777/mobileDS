// Normalises SVG path data to absolute M / L / C / Z commands, so the mobile libraries can draw
// icons with moveTo / lineTo / cubicTo / close only (no SVG parser at runtime, no dependency).
// Handles M L H V C S Q T A Z in absolute and relative forms. Arcs become cubic Béziers.

const tokenize = (d) => {
  const out = []
  const re = /([MmLlHhVvCcSsQqTtAaZz])|(-?(?:\d+\.?\d*|\.\d+)(?:[eE][-+]?\d+)?)/g
  let m
  while ((m = re.exec(d))) out.push(m[1] ?? parseFloat(m[2]))
  return out
}

// Arc flags may be written without separators ("a9 9 0 1 1 0 18" is fine, "a9 9 0 110 18" is not
// handled here); the Playlog set uses separated flags.
const ARGS = { M: 2, L: 2, H: 1, V: 1, C: 6, S: 4, Q: 4, T: 2, A: 7, Z: 0 }

// Endpoint arc to centre parameterisation, then split into <= 90° cubic segments (SVG spec F.6.5).
function arcToCubics(x1, y1, rx, ry, phiDeg, fa, fs, x2, y2) {
  if (x1 === x2 && y1 === y2) return []
  rx = Math.abs(rx)
  ry = Math.abs(ry)
  if (rx === 0 || ry === 0) return [[x1, y1, x2, y2, x2, y2]]
  const phi = (phiDeg * Math.PI) / 180
  const cos = Math.cos(phi)
  const sin = Math.sin(phi)
  const dx = (x1 - x2) / 2
  const dy = (y1 - y2) / 2
  const x1p = cos * dx + sin * dy
  const y1p = -sin * dx + cos * dy
  const lambda = (x1p * x1p) / (rx * rx) + (y1p * y1p) / (ry * ry)
  if (lambda > 1) {
    rx *= Math.sqrt(lambda)
    ry *= Math.sqrt(lambda)
  }
  const num = rx * rx * ry * ry - rx * rx * y1p * y1p - ry * ry * x1p * x1p
  const den = rx * rx * y1p * y1p + ry * ry * x1p * x1p
  let coef = Math.sqrt(Math.max(0, num / den))
  if (fa === fs) coef = -coef
  const cxp = (coef * rx * y1p) / ry
  const cyp = (-coef * ry * x1p) / rx
  const cx = cos * cxp - sin * cyp + (x1 + x2) / 2
  const cy = sin * cxp + cos * cyp + (y1 + y2) / 2
  const angle = (ux, uy, vx, vy) => {
    const a = Math.atan2(ux * vy - uy * vx, ux * vx + uy * vy)
    return a
  }
  const theta1 = angle(1, 0, (x1p - cxp) / rx, (y1p - cyp) / ry)
  let dtheta = angle((x1p - cxp) / rx, (y1p - cyp) / ry, (-x1p - cxp) / rx, (-y1p - cyp) / ry)
  if (!fs && dtheta > 0) dtheta -= 2 * Math.PI
  if (fs && dtheta < 0) dtheta += 2 * Math.PI
  const segments = Math.ceil(Math.abs(dtheta) / (Math.PI / 2))
  const delta = dtheta / segments
  const t = (4 / 3) * Math.tan(delta / 4)
  const point = (th) => {
    const ex = rx * Math.cos(th)
    const ey = ry * Math.sin(th)
    return [cos * ex - sin * ey + cx, sin * ex + cos * ey + cy]
  }
  const deriv = (th) => {
    const ex = -rx * Math.sin(th)
    const ey = ry * Math.cos(th)
    return [cos * ex - sin * ey, sin * ex + cos * ey]
  }
  const out = []
  let th = theta1
  for (let i = 0; i < segments; i++) {
    const [ax, ay] = point(th)
    const [adx, ady] = deriv(th)
    const th2 = th + delta
    const [bx, by] = i === segments - 1 ? [x2, y2] : point(th2)
    const [bdx, bdy] = deriv(th2)
    out.push([ax + t * adx, ay + t * ady, bx - t * bdx, by - t * bdy, bx, by])
    th = th2
  }
  return out
}

/** Returns [["M", x, y], ["L", x, y], ["C", x1, y1, x2, y2, x, y], ["Z"], ...] in absolute coordinates. */
export function normalizePath(d) {
  const tokens = tokenize(d)
  const out = []
  let i = 0
  let cmd = null
  let x = 0
  let y = 0
  let sx = 0
  let sy = 0
  let lastCubic = null // [x2, y2] of the previous C/S, for S reflection
  let lastQuad = null // control point of the previous Q/T, for T reflection
  const take = (n) => {
    const args = tokens.slice(i, i + n)
    if (args.length < n || args.some((a) => typeof a !== "number")) throw new Error(`bad path data near token ${i}: ${d}`)
    i += n
    return args
  }
  while (i < tokens.length) {
    if (typeof tokens[i] === "string") cmd = tokens[i++]
    else if (cmd === null) throw new Error(`path must start with a command: ${d}`)
    const upper = cmd.toUpperCase()
    const rel = cmd !== upper
    if (upper === "Z") {
      out.push(["Z"])
      x = sx
      y = sy
      lastCubic = lastQuad = null
      continue
    }
    const a = take(ARGS[upper])
    const ox = rel ? x : 0
    const oy = rel ? y : 0
    let cubic = null
    let quad = null
    switch (upper) {
      case "M":
        x = a[0] + ox
        y = a[1] + oy
        sx = x
        sy = y
        out.push(["M", x, y])
        cmd = rel ? "l" : "L" // further pairs are implicit linetos
        break
      case "L":
        x = a[0] + ox
        y = a[1] + oy
        out.push(["L", x, y])
        break
      case "H":
        x = a[0] + ox
        out.push(["L", x, y])
        break
      case "V":
        y = a[0] + oy
        out.push(["L", x, y])
        break
      case "C": {
        const c = [a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy, a[4] + ox, a[5] + oy]
        out.push(["C", ...c])
        cubic = [c[2], c[3]]
        x = c[4]
        y = c[5]
        break
      }
      case "S": {
        const [c1x, c1y] = lastCubic ? [2 * x - lastCubic[0], 2 * y - lastCubic[1]] : [x, y]
        const c = [c1x, c1y, a[0] + ox, a[1] + oy, a[2] + ox, a[3] + oy]
        out.push(["C", ...c])
        cubic = [c[2], c[3]]
        x = c[4]
        y = c[5]
        break
      }
      case "Q":
      case "T": {
        const [qx, qy] =
          upper === "Q" ? [a[0] + ox, a[1] + oy] : lastQuad ? [2 * x - lastQuad[0], 2 * y - lastQuad[1]] : [x, y]
        const [ex, ey] = upper === "Q" ? [a[2] + ox, a[3] + oy] : [a[0] + ox, a[1] + oy]
        out.push(["C", x + (2 / 3) * (qx - x), y + (2 / 3) * (qy - y), ex + (2 / 3) * (qx - ex), ey + (2 / 3) * (qy - ey), ex, ey])
        quad = [qx, qy]
        x = ex
        y = ey
        break
      }
      case "A": {
        const ex = a[5] + ox
        const ey = a[6] + oy
        for (const c of arcToCubics(x, y, a[0], a[1], a[2], a[3] !== 0, a[4] !== 0, ex, ey)) out.push(["C", ...c])
        x = ex
        y = ey
        break
      }
    }
    lastCubic = cubic
    lastQuad = quad
  }
  return out
}
