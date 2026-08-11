# CeTZ Renderer

[English](README.md)

CeTZ Renderer는 Typst와 CeTZ 문서를 고품질 SVG, 고해상도 PNG와 PDF로 변환합니다.
기술 다이어그램, 하드웨어 전면 패널, 임베디드 UI 목업, 보고서용 그래픽,
제품 일러스트처럼 재현 가능하고 스크립트로 자동화할 수 있는 출력이 필요한 작업에 적합합니다.

하나의 네이티브 Rust 바이너리가 단일 파일 CLI와 동시 요청을 처리하는 HTTP
렌더링 서비스를 모두 제공합니다. Typst 컴파일, CeTZ 패키지 해석, 내장 글꼴,
SVG 내보내기, PNG 래스터화, PDF 내보내기가 모두 프로세스 내부에서 실행되며
`typst.exe`, Node, Sharp는 실행하지 않습니다.

## 만들 수 있는 결과물

단순한 도형을 넘어 다양한 예제를 제공합니다.

| 예제 | 주요 내용 |
| --- | --- |
| [`editor-export.typ`](examples/editor-export/editor-export.typ) | 이름이 지정된 도형, 연결선, 회전, 편집기에서 생성한 CeTZ 소스 |
| [`embedded-noto.typ`](examples/embedded-noto/embedded-noto.typ) | 한글·영문·숫자와 내장 Noto Sans KR 글꼴 |
| [`korean-business-forms.typ`](examples/korean-business-forms/korean-business-forms.typ) | 품목별 합계와 부가세를 담은 2쪽 분량의 한글 견적서·거래명세서 |
| [`company-risk-card.typ`](examples/company-risk-card/company-risk-card.typ) | 보고서 카드, 아이콘, 점수 원형 차트, 배지, 구조화된 정보 패널 |
| [`ddr3l-power-domain.typ`](examples/ddr3l-power-domain/ddr3l-power-domain.typ) | 고밀도 기술 다이어그램, 패키지 핀, 회로 기호, 정렬된 주석 |
| [`serial-protocol.typ`](examples/serial-protocol/serial-protocol.typ) | 재사용 가능한 패킷 컴포넌트와 9쪽 분량의 한글 UART 규격서; README에는 1-2쪽만 미리보기로 표시 |
| [`uv-meter-front.typ`](examples/uv-meter-front/uv-meter-front.typ) | 산업용 계측기 패널, 세그먼트 LCD, 라벨, 물리 버튼 |
| [`monstar-deck-front.typ`](examples/monstar-deck-front/monstar-deck-front.typ) | 제품 정면도, 디스플레이 격자, 베젤, 상태 인터페이스 |
| [`monstar-deck-isometric.typ`](examples/monstar-deck-isometric/monstar-deck-isometric.typ) | 전면과 측면이 함께 보이는 입체적인 3/4 시점 제품 일러스트 |

## 출력 형식과 연동 방식

- **SVG**는 벡터 형상을 유지하므로 문서, 웹, 후속 편집에 적합합니다.
- **PNG**는 사용자가 지정한 PPI로 래스터화되어 보고서, 미리보기, UI 자산에 활용할 수 있습니다.
- **PDF**는 여러 쪽으로 구성된 입력도 하나의 파일로 묶어 제공합니다.
- **Both**는 Typst 문서를 한 번만 컴파일하고 같은 페이지에서 SVG와 PNG를 생성합니다.
- **All**은 한 번의 컴파일로 SVG, PNG, PDF를 모두 생성합니다.
- **CLI**는 로컬 파일, 스크립트, 빌드 파이프라인, 일괄 작업에 사용할 수 있습니다.
- **HTTP 데몬**은 렌더러를 준비된 상태로 유지하고 제한된 수의 동시 요청을 안정적으로 처리합니다.

여러 쪽인 입력은 번호가 붙은 SVG·PNG 파일과 하나의 다중 페이지 PDF로 생성됩니다.
시스템 글꼴 검색은 기본적으로 비활성화되어 있으며, 한글과 영문을 일관되게
렌더링할 수 있도록 Noto Sans KR Regular를 내장합니다.

## 빌드

```powershell
cargo build --release
```

생성된 바이너리는 `target/release/cetz-render.exe`입니다.

## 단일 파일 변환

각 예제 폴더에는 Typst 소스와 렌더링된 SVG, PNG, PDF가 함께 들어 있습니다.
배포 패키지를 만들 때는 모든 산출물을 먼저 새로 생성한 뒤 `examples/` 디렉터리
전체를 압축 파일에 포함합니다. 예제는 `examples/NAME/NAME.typ` 규칙을 따릅니다.
렌더 스크립트가 폴더를 자동으로 찾으므로 예제를 추가할 때 Justfile을 수정할
필요가 없습니다. 예제 하나만 만들려면 `just render-example NAME`, 전체 예제를
만들려면 `just render-examples`를 실행합니다.

### CeTZ 편집기 내보내기

[Typst 소스](examples/editor-export/editor-export.typ) · [SVG 결과](examples/editor-export/editor-export.svg) · [PNG 결과](examples/editor-export/editor-export.png) · [PDF 결과](examples/editor-export/editor-export.pdf)

<p><img src="examples/editor-export/editor-export.png" alt="CeTZ 편집기 내보내기 미리보기" width="620"></p>

```powershell
# SVG
target/release/cetz-render.exe render `
  --root . `
  examples/editor-export/editor-export.typ

# Typst를 한 번만 컴파일하여 SVG, PNG, PDF 생성
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  --json `
  examples/editor-export/editor-export.typ

# 로컬 CeTZ 체크아웃 가져오기
target/release/cetz-render.exe render `
  --root ../cetz `
  --format all `
  ../cetz/rendered/local-demo.typ
```

시스템 글꼴 검색은 기본적으로 꺼져 있습니다. 문서에 추가 글꼴이 필요하면
`--system-fonts` 또는 여러 개의 `--font-path DIR` 옵션을 사용합니다.

### 내장 한글 글꼴

바이너리에는 Noto Sans KR Regular가 내장되어 있습니다. 시스템 글꼴을 활성화하거나
별도 글꼴 경로를 지정하지 않아도 이 예제의 한글, 영문, 숫자를 SVG, PNG, PDF로
렌더링할 수 있습니다.

[Typst 소스](examples/embedded-noto/embedded-noto.typ) · [SVG 결과](examples/embedded-noto/embedded-noto.svg) · [PNG 결과](examples/embedded-noto/embedded-noto.png) · [PDF 결과](examples/embedded-noto/embedded-noto.pdf)

<p><img src="examples/embedded-noto/embedded-noto.png" alt="내장 한글 글꼴 미리보기" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  --json `
  examples/embedded-noto/embedded-noto.typ
```

### DDR3L 전원 도메인 다이어그램

패키지 핀, 전원 레일, 회로 기호, 정렬된 주석을 한 화면에 담은 고밀도 기술
다이어그램 예제입니다.

[Typst 소스](examples/ddr3l-power-domain/ddr3l-power-domain.typ) · [SVG 결과](examples/ddr3l-power-domain/ddr3l-power-domain.svg) · [PNG 결과](examples/ddr3l-power-domain/ddr3l-power-domain.png) · [PDF 결과](examples/ddr3l-power-domain/ddr3l-power-domain.pdf)

<p><img src="examples/ddr3l-power-domain/ddr3l-power-domain.png" alt="DDR3L 전원 도메인 다이어그램 미리보기" width="720"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/ddr3l-power-domain/ddr3l-power-domain.typ
```

### 업체 위험도 카드

전용 예제 폴더에 소스를 두고 CeTZ 기본 도형과 내장 한글 글꼴만 사용해
업체 위험도 카드를 구성한 예제입니다.

[Typst 소스](examples/company-risk-card/company-risk-card.typ) · [SVG 결과](examples/company-risk-card/company-risk-card.svg) · [PNG 결과](examples/company-risk-card/company-risk-card.png) · [PDF 결과](examples/company-risk-card/company-risk-card.pdf)

<p><img src="examples/company-risk-card/company-risk-card.png" alt="업체 위험도 카드 미리보기" width="720"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/company-risk-card/company-risk-card.typ
```

### 한글 견적서와 거래명세서

한글 견적서와 거래명세서를 A4 2쪽으로 구성한 예제입니다. 내장 글꼴만으로
회사 정보 패널, 품목별 표, 부가세 요약, 결제 조건, 잔액, 사용자 정의 벡터
로고와 직인까지 표현합니다.

[Typst 소스](examples/korean-business-forms/korean-business-forms.typ) ·
[1쪽 SVG](examples/korean-business-forms/korean-business-forms-001.svg) ·
[2쪽 SVG](examples/korean-business-forms/korean-business-forms-002.svg) ·
[PDF 결과](examples/korean-business-forms/korean-business-forms.pdf)

<p>
  <img src="examples/korean-business-forms/korean-business-forms-001.png" alt="한글 견적서 미리보기" width="390">
  <img src="examples/korean-business-forms/korean-business-forms-002.png" alt="한글 거래명세서 미리보기" width="390">
</p>

```powershell
target/debug/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/korean-business-forms/korean-business-forms.typ
```

### 시리얼 프로토콜 규격서

9쪽 분량의 이 예제는 패킷 프레임, 명령 카드, 파라미터 표, 안내 상자를 만드는
재사용 가능한 Typst 컴포넌트를 보여 줍니다. 명령별 데이터에서 SOF, LEN, 응답
CMD, XOR 체크섬 바이트를 산출하며 시스템 글꼴 없이 한글 UART 규격서를 렌더링합니다.
README 미리보기에는 첫 2페이지만 표시합니다.

[Typst 소스](examples/serial-protocol/serial-protocol.typ) ·
[컴포넌트 소스](examples/serial-protocol/protocol-components.typ) ·
[1쪽 SVG](examples/serial-protocol/serial-protocol-001.svg) ·
[2쪽 SVG](examples/serial-protocol/serial-protocol-002.svg) ·
[PDF 결과](examples/serial-protocol/serial-protocol.pdf)

<p>
  <img src="examples/serial-protocol/serial-protocol-001.png" alt="시리얼 프로토콜 미리보기 1쪽" width="390">
  <img src="examples/serial-protocol/serial-protocol-002.png" alt="시리얼 프로토콜 미리보기 2쪽" width="390">
</p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/serial-protocol/serial-protocol.typ
```

### UV 측정기 전면 패널

세그먼트 LCD와 버튼 5개로 구성된 UV 측정기 전면 패널 예제입니다.

[Typst 소스](examples/uv-meter-front/uv-meter-front.typ) · [SVG 결과](examples/uv-meter-front/uv-meter-front.svg) · [PNG 결과](examples/uv-meter-front/uv-meter-front.png) · [PDF 결과](examples/uv-meter-front/uv-meter-front.pdf)

<p><img src="examples/uv-meter-front/uv-meter-front.png" alt="UV 측정기 전면 패널 미리보기" width="420"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/uv-meter-front/uv-meter-front.typ
```

### LCD 키 덱 정면도

실물 참고 이미지를 바탕으로 3 × 5 LCD 키 배열과 좁은 시스템 상태 표시창을
재현한 제품 정면도 예제입니다.

[Typst 소스](examples/monstar-deck-front/monstar-deck-front.typ) · [SVG 결과](examples/monstar-deck-front/monstar-deck-front.svg) · [PNG 결과](examples/monstar-deck-front/monstar-deck-front.png) · [PDF 결과](examples/monstar-deck-front/monstar-deck-front.pdf)

<p><img src="examples/monstar-deck-front/monstar-deck-front.png" alt="LCD 키 덱 정면도 미리보기" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/monstar-deck-front/monstar-deck-front.typ
```

### LCD 키 덱 아이소메트릭 뷰

같은 장치를 전면과 측면이 함께 보이는 3/4 시점으로 표현한 예제입니다.
실물 참고 이미지에 맞춰 입체감도 살렸습니다.

[Typst 소스](examples/monstar-deck-isometric/monstar-deck-isometric.typ) · [SVG 결과](examples/monstar-deck-isometric/monstar-deck-isometric.svg) · [PNG 결과](examples/monstar-deck-isometric/monstar-deck-isometric.png) · [PDF 결과](examples/monstar-deck-isometric/monstar-deck-isometric.pdf)

<p><img src="examples/monstar-deck-isometric/monstar-deck-isometric.png" alt="LCD 키 덱 아이소메트릭 뷰 미리보기" width="620"></p>

```powershell
target/release/cetz-render.exe render `
  --root . `
  --format all `
  --output-dir rendered-rs `
  examples/monstar-deck-isometric/monstar-deck-isometric.typ
```

PDF만 필요하면 `--format pdf`, SVG와 PNG가 필요하면 `--format both`, 세 형식을
모두 만들려면 `--format all`을 사용합니다. 입력이 여러 쪽이면 SVG와 PNG 파일명에
쪽 번호가 붙고, PDF는 모든 쪽을 담은 `name.pdf` 파일 하나로 생성됩니다.

## 데몬

```powershell
target/release/cetz-render.exe serve `
  --root . `
  --output-root rendered-rs-daemon `
  --bind 127.0.0.1:7439 `
  --workers 8 `
  --queue-capacity 64 `
  --warmup examples/editor-export/editor-export.typ
```

상태 확인:

```powershell
Invoke-RestMethod http://127.0.0.1:7439/health
```

렌더링 요청:

```powershell
$body = @{
  input = "examples/editor-export/editor-export.typ"
  format = "all"
  ppi = 144
} | ConvertTo-Json

Invoke-RestMethod `
  -Method Post `
  -ContentType "application/json" `
  -Body $body `
  http://127.0.0.1:7439/render
```

각 요청에는 고유한 작업 디렉터리가 할당됩니다. 응답으로 받은 `url`은
`/artifacts/<job-id>/...` 경로에서 사용할 수 있습니다.

데몬은 동시에 `workers + queue-capacity`개 요청까지만 받아들입니다. 한도를 넘으면
대기 작업을 무제한으로 쌓지 않고 HTTP 429로 응답합니다.
입력 경로는 `--root` 아래에서만 해석되므로 루트 밖의 파일에는 접근할 수 없습니다.

`--warmup`은 HTTP 리스너를 시작하기 전에 대표 문서 하나를 미리 컴파일합니다.
덕분에 첫 요청에서 글꼴, 패키지, CeTZ/WASM, 메모이제이션의 콜드 스타트 비용을
지불하지 않아도 됩니다. JSON 타이밍은 엔진 초기화, 대기열 대기, Typst 컴파일,
SVG/PNG/PDF 내보내기, 산출물 기록, 전체 처리 시간을 단계별로 구분해 제공합니다.

## 다른 저장소에서 사용하기

이 프로젝트는 독립된 Git 저장소입니다. CeTZ Studio 같은 외부 프로젝트에서는
설치된 바이너리를 실행하거나 HTTP 데몬을 호출하면 됩니다. 소스 수준에서 특정
리비전을 고정해야 한다면 이 저장소를 Git 서브모듈로 추가하세요. 렌더러 소스를
외부 애플리케이션 저장소에 복사해서 관리하지 않습니다.

컴포넌트 경계, 측정 시간, 데몬 구조를 선택한 이유는
`docs/ARCHITECTURE_AND_PERFORMANCE.md`에서 확인할 수 있습니다.

## 개발

AI 코딩 에이전트와 함께 작업할 때는 먼저 `AGENTS.md`를 읽으세요. 저장소 지식,
명령, 불변 조건과 `docs/PERSONA.md`의 역할 정의로 안내합니다.

영문 README를 수정한 뒤에는 `just sync-readme-ko`를 실행하세요. 이 명령은
`codex exec`로 Git 변경 사항을 확인한 다음 명령어, 경로, 링크, 기술적 의미는
유지하면서 `README.ko.md`만 자연스러운 한국어로 갱신합니다.

### 에이전트 스킬

다른 환경에서도 사용할 수 있는 Agent Skills 원본은 `skills/cetz-renderer`에 있습니다. 공개된
`SKILL.md` 형식을 따르며 Codex CLI, Claude Code 등 호환되는 코딩 에이전트에서
공유할 수 있습니다. 프로젝트 범위에 설치하려면 아래 스크립트 중 하나를 실행합니다.

```powershell
.\scripts\install-agent-skill.ps1
```

```bash
sh scripts/install-agent-skill.sh
```

설치 프로그램은 범용 `.agents/skills` 대상, Claude Code, Pi, OpenHands 설치 여부를
각각 묻고 심볼릭 링크(권장) 또는 복사를 선택하게 합니다. 기존 대상은 확인 없이
덮어쓰지 않습니다. Claude Code 2.1.203 이상은 심볼릭 링크로 연결된 스킬 디렉터리를
공식 지원하며, 이전 버전에서는 복사 방식을 사용해야 합니다. 비대화형 dry run도
지원합니다.

```powershell
.\scripts\install-agent-skill.ps1 -Mode Symlink -Yes -DryRun
```

```bash
sh scripts/install-agent-skill.sh --mode symlink --yes --dry-run
```

```powershell
cargo fmt -- --check
cargo clippy --all-targets -- -D warnings
cargo test
```

Paseo에서는 작업 공간의 Scripts 패널로 같은 검사를 실행하거나 데몬을 시작할 수
있습니다. 서비스 포트는 `PASEO_PORT`로 전달되며, Paseo 밖에서는 `--port` 또는
`--bind`를 직접 지정할 수 있습니다.
