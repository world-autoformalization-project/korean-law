# LexKernel 법률 형식화 표준 절차 (Law-Porting SOP v0.3)

> 본 문서는 대한민국 현행 성문법을 **LexKernel v0.3 Plane 1 (순수 성문법 1차 의미 코어)**로 옮기고, **Zero-Drift 정형 검증(Lean 4 · TLA+)**까지 완결하기 위한 표준 7단계 절차와 7-Gate 검증 기준을 정의합니다.

---

## 0. 절대 원칙 (Plane 1 Golden Rules)

1. **명시적 기저 해석 커밋먼트 및 판례·학설 격리 (Explicit Interpretive Commitments & Plane 2 Isolation):**
   * 조문을 형식 언어로 옮기는 과정에서 불가피한 기저 형식화 선택(예: `"그 다음 날부터"` → 익일 0시, `"20분의 1"` → 원단위 절사)은 숨기지 않고 `StatutoryRule.interpretiveCommitments`에 출처 문언·선택·근거·상태(`settledStatutory` | `modelingAssumption` | `openForPlane2`)로 명시하여 Gate 5 감사 리포트에 노출합니다.
   * 대법원·헌재 판례 사건번호(`2020다12345` 등), 학설(`다수설/소수설/통설`), 판례 하위 판단 요소(Factors)는 `slot.label`뿐 아니라 `title`, `koreanSummaryTemplate`, `condition.label`, `valueExpr.label`, `epistemicDevice.statement`, `validityEffect.reason`, `interpretiveCommitments` 어디에도 혼입할 수 없으며, Gate 2 린터가 전수 차단합니다.
   * `source_texts.json`의 `verbatimText`는 반드시 국가법령정보센터(law.go.kr) 공포 원문 **전문**을 축약 없이 입력합니다(본문·단서·각 호·조례 위임 단서 누락 금지).
   * 모든 불확정 개념은 `slots.ts`의 빈 `StatutorySlot`으로 선언하되, 조건식·수식에서 실제 사용되지 않는 유령 슬롯은 `UNUSED_DECLARED_SLOT` 에러로 즉시 차단됩니다.
2. **1항 = 1원자규범 & 1:1 Provenance Lock:**
   * 주체·호펠드 지위·시행시점·우선순위·준용 관계가 다른 항은 반드시 개별 `StatutoryRule`로 분리합니다(복수 항 병합 시 `MULTI_PARAGRAPH_AGGREGATION` 차단; 불가분 정량 표 등 제한적 예외는 `coupledArticleJustification` 명시 필수).
   * 모든 `StatutoryRule`, `StatutorySlot`, `BiTemporalTableRow`는 `source_texts.json`의 원문 레코드 및 **SHA-256 해시(`verbatimHash`)**에 1:1 잠금됩니다.
3. **비이진 법학 개념의 정밀 분류 (No Flat `Unknown`):**
   * `효력이 없다` → `LegalValidity.void` / `취소할 수 있다` → `LegalValidity.voidable` / `제3자에게 대항하지 못한다` → `LegalValidity.relativeValid`
   * `~로 본다` → `EpistemicStatus.legalFiction` (반증 원천 불가 — `rebuttalBearer` 지정 시 Gate 2 에러)
   * `~로 추정한다` → `EpistemicStatus.presumed` (반증 가능 — `rebuttalBearer` 필수)
   * `소명하여야 한다` → `ProofStandard.primaFacie`
   * 편면적 강행규정(`asymmetricProtection`)은 반드시 `mandatory: true`와 함께 선언합니다.
4. **이중 구현 금지 (Declarative IR Single Source of Truth):**
   * 정량 수식(5% 증액 상한, 손해배상 3중 하한, 시행령 소액임차인 기준표 및 1/2 상한)은 별도 명령형 TS 함수가 아니라 `StatutePackage.tables` + `ValueExpr` (`cmpExpr`, `quantitativeOutputs`)로 선언합니다.
   * 기간·기한(민법 제157~161조 초일 불산입·역법 월말·공휴일 연장, 익일 0시, 만료 6~2개월 전 역산)은 `TemporalEffect` 및 `{ op: "temporal" }` 조건식으로 선언합니다.
   * 시간·동시성 프로토콜은 `TemporalProtocolIR`로 단일 선언하여 TS BFS(`compileProtocolIRToModel`)와 TLA+(`projectToTlaPlus`)를 동시 투영합니다.

---

## 1. 7단계 법률 이식 절차 (Step-by-Step)

### Step 1. 스캐폴딩 생성 (CLI — 한국 법령 위계 일치)
```bash
npm run port-law -- --tier <constitution|statutes|decrees|ministerial_rules> --id <law_slug> --statute-id <KR-LAW-XXXXXX> --title "<법령명>" --regime <protectiveTeleological|civilFlexible|criminalStrict|taxStrict>
```
* 생성 후 `src/laws/registry.ts`에 팩토리를 등록합니다 (미등록 시 `npm run test:arch` 즉시 실패).

### Step 2. 공식 원문 인제스트 및 해시 잠금 (`source_texts.json`)
* 국가법령정보센터(law.go.kr)에서 **공포된 최신 원문**을 **1항 단위**로 입력하고 `effectiveFrom`, `effectiveTo`(반개구간 `[from, to)`), `rank`(폴더 위계 일치 필수), `articlePath`를 기입합니다.
* `npm run port-law -- --lock-all`로 SHA-256 `verbatimHash`를 잠급니다.

### Step 3. 조문 분해 및 v0.3 Plane 1 IR 인코딩 (`rules/*.ts`)
각 조항을 읽으며 다음 체크리스트에 따라 IR로 변환합니다:
- [ ] **규범 위계(`rank`), 법영역(`regime`), 위임 근거(`delegatedFrom`)** 지정
- [ ] **다중 시점 기준 키(`temporalAnchorKey`)** 지정 (예: 시행령 소액임차인 기준표 → `"earliestMortgageDate"`, 미지정 시 `"asOf"`)
- [ ] **구조화된 `ActionTerm`** 적용: `actionTerm(actionId, "do" | "refrain", { label })` (문자열 액션 사용 시 `UNTYPED_ACTION_TERM` 에러)
- [ ] **호펠드 효과(`effect`) & 명시적 `overrides`** 태깅: 대립/상관-대립/극성/효력격자 충돌이 존재하는 규범 쌍에는 반드시 법적 근거(`lexSuperior`, `lexSpecialis`, `lexPosterior`, `mandatoryProvision`, `notwithstandingClause`)를 명시 (누락 시 `IMPLICIT_HOHFELD_CONFLICT` 에러)
- [ ] **준용(`mutatisMutandis`)** 선언: 피준용 원규범은 순수하게 유지하고, 준용 조항에 `targetRuleId`, `termSubstitutions`, `factKeySubstitutions`, `excludedClauses`, `derivedRuleId`를 선언하여 `MutatisMutandisExpander`가 파생 규범을 자동 전개하도록 구성
- [ ] **정량 수식(`ValueExpr` & `BiTemporalTable`)** 내재화: `StatutePackage.tables`, `ConditionExpr`의 `cmpExpr`, `StatutoryRule.quantitativeOutputs`로 선언
- [ ] **기간·기한(`TemporalEffect` & `temporal` 조건식)** 내재화: 민법 제157~161조 순산/역산 및 익일 0시(제161조 미적용) 정확 지정
- [ ] **불확정 개념 슬롯(`slots`)** 분리: 문언 속 개방 개념만 빈 `StatutorySlot`으로 선언하고 모든 선언 슬롯이 AST에서 최소 1회 사용되도록 검증

### Step 4. 선언적 시간·절차 프로토콜 모델링 (`protocols.ts` → `TemporalProtocolIR`)
* `TemporalProtocolIR`로 상태 변수, 전이 규칙, Safety 불변식을 단일 선언합니다.
* `compileProtocolIRToModel`로 내장 BFS(Gate 4)를 실행하고, `projectToTlaPlus`로 `tla/generated/<Module>.tla` + `.cfg`를 자동 생성하여 0% 드리프트를 보장합니다.
* 현행법에서 구조적 결함(예: 전세사기 Race Condition)이 발견되면 개정안 `TemporalProtocolIR`을 함께 정의해 결함 해소를 증명합니다.

### Step 5. Lean 4 자동 투영 + 핵심 정리 증명 (`lean/LexKernel/Generated/*.lean` & `Theorems.lean`)
* `projectToLean4`가 `StatutePackage`의 전 조문 SHA-256 해시, `StatutorySlot`, `BiTemporalTable`, `ValueExpr` 산식, `StatutoryRule`, 호펠드 대합 정리를 `lean/LexKernel/Generated/<LawPascal>.lean`으로 자동 생성합니다.
* 수기 작성 `lean/LexKernel/Theorems.lean`에서는 생성된 모듈을 import하여 법령 고유의 심층 정리(비대칭 강행규정, 5% 상한 단조성, 1/2 배당 상한 등)를 기계 증명합니다.

### Step 6. 결정론적 한글 역번역 감사 (`reports/<lawSlug>/backtranslation_audit.md`)
* Gate 5 역번역기가 원자 규범·준용 전개 파생 규범·`ValueExpr` 수식·`BiTemporalTable`·`TemporalEffect`를 한글로 결정론적 역번역합니다. 원문과 1:1 대조하여 누락·오역·해석 유출이 없음을 검수합니다.

### Step 7. 7-Gate 검증 하네스 및 CI 통과 (PR 머지 조건)
`npm run harness` 실행 시 아래 **7개 게이트**가 모두 통과해야 PR이 머지됩니다:

| Gate | 검증 항목 | 실패 조건 |
| :---: | :--- | :--- |
| **Gate 1** | 원문 스키마·SHA-256 해시·표 원문 앵커·Lean 해시 동기화 | 해시 불일치, 미등록 `sourceRecordId`, Lean 해시 표류 |
| **Gate 2** | 정적·법철학 린터 (Kelsen/Hohfeld/Plane 1/Atomicity/Conflict) | 깨진 참조·위임·표·제외조항, `UNUSED_DECLARED_SLOT`, `UNTYPED_ACTION_TERM`, `MULTI_PARAGRAPH_AGGREGATION`, `IMPLICIT_HOHFELD_CONFLICT`, 준용 순환, 전 필드 판례·사건번호 유출 |
| **Gate 3** | 다중시점 `EventTimeline`·`ValueExpr`·민법 기간·준용 전개·Cut-Set·실행 시 충돌 검증 | 시나리오 불일치, `Non Liquet` 입증책임 오류, 동시 활성 규범 충돌 |
| **Gate 4** | 시간·절차 모델 체킹 (Built-in BFS on `TemporalProtocolIR`) | 의도되지 않은 Deadlock/Safety 위반 또는 기대 반례 미검출 |
| **Gate 5** | 결정론적 한글 역번역 감사 리포트 생성 (준용 전개·표·수식 포함) | 원문 누락 또는 역번역 누락 규칙 존재 |
| **Gate 6** | Graph 투영(위임·준용 비순환) + Lean 4 / TLA+ 생성 산출물 Zero-Drift 검증 | 위임/준용 순환 감지 또는 `lean/LexKernel/Generated/`, `tla/generated/` 드리프트 감지 |
| **Gate 7** | 외부 정형 검증기 (Lean 4 `lake build` + TLA+ `TLC`) | 로컬 미설치 시 스킵(CI에서는 `--strict` 필수 통과) |
