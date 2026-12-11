# LexKernel v0.3 — Hexagonal/DDD 2-Plane Pure Statutory Formalization Engine

**LexKernel**은 대한민국 법령 체계(**헌법 → 법률 → 대통령령 → 총리령·부령**)와 **Hexagonal + DDD 아키텍처**에 맞춰 성문법의 1차 규범 의미를 판례·학설 오염 없이(`Zero Interpretive Leakage`) 형식화·검증하는 Agent-Native 법률 공학 엔진 및 검증 하네스입니다.

> **AI 코딩 에이전트 및 기여자 필독:** 레포를 clone하면 가장 먼저 [AGENTS.md](AGENTS.md)를 확인하세요. 모든 아키텍처 경계와 Plane 1 순수성 규칙은 `npm run test:arch`로 기계적으로 강제됩니다.

---

## v0.3 핵심 아키텍처 역량

- **`ValueExpr` & `BiTemporalTable` IR 내재화:** 별도 `calculators.ts` 이중 구현 없이 제7조 5%(원단위 절사) 상한, 제6조의3 제6항 손해배상 3중 하한, 시행령 제10·11조 4개 권역 Bi-Temporal 기준표 및 주택가액 1/2 상한을 규범 IR 내부에서 직접 평가합니다.
- **Multi-Anchor `EventTimeline` & 민법 제157~161조 역법 기간 계산:** 수동 불리언 플래그 없이 사건 내 상이한 기준일(`earliestMortgageDate`, `housingDeliveryDate`, `terminationNoticeReceiptDate`, `leaseExpiryDate` 등)과 역법 말일·윤년·공휴일 규칙을 정확히 계산합니다.
- **`MutatisMutandisExpander` 준용 자동 전개:** 제6조의3 제4항(제6조의2 준용) 같은 준용 규정을 AST 치환 및 `excludedClauses` 제거를 통해 파생 규범으로 자동 전개합니다.
- **구조화된 `ActionTerm` & 호펠드(1913) 숨은 규범 충돌 탐지:** `polarity: "do" | "refrain"` 기반 호펠드 가환 대합과 `ImplicitConflictDetector`로 `overrides`가 누락된 모순 규범을 정적(Gate 2)·동적(Gate 3)으로 검출합니다.
- **Single-Source Lean 4 / TLA+ Codegen & Zero-Drift Gate 6:** Plane 1 IR과 `TemporalProtocolIR`로부터 `lean/LexKernel/Generated/*.lean` 및 `tla/generated/*.{tla,cfg}`를 결정론적으로 투영하고, 드리프트 0건을 CI에서 강제합니다.

---

## 디렉토리 구조 (Hexagonal + DDD + 한국 법령 체계)

```text
src/
├── domain/                   # 순수 불변 법철학 도메인 코어 (ValueExpr, TemporalCalc, ActionTerm, TemporalProtocolIR)
├── ports/                    # Hexagonal Ports (LawModule, CodegenOutputPort, InterpretivePlugin, SourceRepositoryPort)
├── application/              # 순수 유스케이스 (Validator, Evaluator, Expander, ConflictDetector, BFS, BackTranslator, Lean4/TLA+ Projectors)
├── infrastructure/           # Imperative Shell (파일 I/O, SHA-256, Codegen Writer, 리포트 생성, Lean/TLA+ CLI 어댑터)
├── laws/                     # 대한민국 법령 위계별 모듈 (Zero I/O, 1항=1원자규범 SRP 분리)
│   ├── registry.ts           # 중앙 법령 레지스트리 (OCP — 하네스가 모든 법령 자동 검증)
│   ├── statutes/
│   │   ├── civil_code/       # 민법 (제3편 제2장 제7절 임대차 제618조 — 일반법)
│   │   └── housing_lease/    # 주택임대차보호법 (제3조~제10조 — 민법 특별법)
│   └── decrees/
│       └── housing_lease_decree/ # 주택임대차보호법 시행령 (제10·11조 Bi-Temporal 표 — 모법 제8조 위임)
├── interpretive/             # Plane 2 플러그인 전용 방화벽 공간 (Plane 1에서 import 금지)
└── harness/                  # 법령 비의존(Law-Agnostic) 7-Gate 검증 하네스 및 v0.3 이식·투영 동기화 CLI
lean/
└── LexKernel/Generated/      # Normative IR에서 자동 투영된 Lean 4 모듈 (`lake build` 커널 검증)
tla/
└── generated/                # TemporalProtocolIR 및 규범 충돌 명세에서 자동 투영된 TLA+ / TLC 모델
```

---

## 빠른 실행 (Node.js 24+, 외부 패키지 불필요)

```bash
# 1. 아키텍처 적합성 테스트 (Hexagonal 경계 · Plane 1/2 방화벽 · 한국 법령 위계 · 레지스트리)
npm run test:arch

# 2. 전체 단위 · 시나리오 · 모델체커 · 하네스 테스트
npm test

# 3. 법령 비의존 7-Gate 검증 하네스 실행 (법령별 + 통합 법령체계 리포트 + Lean4/TLA+ Zero-Drift 검증)
npm run harness

# 4. Normative IR -> Lean 4 / TLA+ 투영 산출물 일괄 동기화
npm run sync-projections

# 5. 신규 대한민국 법령 이식 스캐폴딩 생성
npm run port-law -- --tier statutes --id labor_standards --statute-id KR-LAW-LABOR --title "근로기준법" --regime protectiveTeleological

# 6. 원문 수정 후 전체 법령 SHA-256 해시 일괄 잠금
npm run port-law -- --lock-all
```
