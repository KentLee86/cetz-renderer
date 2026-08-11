#import "protocol-components.typ": *

#set page(
  paper: "a4",
  margin: (x: 18mm, top: 15mm, bottom: 14mm),
  fill: rgb("#f8fafc"),
  header: context {
    if counter(page).get().first() > 1 {
      align(right, text(size: 7pt, fill: muted)[LUMALINK UART PROTOCOL · DEMO SPECIFICATION])
    }
  },
  footer: context {
    grid(
      columns: (1fr, auto),
      text(size: 6.5pt, fill: muted)[CeTZ Renderer · Serial protocol document demo],
      text(size: 6.5pt, fill: muted)[#counter(page).display("1 / 2")],
    )
  },
)
#set text(font: "Noto Sans KR", size: 9pt, fill: ink, lang: "ko")
#set par(justify: true, leading: 0.65em)

#block(
  width: 100%,
  inset: 15pt,
  radius: 8pt,
  fill: rgb("#102b4e"),
)[
  #grid(
    columns: (1fr, auto),
    align: (left + horizon, right + horizon),
    [
      #text(size: 9pt, weight: "bold", fill: rgb("#72c2f1"))[DEMO SPECIFICATION · REV 1.0]
      #v(7pt)
      #text(size: 25pt, weight: "bold", fill: white)[LumaLink 시리얼 통신]
      #linebreak()
      #text(size: 15pt, fill: rgb("#d8ebf8"))[LED 컨트롤러 패킷 설명서]
      #v(9pt)
      #text(size: 8pt, fill: rgb("#afc9dc"))[간결한 바이너리 프레임 · 요청/응답 방식 · XOR 무결성 검사]
    ],
    box(
      width: 52pt,
      height: 52pt,
      radius: 10pt,
      fill: rgb("#1769aa"),
      align(center + horizon)[
        #text(size: 10pt, weight: "bold", fill: white)[UART]
        #linebreak()
        #text(size: 7pt, fill: rgb("#cde8fa"))[BINARY]
      ],
    ),
  )
]

#v(10pt)
#section-title("01", "통신 사양", subtitle: "호스트가 명령을 전송하고 장치가 동일 SEQ로 응답합니다.")

#grid(
  columns: (1fr, 1fr, 1fr, 1fr),
  gutter: 6pt,
  ..(
    ("115200", "Baud rate"),
    ("8N1", "Data · Parity · Stop"),
    ("LSB first", "Bit order"),
    ("50 ms", "Response timeout"),
  ).map(item => block(
    inset: 8pt,
    radius: 5pt,
    fill: white,
    stroke: 0.7pt + line,
  )[
    #text(size: 12pt, weight: "bold", fill: blue, item.first())
    #linebreak()
    #text(size: 6.5pt, fill: muted, item.last())
  ]),
)

#v(10pt)
#section-title("02", "공통 프레임", subtitle: "모든 숫자는 16진수 1 byte이며 다중 바이트 값은 Little Endian입니다.")

#packet-frame(
  "기본 패킷 레이아웃",
  (
    (value: "AA", label: "SOF · 1 B", role: "sof"),
    (value: "LEN", label: "길이 · 1 B", role: "length"),
    (value: "CMD", label: "명령 · 1 B", role: "command"),
    (value: "SEQ", label: "순번 · 1 B", role: "sequence"),
    (value: "DATA…", label: "페이로드 · N B", role: "payload"),
    (value: "CHK", label: "XOR · 1 B", role: "checksum"),
  ),
)

#parameter-table((
  (name: "SOF", size: "1 B", range: "0xAA", description: "프레임 시작을 알리는 고정 바이트"),
  (name: "LEN", size: "1 B", range: "0x02–0xFF", description: "CMD + SEQ + PAYLOAD의 바이트 수"),
  (name: "CMD", size: "1 B", range: "0x00–0x7F", description: "요청 명령 코드, 응답은 CMD | 0x80"),
  (name: "SEQ", size: "1 B", range: "0x00–0xFF", description: "요청과 응답을 연결하는 순환 번호"),
  (name: "PAYLOAD", size: "N B", range: "가변", description: "명령별 파라미터 또는 응답 데이터"),
  (name: "CHK", size: "1 B", range: "XOR", description: "LEN부터 PAYLOAD 마지막 바이트까지 XOR"),
))

#v(8pt)
#grid(
  columns: (1fr, 1fr),
  gutter: 7pt,
  note-box("LEN 계산", [SOF, LEN, CHK는 길이에 포함하지 않습니다. 최소값은 CMD와 SEQ만 포함한 `0x02`입니다.]),
  note-box("CHK 계산", [`CHK = LEN ⊕ CMD ⊕ SEQ ⊕ PAYLOAD[0..N]`이며 수신기는 계산 결과가 다르면 패킷을 폐기합니다.], tone: "warning"),
)

#v(10pt)
#section-title("03", "응답과 오류", subtitle: "응답 CMD는 요청 CMD의 최상위 비트를 1로 설정합니다.")

#grid(
  columns: (1fr, 1fr, 1fr),
  gutter: 6pt,
  ..(
    ("00", "OK", "명령 정상 처리", green),
    ("01", "BAD_CMD", "지원하지 않는 명령", amber),
    ("02", "BAD_VALUE", "파라미터 범위 오류", red),
  ).map(item => block(inset: 7pt, radius: 4pt, fill: white, stroke: 0.7pt + line)[
    #text(size: 10pt, weight: "bold", fill: item.at(3), item.at(0))
    #h(5pt)
    #text(size: 7.5pt, weight: "bold", fill: ink, item.at(1))
    #linebreak()
    #text(size: 6.5pt, fill: muted, item.at(2))
  ]),
)

#pagebreak()

#section-title("04", "명령 상세", subtitle: "반복되는 명령 설명은 command-card 함수와 데이터 인자로 생성됩니다.")

#command-card(
  "SET_BRIGHTNESS",
  "CMD 0x10",
  [LED 전체 밝기 설정],
  (
    (value: "AA", label: "SOF", role: "sof"),
    (value: "03", label: "LEN", role: "length"),
    (value: "10", label: "CMD", role: "command"),
    (value: "01", label: "SEQ", role: "sequence"),
    (value: "64", label: "밝기 100", role: "payload"),
    (value: "76", label: "CHK", role: "checksum"),
  ),
  (
    (value: "AA", label: "SOF", role: "sof"),
    (value: "03", label: "LEN", role: "length"),
    (value: "90", label: "RSP CMD", role: "command"),
    (value: "01", label: "SEQ", role: "sequence"),
    (value: "00", label: "STATUS OK", role: "success"),
    (value: "92", label: "CHK", role: "checksum"),
  ),
  (
    (name: "brightness", size: "1 B", range: "0–100", description: "0은 소등, 100은 최대 밝기"),
    (name: "status", size: "1 B", range: "0x00–0x02", description: "응답 처리 결과 코드"),
  ),
  note: [설정값은 즉시 적용됩니다. 범위를 벗어나면 `BAD_VALUE(0x02)`를 반환하고 이전 밝기를 유지합니다.],
)

#v(9pt)

#command-card(
  "GET_STATUS",
  "CMD 0x20",
  [전원·밝기·온도 상태 조회],
  (
    (value: "AA", label: "SOF", role: "sof"),
    (value: "02", label: "LEN", role: "length"),
    (value: "20", label: "CMD", role: "command"),
    (value: "02", label: "SEQ", role: "sequence"),
    (value: "20", label: "CHK", role: "checksum"),
  ),
  (
    (value: "AA", label: "SOF", role: "sof"),
    (value: "05", label: "LEN", role: "length"),
    (value: "A0", label: "RSP CMD", role: "command"),
    (value: "02", label: "SEQ", role: "sequence"),
    (value: "01", label: "전원 ON", role: "success"),
    (value: "64", label: "밝기 100", role: "payload"),
    (value: "2A", label: "온도 42°C", role: "payload"),
    (value: "E8", label: "CHK", role: "checksum"),
  ),
  (
    (name: "power", size: "1 B", range: "0 / 1", description: "0: OFF, 1: ON"),
    (name: "brightness", size: "1 B", range: "0–100", description: "현재 적용 중인 밝기"),
    (name: "temperature", size: "1 B", range: "0–125", description: "컨트롤러 내부 온도, 단위 °C"),
  ),
  note: [조회 명령에는 요청 PAYLOAD가 없습니다. 예제 응답은 전원 ON, 밝기 100%, 내부 온도 42°C를 의미합니다.],
)

#v(8pt)
#note-box(
  "구현 메모",
  [수신기는 SOF 탐색 → LEN만큼 본문 수신 → CHK 확인 → CMD 처리 순서로 파싱합니다. 타임아웃 또는 CHK 불일치 프레임에는 응답하지 않습니다.],
  tone: "success",
)
