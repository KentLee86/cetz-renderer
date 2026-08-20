// A4 drafting / measuring target, sized for a 15 mm printer margin.
//
// Nothing is drawn outside the field, so the sheet prints complete:
//
//   field      180 × 265 mm at (15, 15) – (195, 280) = 36 × 53 cells of 5 mm
//   grid       1 mm, with 5 / 10 / 50 mm accents measured from the centre, so
//              the accents and the +/- cm labels line up. x -> right +, y -> up +.
//   rings      every 1 mm about (105, 145), r = 1 … 80 mm, 5 / 25 mm accents
//   rays       every 5° from the origin out, 1° ticks in the r 78–80 mm band,
//              labelled every 15° (0° = east, CCW positive)
//   fiducials  four corner marks on an exact 150 × 235 mm rectangle
//   ruler      100 mm with 1 / 5 / 10 mm ticks plus a 10 mm checker bar
//
// The fiducials, the ruler and the known radii let a photograph of the sheet be
// rectified and scaled on its own, without a separate reference object.
//
// To change the printer margin, edit `margin`, `cols`, `rows` and `ring-max`.

#set page(paper: "a4", margin: 0pt, fill: white)
#set text(font: "Noto Sans KR", size: 4.5pt, fill: rgb("#6B7178"))

#let page-w = 210mm
#let page-h = 297mm

#let margin = 15mm
#let ox = margin
#let oy = margin
#let cols = 36 // (210 - 2*15) / 5
#let rows = 53 // (297 - 2*15) / 5, rounded down; the 2 mm remainder goes to the foot
#let field-w = cols * 5mm // 180 mm
#let field-h = rows * 5mm // 265 mm

#let cx = ox + 18 * 5mm // 105 mm - horizontal centre of the field
#let cy = oy + 26 * 5mm // 145 mm - the origin (0, 0) of both scales
// field reach from the origin, in millimetres (screen dy: + is down)
#let nx0 = -90
#let nx1 = 90
#let my0 = -130
#let my1 = 135
#let ring-max = 80mm // 105 ± 80 leaves 10 mm inside the side frames
#let ring-n = 16 // 16 rings of 5 mm
#let label-r = 85mm

// ---------------------------------------------------------------- strokes ---
#let g1 = 0.12pt + rgb("#E9ECEF")
#let g5 = 0.2pt + rgb("#D3D8DE")
#let g10 = 0.32pt + rgb("#AEB6BE")
#let g50 = 0.6pt + rgb("#767E86")
#let frame = 0.6pt + rgb("#3C424A")

#let c1 = 0.12pt + rgb("#D3E2EF")
#let c5 = (paint: rgb("#8FB6D8"), thickness: 0.25pt, dash: "densely-dashed")
#let c-maj = 0.5pt + rgb("#2F6E9B")

#let r1 = 0.15pt + rgb("#CDA294")
#let r5 = (paint: rgb("#D9B7A9"), thickness: 0.22pt, dash: "densely-dotted")
#let r15 = (paint: rgb("#BF8B79"), thickness: 0.3pt, dash: "dashed")
#let r30 = 0.45pt + rgb("#9A5843")

#let mark = rgb("#23282E")
#let ink = rgb("#3C424A")
#let blue = rgb("#2F6E9B")
#let rust = rgb("#9A5843")

// ---------------------------------------------------------------- helpers ---
#let polar(r, a) = (cx + r * calc.cos(a), cy - r * calc.sin(a))

#let at(x, y, body) = place(top + left, dx: x - 7mm, dy: y - 3mm, box(
  width: 14mm,
  height: 6mm,
  align(center + horizon, body),
))

#let tag(x, y, body) = at(x, y, box(fill: white, inset: (x: 0.7mm, y: 0.35mm), body))

// n is millimetres from the origin, so accents stay symmetric about it
#let grid-weight(n) = {
  let d = calc.abs(n)
  if calc.rem(d, 50) == 0 { g50 } else if calc.rem(d, 10) == 0 { g10 } else if calc.rem(d, 5) == 0 { g5 } else { g1 }
}

// signed label: −8 / 0 / +8
#let signed(v) = if v > 0 { "+" + str(v) } else if v < 0 { "−" + str(-v) } else { "0" }

#block(width: page-w, height: page-h, {
  // ------------------------------------------------------------ 5 mm grid ---
  for n in range(nx0, nx1 + 1) {
    place(top + left, dx: cx + n * 1mm, dy: oy, line(
      start: (0mm, 0mm),
      end: (0mm, field-h),
      stroke: grid-weight(n),
    ))
  }
  for m in range(my0, my1 + 1) {
    place(top + left, dx: ox, dy: cy + m * 1mm, line(
      start: (0mm, 0mm),
      end: (field-w, 0mm),
      stroke: grid-weight(m),
    ))
  }

  // ------------------------------------------------------- cartesian axes ---
  place(top + left, line(start: (ox, cy), end: (ox + field-w, cy), stroke: 0.5pt + mark))
  place(top + left, line(start: (cx, oy), end: (cx, oy + field-h), stroke: 0.5pt + mark))

  // ---------------------------------------------------------- radial rays ---
  // 1° ticks live in the rim band only: at r = 78 mm neighbours are 1.36 mm
  // apart, while full-length 1° rays would collapse into ink near the centre.
  for i in range(0, 360) {
    if calc.rem(i, 5) != 0 {
      place(top + left, line(start: polar(78mm, i * 1deg), end: polar(ring-max, i * 1deg), stroke: r1))
    }
  }
  for i in range(0, 72) {
    if calc.rem(i, 18) != 0 {  // 0 / 90 / 180 / 270 are drawn as the axes
      let a = i * 5deg
      let s = if calc.rem(i, 6) == 0 { r30 } else if calc.rem(i, 3) == 0 { r15 } else { r5 }
      place(top + left, line(start: polar(0mm, a), end: polar(ring-max, a), stroke: s))
    }
  }

  // ----------------------------------------------------- concentric rings ---
  for i in range(1, 81) {
    let r = i * 1mm
    let s = if calc.rem(i, 25) == 0 or i == 80 { c-maj } else if calc.rem(i, 5) == 0 { c5 } else { c1 }
    place(top + left, dx: cx - r, dy: cy - r, circle(radius: r, stroke: s, fill: none))
  }

  // --------------------------------------------------------- origin mark ---
  place(top + left, dx: cx - 0.6mm, dy: cy - 0.6mm, circle(radius: 0.6mm, fill: mark, stroke: none))

  // ------------------------------------------------------ angle labelling ---
  for i in range(0, 24) {
    let p = polar(label-r, i * 15deg)
    tag(p.at(0), p.at(1))[#text(size: 5.5pt, fill: rust)[#{ i * 15 }°]]
  }

  // ----------------------------------------------------- radius labelling ---
  for r in (25, 50, 75, 80) {
    tag(cx + 7mm, cy - r * 1mm + 2.5mm)[#text(size: 5.5pt, fill: blue)[R#r]]
  }

  // ------------------------------------------------------------ fiducials ---
  // centres (30, 30) (180, 30) (30, 265) (180, 265) -> 150 x 235 mm
  for fx in (30mm, 180mm) {
    for fy in (30mm, 265mm) {
      place(top + left, dx: fx - 3mm, dy: fy - 3mm, rect(width: 6mm, height: 6mm, fill: mark, stroke: none))
      place(top + left, dx: fx - 1.1mm, dy: fy - 1.1mm, circle(radius: 1.1mm, fill: white, stroke: none))
      place(top + left, dx: fx - 0.35mm, dy: fy - 0.35mm, circle(radius: 0.35mm, fill: mark, stroke: none))
    }
  }

  // ---------------------------------------------------------------- ruler ---
  let rx = 55mm // 55 .. 155 mm
  let ry = 245mm // baseline
  place(top + left, line(start: (rx, ry), end: (rx + 100mm, ry), stroke: 0.5pt + mark))
  for i in range(0, 101) {
    let h = if calc.rem(i, 10) == 0 { 3mm } else if calc.rem(i, 5) == 0 { 2mm } else { 1mm }
    place(top + left, line(
      start: (rx + i * 1mm, ry),
      end: (rx + i * 1mm, ry - h),
      stroke: 0.35pt + mark,
    ))
  }
  for i in range(0, 11) {
    tag(rx + i * 10mm, ry - 5.5mm)[#text(size: 5.5pt, fill: ink)[#{ i * 10 }]]
  }
  for i in range(0, 10) {
    place(top + left, dx: rx + i * 10mm, dy: ry + 1mm, rect(
      width: 10mm,
      height: 2.5mm,
      fill: if calc.even(i) { mark } else { white },
      stroke: 0.25pt + mark,
    ))
  }
  tag(rx + 50mm, ry + 7.5mm)[#text(size: 5.5pt, fill: ink)[100 mm]]

  // ------------------------------ signed cm scale, zero at the polar origin ---
  // +/-9 and +13 would land on the frame itself, so they are left implicit
  // nudged 3 mm off its own line so the line never crosses the digits;
  // j = 0 is left out because the 180° label already sits there
  for i in range(-8, 9) {
    tag(cx + i * 10mm + 3.4mm, oy + 3.4mm)[#text(size: 6.5pt, fill: ink)[#signed(i)]]
  }
  for j in range(-13, 13) {
    if j != 0 {
      tag(ox + 5mm, cy - j * 10mm + 3.2mm)[#text(size: 6.5pt, fill: ink)[#signed(j)]]
    }
  }

  // ------------------------------------------------------ frame and notes ---
  place(top + left, dx: ox, dy: oy, rect(width: field-w, height: field-h, stroke: frame, fill: none))

  place(top + left, dx: 40mm, dy: 274mm, box(fill: white, inset: (x: 1mm, y: 0.6mm))[
    #text(size: 4.5pt, fill: ink)[
      field 180 × 265 mm · grid 1 mm · rings Δ1 mm r 1–80 · rays Δ5° + 1° rim ticks · fiducials 150 × 235 mm · origin (0,0) at sheet (105, 145) mm, x→right +, y→up +
    ]
  ])
})
