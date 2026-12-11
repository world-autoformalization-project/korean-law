# 대한민국 법률 형식화 (`LexKernel`)

[![CI](https://github.com/world-autoformalization-project/korean-law/actions/workflows/ci.yml/badge.svg)](https://github.com/world-autoformalization-project/korean-law/actions/workflows/ci.yml)
[![Lean 4](https://img.shields.io/badge/Lean_4-v4.14.0-blue.svg)](lean/README.md)
[![TLA+](https://img.shields.io/badge/TLA%2B-TLC_Verified-purple.svg)](tla/README.md)
[![Node.js](https://img.shields.io/badge/Node.js-24%2B_(Zero_Deps)-339933.svg)](package.json)
[![Keep a Changelog](https://img.shields.io/badge/changelog-Keep_a_Changelog_1.1-E05735.svg)](CHANGELOG.md)

**한국어** | [English](README.en.md)

> [!WARNING]
> **DISCLAIMER**
> 본 저장소는 **AI-Native 프로젝트**로, AI 에이전트 주도로 설계·형식화·구현되었습니다.
> 현재까지 **전문적인 법철학자나 법률 전문가가 관여하지 않았으므로**, 법철학적 개념화·조문 해석·형식화 결과에 **틀린 부분이나 누락이 많을 수 있습니다.**
> 이 프로젝트는 연구·실험 목적이며 법률 자문을 제공하지 않습니다. 오류 지적 및 전문가의 기여(Issue / PR)를 환영합니다.

**대한민국 현행 성문법의 1차 규범 의미를 법철학적 원리에 입각해 기계 검증 가능하도록 형식화하는 프로젝트입니다.**

`world-autoformalization-project/korean-law`는 단순한 조문 상호참조 링커나 비정형 법률 RAG의 한계를 넘어, 공포된 한국 성문법의 **1차적 규범 의미**를 단일 불변 **Normative IR**로 형식화합니다. 이 단일 진실 원천(Single Source of Truth)에서 **Lean 4 커널 증명**, **TLA+ 시간·동시성 모델**, **핵심 쟁점(Dispositive Cut-Set) 분석기**, **원문 1:1 결정론적 한글 역번역**을 **드리프트 0%**로 자동 투영·검증합니다.

---

## 왜 이 프로젝트가 필요한가

기존 법률 AI와 형식화 프로젝트는 대체로 두 가지 한계 중 하나에 빠집니다.

1. **얕은 구조 링커의 한계:** 법조문을 평문 문자열로 감싸 상호참조만 검사하면 실제 구성요건·정량 계산·기한·규범 충돌을 추론할 수 없습니다.
2. **비정형 법률 RAG / 단독 LLM의 한계:** 문서 청킹 과정에서 본문과 단서(`다만`)·예외 조항이 절단되며, 다단계 법령 추론에서 정확도가 급락하고 전제 환각이 발생합니다.

**LexKernel**은 두 가지 아키텍처 원칙으로 이를 해결합니다.

* **2-Plane 분리 — 명시적 기저 해석 커밋먼트(Plane 1) + 판례·학설 격리(Plane 2):**
  * 조문을 형식 언어로 옮기는 행위 자체(예: *"그 다음 날부터"* → 익일 0시, *"20분의 1"* → 원단위 절사)는 필연적으로 기저 해석 선택을 수반합니다. LexKernel은 "해석 없음"을 가장하지 않고, **Plane 1 (`LexKernel Core` + `src/laws/`)**에서 모든 기저 형식화 선택을 `interpretiveCommitments`로 명시·추적하며 불확정 개념(*"정당한 사유"*, *"실제 거주 목적"*, *"현저한 위반"*)을 타입이 지정된 빈 슬롯(`StatutorySlot`)으로 격리합니다.
  * **Plane 2 (`src/interpretive/`):** 대법원 판례의 하위 판단 요소, 전원합의체 판례 변경, 다수설/소수설은 Plane 1 코드를 수정하지 않고 [`InterpretivePlugin`](src/ports/interpretive_plugin.ts) 포트를 통해 외부 플러그인으로 주입합니다.
* **단일 IR → 다중 백엔드 자동 투영 (`IR ↔ 산출물 0% 동기화 드리프트`):** 하나의 선언적 Normative IR이 정적 린팅, `ValueExpr` 정량 평가, 민법 제157~161조 기간 계산, `MutatisMutandis`(준용) 자동 전개, 호펠드 숨은 충돌 탐지, BFS 모델 체킹, 그리고 Lean 4 / TLA+ 코드 생성까지 일관되게 구동합니다.
  * *정합성 구분:* 자동 투영과 SHA-256 잠금은 **구문적 정합성(Syntactic)**과 **IR ↔ 생성물 동기화(0% Sync Drift)**를 보장하며, Lean/TLA+는 **모델 내부 논리 정합성(Logical)**을 검증합니다. 실제 법령과 IR 사이의 **의미론적 충실성(Semantic Fidelity)**은 원문 대조 역번역 감사(Gate 5)와 법학 전문가의 지속적 검증이 필요한 별개 과제입니다.

---

## 아키텍처 개요

```mermaid
flowchart LR
    SRC["대한민국 공식 성문법 원문<br/>(SHA-256 잠금 XML/JSON)"] --> IR["Plane 1 Normative IR<br/>(src/domain + src/laws)"]
    IR --> EXP["MutatisMutandis 준용 전개기<br/>& 숨은 규범 충돌 탐지기"]
    EXP --> EVAL["평가기 & Cut-Set 쟁점 분석기<br/>(ValueExpr + EventTimeline + Non Liquet)"]
    IR --> LEAN["Lean 4 커널 증명<br/>(lean/LexKernel/Generated/*.lean)"]
    IR --> TLA["TLA+ / TLC & 내장 BFS<br/>(tla/generated/*.tla)"]
    IR --> BACK["결정론적 한글 역번역기<br/>(원문 1:1 대조 감사)"]
    P2["Plane 2: InterpretivePlugin<br/>(판례 · 학설 — 방화벽 격리)"] -.->|"StatutorySlot 구현 주입"| EVAL
```

### 엔진 5대 핵심 기둥

| 기둥 | 해결하는 문제 | 상세 문서 |
| :--- | :--- | :--- |
| **3축 비이진(Non-Boolean) 법학 타입** | 단순 `Unknown` 대신 `LegalValidity`(효력 격자: 유효/무효/취소가능/유동적무효/상대효력), `EpistemicStatus`(간주/추정/진위불명 입증책임 + 본증·소명), 빈 `StatutorySlot`으로 정밀 분리합니다. | [`src/domain/README.md`](src/domain/README.md) |
| **민법 기간 계산 & 다중 기준 시점** | 민법 제157~161조(초일 불산입, 0시 단서, 역법 월·윤년, 공휴일 연장)와 규칙별 `temporalAnchorKey`(`EventTimeline`)를 지원해 한 사건 안에서 2021년 시행령(담보물권 설정일)과 2024년 법률을 동시 평가합니다. | [`src/domain/README.md`](src/domain/README.md) |
| **호펠드(1913) 극성 & 숨은 충돌 탐지** | 구조화된 `ActionTerm`(`do`/`refrain`)으로 `overrides`가 누락된 숨은 규범 충돌(`DIRECT_OPPOSITE`, `CORRELATIVE_OPPOSITE`, `DEONTIC_POLARITY_CONFLICT`, `VALIDITY_LATTICE_CONFLICT`)을 자동 적발합니다. | [`src/application/README.md`](src/application/README.md) |
| **실행 가능한 준용(`MutatisMutandis`) & `ValueExpr`** | `~에 준용한다`를 파생 규칙으로 자동 전개(용어·사실키·override 타깃 치환)하고, 5% 상한·주택가액 1/2 상한·손해배상 3중 하한 수식을 IR 내부에서 직접 평가합니다. | [`src/application/README.md`](src/application/README.md) |
| **7-Gate 검증 하네스 & ArchUnit 방화벽** | SHA-256 원문 잠금, Plane 1 순수성, Hexagonal 의존성 경계(ArchRules 1–10), Lean 4 / TLA+ 0% 드리프트, 1:1 한글 역번역을 모든 PR에서 자동 강제합니다. | [`src/harness/README.md`](src/harness/README.md) |

---

## 빠른 시작

**Node.js 24+**만 있으면 됩니다 (**외부 런타임 npm 의존성 0개**).

```bash
# 1. 저장소 클론 및 로컬 Git 훅 설치 (main 직접 커밋 차단 & Conventional Commits 강제)
git clone https://github.com/world-autoformalization-project/korean-law.git
cd korean-law
npm run hooks:install

# 2. 아키텍처 적합성 테스트 실행 (ArchRules 1–10)
npm run test:arch

# 3. 전체 테스트 실행 (도메인 · 법령 · 모델체커 · 하네스 · 적대적 법 적용 경계 사례)
npm test

# 4. 법령 비의존 7-Gate 정형 검증 하네스 실행
npm run harness
```

로컬 외부 정형 검증기 실행 (미설치 시 [GitHub Actions CI](.github/workflows/ci.yml)에서 자동 강제 실행):

```bash
npm run lean:build            # Lean 4.14.0 커널 증명 빌드 및 검증
npm run tla:check-current     # TLA+ TLC: 현행 주임법 제3조 제1항 전세사기 Race 반례 검출
npm run tla:check-amendment   # TLA+ TLC: 접수 즉시 대항력 개정안 0 위반 증명
```

---

## 저장소 및 모듈별 문서 지도

문서가 거대해지지 않도록 각 아키텍처 경계마다 자체 `README.md`를 분산 배치했습니다.

| 디렉토리 | 책임 | 모듈 문서 |
| :--- | :--- | :--- |
| `src/domain/` | 순수 불변 법철학 도메인 코어 (Zero I/O) | [`src/domain/README.md`](src/domain/README.md) |
| `src/ports/` | Hexagonal 포트 계약 (`LawModule`, `InterpretivePlugin`, `SourceRepositoryPort`) | [`src/ports/README.md`](src/ports/README.md) |
| `src/application/` | 순수 검증·평가·준용전개·충돌탐지·역번역·코드젠 유스케이스 | [`src/application/README.md`](src/application/README.md) |
| `src/infrastructure/` | Imperative Shell (파일 I/O, SHA-256, 리포트/코드젠 라이터, 프로버 어댑터) | [`src/infrastructure/README.md`](src/infrastructure/README.md) |
| `src/laws/` | 대한민국 법령 위계별 코퍼스 (`statutes/`, `decrees/`, `registry.ts`) | [`src/laws/README.md`](src/laws/README.md) |
| `src/interpretive/` | Plane 2 판례·학설 플러그인 방화벽 공간 | [`src/interpretive/README.md`](src/interpretive/README.md) |
| `src/harness/` | 법령 비의존 7-Gate 하네스 및 `port-law` / `sync-projections` CLI | [`src/harness/README.md`](src/harness/README.md) |
| `lean/` | Lean 4 커널, 주임법 기계 검증 정리 및 0-드리프트 자동 생성 모듈 | [`lean/README.md`](lean/README.md) |
| `tla/` | TLA+ 시간·동시성 절차 명세 (수기 핵심 모델 및 자동 투영 명세) | [`tla/README.md`](tla/README.md) |
| `docs/semantics/` | 규범·인식론(K3)·증명책임·3치 WFS·백엔드 적합성 수학적 의미론 명세 | [`normative-semantics.md`](docs/semantics/normative-semantics.md) · [`backend-conformance.md`](docs/semantics/backend-conformance.md) |

---

## 현재 형식화된 대한민국 법령

| 위계 | 법령 | 범위 | 핵심 검증 항목 |
| :--- | :--- | :--- | :--- |
| `statutes/` | **민법** (`civil_code`) | 제3편 제2장 제7절 임대차 (제618조) | 특별법(`lexSpecialis`)에 의해 우선 적용되는 일반사법 기준 |
| `statutes/` | **주택임대차보호법** (`housing_lease`) | 제3조 ~ 제10조 (1항 = 1원자규범) | 제3조 제1항 익일 0시 전세사기 Race 반례 검출(TLA+/BFS), 제10조 편면적 강행규정 비대칭 무효화, 제6조의3 제4항 준용 자동 전개, Cut-Set 및 `Non Liquet` 입증책임 |
| `decrees/` | **주택임대차보호법 시행령** (`housing_lease_decree`) | 제10조 · 제11조 (2021·2023 전 4개 권역) | 모법 제8조 교차 위임 검증(`RULE-HL-8-1`), `earliestMortgageDate` Bi-Temporal 조회 및 주택가액 1/2 상한 |

---

## 기여 방법 및 거버넌스

* **`main` 브랜치 직접 푸시는 전면 금지**되어 있습니다. 모든 변경은 기능별로 분리된 PR과 CI 통과를 거쳐야 합니다.
* **개발자 기여자:** [`CONTRIBUTING.md`](CONTRIBUTING.md)와 [`docs/DOCUMENTATION_GUIDELINES.md`](docs/DOCUMENTATION_GUIDELINES.md)를 먼저 읽어주세요.
* **AI 코딩 에이전트:** [`AGENTS.md`](AGENTS.md)와 [`docs/LAW_PORTING_PROCEDURE.md`](docs/LAW_PORTING_PROCEDURE.md)를 시작점으로 삼으세요.
* **변경 이력:** [`CHANGELOG.md`](CHANGELOG.md)에서 확인하세요.
