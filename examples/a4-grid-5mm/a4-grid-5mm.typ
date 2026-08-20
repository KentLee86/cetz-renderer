// A4 5 mm graph grid.
//   5 mm  light hairline
//  10 mm  medium line
//  50 mm  heavy line
// Centimetre labels run along the top and left edges. The dashed rectangle marks
// a 5 mm inset — the border a typical desk printer cannot reach.

#set page(paper: "a4", margin: 0pt, fill: white)
#set text(font: "Noto Sans KR", size: 5pt, fill: rgb("#8A9199"))

#let page-w = 210mm
#let page-h = 297mm
#let step = 5mm

#let minor = 0.2pt + rgb("#CBD0D6")
#let mid = 0.35pt + rgb("#9AA2AA")
#let major = 0.6pt + rgb("#59616A")
#let frame = 0.8pt + rgb("#3C424A")
#let safe = (paint: rgb("#C0563F"), thickness: 0.4pt, dash: "dashed")

#let weight-for(i) = {
  if calc.rem(i, 10) == 0 { major } else if calc.rem(i, 2) == 0 { mid } else { minor }
}

#let cols = 42 // 210 mm / 5 mm
#let rows = 59 // 297 mm / 5 mm, last full line at 295 mm

#block(width: page-w, height: page-h, {
  // vertical lines
  for i in range(0, cols + 1) {
    place(top + left, dx: i * step, line(
      start: (0mm, 0mm),
      end: (0mm, page-h),
      stroke: weight-for(i),
    ))
  }

  // horizontal lines
  for i in range(0, rows + 1) {
    place(top + left, dy: i * step, line(
      start: (0mm, 0mm),
      end: (page-w, 0mm),
      stroke: weight-for(i),
    ))
  }

  // printer safe area
  place(top + left, dx: 5mm, dy: 5mm, rect(
    width: page-w - 10mm,
    height: page-h - 10mm,
    stroke: safe,
    fill: none,
  ))

  // page frame
  place(top + left, rect(width: page-w, height: page-h, stroke: frame, fill: none))

  // centimetre labels: top edge
  for i in range(1, int(cols / 2) + 1) {
    place(top + left, dx: i * 10mm + 0.7mm, dy: 0.7mm)[#text(str(i))]
  }

  // centimetre labels: left edge
  for i in range(1, int(rows / 2) + 1) {
    place(top + left, dx: 0.7mm, dy: i * 10mm + 0.7mm)[#text(str(i))]
  }

  // corner note, on an opaque patch so it stays legible over the grid
  place(bottom + right, dx: -6mm, dy: -6.5mm, box(
    fill: white,
    inset: (x: 1.2mm, y: 0.6mm),
    text(size: 4.5pt)[A4 210 × 297 mm · 5 mm grid · dashed = 5 mm printer safe area],
  ))
})
