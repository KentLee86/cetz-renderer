// Layout calibrated against reference/original.png (595x831 px @ 72 dpi, so 1 px == 1 pt).
//
// The reference runs edge to edge (1.9 mm top margin), which a desk printer
// cannot reproduce. Everything below keeps the calibrated geometry; the whole
// body is then scaled down so it clears the unprintable border. Set
// `print-scale` to 100% and the page margins to
// `(left: 16pt, right: 18pt, top: 3.5pt, bottom: 3pt)` for a pixel-exact
// reproduction of the reference.
//
// The 14 mm margin is deliberate slack, not taste: desk printers reserve a
// 4-5 mm unprintable border and some drivers align the page to that border
// instead of the sheet, shifting everything ~6 mm down and right. 14 mm
// survives that shift; the earlier 8 mm did not (the last notice line was
// clipped mid-glyph).
#let print-scale = 92%
#let content-width = 562.28pt // reference content column: 595.28pt - 16pt - 18pt

#set page(paper: "a4", margin: (x: 13.75mm, top: 13.7mm, bottom: 12mm), fill: white)
#show: body => scale(
  x: print-scale,
  y: print-scale,
  origin: top + left,
  reflow: true,
  block(width: content-width, body),
)
#set text(font: "Noto Sans KR", size: 8.5pt, fill: rgb("#222222"), lang: "ko")
#set par(leading: 6.85pt, spacing: 0pt)

#let teal = rgb("#007F6B")
#let teal-dark = rgb("#019377")
#let teal-light = rgb("#D7EEE6")
#let panel = rgb("#F5F6F6")
#let money-red = rgb("#A83B45")
#let ink = rgb("#222222")
#let title-ink = rgb("#1A1A1A")
#let muted = rgb("#5A5A5A")
// Rule weights are matched to the ink measured per gridline in original.png:
// inner hairlines ~80, table edges ~137, contract table edge ~175.
#let rule = rgb("#A2A2A2")
#let hair = 0.9pt + rule
#let edge = 1.2pt + rgb("#8A8A8A")
#let edge-strong = 1.3pt + rgb("#7C7C7C")
#let block-width = 392pt

// Only NotoSansKR-Regular is embedded in the renderer, so `weight: "bold"` is a
// no-op. These stroke widths reproduce the reference weights; each level was
// calibrated against the ink mass measured in original.png.
#let w1 = 0.016em // slight
#let w2 = 0.026em // body emphasis
#let w3 = 0.036em // semibold
#let w4 = 0.050em // bold
#let w5 = 0.058em // heavy
#let w6 = 0.068em // extra heavy

#let customer-grade = "VIP"
#let quote-date = "2026-08-19"
#let model-name = "기아 더 올 뉴 셀토스 HEV 2026년형 가솔린 1.6 (실효세율 조정) 프레스티지"
#let model-price = "33,550,000 원"
#let color-lines = ("외장 : 스노우 화이트 펄(SWP)", "내장 : 그레이")
#let color-price = "80,000 원"
#let option-lines = (
  "빌트인 캠 2 플러스",
  "12.3인치 클러스터",
  "스마트 커넥트",
  "드라이브 와이즈",
  "모니터링",
  "헤드업 디스플레이",
  "컴포트",
  "실내 V2L",
)
#let option-price = "6,090,000 원"
#let vehicle-total = "39,720,000 원"
#let term-months = "60개월"
#let maintenance-plan = "Self"
#let prepay = "0 원"
#let deposit = "0 원"
#let mileage = "20,000 km"
#let residual-rate = "56%"
#let residual-price = "22,243,200 원"
#let monthly = "562,870 원"
#let initial-cost = "0 원"
#let bank-account = "온빛은행 591-900055-17937 / 예금주 : 온빛캐피탈(주)"

// ---------------------------------------------------------------- header ---

#grid(
  columns: (1fr, auto),
  align: (left + horizon, right + horizon),
  text(size: 18.6pt)[
    #text(fill: teal, stroke: w4 + teal)[온빛캐피탈] #text(fill: title-ink, stroke: w4 + title-ink)[장기렌트 견적서]
  ],
  grid(
    columns: (29pt, auto),
    column-gutter: 2pt,
    align: (center + horizon, left + horizon),
    box(width: 29pt, height: 29pt)[
      #image("onbit-logo.svg", width: 100%, height: 100%, fit: "contain")
    ],
    text(size: 15.5pt, fill: teal, stroke: w4 + teal)[온빛캐피탈],
  ),
)

#v(23pt)
#grid(
  columns: (86pt, 8pt, 162pt, 56pt, 58pt, 1fr),
  align: (center + horizon, left, left + horizon, left + horizon, left + horizon, left),
  text(size: 12pt, fill: title-ink, stroke: w4 + title-ink, customer-grade),
  [],
  text(size: 11pt, fill: rgb("#333333"), stroke: w2 + rgb("#333333"))[고객님],
  text(size: 10pt, fill: muted, stroke: w1 + muted)[견적일자],
  text(size: 10.5pt, fill: title-ink, stroke: w2 + title-ink, quote-date),
  [],
)
#v(7.1pt)
#grid(
  columns: (86pt, 155pt, 1fr),
  line(length: 100%, stroke: 1pt + rgb("#1F1F1F")),
  [],
  line(length: 100%, stroke: 0.7pt + rgb("#8D8D8D")),
)

// --------------------------------------------------------------- vehicle ---

#v(18.3pt)
#line(length: 100%, stroke: 2.6pt + rgb("#B9CEC3"))
#v(7.3pt)
#grid(
  columns: (block-width, 1fr),
  align: (left + top, center + top),
  [
    #table(
      columns: (16pt, 26pt, 1fr, auto),
      rows: (18.8pt, 32.2pt, 109.4pt),
      inset: 0pt,
      align: (left + horizon, left + horizon, left + horizon, right + horizon),
      stroke: (x, y) => (top: none, bottom: hair, left: none, right: none),

      [], text(size: 9pt, fill: title-ink, stroke: w1 + title-ink)[모델],
      text(size: 8.5pt, stroke: w6 + ink, model-name),
      text(size: 8.8pt, stroke: w2 + ink, model-price),

      [], text(size: 9pt, fill: title-ink)[색상],
      text(size: 8.5pt, stroke: w2 + ink)[#color-lines.at(0)#linebreak()#color-lines.at(1)],
      text(size: 8.8pt, stroke: w2 + ink, color-price),

      [], text(size: 9pt, fill: title-ink)[옵션],
      text(size: 8.5pt, stroke: w2 + ink, option-lines.map(l => [#l]).join([#linebreak()])),
      text(size: 8.8pt, stroke: w2 + ink, option-price),
    )
    #v(5.1pt)
    #align(right, text(size: 9.2pt, fill: money-red, stroke: w6 + money-red, vehicle-total))
  ],
  [
    #v(8.1pt)
    #pad(left: 30.5pt, right: 17.8pt, image("seltos.png", width: 100%))
    #v(14.5pt)
    #align(right, text(size: 7pt, fill: muted, stroke: w1 + muted)[※ 위 이미지는 실제 판매모델과 다를 수 있습니다.])
  ],
)

// ------------------------------------------------------------- structure ---

#let section-title(body, before: 12pt, after: 3pt) = {
  v(before)
  grid(
    columns: (8pt, 6pt, auto),
    align: (left + horizon, left, left + horizon),
    box(width: 8pt, height: 8pt, fill: title-ink),
    [],
    text(size: 10.2pt, fill: title-ink, stroke: 0.020em + title-ink, body),
  )
  v(after)
}

#let label-cell(body, fill: teal-light, color: title-ink, size: 10pt, w: 0pt) = table.cell(
  fill: fill,
  align: center + horizon,
)[#text(size: size, fill: color, stroke: if w == 0pt { none } else { w + color }, body)]

#let value-cell(
  body,
  fill: white,
  color: ink,
  size: 10pt,
  w: 0.058em,
  align: right + horizon,
  inset-x: 3pt,
) = table.cell(
  fill: fill,
  inset: (x: inset-x, y: 0pt),
  align: align,
)[#text(size: size, fill: color, stroke: if w == 0pt { none } else { w + color }, body)]

#let split-stroke(rows, outer: edge) = (x, y) => (
  left: if x == 1 { hair } else { none },
  right: none,
  top: if y == 0 { outer } else { hair },
  bottom: if y == rows - 1 { outer } else { hair },
)

// -------------------------------------------------------- contract terms ---

#section-title(before: 19.5pt)[계약 조건]

#[
#set text(baseline: 1pt)
#table(
  columns: (275pt, 1fr),
  rows: (23.5pt, 22.6pt, 22.2pt, 23.4pt, 22.3pt, 21.3pt, 24.9pt),
  inset: (x: 4pt, y: 0pt),
  stroke: split-stroke(7, outer: edge-strong),
  label-cell[계약기간], value-cell(term-months),
  label-cell[정비상품], value-cell(maintenance-plan),
  label-cell[선납금], value-cell(prepay),
  label-cell[보증금], value-cell(deposit),
  label-cell[약정거리(年)], value-cell(mileage),
  label-cell[만기 인수가격],
  table.cell(fill: white, inset: (x: 3pt, y: 0pt), align: horizon)[
    #grid(
      columns: (1fr, auto),
      align: (left + horizon, right + horizon),
      text(size: 9pt, fill: muted, stroke: w2 + muted, residual-rate),
      text(size: 10pt, stroke: 0.044em + ink, residual-price),
    )
  ],
  label-cell([월 납입액(부가세포함)], fill: teal-dark, color: white, w: w3),
  value-cell(monthly, fill: teal-light, color: money-red),
)
]

#v(7.7pt)

#table(
  columns: (275pt, 1fr),
  rows: (23.7pt, 21.4pt),
  inset: (x: 4pt, y: 0pt),
  stroke: split-stroke(2, outer: edge-strong),
  label-cell([초기납입비용(선납금+보증금)], fill: teal-dark, color: white, size: 9.3pt, w: w3),
  value-cell(initial-cost, size: 9.4pt),
  label-cell([입금 계좌], fill: teal-dark, color: white, size: 9.3pt, w: w3),
  value-cell(bank-account, size: 9.4pt, align: left + horizon, inset-x: 5pt),
)

// ------------------------------------------------------- insurance terms ---

#let panel-row(label, value, w: w3) = (
  label-cell(label, fill: panel, size: 8pt),
  value-cell(value, size: 8.3pt, w: w, align: left + horizon, inset-x: 7pt),
)

#section-title(before: 13.65pt)[보험 조건]

#table(
  columns: (79pt, 1fr),
  rows: (14pt, 14pt, 14.4pt),
  inset: (x: 4pt, y: 0pt),
  stroke: split-stroke(3),
  ..panel-row([운전연령], [만 26세 이상 \~ 만 75세 이하], w: w2),
  ..panel-row([의무가입], [대인배상 I, 대인배상 II, 무보험차상해(최고액 2억), 긴급출동], w: w2),
  ..panel-row([필수가입], [대물 : 1억원, 자손 : 1억원, 자차(자기부담금) : 30만원], w: w2),
)

// ----------------------------------------------------- maintenance terms ---

#let grid-cell(body, fill: white, w: w3) = table.cell(
  fill: fill,
  align: center + horizon,
)[#text(size: 8.4pt, fill: ink, stroke: if w == 0pt { none } else { w + ink }, body)]

#let foot-note(body) = {
  v(3pt)
  text(size: 8.2pt, fill: muted, stroke: w2 + muted, body)
}

#section-title(before: 13.55pt)[정비 조건]

#table(
  columns: (123.8pt, 73pt, 72.9pt, 72.9pt, 73pt, 72pt, 1fr),
  rows: (14.5pt, 14.5pt, 14pt),
  inset: (x: 2pt, y: 0pt),
  stroke: (x, y) => (
    left: if x == 0 { none } else { hair },
    right: none,
    top: if y == 0 { edge } else { hair },
    bottom: if y == 2 { edge } else { hair },
  ),
  grid-cell([상품명(정비구분)], fill: panel, w: w1),
  grid-cell([순회점검], fill: panel, w: w1),
  grid-cell([소모품교환], fill: panel, w: w1),
  grid-cell([타이어], fill: panel, w: w1),
  grid-cell([대차서비스], fill: panel, w: w1),
  grid-cell([고장수리], fill: panel, w: w1),
  grid-cell([법정검사], fill: panel, w: w1),
  grid-cell([Self (자가 정비)]),
  grid-cell([X]), grid-cell([X]), grid-cell([X]), grid-cell([X]), grid-cell([X]), grid-cell([O]),
  grid-cell([Special (정비 지원 서비스)]),
  grid-cell([2개월 1회]), grid-cell([O]), grid-cell([O]), grid-cell([O]), grid-cell([O]), grid-cell([O]),
)
#foot-note[※ 대차서비스는 차량 입고하여 수리 시 수리시간이 8시간을 초과하는 경우에만 제공]

// ----------------------------------------------------- required documents ---

#section-title(before: 16.7pt)[구비서류]

#table(
  columns: (79pt, 1fr),
  rows: (15pt, 14pt, 26.5pt),
  inset: (x: 4pt, y: 0pt),
  stroke: split-stroke(3),
  ..panel-row([개인], [운전면허증 사본 / 재직증명서 / 소득금액증명원 / 재산세과세표준증명원 / 자격증 사본 (전문직 한정)]),
  ..panel-row([개인사업자], [운전면허증 사본 / 사업자등록증 사본 / 부가세과세표준증명원]),
  ..panel-row(
    [법인사업자],
    [#set par(leading: 7pt)
      사업자등록증 사본 / 법인주주명부 / 법인등기부등본 / 법인인감증명서 / 최근 2개년도 재무제표 / #linebreak()
      자동이체통장 사본 ※대표이사 연대보증 입보 필수],
  ),
)
#foot-note[※ 모든 원본서류는 계약체결 시점 기준, 3개월 이내 발급분만 유효합니다.]

// ------------------------------------------------------------- notices ---

#section-title(before: 16pt, after: 6pt)[안내 사항]

#block[
  #set par(leading: 9.2pt)
  #set text(size: 8.5pt, stroke: w3 + ink)
  #text(fill: money-red, stroke: w3 + money-red)[○ 상기 견적은 차량가격의 변동 및 렌트조건에 따라 변경될 수 있으며, 렌트계약 체결 시 확정됩니다.]
  #linebreak()
  #h(11pt)#text(fill: money-red, stroke: w3 + money-red)[(견적유효기간은 작성일로부터 14일 이내)]
  #linebreak()
  ○ 상기 견적에 언급되지 않은 유지관리서비스 항목과 발생비용은 고객 부담조건입니다.
  #linebreak()
  ○ 차량 반납 시 주행거리 및 차량상태에 따라 감가 금액이 발생할 수 있습니다.
]
