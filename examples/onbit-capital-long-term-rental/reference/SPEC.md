# 온빛캐피탈 장기렌트 견적서 — pixel spec

Ground truth: `original.png` (595×831, A4 @ 72 dpi, bottom edge clipped). At 72 dpi
**1 px == 1 pt**, so every number below can be used verbatim in the Typst source.

The example ships under the invented name 온빛캐피탈 (Onbit Capital); the ground
truth is a real Hana Capital quotation, kept only as the calibration target.
Every measurement below still describes it.

## Canvas

- A4 portrait. Every measurement below is the *calibrated* geometry, which
  matches the reference at `margin: (left: 16pt, right: 18pt, top: 3.5pt,
  bottom: 3pt)` and `print-scale: 100%`.
- The shipped file uses `print-scale: 92%` with `margin: (x: 13.75mm,
  top: 13.7mm, bottom: 12mm)`, giving an ink box of 183.3 × 268.1 mm centred
  with 13.4 mm side and 14.5 mm top/bottom margins. Set the two values back to
  reproduce the reference pixel for pixel.
- The margin is sized for a shifted print, not just for the unprintable border.
  Desk printers reserve 4–5 mm, and some drivers align the page to that border
  rather than to the sheet, moving everything ~6 mm down and right. An 8 mm
  margin left only 2 mm of slack after such a shift and clipped the last notice
  line mid-glyph; 13.4 mm survives it.
- PNG export carries a `pHYs` chunk (see `with_png_density` in `src/engine.rs`).
  Without it, viewers assume 96 dpi and print the 144 ppi page at 315 × 446 mm.
- Content column: x 16…577 (561 pt wide); ink runs from y≈2 down to y≈833
- Font: Noto Sans KR. Typst line box is ≈0.724 em, so `leading = pitch − 0.724·size`.

## Colors (sampled)

| Token | Hex | Use |
| --- | --- | --- |
| ink | `#222222` | body copy |
| title-ink | `#1A1A1A` | title, section squares |
| teal | `#007F6B` | title word `온빛캐피탈`, logo ring and word |
| logo-gold | `#E39A2B` | dot in the logo ring gap |
| teal-dark | `#019377` | contract accent label cells |
| teal-light | `#D7EEE6` | contract label cells, 월 납입액 value cell |
| panel | `#F5F6F6` | insurance / documents / maintenance header cells |
| money-red | `#A83B45` | vehicle total, monthly value, first notice |
| rule | `#A2A2A2` | 0.9 pt inner hairlines (ink ≈ 80 per gridline) |
| edge | `#8A8A8A` | 1.2 pt table outer border (ink ≈ 137) |
| edge-strong | `#7C7C7C` | 1.3 pt contract table outer border (ink ≈ 175) |
| mint rule | `#B9CEC3` | 2.6 pt rule above the vehicle grid (y 89) |
| header rules | `#1F1F1F` / `#8D8D8D` | VIP underline (x 0…86) / date underline (x 241…561) |

## Type sizes

| Element | pt |
| --- | --- |
| title | 18.6 bold |
| logo word | 15.5 bold (mark 29 pt box) |
| VIP / 고객님 / 견적일자 / date | 12 bold / 11 / 10 / 10.5 |
| vehicle label / value / price / total | 9 bold / 8.5 / 8.8 / 9.2 bold |
| section title | 10.2 bold, 8 pt square + 6 pt gutter |
| contract label + value | 10 |
| contract table 2 (labels / values) | 9.3 / 9.4 |
| insurance & documents label / value | 8 bold / 8.3 |
| maintenance grid | 8.4 |
| ※ footnotes | 8.2 |
| notices | 8.5 |

## Weights

The renderer only embeds `NotoSansKR-Regular.otf`, so `weight: "bold"` resolves
back to the regular face and is a no-op. Weight is reproduced with glyph strokes
instead; the ladder below was fitted to the ink mass measured in `original.png`
(mass ≈ 1.04 + 12·stroke_em relative to unstroked text).

| Level | Stroke | Applied to |
| --- | --- | --- |
| — | none | mint / gray label cells, 모델·색상·옵션 labels, `56%` |
| w1 | 0.016 em | maintenance header, car disclaimer |
| 0.020 em | section titles |
| w2 | 0.026 em | 고객님, date, option & color lines, prices, insurance values, footnotes |
| w3 | 0.036 em | teal accent labels, maintenance body, documents values, notices |
| 0.044 em | 만기 인수가격 value |
| w4 | 0.050 em | title, logo word, `VIP` |
| w5 | 0.058 em | contract values, 입금 계좌 |
| w6 | 0.068 em | model name, vehicle total |

Gridline weight matters as much as glyph weight: the reference rules carry about
2.5× the ink of a 0.7 pt `#D8D8D8` hairline, and table edges about 4×.

## Column geometry (content-relative)

- vehicle block: left column 392 pt, labels indented 16 pt, values at 42 pt,
  price right-aligned at 392 pt; the car silhouette is 118 × 63 pt at page
  x 441…558, y 106…169 (`seltos.png` is cropped to the silhouette, so it is
  placed with `pad(left: 30.5pt, right: 17.8pt)`), note right-aligned
- contract tables: label column 275 pt (mint ends at x 291)
- insurance / documents: label column 79 pt
- maintenance: 123.8 / 73 / 72.9 / 72.9 / 73 / 72 pt, then the remainder —
  the reference columns are not exactly equal

## Vertical landmarks (page y)

| y | element |
| --- | --- |
| 2…31 | title row (logo mark 474…500) |
| 54…65 | VIP / 고객님 / 견적일자 row, underline at 71 |
| 89 | mint rule; the spec grid starts 7.3 pt below it, not flush |
| 96 / 115.6 / 147.8 / 257 | vehicle row boundaries (heights 18.8 / 32.2 / 109.4) |
| 260…271 | vehicle total |
| 299…512 | contract table 1 rows 23.5 / 22.6 / 22.2 / 23.4 / 22.3 / 21.3, accent row 24.9; 7.7 pt split; table 2 rows 23.7 / 21.4 |
| 537…579 | insurance table (14 / 14 / 14.4) |
| 604…646 | maintenance table (14.5 / 14.5 / 14) |
| 684…739 | documents table (15 / 14 / 26.5) |
| 776 / 792 / 808 / 822 | notice lines (15.3 pt pitch) |

Line pitch is 13 pt inside the vehicle option list and 15.3 pt in the notices.

## Layout notes

1. Title reads teal `온빛캐피탈` + near-black `장기렌트 견적서`; the mark
   (`onbit-logo.svg`, an open teal ring with a gold dot in the gap) plus a teal
   wordmark sit flush right in a 29 pt box with a 2 pt gutter.
2. `VIP` is centered over a black 86 pt underline; the date underline is a light
   gray hairline that starts under `견적일자`.
3. Vehicle grid: bold labels vertically centered, stacked option lines, car crop
   on the right with a gray disclaimer beneath it.
4. Contract: mint label column, white values, last three labels dark teal with
   white text. 월 납입액 sits on a mint value cell with red text and is separated
   from the 초기납입비용 / 입금 계좌 pair by a 7.7 pt white gap. Contract table 1
   sets its text 1 pt below the cell centre (`text(baseline: 1pt)`); table 2 does
   not.
5. Insurance / documents: gray labels, left-aligned values, no outer vertical
   borders — only the label/value divider and the horizontal hairlines.
6. Maintenance: gray header row, `Self (자가 정비)` / `Special (정비 지원 서비스)`.
7. Notices: open circles; first item red, including the bold
   `(견적유효기간은 작성일로부터 14일 이내)` continuation line.
