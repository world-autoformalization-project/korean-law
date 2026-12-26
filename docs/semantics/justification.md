# 명제별 정당화와 증명책임

## Lean에서 사건 설명 조회하기

`Application.assess laws raw slice`가 반환한 심사 결과 `a`에서 `let explanation := a.explanation`을 한 번 만들고 `explanation.paths key`로 판단별 근거를 조회합니다. 조회 키를 정규화한 뒤 선택된 생산자가 없으면 빈 목록을 반환합니다. 규칙 순번과 의존성 추적은 이 심사의 실행에 고정됩니다. 준용 규칙만 선택한 경우에도 원 규칙과 준용 지시는 같은 심사의 전체 선언에서 가져옵니다.

기존 Lean 함수 `Application.justificationPath`와 `Application.obligationRows`의 호출자는 각각 `explanation.paths key`와 `a.obligationRows`로 이전합니다. 별도 선언, 규칙, 순번, 다른 사건의 추적 기록이나 가상 실행의 효과를 이 조회에 전달할 수 없습니다. 증명과 가설 검토에 쓰는 저수준 `Program.effectLayers`는 계속 사용할 수 있습니다.

공개 CLI는 기존의 `judgments[].paths`와 `obligations`를 그대로 반환합니다. Rust의 해석 출처 표시는 Lean이 확정한 각 경로를 바탕으로 추가됩니다.

## 판정 근거 읽기

[Lean 판정](../../lean/LexKernel/Application/Justification.lean)은 각 `judgments[].key`에 도달하는 규칙마다 `paths[]` 항목을 만듭니다. 지지 경로의 식별자는 판단 키와 규칙 ID의 쌍입니다. 같은 규칙의 다른 결론은 별개로 반박될 수 있습니다.

| 필드 | 의미 |
|---|---|
| `ruleTruth`, `supportTruth` | 규칙의 채택과 이 결론에 대한 지지 여부를 각각 표시합니다. |
| `sourceReferences`, `interpretiveAssumptions` | 동결한 원문 레코드와 모델링에서 채택한 해석 선택입니다. |
| `premises`, `normReferences` | 연결된 판단 키와 부정 극성, 특정 생산자를 요구하는 경우 그 ID, 효력을 조회하는 규범 ID입니다. |
| `evidenceReferences` | 사실·슬롯의 증거 상태, 심사 개시 표시, 법률 평가, 수량 비교와 시간 조건입니다. `negative`는 단서와 부정 연산을 합산한 극성입니다. |
| `inferenceRule`, `applicableContext` | 적용한 규칙, 쟁점, 절차, 해석 체제와 기준일입니다. |
| `attacks` | 배제·무효화는 추론을, 직접 반박은 결론을, 인용한 판단에 대한 반박은 전제를 겨냥합니다. 공격 규칙의 채택 여부를 함께 표시합니다. |

전제를 향한 공격은 간접 영향 후보입니다. 다른 생산자가 있으면 그 전제가 유지될 수 있습니다. 원문에서 입력 종류에 따라 고르는 조건은 선택된 쪽만 기록합니다. 일반적인 논리합의 두 피연산자는 모두 남기므로 이 목록은 최소 충분 근거보다 클 수 있습니다. 최종 채택과 반박 여부는 [고정점](well-founded-semantics.md)의 결과를 읽습니다.

### 선택 심사 표시의 응답 형식 변경

`judgments[].paths[].evidenceReferences[].reference`에서 심사 개시 표시는 종전 `fact`에서 `inquiry`로 바뀌었습니다. 예를 들어 `{"inquiries":["HL-SLOT-2-RESIDENTIAL"]}`로 주거용 여부의 심사를 요청한 사건에서 관련 경로는 다음 항목을 반환합니다.

```json
{"kind":"inquiry","key":"housingUseDisputed","present":true,"requested":true}
```

호출자는 이 종류에서 `requested`로 심사 요청 여부를 읽습니다. `present`는 그 시점에 표시가 있는지 뜻합니다. `epistemic`, `requiredStandard`, `party`, `riskFallsOn`은 제공하지 않습니다. 심사할 수 없던 시점의 `assessment`는 `present: false`이고 `epistemic`은 `unknown`입니다. 이 경우 나중에 수리한 답변과 이유도 그 경로에 표시하지 않습니다.

## 대체 근거와 해석의 상한

`guardSelections`에는 도달한 분기와 그 시점에 입력되었거나 적용이 유예된 키가 표시됩니다. 관찰된 사실이나 사건만으로 상세 분기가 열리면 선택 자체에 별도 주장 의존을 부여하지 않습니다. 슬롯 또는 합의로만 분기를 선택했다면 그 묶음 전체를 `slotDependencies`와 `stipulationDependencies`에 포함합니다. 각 키를 하나씩 제거해도 다른 키가 같은 분기를 열 수 있기 때문입니다. 합의한 명제에 독립적인 생산자가 있어도 그 합의가 분기를 열어 준 이력은 남습니다. 선택된 본문과 예외의 값 의존성은 별도로 추적합니다. 예컨대 적용 판본이 없어 상세 생산자가 빠진 경우에도 요약 판단을 대체한 슬롯은 근거에 남습니다. 이 사실만으로 해당 슬롯의 증거값을 읽거나 제안할 권한이 생기지 않습니다.

[해석 어댑터](../../src/interpretive/README.md)는 규칙과 각 지지 경로에서 접근 가능한 슬롯에 출처를 연결합니다. 판단 전체의 `heuristicDependent`, `callerSlotDependent`, `conservativeAuthorityCeiling`은 미정·실패 경로까지 포함합니다. `justifiedBy`는 판단과 지지가 모두 참인 생산자만 열거합니다. 적용한 휴리스틱이나 직접 입력한 슬롯 없이도 성립한 경로가 하나 있으면 판단의 `effectiveAuthorityCeiling`은 `statutoryText`입니다. 이 값은 해당 사실의 신뢰도를 보증하지 않습니다.

실험적 경로만 성립하면 `experimentalHeuristic`입니다. 독립적인 법정 경로가 없고 사용자 슬롯이나 명시적 합의가 결론을 지지하면 권위를 인증할 수 없어 `null`입니다. 같은 경로에 사용자 슬롯과 실험적 제안이 모두 있으면 두 표지를 유지하고 상한은 `null`입니다. 성립한 경로가 없는 경우도 `null`입니다. 한 생산자의 내부 논리합과 그 전제의 간접 의존은 보수적으로 처리합니다. 실제 변화는 별도 평가한 `strictBaseline`과 비교합니다.

`stipulationDependencies`는 선택된 조건과 공격 경로에서 도달 가능한 합의 중 독립적으로 성립하지 않은 명제입니다. 직접적인 생산 경로가 참이고 그 경로가 합의와 입력 슬롯에 의존하지 않으면 해당 명제를 제외합니다. 이때 합의 입력을 삭제하여 다른 요약 입력 분기가 선택되는 일은 없습니다. 남은 합의 의존성은 `callerStipulationDependent`로 표시하며 관계별 효과와 충돌에도 같은 검사를 적용합니다.

[통지 권능 회귀 사례](../../tests/justification.test.mjs)에서 요구에 따른 갱신이 확인되면 그 경로만으로 통지 권능이 성립합니다. 묵시적 갱신 경로의 실거주 제안이 미정이어도 독립적인 근거가 남습니다. 반대로 실험적 경로만 참이면 실패한 다른 경로의 권위를 가져오지 않습니다.

## 명시적 논증의 비교

독립 비교와 성문법 결합은 모두 `Dispute.checkedIds`에서 논증·추론·전제·결론·공격 대상의 식별자를 검사합니다. 판단의 이름과 당사자, 행위 및 해소 조건은 법령과 같은 `Judgment.checkIdentity`로 확인합니다. 증거 이름, 부담자와 선호 근거도 명시해야 합니다. [비교 검사](../../lean/LexKernel/ArgumentIdentityTests.lean)는 같은 증거의 증명과 반증이 각 공격에 미치는 영향을 확인합니다.

[Justification](../../lean/LexKernel/Semantics/Justification.lean)의 `Dispute`는 Lean에서 구성하는 유한 논증 모형입니다. 쟁점과 단계가 같은 맥락에서 각 논증은 모든 전제와 지정 증거의 충족을 요구합니다. 전제 공격은 그 명제를 사용하는 논증에, 결론 공격은 그 명제의 생산자에, 추론 공격은 지정한 추론을 사용하는 논증에 작용합니다. 해당 논증을 기존 `CoreProgram`의 규칙으로 변환하고 공격에 대한 배제를 같은 평가기로 계산합니다.

근거가 있는 `Preference`는 같은 쟁점·단계에서 두 논증 사이의 공격을 막을 수 있습니다. A를 B보다 우선한다는 직접 근거가 있고, 이 맥락의 제출된 근거를 따라 B에서 A로 되돌아가는 경로가 없어야 합니다. [선호 정리](../../lean/LexKernel/Semantics/Justification.lean)의 `prefer_iff`가 이 필요충분조건을 보입니다. 선호 자체가 논증을 채택하지 않습니다.

예컨대 A가 B에 우선하고 B가 C에 우선한다는 근거만 제출하면 C가 A를 공격할 때 그 공격은 유지됩니다. A와 C를 직접 비교한 근거가 없기 때문입니다. 같은 맥락에서 C가 A에 우선한다는 근거까지 제출하면 세 방향 모두 반대 경로가 생겨 세 선호 모두 효력을 보류합니다. 별개의 단계에서 나온 근거는 이 순환을 완성하지 않습니다.

이 비교는 제출한 근거만을 대상으로 [기존 도달성 검사](../../lean/LexKernel/Semantics/Priority.lean)를 사용합니다. [민사판결의 우선관계](civil-review.md)에서는 경로를 따라 우선관계를 전파할 수 있습니다. 등록 법령의 위계와 배제 규칙은 성문법 선언에 따릅니다.

## 증명 부족과 미입력

`Burden`은 쟁점·단계·사실 또는 슬롯에 부담자와 증명도를 연결합니다. 명시적인 증명 실패와 증명도 미달은 증거 층에서 미정이고 `riskFallsOn`에 위험 부담자가 기록됩니다. 생략한 증거는 이 필드가 비어 있습니다. 등록 법령에서는 [발생 위치와 극성](burden-of-proof.md)에 따라 절차 효과를 계산합니다. 별도의 논증 모형에서는 적극적으로 증명해야 할 전제만 입력합니다.

[합성 사례](../../lean/LexKernel/JustificationTests.lean)는 경쟁하는 두 해석, 선호 맥락 변경, 독립적 지지와 공격 대상을 검사합니다. 형사 증명 예에서는 같은 자료가 예비 단계의 낮은 기준은 충족하지만 심리 단계에서는 증명 부족으로 신청이 받아들여지지 않습니다. 실체적 사실의 진리값은 계속 미정입니다. 이 사례는 실제 사건에 대한 판정이나 개별 법령의 이식 범위에 포함되지 않습니다.

## 독립적인 논증 비교

Lean의 `Dispute.resolve`와 `resolveAll`은 기본적으로 재판 층을 사용합니다. 증거 층을 조회할 때는 마지막 인자에 `.epistemic`을 지정합니다. 증명도 미달은 증거 층에서 미정이고 적극적 전제의 재판 층에서는 실패입니다. 이 선택은 [결합 논증](statutory-arguments.md)과 같은 기준을 사용합니다. 독립 논증에는 성문 근거 경로가 없으므로 `.path` 공격을 거절합니다.

node scripts/run.mjs compare 명령은 한 줄에 쟁점과 단계(context), 질문(question), 서술형 사실(facts), 출처(sources), 논증(arguments), 공격(attacks), 선택적인 선호(preferences)를 받는다. [요청과 거부 예시](../../tests/arguments.test.mjs)를 참조한다. 공격은 ID로 지목한 개별 추론을 겨냥한다. 같은 결론에 대한 다른 논증은 독립적으로 남을 수 있다. 결과에서 공격자의 상태와 선호로 차단된 공격을 구분한다.

이 명령은 주어진 전제 아래 논증의 수용 여부를 평가한다. 사실과 해석의 서술을 규칙으로 자동 번역하거나 인용한 문헌의 진위와 권위를 확인하지 않는다. 출처 ID와 공격 대상의 유효성은 구조적으로 검사한다. 등록 법령을 평가하는 eval 명령과 입력 및 결과가 분리되어 있다.

## 추론 근거에 대한 이의

두 해석 사이의 일반 공격은 쟁점과 단계가 같은 선호에 의해 차단될 수 있다. compare 요청에서 공격에 "kind":"undercut"을 명시하면 해당 추론의 적용 근거 자체를 다툰다. 우선하는 해석도 그 자체로 유효한 수권 근거를 만들 수 없다. 공격자의 지지가 무너지면 이 공격도 실패한다. [검사](../../tests/arguments.test.mjs)는 같은 양방향 선호 정책에서 공격 유형만 바꿔 결과를 비교한다. 어떤 이의가 이 유형에 속하는지는 입력자의 모델링 선택이다. 이 구분이 성문법 위계나 다른 공격을 자동 변경하지 않는다.

[성문법과 논증의 공동 고정점](statutory-arguments.md)은 Lean 작성자가 권한을 선언하는 경우에 사용한다. 독립 비교 명령은 법령을 공격하거나 그 판단을 변경하지 않는다. 결합 시에는 [별도 법령 평가와의 대조](argument-audit.md)를 함께 읽는다.
