# Lean 4 실행 커널

`lake build`는 라이브러리, 일반 정리, 사례 증명, `lexkernel` 실행 파일을 빌드합니다. `LexKernel/Laws/Registry.lean`의 모듈이 단일 법령 목록입니다. `Main.lean`만 구체 법령과 응용 코드를 연결하고 표준 입출력을 처리합니다.

[증거와 법률상 귀속](../docs/semantics/epistemic-semantics.md)에서 관찰은 증명·반증·미증명으로 한정합니다. 규칙의 `attribution`은 주결론에만 붙습니다. 기존 `fiction := some 설명` 선언은 `attribution := .legalFiction 설명`으로 작성합니다. `.presumption`은 같은 규칙의 `exc`를 반증 경로로 표시하며 자체적으로 사실값이나 입증책임자를 만들지 않습니다. [경계 검사](LexKernel/AttributionTests.lean)는 전제 미충족, 예외 성립, 주결론만 반박된 경우를 각각 확인합니다.

증거 입력의 `proved`와 `disproved`는 `kind`와 `std`만 받는다. `unproven`에만 미증명 보고의 `burdenBearer`가 필요하다. [증명책임 규칙](../docs/semantics/burden-of-proof.md)이 그 보고를 채택할 조건을 정한다.

[요건의 미충족](LexKernel/NormativeIR/Rule.lean)은 `r.unmetRequirement criterion`으로 작성할 수 있다. 기본 대상은 주결론이다. 추가결론을 검사할 때는 `r.unmetRequirementFor criterion key owned`에 그 판단이 r의 결론 중 하나임을 보이는 증명을 전달한다. 규정 r이 유효하고 지정한 요건의 평가와 선택한 공개 결론이 모두 거짓이어야 한다. 다른 근거가 같은 결론을 지지하면 이 경로가 막힌다. 요건을 직접 지정하는 이유는 규칙 전체에 관할이나 날짜처럼 독립적인 조건이 있을 수 있기 때문이다. 소비하는 규칙의 주장자와 부정 위치에서 평가되므로 증명책임을 대조한다. [양쪽 경계의 동치 정리](LexKernel/Semantics/PositiveSupport.lean)와 [반례](LexKernel/UnmetRequirementTests.lean)에서 미입력·미증명·다른 근거·적용 배제·무효화를 구분한다. 별도의 부인 명제가 필요하면 명시적으로 선언한다.

[당사자와 행위의 치환](LexKernel/Core.lean)은 여덟 법적 지위에 대해 한 곳에서 정의합니다. 개별 관계는 당사자를, 행위 바인딩은 맥락을, [공동 사건](LexKernel/Semantics/Joint.lean)은 둘을 함께 바꿉니다. 행위 방향을 반대로 하는 연산과 치환의 순서를 바꿔도 결과가 같은 경우, 상관 지위와 대립 지위 및 [기존 충돌](LexKernel/Semantics/Relations.lean)이 보존됩니다. 두 당사자를 한 사람으로 묶으면 새 충돌이 생길 수 있으므로 치환 전 결과만으로 충돌 검사를 끝내지 않습니다.

[판단의 동일성](LexKernel/NormativeIR/Judgment.lean)은 선언과 실행 양쪽에서 같은 타입을 쓴다. `Judgment.ir`는 정규화된 판단을 보존한다. `Judgment.ir_eq_iff_mem_views`는 실행 키가 일치할 필요충분조건이 공개된 관점 중 하나에 속하는 것임을 증명한다. JSON은 내보낼 때만 구성한다.

| 경계 | 책임 |
|---|---|
| [Core](LexKernel/Core.lean), [NormativeIR](LexKernel/NormativeIR/Rule.lean) | 호펠드 관계, 단위가 있는 산식, 절차와 수권 |
| [Laws](LexKernel/Laws/Registry.lean) | 원문 참조, 기초 해석, 법령별 순수 선언 |
| [선언 검사](LexKernel/Semantics/Declarations.lean) | [준용 전개](LexKernel/Semantics/Adaptation.lean), [공개 판단 연결](LexKernel/Semantics/JudgmentLinks.lean), 위임·권한 및 정적 입력 검사 |
| [사건별 선택](LexKernel/Semantics/Selection.lean) | 관측 가능한 사건과 적용할 판본, 누락된 이력, 진단 및 [프로그램](LexKernel/Semantics/Program.lean) 구성 |
| [평가용 변환](LexKernel/Semantics/Compile.lean) | 프로그램의 조건과 판단을 평가용 색인으로 변환하고 선택된 증명 정책에 맞게 관측값을 전달 |
| [RefEvaluator](LexKernel/Semantics/RefEvaluator.lean) | 긍정·부정 의존을 구분하는 고정점 |
| [Ports](LexKernel/Ports/CaseInput.lean) | JSON을 값으로 변환하고 버전이 있는 표현식을 내보냄 |
| [Application](LexKernel/Application/Evaluate.lean) | 결정의 층위, 근거 경로, 금액, 반사실 분석과 배분 |
| [Theorems](LexKernel/Theorems.lean), [KernelTheorems](LexKernel/Semantics/KernelTheorems.lean) | 실행식 성질과 추상 커널의 조건부 정리 |

[slotOccurrences](LexKernel/Semantics/InputSchema.lean)는 요건과 예외에 나타난 슬롯의 순서와 중복을 보존합니다. 입력 검증과 질문 목록은 전체 판본을 확인하고, [판정 환경](LexKernel/Semantics/Compile.lean)은 해당 시점에 채택한 규칙의 증명 슬롯을 한 번 수집합니다. `Program.proofSlots_eq`는 선언 순서와 종류의 보존을, `Program.proof_read`는 증명도와 명시적 증명 실패를 같은 선언으로 평가함을 보입니다.

## 선언과 출처

[같은 판본 안의 조건부 변경](../docs/semantics/well-founded-semantics.md#같은-판본-안의-조건부-변경)은 `Revision.authority`에 수권 규칙 ID를 지정하고 해당 규칙의 결론에 `Judgment.revision`으로 원경로와 변경 경로를 명시한다. 원규칙의 `revisions`를 [전개기](LexKernel/Semantics/Expansion.lean)에 전달한다. 한정된 금액 변경과 결과 전체의 교체는 [서로 다른 연산](LexKernel/NormativeIR/Revision.lean)이다. 단일 조문 준용의 모델과 공동 인스턴스의 복사 대상, 신규 입법안에는 복수 변경 경로를 허용하지 않는다. 일반 사건에서는 전개된 경로도 동일하게 구체화하고 입력·판본·권한을 검사한다.

[논증 선호](../docs/semantics/justification.md)는 쟁점과 단계가 일치하는 직접 근거를 요구한다. `Priority.stronger`가 같은 맥락에서 간접적인 반대 경로가 있는지도 확인한다.

`Slot`은 증명 기준과 부담자가 있는 사실 질문이다. `OpenSlot`은 사실 질문과 법적 평가를 구분한다. [StatutorySlot](LexKernel/Semantics/ObservationKeys.lean)은 해당 질문이 등장한 규칙과 요건·예외 구분을 함께 보관한다. 별도 레이블이나 부담자 복사본을 받지 않는다. 기존에 이 구조체를 직접 만들던 코드는 `StatutoryRule.slotSites`나 `Program.slotSites`를 사용한다. `SlotKind`는 경험적 단위, 규범적 평가, 재량 및 일반조항이라는 독립적인 검토 관점을 표현한다. `normativeSlot`에는 증명책임자를 기재하지 않는다. 이미 선언된 질문을 자동으로 특정 검토 관점에 배정하지 않는다.

법령 선언은 `Core`와 `NormativeIR`에만 의존합니다. `Semantics`가 선언을 실행식으로 옮깁니다. 요건사실의 네 역할은 `PropositionRole`로 통일하고, 절차상 위험이 어느 편에 있는지는 `PropositionRole.toBurdenRole`로 정합니다. 기존 `BurdenRoleIR`을 직접 참조하는 Lean 코드는 `LexKernel.PropositionRole`을 사용합니다. 권리저지사실의 이름은 공개 형식과 같은 `obstructive`입니다.

## 식별자와 표시 문구

[Judgment.checkIdentity](LexKernel/Semantics/InputSchema.lean)는 상관관계 양쪽의 이름을 같은 표준형에서 확인한다. 별도 범위가 없는 법률관계도 양 당사자와 행위가 필요하다. 기관 사실은 인수가 없을 수 있다. 선언한 인수를 빈 문자열로 채우는 것은 허용하지 않는다.

유동적 무효의 해소 조건에도 식별자가 필요하다. [논증 식별 검사](LexKernel/ArgumentIdentityTests.lean)는 독립 비교와 성문법 결합에서 같은 판단을 읽고, 잘못된 결론을 내는 논증이 다른 근거를 공격할 수 없음을 확인한다.

[hasVisibleText](LexKernel/Core.lean)는 공백, 제어 문자, 점자 공백, [Unicode 17의 Default_Ignorable_Code_Point](https://www.unicode.org/Public/17.0.0/ucd/DerivedCoreProperties.txt)만 들어 있는 이름과 근거 문구를 거른다. 텍스트 중간의 문자를 지우거나 비슷해 보이는 두 이름을 같은 식별자로 바꾸지 않는다. 같은 표기가 다른 개념을 뜻할 수 있으므로 역할과 적용 범위는 명시적으로 선언한다.

## 개념과 실행 규칙

`primary`와 `additional`은 한 규칙이 지지하는 비어 있지 않은 결론 목록입니다. `.institution`은 제도적 사실, `.position`은 지위, `.validity`는 지정된 행위의 효력입니다. `.normValid`는 조건에서만 조회할 수 있습니다. `.judgment`는 결론의 지지 여부를, `.supportedBy`는 특정 규칙에서 그 결론으로 가는 경로를 조회합니다.

`그리고`, `또는`, `.neg`는 [NAND 한 종류](LexKernel/Semantics/JudgmentIR.lean)로 컴파일됩니다. [표현력 정리](LexKernel/Expressiveness.lean)와 [법령 조건식의 보존 증명](LexKernel/LoweringSafety.lean)은 비교용 명세로 동치를 검사합니다. [법령별 안전성](LexKernel/StatuteSafety.lean)은 실제 컴파일한 규칙의 요건과 예외를 검사합니다.

정적 그래프의 judgmentLinks는 전제·예외의 위치, 극성, 정규 판단과 생산 후보를 기록합니다. 개별 지지는 지정 경로만, 공적 판단은 전 판본의 후보를 가리킵니다. 실제 사건의 선택은 paths의 premises와 guardSelections에서 확인합니다.

[규범 심사](LexKernel/Application/NormReview.lean)는 심사 근거가 된 규칙을 `ReviewedFinding.authority`에 함께 보관합니다. 단건과 일괄 심사 모두 [`evaluationPaths`](../docs/semantics/edition-review.md#원문-판본과-본안의-선택-경로)를 만들 때 본안의 `Selection`을 그대로 사용합니다. 원문에 속하는 규칙 ID를 준용 전개까지 모은 뒤 본안에 적용한 판본에서 선택 여부와 기준일을 읽습니다.

## JSONL

[요청 해석](LexKernel/Ports/Evaluation.lean)에서 단건, 배분, 공동 심사, 규범 심사 기록을 구분하고 [응용 계층](LexKernel/Application/Requests.lean)이 주입받은 법령과 정책을 적용합니다. [역할 선언](LexKernel/NormativeIR/Profile.lean)으로 `grounding`을 한 번 검증하고 [경로 및 규범 심사](LexKernel/Application/Binding.lean)와 [구체화](LexKernel/Semantics/Specialize.lean)에 같은 결과를 넘깁니다. [공동 심사](LexKernel/Application/JointInput.lean)는 제출한 행 전체에서 산출한 법령과 생산자 목록을 함께 받습니다. `id`, `scope`, `roleBindings`는 배분의 각 행에서만 사용합니다. 배분 전체에는 `relations`와 `openWorld`만 허용합니다. 분석 질의나 다른 심사 요청을 행에 중첩할 수 없습니다.

등록되지 않은 최상위 필드와 증거·합의에 덧붙인 권위 표시는 입력 오류입니다. `facts` 안에는 해석 어댑터가 관찰할 부가 자료도 입력할 수 있습니다. [공통 입력 검사](../tests/request-contract.test.mjs)는 같은 요청을 직접 실행과 CLI로 대조합니다.

[효력 상실 심사](LexKernel/Application/NormReview.lean)에서는 단건과 일괄 심사가 공통으로 호출하는 `Assessment.reviewAuthority`가 `stipulations`가 있는 심사 기록을 거부합니다. 해당 합의를 다른 규칙만 읽는 경우에도 마찬가지입니다. 일반 사건의 `assess`는 등록된 합의와 상관 지위를 같은 정규 판단으로 처리합니다. [가상 투영](../docs/semantics/edition-review.md)은 가정한 종료일로 기간만 계산하며 심사 권한을 증명하지 않습니다.

[요청 해석기](LexKernel/Ports/StrictJson.lean)는 평가·논증·입법 입력에서 같은 객체 안의 중복 필드를 거부합니다. 이스케이프를 푼 이름으로 비교하며, 배열의 서로 다른 행에 같은 필드를 쓰는 것은 허용합니다. UTF-16 이스케이프는 올바른 대리쌍을 하나의 문자로 읽고 짝이 없는 대리 코드를 거부합니다. Lean과 Rust 모두 최상위 객체나 배열을 포함해 최대 127단계의 중첩을 허용합니다. 문자열 안의 괄호는 세지 않습니다.

저장소 루트에서 `node scripts/run.mjs eval`을 실행합니다. 각 줄은 JSON 한 개입니다. 실패하면 그 줄에 `error`가 돌아옵니다. 금액과 비율은 정수입니다. 원화, 개월 수, 백분율, bp는 별도 단위입니다. 큰 정수를 읽을 때 클라이언트의 정밀도에 주의하세요.

```json
{"timeline":{"asOf":"2026-06-01"},"facts":{"monthsSinceLastIncrease":13,"currentRentWon":1000000,"requestedRentWon":1030000,"localOrdinanceCapBps":300},"slotInputs":{"HL-SLOT-7-1-INCREASE-ASSESSMENT":{"kind":"assessment","value":true,"basis":"제7조","reason":"변동으로 조정이 필요한 사례"},"HL-SLOT-7-1-INCREASE-FACTS":{"kind":"proved","std":"highProbability"}},"sensitivity":"RULE-HL-7-1"}
```

- `facts`의 생략은 미상, `null`은 명시적 부재입니다. 불리언은 직접 주어진 사실입니다. 증거 객체의 `kind`는 `proved`, `disproved`, `unproven`입니다. 마지막에는 비어 있지 않은 `burdenBearer`가 필요합니다. 이 세 필드 외의 메타데이터로 권위를 부여할 수 없습니다. `std`는 `primaFacie`, `highProbability`, `beyondReasonableDoubt`입니다.
- `unproven.burdenBearer`는 규칙이 명시적으로 `.fromRecord`를 허용한 사실에만 위험을 배정합니다. 부담을 배정하지 않은 사실은 미정으로 남습니다. [증명책임](../docs/semantics/burden-of-proof.md)을 참조하세요.
- `slotInputs`의 미입력과 `"undecided"`는 증명 부족과 구분합니다. `stipulatedJudgments`는 법령이 허용한 명제에 한합니다. 테스트용 `--fixture`에서만 `ruleIds`로 부분 프로그램을 지정합니다.
- `procedure` 기본값 `civilPleading`은 미정 예외에 민사 절차의 기본 처리를 적용합니다. `openRecord`는 재판 층의 미정을 유지합니다. `epistemic`, `adjudicative`, `pleadingClosure`는 각각 논리값 문자열입니다. 절차 종결 후에도 미정일 수 있습니다.
- `normativeConflicts`는 [상반 결론의 발견](../docs/semantics/normative-semantics.md#상반-결론의-발견) 결과입니다. 각 쌍의 `pleadingClosure`가 `"true"`이면 두 경로 모두 같은 범위에서 종결 후에도 지지됩니다. `attacksOther`는 상대에 대한 직접 공격 선언입니다.
- `coverageGaps`는 선택된 규칙 중 해당 판단을 지지할 생산자가 없고, 시기별 표에 연결된 생산자가 적용 기간 밖인 경우를 표시합니다. 적용 자료가 없는 것만으로 거짓을 확정하지 않습니다. 다른 명백한 요건 실패는 그대로 반영합니다.
- `normValid`는 무효화 공격의 결과입니다. `conditionsSatisfied`와 `procedurallyEstablished`는 배제 전 요건입니다. `pleadingClosure`는 배제 후 채택 여부입니다. `effectFullyDetermined`는 해당 경로의 결론과 금액이 확정됐는지 표시합니다.
- [판단 출력](LexKernel/Ports/Judgment.lean)은 선언과 사건에서 같은 형식을 쓴다. 행위 효력 표지는 `valid`, `void`, `pendingVoid`이며 마지막 표지 뒤에는 공백과 보완 조건을 담은 JSON 문자열 하나가 온다.
- `rules[id].conclusions`에는 그 규칙에서 반박을 통과한 결론만 들어갑니다. `effect`와 `validity`는 그중 첫 지위와 첫 행위 효력이며 없으면 `null`입니다. 내보내기에서는 선언된 전체 목록과 그 첫 항목들을 표시합니다. `judgments[].paths[].supportTruth`는 해당 경로의 지지 상태이고 `ruleTruth`는 규칙 채택 여부입니다.
- `judgments[].paths`에서 같은 결론의 지지 규칙과 반박을 확인합니다. `sensitivity`는 선택한 규칙에 영향을 주는 슬롯을 전수 검사합니다. 선택한 규칙에서 도달 가능한 열린 슬롯이 12개를 넘으면 오류를 반환합니다. 모든 열린 슬롯을 제공한 상태에서 조건 분기를 선택하므로, 슬롯을 추가할 때 바뀌는 분기와 간접적인 공격 경로도 반영합니다.
- `relations`에 각 사건과 `id`, `scope`를 함께 넣으면 동일 주택별 공동 상한을 배분합니다. `openWorld` 기본값은 `true`입니다. `roleBindings`의 역할별 개체 ID로 판정 후 지위를 구체화합니다. 바인딩하지 않은 역할은 관계마다 구분합니다. `boundEffects`와 `boundValidities`에 지위와 행위 효력을 각각 모읍니다. 명단이 완전할 때만 `false`를 사용합니다. 공동 상한 불일치와 중복 ID는 오류입니다.
- [배분](LexKernel/Application/Allocation.lean)은 관계별 원본 입력에서 슬롯과 조건 분기에 쓰는 키의 자료 종류를 확인한 뒤 기준일에 보이는 자료만 묶습니다. 공개일이 기준일보다 늦은 자료도 잘못된 키로 제출하면 오류입니다.
- `roleBindings`에는 [지위와 대항력 판단의 당사자](LexKernel/Semantics/Relations.lean), [동일인·집단·범위 역할](LexKernel/Semantics/Grouping.lean)만 지정합니다. 범위 역할을 다시 지정하면 행의 `scope`와 같아야 합니다. [역할 검사 예시](../tests/relations.test.mjs)를 참조하세요.
- `Semantics.GuardTrace`는 선택된 분기의 전제와 선택 근거를 함께 기록합니다. `HistoricalInputs`는 과거의 증거값·합의 의존성과 현재 또는 과거의 분기 선택 의존성을 구분합니다. `slotDependencies`와 `stipulationDependencies`에는 선택 근거가 포함되며 증거 제안이나 민감도 분석에는 실제 값 읽기만 사용합니다.
- 단건의 `proofSlotIds`와 배분의 `relationSupport[].proofSlotIds`는 선택한 분기와 과거 이력에서 읽는 증거 슬롯입니다. 배분에서는 각 관계의 개별 규칙과 [공동 금액·자격 규칙](../docs/semantics/relations.md)을 각각 실제로 평가한 자료에서 추적합니다. `boundEffects`, `boundFindings`, `boundValidities`와 충돌 쌍의 `support.records`에는 해당 결론을 지지한 관계별 슬롯과 합의 의존성이 있습니다. [해석 어댑터](../src/interpretive/README.md)는 이 정보를 사용해 출처를 표시합니다.
- `Application.ReportAudience.adapter`는 단건과 공동 사건의 Lean 응답에 `proofSlotIds`를 추가합니다. 단건은 날짜가 지정된 관찰이 있으면 `admittedObservations`도 반환합니다. 공동 사건의 `jointSlots`와 배분의 `relationSupport`도 이 해석 단계에서 사용합니다. [일괄 심사](../docs/semantics/review-batch.md)의 본안은 `.publicResult`로 평가해 제안용 자료를 만들지 않습니다. [Rust의 공개 변환](../src/interpretive/mod.rs)은 `lexctl eval` 응답을 내보내기 전에 이 네 필드를 제거합니다.

`lexkernel export`는 감사용 `lexkernel/1` 전체 트리를 출력합니다. 커널에 파일 I/O, 해석 플러그인, 법령명에 의존하는 분기를 넣지 마세요.

## 실행 경로의 증명 범위

[공격의 판정과 보고](LexKernel/Semantics/DefeatReport.lean)는 같은 고정점에 사용한 규칙을 읽는다. `exclude`와 `invalidate`는 모두 대상 규칙의 적용을 막지만 `normValid`에 영향을 주는 것은 후자뿐이다. 결론에 대한 반박은 판단별 지지 경로에서 별도로 읽는다. 대상이 없으면 조회 결과가 없고, 유효하다고 표시하지 않는다.

`DefeatIndex`는 실제 프로그램과 평가 결과에 매여 있다. 확정 공격·미정 공격의 순서와 무효화 결과가 직접 조회와 같다는 증명을 담는다. [평가기](LexKernel/Semantics/RefEvaluator.lean)의 `stepProgram_eq_indexed`는 매 단계의 지지·공격 대상을 배열에 표시하는 구현에 대해서도 성립한다. 인덱스를 할당하는 크기는 선언된 규칙 수와 판단 수에 한정한다.

[판결 충돌](../docs/semantics/judicial-conflict.md)과 [민사판결의 구속 범위](../docs/semantics/civil-review.md)는 해당 심사 절차가 원래 요청으로 계산한 결과를 각각 증명합니다. 작성자가 선택한 별도 심사 함수로 얻은 값은 실험용으로만 구분합니다.

[미정 상태 진단](../docs/semantics/well-founded-semantics.md#진단)은 최종 판단층의 미정 간선에 한해 [한 단계 변화](LexKernel/Semantics/CycleDiagnostics.lean)를 검사합니다. 의존성 감사에는 원래 그래프를 씁니다. `eval`과 `compare`에 공통으로 쓰는 [출력 변환](LexKernel/Application/CycleDiagnostics.lean)은 이 결과를 규칙 ID 및 판단과 연결합니다. 동일 프로그램의 그래프와 고정점만 받을 수 있도록 두 등식을 요구합니다. 독립 논증을 읽는 Lean 코드에서는 `Justification.Resolution d ctx layer`로 논증망·맥락·평가 층을 지정합니다.

[사건 설명 조회](../docs/semantics/justification.md#lean에서-사건-설명-조회하기)는 승인된 `Assessment`의 `explanation.paths`와 `obligationRows`를 사용합니다. [회귀 검사](LexKernel/AssessmentExplanationTests.lean)는 원문, 결론, 순번 및 실행 기록을 서로 다른 심사에서 가져와 조합하는 호출을 확인합니다.

[미정 상태 진단](../docs/semantics/well-founded-semantics.md#진단)은 최종 판단층의 미정 간선에 한해 [한 단계 변화](LexKernel/Semantics/CycleDiagnostics.lean)를 검사합니다. 의존성 감사에는 원래 그래프를 씁니다. `eval`과 `compare`에 공통으로 쓰는 [출력 변환](LexKernel/Ports/CycleDiagnostics.lean)은 이 결과를 규칙 ID 및 판단과 연결합니다.

[등록 규칙 조합 검사](LexKernel/RegisteredCompositionTests.lean)는 제768조 혈족 관계의 선택지 분할, 헌법재판소법 제47조 제2항의 양립 가능한 분류, 민법 제142조 착오 취소에 적용한 가정적 순환을 빌드마다 실행합니다. 등록 규칙에서 가져온 국소 집합에 대한 검사입니다. 민사판결의 구속 범위는 법률 어댑터인 CivilReview에서 따로 검사하며, 일반 평가 요청에 가정적 의존성을 부과하지 않습니다.

`Semantics/CompiledSafety.lean`은 수치식의 부분정보 평가가 관측값을 보존하는 구체화 결과를 포함함을 증명합니다. `Program.compiled_convergence`는 컴파일된 두 층의 고정점 일관성을, `compiled_partiality`는 같은 프로그램과 분기 선택에서 입력 환경을 구체화할 때 확정된 인식적 판단이 유지됨을 증명합니다. 법령 버전이나 분기가 달라지는 재컴파일에는 이 정리를 적용할 수 없습니다.

[제도적 전이](../docs/semantics/transitions.md)는 권능 근거, 행사, 적법성, 효력과 관찰된 상태를 구분합니다. `TransitionSpec`의 권능은 성공 가능한 각 분기에서 긍정적으로 요구되어야 합니다.

준용에 `adaptedGrantEvent`를 선언하면 해당 사건 날짜가 주어진 경우 취득일이 행사 기준일 이내인지 판정합니다.

[판단별 정당화](../docs/semantics/justification.md)에서 근거 규칙, 원문, 전제, 증거, 공격 대상과 입증 부담을 확인할 수 있습니다. 명시적 논증망은 동일한 고정점 평가기를 사용합니다.

[규칙 효과](LexKernel/Semantics/RuleEffects.lean)는 `HistoryEffects.ruleEffects`로 해당 평가층의 규칙과 기록을 함께 읽습니다. `Program.ruleSupport`가 주결론과 추가 결론별로 구한 지지를 채택 목록과 효과 확정성에 함께 사용합니다. 주결론이 참인 생산자에게만 금액·의제·지분을 귀속합니다. `HistoryEffects.ruleEffects_order`는 선택한 규칙 순서가 보존됨을 보입니다.

응용 계층은 검증된 실행에서 얻은 `RuleEffect`를 공개 JSON으로 변환합니다. 출력의 `status`를 다시 읽어 확정성을 결정하는 경로는 없습니다. 정확한 0원은 확정 금액이며 금전채무의 원금과 이행 금액에는 양수만 인정합니다. [효과 귀속 검사](LexKernel/EffectAttributionTests.lean)는 부분 반박, 계산 오류 가능성, 빈 명부와 누락된 명부를 대조하고 [기존 출력 형식](../docs/semantics/normative-semantics.md)을 검증합니다.

[상관관계](LexKernel/NormativeIR/Judgment.lean)는 수권·의무 선언과 생산자 검증에도 적용합니다. `ConditionExpr.powerPath_correlative`와 `StatutoryRule.declaresPosition_correlative`는 [지지 경로](LexKernel/Semantics/Compile.lean)가 관계를 표현한 쪽에 따라 달라지지 않음을 보입니다.

`FiniteRelation`은 부분적으로 알려진 명단의 소속 여부와 합계 구간을 다룹니다. `Grouping`은 배분 규칙에 선언하며 같은 범위와 같은 배분 단위에서 금액을 먼저 합산합니다. 배분과 무관한 법적 효과에는 원래 사건 입력을 사용합니다.

[관계 식별자 검사](LexKernel/Semantics/RelationInput.lean)는 JSON 해석과 Lean의 직접 배분에서 같은 입력 규칙을 적용합니다. `RelationRow.external_actor`는 입력에 명시한 당사자가 계약별 역할과 집단에 쓰는 내부 식별자의 접두사를 갖지 않음을 보입니다.

[결합 검증](LexKernel/CrossDomainTests.lean)은 쟁점별 증거 판단, 명단의 정족수, 권능과 효력 범위를 한 의결 사례에서 함께 검사합니다. [배분 구체화 검사](../tests/relational-refinement.test.mjs)는 세 계약의 모든 분할을 양쪽 실행 경로로 대조합니다.

[공동 추론](../docs/semantics/relations.md#여러-법적-객체의-공동-추론)은 `joint`로 여러 표결·의안·소추·대행·임명을 한 프로그램에 전개한다. 각 행의 증거와 이력은 독립적인 주소를 사용하고, 법령이 지정한 생산자와 행사일만 공유한다.

합의는 [분기 선택과 지지 검사](../docs/semantics/well-founded-semantics.md)에서 같은 정규형을 씁니다. Lean 작성자는 `Application.checkedDecision`으로 합의와 실제 지지 경로의 충돌까지 검사합니다.

## 유한 명단

`rosters`는 명단별 `rows`와 `openWorld`(기본 참)를 받습니다. 행마다 고유한 `id`, 선언된 `class`, 구성원 여부 `included`를 둡니다. 생략하거나 null로 둔 소속은 미정입니다. 명단이 없을 때 인원은 0 이상으로 열려 있습니다. `ValueExpr.count`는 명단과 분류를 지정한 무차원 수량입니다. 지분은 판단에 성공한 경로에서만 `shares`의 분자·분모 쌍으로 출력합니다. 열린 명단에서는 추가 구성원을 배제하지 않습니다.

## 입력 계약

[필수 전제 검사](LexKernel/Semantics/Premises.lean)는 규칙에서 반드시 인용하는 긍정 전제와 사건에서 답변이 필요한 질문을 같은 구조로 찾는다. 긍정 인용은 부정 아래로 들어가지 않는다. 질문은 긍정·부정 어느 쪽을 확인할 때에도 심사 범위를 따른다. [보충 논증 검사](LexKernel/InquiryWarrantTests.lean)는 미개시 심사와 답변이 없는 심사를 구별한다.

[선택 심사](LexKernel/Semantics/Inquiries.lean)는 법령이 함께 심사하도록 선언한 질문들을 묶습니다. `inquiries`로 질문을 선택하면 같은 심사에 속한 질문도 열리고, 답변과 증거의 제출 시점은 그대로 유지됩니다.

[법률 판단 읽기](LexKernel/Semantics/Compile.lean)는 각 시점의 `Inquiry.answer`를 사용합니다. 당시 심사할 수 없는 질문은 긍정과 부정 모두 미정으로 둡니다. [논증 자료 검사](LexKernel/Semantics/RecordAdmission.lean)는 전체 선언에서 심사 개시용으로 지정된 키를 증거로 읽는 요청을 거부합니다. [해지 통지 검사](../tests/inquiries.test.mjs)는 접수 이후에 열린 심사와 접수 당시의 심사를 나중에 공개한 경우를 구별합니다.

같은 배분 범위에서는 기록 기준일과 절차, Grouping의 공통 사실과 사건이 일치해야 합니다. 각 행을 기록 시점에 투영한 후 이 조건을 검사하고 가구별로 묶습니다. 공개 전 슬롯을 가정하려는 요청은 투영 전에 검사합니다.

[공격 대상 주소](LexKernel/Semantics/JudgmentIR.lean)는 성문법의 적용 배제·효력 상실, 독립 논증 및 통합 논증에서 같은 방식으로 정합니다. `CoreProgram.targetIndices_sound`와 `targetIndices_complete`는 선택된 목록에서 각 주소가 지목한 이름에 대응하고 요청한 이름이 존재하면 주소를 얻음을 보입니다. 어떤 판본을 선택해야 하는가는 별도의 문제입니다.

[행사일 논증 검사](LexKernel/ArgumentOccurrenceTests.lean)는 당일 이의를 기준일에 시행된 규칙과 함께 평가합니다. 미래 판본 때문에 별도 고정점을 계산해도 원래 규칙의 순번과 그날의 순번을 혼동하지 않습니다. [의존 관계 감사](LexKernel/Semantics/ArgumentAudit.lean)는 전제가 확정되기 전의 이의도 추적합니다.

[논증 결합](../docs/semantics/statutory-arguments.md)은 판단 전체를 읽는 전제 공격과 지정 경로에 대한 공격을 구별합니다. 독립 논증의 층별 조회는 [논증 비교](../docs/semantics/justification.md)를 참고하세요.

같은 결론의 보충 논증에도 적용할 [필수 요건](../docs/semantics/statutory-arguments.md#같은-결론의-필수-요건)을 본문 표지로 지정합니다. [검사 사례](LexKernel/RequiredClauseTests.lean)는 선언별 부담자, 선택된 판본과 동결한 조건, 보충의 독립성을 확인합니다.

Lean 작성자는 결합 결과에서 `r.conflicts .epistemic`처럼 평가 단계를 지정해 [상반된 경로](LexKernel/Semantics/JoinedConflicts.lean)를 확인합니다. [결합 충돌 검사](LexKernel/JoinedConflictTests.lean)는 법규와 논증의 출처, 이의에 의한 배제, 개별 결론 반박, 행사일과 순환을 따로 확인합니다. 논증을 추가하지 않은 사건의 `normativeConflicts` 출력은 그대로 유지됩니다.

[증명책임](../docs/semantics/burden-of-proof.md)의 양극성 반복은 경로별 `oppositeBurdenPolarities`에 표시됩니다. 부담자 없는 증거의 미정은 Core와 컴파일러가 동일하게 처리합니다. [고정점 평가](../docs/semantics/well-founded-semantics.md)는 `refEvalProgram`을 사용합니다.

동일한 슬롯 ID의 증명 기준과 부담자는 모든 선언에서 같아야 합니다. 수치 키의 단위는 양쪽 입력 분기와 출력식을 포함한 모든 사용처에서 일치해야 합니다. 선택 필드 `units`에 `{"depositWon":"won"}`처럼 지정하면 해당 값과 선언 단위를 함께 검사합니다. `timeline.requiredEvents`로 열거한 날짜가 빠지면 입력 오류입니다. 그 밖의 날짜에는 기존 기준일 정책과 `anchorDefaulted` 표시가 유지됩니다. `literalOnly`는 이식한 문언 이외의 해석 연산을 제한하는 모형 설정입니다.

[판단의 동시 표현](LexKernel/JudgmentBoundary.lean)은 사실 입력에서 고정 프로그램 하나로 여러 판단의 증거 층 진리값을 표현할 필요충분조건을 증명합니다. [반례와 합성 사례](LexKernel/JudgmentBoundaryTests.lean)를 함께 확인할 수 있습니다.

[표현력과 재컴파일](../docs/EXPRESSIVE_BOUNDARY.md)은 유한 독립 입력에서의 표현 가능 조건과 분기 변경 반례, 서로 다른 사건의 인식 층 비교 정리를 설명한다.

별도 --arguments 진입점은 Ports/Arguments에서 입력을 확인하고 Application/Arguments가 [맥락별 논증](../docs/semantics/justification.md)을 비교한다.

[고정점 평가기](LexKernel/Semantics/RefEvaluator.lean)의 실행 시 최적화는 Lean의 csimp 동등성 정리로 연결한다. 한 단계에서 활성 규칙과 패배·지지 대상을 먼저 모으고 그 단계의 판단들이 공유한다. 입력과 평가 층을 바꾸면 다시 계산한다. 참조 정의와 정리의 대상을 유지한다.

[닫힌 명단의 소속 분석](LexKernel/Application/RosterAnalysis.lean)은 지정한 명단의 미정 인원이 8명 이하인 경우 두 소속값의 모든 조합을 확인한다. 기본 판정과 별도로 규칙별 층별 결과의 건수와 증인 하나씩을 보인다. 열려 있는 명단, 모순되는 완성, 관계 배분과의 혼용은 거부한다. [의결 사례](../docs/semantics/assembly-vote.md) 참조.

[복수 상한](../docs/semantics/relations.md)은 [배분 실행기](LexKernel/Application/Allocation.lean)에서 금액별로 계산한다. [Grouping.same_plan](LexKernel/Semantics/Grouping.lean)은 직접 지지와 보조 규칙을 거치는 지지 모두에서 배분 단위의 일치를 보인다. [배분 검사](LexKernel/AllocationTests.lean)는 합산한 권원을 개별 효과에 쓰거나 개별 효과를 보조 규칙을 거쳐 집단 권원으로 쓰는 경우를 거부한다. 같은 관찰과 별도의 보조 요건은 함께 사용할 수 있다.

[효력 범위 조회](../docs/semantics/transitions.md)는 기록일 현재 개별 주결론이 지정한 법률관계와 과거 기준일에 적용되는지 확인한다.

[유형이 있는 관계](../docs/semantics/relations.md)의 개체·역할과 유한 양화는 Semantics/Grounding.lean에서 기존 판단과 조건식으로 전개한다.

[추론 근거 공격](../docs/semantics/justification.md)은 맥락별 선호의 적용 범위를 독립적인 논증별로 검사한다.

[사건 이력](../docs/semantics/transitions.md)은 행사 당시 권능과 자료의 적용일·기록일을 구별한다. Lean에서 `let h := p.effectsAt c .pleadingClosure`를 한 번 얻고 `h.transitions`, `h.obligations`, `h.snapshot`, `h.prior`를 읽는다. 기존의 `Program.transitions`, `Program.obligations`처럼 별도 판정값을 받는 경로는 제거했다. 합의 전제와 상태 관찰의 충돌까지 검사할 때는 `let run ← Application.checkedEffects p c`로 실행을 얻는다. `run.layers`와 `Application.dependencyTrace run`이 같은 입력과 실행을 공유한다.

규칙에 `obligation`을 선언하면 단일 사건의 `obligations`에 의무 발생, 존속, 이행, 별도 해소, 기한 위반을 구분해 표시한다. [의무 이력](../docs/semantics/transitions.md#의무의-이력)에서 `accrual`은 발생일의 판단을 보존하고 판본 종료 시의 처리 방침을 지정한다. [잔액과 이전](LexKernel/Semantics/Obligations.lean)은 날짜별 이행액과 당사자 변경을 추적한다.

[규칙 간 결과 전달](../docs/semantics/composition.md)은 선행 법령의 배분액과 상태를 후속 법령에서 사용하는 Lean API다.

[적용 구간](../docs/semantics/transitions.md#적용-구간과-기준일)은 원문·규칙·수치표에서 같은 양 끝의 포함 여부를 사용합니다. 법령 식별자와 원문 기록 식별자를 분리하고, 소유 법령을 지정한 `Source.span`에서 원문과 같은 적용 구간을 보존합니다.

[판본 선택](LexKernel/Semantics/Selection.lean)은 등록된 생산자가 있으나 기준일에 적용할 판본이 없는 공통 명제를 coverageGaps로 표시한다. 특정 규칙을 지목한 경로는 별도로 supportGaps에 남긴다. 다른 생산자가 같은 결론을 내도 해당 근거를 대신하지 않는다. closedHistory는 구간 밖에서 해당 경로가 존재하지 않음을 확인한 선언에만 쓴다. 별도 지정이 없으면 과거의 규정 누락을 미정으로 둔다. 등록 자체가 안 된 조문과 부칙은 탐지하지 못한다. `Program.support_has_producer`는 근거 경로가 참이면 현재 선택한 생산자가 그 결론을 실제로 선언했다는 것을 보인다.

[StatutoryArguments.resolveCase](../docs/semantics/statutory-arguments.md) evaluates enacted paths and authorized arguments together. `selectUnstipulated` binds a successful build to its laws, record and optional fixture slice. Pass that selection to `StatutoryArguments.resolve` to reuse it. Only a Lean author can declare a warrant. The ordinary case input cannot introduce one.

[Reachability](../docs/semantics/reachability.md) computes recursive paths over finite relations. Only the current record may use a derived observation. The CLI accepts a single acyclic relation and returns definite distances when available.

[Cyclic composition](../docs/semantics/cyclic-composition.md) checks recursive links, proves bounds for joint resolutions and certifies finite feedback over named support values.

[CapacityArgumentTests](LexKernel/CapacityArgumentTests.lean) distinguishes public conclusions from named statutory paths under hypothetical attacks and alternative arguments.

The [distance proofs](LexKernel/Semantics/Reachability.lean) cover shortest paths, common endpoints and the preservation of returned distances under admissible refinements.

[Typed declarations](LexKernel/NormativeIR/Grounding.lean) expose signatures and binding to law packages. The compiler, finite relations and their preservation proofs remain in [Grounding](LexKernel/Semantics/Grounding.lean). A signature fixes the roles and sorts. Distinct acts still need distinct input identifiers.

[State effects](../docs/semantics/transitions.md) have a start and optional exclusive end. Supersession targets named contributions and can persist beyond a replacement’s exclusive end if explicitly declared. Authority remains assessed at occurrence.

[Repartition](LexKernel/Semantics/Decomposition.lean) preserves ordered compiler inputs. Crossing a stage boundary requires a separate proof. Feedback.solveMonotone uses a proof about the actual trial function for the current case.

[Exercise-time checks](../docs/semantics/transitions.md) bind a named power and the complete exercise premise to the recorded event. A later grant cannot authorize a past exercise.

TemporalEffect.dayLE compares two calendar dates with an optional displacement in days. DatePoint.fixed cannot be overridden by case input. DatePoint.event uses the visible record, and DatePoint.asOf uses the current evaluation cutoff.

Grounding.Signature.template names the slots in a registered declaration. A concrete use binds identifiers by role and kind. Signature.within adds the legal scope to distinguish repeated acts involving the same parties.

[Law vocabulary](../docs/semantics/vocabulary.md) separates signatures from rule conditions and keeps a common concept in one module when statutes and decrees exchange it.

Historical grants exclude future anchors. Transition state is local to the ordered parties, object, jurisdiction and result. A supplied observation shared by distinct scopes is ambiguous and rejected. See [transitions](../docs/semantics/transitions.md).

The exported `temporal` field is the rule’s declared effect. Dates inside `pre` and `exc` retain their logical scope. A test of an elapsed interval under a negation or alternative never supplies an effect.

[External legal premises](../docs/semantics/epistemic-semantics.md) without a producer in any edition remain unknown unless expressly supplied. Their absence is distinct from a missing edition.

When an ambiguous fact is split, declare an `InputConstraint.retired` with the former key and its replacements. The evaluator rejects supplied obsolete values, including false and explicit absence, and names the alternatives. It never infers which replacement was intended.

[Evidence identity](../docs/semantics/vocabulary.md) is checked across packages before filtering by date. A slot name cannot also address a fact, including in a dated record.

[Observation](../docs/semantics/observation.md) proves when current results suffice under repeatable changes and returns separating traces for a specified finite suite.

A statutory `Warrant` that supplies a judgment or challenges an inference must declare the operation and its effect direction. [Interpretation tests](LexKernel/InterpretationTests.lean) check admission, substitution and withdrawal without editing the statute.

[Office](LexKernel/NormativeIR/Office.lean) matches an actor, institution, office, action and matter at the exercise event. List the applicable holders, substitutes and suspensions explicitly. Each matching mandate supplies its own evidence and optional inclusive start and exclusive end. A missing named date remains unknown. [Company signing tests](LexKernel/OfficeTests.lean) combine these conditions with an independent grant and `exerciseAt`.

[사건별 결합](../docs/semantics/relations.md)은 법령의 서명을 컴파일 전에 실제 식별자에 연결한다. 규범의 근거와 전제가 같은 관계를 청구권과 의무로 나누어 적은 경우에도 원래 표기를 유지하면서 같은 행위 범위를 결합한다.

[논증 증거](../docs/semantics/statutory-arguments.md)는 공개일을 적용하기 전에 원기록과 전체 법령 판본의 관찰 경로를 검사한다. 새 증거 이름은 허용하며 사실과 증명 슬롯의 동명 입력은 거부한다.

[논증 전제 검사](LexKernel/ArgumentPremiseTests.lean)는 비활성 판본의 공개 판단을 논증만 읽는 경우와 다른 규칙도 읽는 경우를 대조한다. `withPremises_retains`는 기존 공개 키의 인덱스, 선택된 규칙과 지지 경로의 보존을 증명한다.

[규범 변경](../docs/semantics/enactment.md)은 검토된 판본과 제도적 행위의 근거 경로를 연결한다. `Enactment.run`은 앞서 시행된 상위 판본을 다음 입법의 수권 근거로 삼아 시행·교체·폐지 이력을 계산하고, 판본이 확정되면 별개 사건을 다시 컴파일해 판단한다.

입법 단계는 해당 법안의 키로 찾은 한 원기록에서 당일과 전날을 따로 평가한다. 같은 법령 목록을 쓰는 별개 사건의 평가를 대입할 수 없다. `Result.rerun`은 같은 계획과 입법 기록, 후속 사건을 다시 평가하면 이력과 판정이 모두 일치함을 보인다.

입법의 행사·시행 규칙이 그 날짜의 판본 목록에서 빠진 경우에도 같은 규칙의 이력 공백을 확인한다. [검증 사례](LexKernel/EnactmentTests.lean)는 열린 공백이 후속 부정 판단을 성립시키지 않는지 검사한다.

[출력별 순환 의존성](../docs/semantics/cyclic-composition.md)을 증명하면 Feedback.solveLocal로 출력별 검증 표를 사용할 수 있다.

[절차별 증명](../docs/semantics/burden-of-proof.md)은 명시적으로 연결한 관측 자료만 공유하고 각 절차에서 판단을 독립적으로 계산한다.

[발생일](../docs/semantics/transitions.md) 전제는 establishedAt으로 지정한다. 권능 행사는 독립 수권을 요구하는 exerciseAt으로만 선언한다.


기관의 개별 수권은 `Office.Power.position`으로 표현한다. 사건별 수권은 `Power.template`에서 직위와 대상 역할을 선언한다. `Grounding.bindAction`은 같은 역할의 행위 인자만 사건과 대상에 한 번 결합한다. 상관·대립 지위에도 동일한 결합이 적용된다.

`Program.OriginTable`은 동일한 실행 프로그램 안에서 근거 경로 순서를 공유한다. 판본이나 시점이 달라지면 해당 프로그램의 표를 사용하며 원래 근거 목록과의 동일성을 Lean이 검사한다.

준용 원문에 우선관계가 있는 경우에만 `MutatisMutandis.newOverrideTarget`에 대체할 규칙을 지정한다. 원문에 해당 관계가 없으면 `none`으로 둔다.

[`replaceClause`의 대상](../docs/semantics/normative-semantics.md)은 원문 요건의 모든 성공 분기에 필요한 한 개의 긍정 절로 표시한다. 전이가 없는 준용에서는 준용 규칙의 `primary`에 그 규정의 적용 판단을 둔다. 전개 경로의 `premises`에서 이 규칙을 찾아 준용 자체의 판단 근거와 `normPremises`를 추적한다.

전개 경로의 `interpretiveAssumptions`와 내보내기의 `commitments`는 준용을 정한 조문의 해석 선택이다. 원형의 해석 선택은 양쪽에서 `adaptationContext.model.commitments`로 찾는다. `invoking`과 `model`은 각 규칙·원문 식별자, 판본 기준일, 해석 범위와 열거 방식을, `replacedClause`는 교체한 절을 표시한다. 전개 경로의 판본은 `invoking.anchor`로 선택한다. 원형에서 물려받은 시간 요건이나 단서에 쓰인 사건 날짜는 그대로 판정한다.

판결에 따른 효력 종료는 `Cessation.Policy`로 등록된 근거에서만 읽는다. `Cessation.close`는 평가 사본의 시간 범위를 줄이며 출처와 판단 내용은 보존한다.

판결에 따른 효력 종료는 `Cessation.Policy`로 등록된 근거에서만 읽는다. [심사](LexKernel/Application/NormReview.lean)에서는 전체 사건의 `Assessment.resolveReview`가 지지 판정과 종료 기준일을 함께 읽는다. `reviewFinding`의 성공 결과는 법령 목록·심사 경로·기준일을 보존하며 `projectReviewed`가 같은 목록에만 적용한다. 가정한 종료일로 기간을 계산할 때는 `Cessation.Hypothetical`을 사용한다.

등록된 입법 기록은 `node scripts/run.mjs enact`로 평가한다. [입력 예와 변경 이력](../docs/semantics/enactment.md#등록된-계획의-명령행-실행)을 참조한다.

경로 증거를 사건에 연결할 때는 [경로와 당사자](../docs/semantics/kinship.md)에서 선언한 역할 순서와 관측된 수량을 대조합니다.

[소급효과 조회](../docs/semantics/civil-cancellation.md)는 결론에 연결된 사람과 행위의 사건별 식별자를 사용합니다.

사건에 결합된 의무와 이행 경로가 같은 대상 역할을 명시하면 [의무 기록](../docs/semantics/relations.md)에도 그 식별자를 보존합니다.

[제도 변경](../docs/semantics/enactment.md)은 증거와 절차 양쪽에서 확인된 내용만 공통 판단으로 옮깁니다. 한쪽에서만 나온 부정은 확정 거절로 기록하지 않습니다.

[단계 조합](../docs/semantics/composition.md)에서는 비활성 판본까지 포함해 공통 관찰의 의미가 일치하는지 검증하고 결과에 증명을 포함합니다.

[상태 전이](../docs/semantics/transitions.md)는 법령의 수권 역할과 실제 행사자·상대방·객체를 나누어 기록합니다.

[같은 사람에 관한 사실](../docs/semantics/civil-cancellation.md)을 등록한 경우에만 적극적으로 주장한 동일성과 사건의 당사자 식별자를 비교합니다.

[공유 명부](../docs/semantics/composition.md)는 사건 전체에서 검사한 뒤 각 단계에서 사용하는 명부만 넘깁니다. 분류와 유일성은 공유하며 배분 가중치는 규칙별로 정합니다.

[취소소송 당사자의 식별](../docs/semantics/party-assertions.md)에서 당사자라는 주장과 비당사자라는 주장이 같은 사건의 같은 주체를 가리키는지 확인합니다.

조건 분기의 관찰 이름과 합의 가능한 공개 판단 후보는 Lean에서 계산합니다. 실제로 입력을 허용할지는 사건별 입력 규약에서 따로 검사합니다.

[행정심판과 제소일](../docs/semantics/administrative-remedies.md)은 전치에 관한 별도 판단이 있을 때 그 결과를 제소기간의 한 근거로 사용하고 인지 전 제소를 따로 기록합니다.

[제3자의 국외 재심청구](../docs/semantics/administrative-judgments.md)에서는 단기와 장기의 기준 사건을 따로 평가합니다.

[행정소송의 추후보완](../docs/semantics/administrative-remedies.md)은 민사소송의 기준을 준용하고 실제 제소일의 기간 준수 여부를 따로 검토합니다.

[재처분 의무](../docs/semantics/administrative-judgments.md)의 발생일과 이행일은 각각 해당 시점의 자료로 평가합니다.

[행정청의 기속](../docs/semantics/administrative-judgments.md)은 후속 처분 당시의 대상 부분과 관할을 기준으로도 확인합니다.

[제3자 재심사유](../docs/semantics/administrative-judgments.md)는 취소판결의 직접 효력을 별도 경로로 추적합니다.

[위헌결정의 효력](../docs/semantics/constitutional-review.md)과 재심청구는 각각의 기준일에 맞는 판본으로 검토합니다.

[취소소송 기간과 추완](../docs/semantics/administrative-remedies.md)의 연혁 검사는 처분 기록과 장애 사유 소멸일에 적용되는 판본을 구별합니다.

[전치 절차](../docs/semantics/administrative-remedies.md)는 재결일과 재결서 송달일을 구분하고 실제 제소일에도 당시의 전치 요건을 확인합니다.

[제도적 효력](../docs/semantics/effect-layers.md)은 성립 당시와 평가 시점에 같은 증거층을 사용하고 최종 적용값과 세 층의 결과를 함께 표시합니다.

[고정점 평가](../docs/semantics/well-founded-semantics.md)에서 판단의 인덱스와 반박 후보를 한 단계 안에서 재사용합니다. 단계별 동등성 및 예제의 두 경계는 Lean 커널에서 검증합니다.

[효력 상실 범위](../docs/semantics/edition-review.md)는 심판 대상과 원문 및 시행일을 따라 추적합니다.

여러 결정의 기록을 합산하려면 [심사 기록 묶음](../docs/semantics/review-batch.md)에 각 기록과 본안을 따로 제출합니다.

[관찰 이름](../docs/semantics/observation-keys.md)은 자료의 종류와 함께 확인합니다. 기록에서 보이지 않는 자료도 다른 통로의 이름을 쓸 수 없습니다.

[슬롯 가정 분석](../docs/semantics/slot-analysis.md)은 사건의 원래 기록을 보존하며 허용된 가정별 평가와 배제 사유를 함께 돌려줍니다.

[부분표의 표현 가능성](../docs/semantics/completion-boundary.md)은 고정된 입력 공간과 하나의 출력에 관한 성질입니다. 상충을 보이는 관찰 쌍도 확인할 수 있습니다.

주택임대차보호법상 대항력은 임차인과 주택에 관한 판단 및 제삼자에 대한 지위로 표시합니다. 임대차 자체의 유효성은 이 두 근거에서 추론하지 않습니다.

[금전 이행](../docs/semantics/transitions.md)은 의무와 사건 키로 구별합니다. 다른 근거가 같은 지급을 지지해도 중복 공제하지 않습니다.

[행위에 대한 독립 판단](../docs/semantics/act-findings.md)에서 유효성, 적법성, 취소 권능, 통용, 대항력 및 집행가능성을 나누어 조회합니다.

[법률 판단](../docs/semantics/epistemic-semantics.md)은 증명과 별도로 근거와 이유를 받습니다. 재량 행사는 권능과 선택 기록으로 따로 확인합니다.

[정당방위](../docs/semantics/criminal-proof.md)에서 침해의 부당성과 방위의 상당성을, [재심청구](../docs/semantics/constitutional-review.md)에서 이유의 동일성을 `Slot.legal`로 선언합니다. 침해 시점의 증거와 실제 기각결정의 기록은 각각 별도로 확인합니다.

[규범의 동일성](../docs/semantics/normative-semantics.md)은 명시적으로 선언합니다. 같은 규범을 지지하는 경로를 평가 시점마다 다시 선택합니다.

[행정소송의 추후보완](../docs/semantics/administrative-remedies.md)에서 준용 범위에 대한 판단과 보완 사실의 증명을 별도로 기재합니다.

단계별 합성과 채무 이행 후속 심사에서 `Result.replay`는 원래 법령 목록과 사건, 계획으로 계산한 이력과 후속 판정이 함께 보존됨을 보입니다. 전달한 상태의 적용일을 지우거나 다른 사건의 변제 이력을 붙일 수 없습니다.

[단계별 합성](../docs/semantics/composition.md)과 [순환 합성](../docs/semantics/cyclic-composition.md)은 전달받은 미결 판단과 수량을 사실 증명의 종결 대상에서 제외합니다.

[채권 이전과 변제](../docs/semantics/duty-successors.md)에서는 지급 시점의 채권관계와 별도 수령 근거를 확인한 뒤 잔액과 당사자 지위를 다음 단계로 전달합니다.

[효력 범위와 독립성](../docs/semantics/local-effects.md)은 두 전이의 변경 대상과 선행 요건을 함께 확인합니다.

[종전 판본의 전이](../docs/semantics/transitions.md)는 당시 권능과 효력 개시, 판본 종료 직전의 근거, 경과 규정을 따로 확인합니다.

[판본 선택](LexKernel/Semantics/Editions.lean)에서 일반 사건은 기록에 나타난 예정일로 적용 판본을 조회할 수 있습니다. 효력 상실 심사, 입법 이력 평가, 단계별 합성의 선행 판단은 `Program.authorityAtRecord`로 각 기록의 기준일까지 시행된 판본만 사용합니다. 시행 전 판본이 섞였으면 예정일은 그대로 두고 규범 전제와 이력 공백을 다시 연결해 지지와 반박을 재평가합니다. `Program.authorityAtRecord_started`는 선택된 모든 규칙이 이 시점 조건을 만족함을 보입니다.

[일부 규범의 심사](../docs/semantics/edition-review.md)는 원문 판본과 해당 규범을 함께 지정하고 다른 근거와 후속 처분을 재평가합니다.

[상충하는 확정 판단](../docs/semantics/judicial-conflict.md)은 개별 지지 경로를 유지하고 동일한 범위의 양립할 수 없는 판단을 후속 평가에서 미정으로 둡니다.

[규칙 분할의 검증](../docs/semantics/rule-partition.md)은 증명책임의 위치를 확인하고 각 층의 고정점에서 기존 판단과 분할 경로의 대응을 증명합니다.

[`Semantics.Frame`](LexKernel/Semantics/Frame.lean)은 정형성을 증명한 프로그램과 환경을 한 평가 층에 고정합니다. 순환 합성의 사영과 규칙 분할은 `Semantics.Simulation.transport`로 두 평가 결과의 하한·상한 대응을 함께 증명합니다.

[제약된 세계의 평가](../docs/semantics/constrained-worlds.md)는 가능한 관찰과 결과를 함께 보존합니다. 자연수 임계값으로 주어진 제약에서는 0과 각 경계에서 슬롯을 다시 평가합니다.

[행사의 선행 요건](../docs/semantics/causal-composition.md)은 각 행사일에 수권을 평가하고 여러 전이와 즉시 행사를 하나의 고정점에 연결합니다.

[후소에서의 판단](../docs/semantics/civil-review.md)은 전소 판결의 확정과 기판력 범위를 먼저 평가하고, 별도 근거가 있는 우선관계를 반영합니다. 판결 목록과 비교 근거 목록을 각각 열어 둘 수 있습니다. 금액이 일부만 겹치면 `paths.parts`에서 구간별 충돌과 우선관계를 확인합니다. 전액에 대한 전제는 모든 구간의 확정 판단이 같을 때만 확정됩니다.

[민사소송법 입력](../docs/semantics/civil-procedure.md)에서 상소 적법성, 쟁점 동일성 및 효력 대상자 자격은 법률 판단으로 받습니다. 주문 문언·목적물 소지·소송수행·추후보완 장애의 증명은 별도 슬롯에 기록합니다.

[민법 취소](../docs/semantics/civil-cancellation.md)는 제삼자 해당성과 대리권 범위를 법률상 평가로 받고 관여 사실과 대리의 근거 사실은 따로 확인합니다. [상속 적용례](../docs/semantics/succession.md)에서도 행위일, 법정 행위 해당성 평가, 상속권 상실을 구분합니다.

`inquiryGroups`는 단일 사건 평가에서 제공합니다. 배분에서는 각 행 안에 심사 요청을 전달할 수 있습니다. 공동 심사 모드의 별도 입력 형식에는 이 요청을 지원하지 않습니다.

`EpistemicStatus.checkObservation`은 사건 자료와 법률상 도출을 구별합니다. `ObservationKeys.checkRecord`는 공개일에 따른 필터링 전에 선언된 관찰 자료를 확인합니다. 논증에서도 같은 검사를 수행합니다. 증명 실패를 일괄 거짓으로 읽던 `resolvesTo`는 제거했습니다. 인식적 판정은 `resolvesTo3Opt`, 증명책임을 반영하는 판정은 `evalAdjudicative`를 사용합니다.

[금액 선언](LexKernel/Semantics/QuantitySchema.lean)은 판본과 사건을 고르기 전에 검사합니다. 한 규칙의 출력명, 전체 프로그램의 표 ID와 배분 금액명, 한 행의 열 이름과 선택 키는 각각 고유해야 합니다. 배분 대상 금액을 내는 규칙은 같은 규칙에서 한도액도 제공해야 합니다. 표 조회는 현재 단일 선택 키를 사용하므로 모든 행이 해당 키와 조회 열을 제공해야 합니다. 같은 선택값에 대한 효력 구간은 종료일을 제외하며 서로 겹칠 수 없습니다. [경계 사례](LexKernel/QuantitySchemaTests.lean)는 평가와 감사 내보내기가 같은 오류를 거절하는지 확인합니다.

`Judgment.mem_views_iff`는 같은 법률관계로 정규화되는 서술이 정확히 그 관계의 두 관점임을 증명합니다. 호펠드 관계 이외의 판단에는 자기 자신의 서술만 있습니다. 내보내기의 `positionViews`는 정규형을 먼저 적으며, `judgmentLinks`는 사용 위치와 생산자를, `validityUses`는 규범 효력 참조를 전달합니다.

[사건 자료 검사](LexKernel/Semantics/ObservationKeys.lean)는 Lean 호출에서도 공개 시점에 따른 선별 전에 실행됩니다. 적용일 `asOf`는 별도 사건으로 덮어쓸 수 없습니다. 사건의 기록일은 발생일보다 이를 수 없고, 증거의 발효일과 공개일에는 그런 순서를 가정하지 않습니다. 관찰값 없는 날짜를 거절하되, 후속 판단이 명시적으로 예약한 입력은 미결 상태로 남겨 둡니다. [회귀 검사](LexKernel/RecordBoundaryTests.lean)는 파서를 거치지 않고 이 경계를 확인합니다.

[계산 결과의 증명](LexKernel/Semantics/CheckedResult.lean)은 결과를 원래 계산에 묶습니다. 단계별 조합·상태 전이·증거 비교가 같은 도구를 사용합니다. 증명을 제거해도 성공값과 오류가 그대로 보존된다는 정리가 있습니다.

[민감도 분석](LexKernel/Semantics/Analysis.lean)에서 `Program.openSlots`는 답이 미정인 질문입니다. `Program.analysisSlots`는 그중 기록일에 가정할 수 있는 질문입니다. `Program.sensitivity`는 지정한 열의 자격을 확인하여 `Except String Impact`를 반환합니다. `Program.analyze`는 가정 가능한 질문을 자동으로 고릅니다. `Program.analyze_same_record`는 동일한 프로그램과 기록일에 보이는 같은 자료에서 같은 민감도가 나옴을 보입니다. [가정 실험](LexKernel/Application/SlotAnalysis.lean)에는 `Program.checkTrialSlots`로 확인한 열만 사용합니다. 원자료의 공개일이나 적용일이 아직 오지 않은 열은 새 값으로 덮어쓸 수 없습니다.

[사건 기록](LexKernel/Semantics/Case.lean)은 관측값과 법적 평가, 기록일, 발효일을 관리합니다. `withCutoff`은 원자료를 보존한 채 조회 기준일을 바꿉니다. `atRecord`는 당시 알 수 없던 내용을 제외합니다. `atExercise`는 그렇게 선별한 기록으로 과거 행사 당시의 요건을 평가하기 위해 값을 가립니다. 발효 전이라는 표지를 유지하므로 같은 과거 시점에 다시 투영해도 차선의 요건이 선택되지 않습니다. [수량식](LexKernel/Semantics/Quantity.lean)과 [입력 스키마](LexKernel/Semantics/InputSchema.lean)는 이 기록을 따로 소비하며 서로를 가져오지 않습니다.

### 법령 명부와 사건의 수명

법령을 한 번만 쓸 때는 [`selectProgram`](LexKernel/Semantics/Catalog.lean)을 사용합니다. 여러 건을 처리할 때는 같은 패키지 목록으로 `prepareCatalog`를 한 번 호출하고, 매번 `catalog.select raw slice`로 사건과 판본을 선택합니다. `Catalog.one_off`는 두 경로의 성공값과 오류가 모두 같음을 증명합니다. [`evaluate_with_catalog`](LexKernel/Application/Evaluate.lean)는 같은 성질을 전체 평가 응답까지 보입니다.

[요청 처리기](LexKernel/Application/Requests.lean)는 JSONL 스트림마다 법령 선언을 한 번 연결합니다. 입력 채널, 법적 질문과 수량 단위는 전개된 규칙의 [관측 스키마](LexKernel/Semantics/ObservationKeys.lean)에서 가져옵니다. 당사자를 구체화하거나 규범 심사로 적용 범위가 바뀌거나 공동 사건의 규칙을 확장하면 새 법령 목록을 별도로 연결합니다. 각 줄의 기록 시점과 절차, 명부의 가정별 완성, 판단과 오류는 공유하지 않습니다. [혼합 실행 검사](../tests/request-contract.test.mjs)는 심사 신청, 다른 당사자, 잘못된 단위와 판본을 연속해서 입력합니다.

- [선언 연결](LexKernel/Semantics/Declarations.lean)을 마친 `DeclarationSet`은 전개된 규칙과 관측 스키마, 표, 입력 제약, 심사 범위와 외부 전제를 한 묶음으로 보존합니다. [선택](LexKernel/Semantics/Selection.lean)은 다른 패키지 목록을 받을 수 없습니다. 입법 후보는 해당 계획에서 미리 참조할 수 있지만 시행되기 전에는 사건에 규칙, 외부 전제나 입력을 추가하지 않습니다. 후보를 참조한 선언과 선택의 타입에는 그 후보 목록이 남습니다.
- 원기록은 `Case.checkSubmission`으로 확인합니다. 합의는 `stipulable`에서 허용한 판단만 받습니다. 같은 청구권과 의무를 중복 제출할 수 없습니다. [검증한 결정](LexKernel/Application/CheckedDecision.lean)은 해당 `Selection`만 받습니다. 슬롯이나 명부가 달라지면 같은 법령으로 변경한 사건을 새로 선택합니다.
- `Selection`은 원자료·허용 범위·법령에 종속됩니다. 선택한 프로그램과 공개된 기록, 입력 진단을 함께 반환합니다. `Selection.built`는 이 프로그램이 기존 수학적 정의인 `buildProgram`의 결과와 같음을 보입니다.
- [공동 배분](LexKernel/Application/Allocation.lean)은 여러 건에 명부만 공유합니다. 합산 후 변경된 사건, 원래 사건, 귀속이 불분명한 후보마다 다시 선택합니다. 날짜나 규칙 이름이 같아도 결정과 전제를 공유하지 않습니다. [경계 검사](LexKernel/CatalogTests.lean)는 다른 명부와 기록의 혼입을 거부합니다.

[사건 판단](LexKernel/Application/Assessment.lean)은 선택한 법령, 원자료, 허용 범위와 그 기록으로 검증한 실행을 함께 보존합니다. 결정과 설명, 이행 내역, 민감도 분석은 같은 판단을 받습니다. 가정이 달라지면 새 기록으로 다시 판단합니다. `Assessment.unique`는 같은 선택 조건에서 승인된 판단이 유일함을 보입니다. 이 명제는 해석의 유일성이나 모든 쟁점의 결정 가능성을 뜻하지 않습니다.

[입력 진단](../docs/semantics/epistemic-semantics.md#입력-진단)은 `InputDiagnostic`으로 원인을 보존합니다. [응답 필드](LexKernel/Ports/CaseInput.lean)는 단일 사건과 슬롯 가정행이 공유합니다. `InputDiagnostic.contradiction_iff`는 불일치 목록에 포함되는 조건을 증명합니다.

[반대해석](../docs/semantics/statutory-arguments.md#반대해석의-적용-범위)에 의한 논증의 영향은 대상별 해석 정책과 열거 성격을 확인합니다. 명시적 대조는 필수 요건과 반대 판단의 성문법 경로에 연결합니다. 하나의 적용을 다툴 수 있고, 새 효과를 공급하려면 별도 권원이 필요합니다.

[ProgramFrame](LexKernel/Semantics/ProgramFrame.lean)의 `Program.frame`은 같은 기록에서 층별 이력과 환경을 얻습니다. [논증 결합](../docs/semantics/statutory-arguments.md)의 `Resolution`은 판정에 사용한 프로그램과 사건을 고정합니다.

### 필수 전제와 단순 출현

[전제의 구조](LexKernel/Semantics/Premises.lean)는 표현식에 등장한 모든 항목과 성립에 필요한 항목을 구분합니다. 하나의 조항을 지목하려면 예외를 포함한 전체 규칙에서 그 이름이 유일해야 합니다. 권능의 근거, 입법행위와 시행, 준용 대상, 반대해석의 대조 조건은 같은 분기 규칙을 사용합니다. 각 문맥이 요구하는 생산자, 결론, 표지는 해당 문맥에서 정합니다.

예를 들어 `(허가 ∧ 신고) ∨ (허가 ∧ 통지)`에는 허가가 필요합니다. `허가 ∨ 신고`에는 허가가 등장해도 허가 없이 성립하는 경로가 있습니다. 미리 선택하는 대체 조건도 두 경로를 모두 검사합니다. 부정 아래에 들어간 항목으로 적극적 권한을 부여하지 않습니다.

[PositiveSupport](LexKernel/Semantics/PositiveSupport.lean)의 `Program.active_requiresPositive`는 각 평가 층위와 고정점의 양쪽 경계에서 규칙이 활성화되면 그 경계에서 인정되는 전제의 출현이 하나 이상 있음을 증명합니다. 상한의 가능성은 그 전제를 확정하지 않습니다. 이 검사는 충분조건이며 이중 부정을 포함한 모든 논리적 필연성을 탐색하지 않습니다.

인과 합성에서 행사 경로를 직접 읽는 규범 전제는 권능을 상대방의 입장에서 표현해도 거부합니다. [규범의 근거 판별](LexKernel/Semantics/Norms.lean)에 쓰는 규범 식별자와 정규화한 판단을 그대로 대조합니다.

[DatedEffects](LexKernel/Semantics/DatedEffects.lean)는 전이 합성에 쓰이는 날짜마다 원본 기록을 다시 선택하고 이력 계산과 전이 검사를 수행합니다. [행사의 선행 요건](../docs/semantics/causal-composition.md)과 [지역 효과](../docs/semantics/local-effects.md)는 이 계산을 공유합니다.

[우선관계의 성립 조건](../docs/semantics/normative-semantics.md#우선-근거의-선언과-검증)은 선언할 때 검사합니다. `NormRank.atLeast`와 `NormRank.above`는 각각 동급 이상과 엄격한 상위를 뜻합니다. `NormRank.coversLevel`은 평가기가 수치로 표현한 같은 비교입니다. 반박은 생산자별 등급과 표준화한 판단을 함께 확인합니다.

[규칙 분할](../docs/semantics/rule-partition.md)의 `Report.preserved`는 같은 사건에 대해 검증한 두 `Assessment`의 실제 결정에서 규칙과 판단의 대응을 증명합니다.

### 명부와 배분의 수량 경계

[구간](LexKernel/Semantics/Interval.lean)은 원자료가 나타내는 값의 범위를 기술합니다. [유한 관계](LexKernel/Semantics/FiniteRelation.lean)는 관측된 구성원과 누락 가능성을 함께 보존합니다. `Bounds.interval_mem`은 음이 아닌 정수가 구간에 속한다는 조건이 두 표현에서 동치임을, `aggregate_wf`는 일관된 행의 합계가 역전되지 않음을 보입니다. 인원수 계산은 이 증명을 사용합니다.

[배분](LexKernel/Semantics/Allocation.lean)은 집단별 청구와 정한 한도를 받아 배분 구간을 반환합니다. 적용할 권원과 배분 대상이 누구인지는 앞단에서 정합니다. `Allocation`의 Lean 생성자에는 `⟨bounds,id⟩`를 전달합니다. 슬롯 민감도 분석과 인원 집계가 서로의 실행기를 불러오지 않습니다.

생산자가 없는 지위도 합의할 수 있거나 반박 대상이면 `positionViews`에 두 관점을 한 번씩 기록합니다. [합성 사례](../tests/position_views.lean)에서 상대방의 의무에 관한 합의는 청구권을 묻는 공개 판단에 사용할 수 있습니다. 특정 규칙의 지지를 요구하는 `supportedBy`는 그 규칙이 해당 지위를 결론으로 선언해야 합니다. 반박 대상으로 적는 것만으로는 공개 판단의 전제나 합의 대상이 되지 않습니다.

### 입력과 사건 처리의 경계

[입력 포트](LexKernel/Ports/)는 필드와 선언 형식, 행별 기록을 해석합니다. 날짜와 식별자가 맞아도 경로가 실제로 이어지는지, 합쳐진 사건이 어떤 규칙을 사용하는지, 심사 기록 사이에 양립할 수 없는 효력이 있는지는 포트가 결정하지 않습니다.

- [경로 질의](LexKernel/Application/PathQuery.lean)는 당사자를 확인한 뒤에만 관계를 계산하고 관측값을 사건에 연결합니다.
- [공동 사건](LexKernel/Application/Requests.lean)은 입력 행으로부터 등록된 규칙을 구체화하고 각 행의 관측 범위를 검사한 뒤 재직 및 효과를 계산합니다.
- [일괄 심사](LexKernel/Application/ReviewBatch.lean)의 `execute`는 등록된 법령·프로필·당사자 제약·심사 정책과 원래 요청을 받습니다. 각 심사 기록과 본안은 같은 법령에서 따로 구체화합니다. 심사 기록의 주체, 대상 판본, 결정일과 공개일을 대조한 뒤 성립한 기간 변경만 본안에 반영합니다.
- [독립 논증](LexKernel/Application/Arguments.lean)은 쟁점 및 단계와 우선관계를 읽고 공통 평가기를 사용합니다. 성문법의 지지 경로와 이력 추적은 [별도 모듈](LexKernel/Semantics/SupportTrace.lean)에 있습니다.

[공동 사건](../docs/semantics/relations.md)의 전개는 제출한 행과 규칙 주소의 대응을 보존합니다. 다른 행의 전제는 명단에 실제로 들어 있는 행에서만 가져오며, 각 결론의 이름은 생산한 행에서 정합니다.

### 표의 관측과 입력 모형

실행 경로에서는 [Case.tableCell](LexKernel/Semantics/Quantity.lean)이 날짜와 선택값에 해당하는 셀을 읽습니다. 선택값 또는 필요한 시점이 없으면 값은 열려 있습니다. 좌표가 정해졌는데 행이나 열이 없으면 오류입니다. [구체적인 값 보완](LexKernel/Semantics/CompiledSafety.lean)은 열린 관측만 채웁니다. 같은 표 원자료를 읽고 구간 계산이 그 값을 포함하는지 증명합니다.

구버전의 누락값·문자열·진위·슬롯 입력 모형으로 정리를 작성하는 경우 [ReferenceInputs](LexKernel/ReferenceInputs.lean)를 직접 가져옵니다. 이 모듈은 라이브러리 빌드에서 검증하며 실행 파일은 가져오지 않습니다. `lookupTableApproxInt_known`은 확정된 선택값과 기본값 없는 조회에서 참조 모형과 실행 경로가 행·열 누락까지 일치함을 보입니다.

[단계 간 전달](LexKernel/Semantics/Composition.lean)은 원자료에 파생 주소가 직접 지정되면 거부합니다. 순환 계산의 가정값은 해당 시험의 반환 경로에서만 사용합니다.

### 경로 관측의 인수와 재검사

[PathInput](LexKernel/Semantics/PathInput.lean)은 관계와 관측일을 보관하고, [Reachability](LexKernel/Semantics/Reachability.lean)는 관계를 계산합니다. [PathRecord](LexKernel/Semantics/PathRecord.lean)의 `Projection.attach`는 질의를 받아 사건과 답을 함께 반환합니다. [RecordAdmission](LexKernel/Semantics/RecordAdmission.lean)에서 사건을 인수할 때 법령과 논증의 추가 독자가 읽는 경로를 같은 방식으로 검증합니다. [관측일과 검증 범위](../docs/semantics/reachability.md)를 참조하세요.

### 주결론과 효과의 소유

[RuleOutcome](LexKernel/NormativeIR/Rule.lean)은 주결론·추가결론과 그 경로의 금액, 추정·간주, 의무·전이, 법적 시간, 적용 범위, 반박·배제 정보를 함께 보관합니다. 기존 선언은 같은 필드명을 사용합니다. 조건부로 결론을 교체할 때는 `StatutoryRule.replaceOutcome`에 새 효과 묶음과 예외를 명시합니다. 새 묶음에 적지 않은 이전 효과가 남지 않는다는 점은 `replaceOutcome_exact`가 보입니다. 위임·준용·개별 규범의 권원은 별도로 선언하고 검증합니다. 이 연산은 권한 있는 변경인지 판단하지 않습니다.

### 사건 판본과 과거 행사 판본

[Editions](LexKernel/Semantics/Editions.lean)에서 두 시계가 같은 전개 규칙과 규범 연결, 공백 처리, 공개 질문 배열을 사용합니다. 사건에서는 선언한 기준일을 사용합니다. 과거 행사의 판단은 그 시점까지 시행이 시작된 판본으로 제한하고, 이미 참조한 질문의 인덱스를 유지합니다. 두 판본의 규칙 ID와 순서가 각각 그 날짜 필터와 정확히 일치한다는 점을 `programAtRecord_ids`와 `Program.atOccurrence_ids`가 보입니다.

기록의 적격성과 출처는 [Selection](LexKernel/Semantics/Selection.lean)이 검사합니다. 재생기는 검사를 마친 프로그램으로 과거 판본을 구성합니다. 검증 코드를 작성할 때 `buildProgram`은 `Semantics.Selection`에서, 선언 검사는 `Semantics.Declarations`에서 직접 가져옵니다. 프로그램의 슬롯 목록과 법적 질문은 민감도 탐색을 불러오지 않고도 조회할 수 있습니다.

### 부분 정보의 연산

[판단의 진릿값과 오류](LexKernel/Semantics/AbstractTruth.lean), [정수 구간](LexKernel/Semantics/IntervalArithmetic.lean), [배분](LexKernel/Semantics/ProRata.lean)은 각각 필요한 연산만 가져온다. 기존 [Approx](LexKernel/Semantics/Approx.lean)는 날짜·집합 모형과 [배분 정리](LexKernel/Semantics/ProRataSafety.lean)까지 제공하는 참조용 진입점이다.

덧셈·뺄셈·최솟값·최댓값·곱셈은 `ApproxResult.combine`을 사용한다. `combine_sound`와 `combine_infoLe`가 정상값의 포함과 정밀도 보존을 각 연산의 구간 성질로 환원한다. 이 보장은 가능한 값을 빠뜨리지 않는다는 뜻이다. 구간 안의 모든 값이 가능하다는 보장은 아니다. 분모가 0일 수 있는 나눗셈이나 선택되지 않은 분기의 오류를 전파하지 않는 조건문은 각자의 오류 규칙을 유지한다.

배분의 `Participant.claim`과 `cap`은 [Relation.Bounds](LexKernel/Semantics/FiniteRelation.lean)를 사용한다. 정수 범위는 `Relation.Bounds.ofInterval`로 변환한다. 결과가 `none`이면 배분 가능한 금액이 없고, `some (.exact 0)`은 0원이 확정됐다는 뜻이다. [배분 건전성](LexKernel/Semantics/AllocationSafety.lean)은 각 행의 기여와 한도가 허용한 집합 안에 있다는 가정에서 성립한다.

#### 제출값의 형식과 관측 시점

[RecordAdmission](LexKernel/Semantics/RecordAdmission.lean)은 [ObservationKeys](LexKernel/Semantics/ObservationKeys.lean)가 판본 전체에서 모은 참거짓·수량·표 선택자에 같은 형식 검사를 적용합니다. 조건문에 따로 쓰지 않은 상태 관측과 적법성 보고도 포함합니다. 시점상 보이지 않는 자료도 제출 형식을 지켜야 합니다. 가시성을 계산한 뒤에는 공개 전의 값이 추론이나 진단에 쓰이지 않습니다. 존재 여부만 묻는 조건은 자료형을 새로 정하지 않습니다. 수량의 명시적 부재와 누락된 사실은 구별합니다.

표의 선택자에 제출된 문자열은 공개된 뒤 해당 키를 읽는 표 중 적어도 한 곳에 등록되어야 합니다. `tableKey`를 명시하면 그 표의 값으로 더 좁힙니다. 이미 등록된 값이어도 특정 날짜의 행이 없을 수 있습니다. 해당 시점에 금액을 계산할 수 있는지는 [수량 의미론](LexKernel/Semantics/Quantity.lean)이 판단합니다.

#### 증명책임과 판본

[ReplaySchedule](LexKernel/Semantics/ReplaySchedule.lean)이 행사·지위 성립, [채무 발생과 연체 확인](LexKernel/Semantics/AccrualDates.lean), 종료된 판본의 전이 확인에 필요한 날짜들을 정합니다. [입력 심사](LexKernel/Semantics/BurdenAdmission.lean)와 [과거 평가](LexKernel/Semantics/Transitions.lean)는 이 날짜와 같은 판본 선택 함수를 사용합니다. 각 날짜에 같은 관측을 읽는 규칙마다 부담 주체나 역할이 고정돼 있는지, 보고된 주체를 인식할 수 있는지 검사합니다. 다른 판본의 당사자는 그 자격만으로 현재 보고를 뒷받침하지 못합니다.
