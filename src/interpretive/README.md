# Plane 2 해석 어댑터

[mod.rs](mod.rs)는 증거 출처와 허용 모드를 관리합니다. [housing_lease.rs](housing_lease.rs)는 실거주와 차임에 대한 두 가지 실험적 제안을 만듭니다. Rust 조립 지점만 이 코드를 호출합니다. 사건의 규칙 선택, 의존 경로와 판정은 Lean이 계산합니다.

실험적 증거 제안의 `burdenBearer`는 `unproven`에만 넣는다. 설명과 실제 제출에 같은 증거 객체를 사용하며, 제안의 출처와 권위는 별도로 보존한다.

| 실행 명령 | 적용되는 제안 |
| --- | --- |
| `node scripts/run.mjs eval` | 기본 `strict` 모드에서 실험적 제안을 보류합니다. |
| `node scripts/run.mjs eval --interpretive` | 직접적인 판시 이상의 근거를 요구합니다. 현재 두 제안은 모두 보류합니다. |
| `node scripts/run.mjs eval --explore` | 사용자가 지정하지 않은 슬롯에 실험적 제안을 적용합니다. |

`--mode strict`, `--mode interpretive`, `--mode exploratory`로도 선택합니다. 모드는 프로세스 단위입니다. JSONL 입력의 모드·플러그인·해석 오버레이와 증거에 붙인 출처·권위 주장은 거부합니다. `slotInputs`의 명시적 `"undecided"`도 모든 모드에서 우선합니다.

사건 필드와 증거·합의 형식은 [Lean 입력 경계](../../lean/LexKernel/Ports/Evaluation.lean)에서 검사합니다. 원래 사건이 거부되면 `error`만 반환합니다. 엄격 평가가 성공한 뒤 탐색용 증거를 만들거나 적용하는 과정에서 실패하면 최상위 `error`와 함께 `strictBaseline`에 같은 입력의 공개 엄격 응답을 보존합니다. 예를 들어 새로 제안한 증거로 임대차 종료가 성립하지만 기존 기록이 종료를 부정하면 그 모순은 탐색에만 해당합니다. 이때 원래의 엄격 평가를 다시 실행하거나 적용에 실패한 제안을 그 결과에 섞지 않습니다.

## 제안과 근거

- 먼저 기본 사건을 평가하고 Lean이 `proofSlotIds`로 지정한 증거 슬롯만 다룹니다. 실거주 요소에는 참·거짓을, 경제지표에는 부호 있는 64비트 정수 퍼센트를 받습니다. 모르는 값은 생략합니다.
- `cpiOrTaxChangePct`와 `marketRentDivergencePct`는 Lean이 정수로 받아들인 뒤 지수 표기까지 정확히 읽습니다. `-3e0`은 `-3`과 같고 `-3.0e1`은 `-30`과 같습니다. 소수 자릿수가 남는 `-3.0`이나 `-300e-2`는 Lean의 정수 검사에서 거부됩니다. 숫자를 담은 문자열은 경제지표로 변환하지 않습니다. 부호 있는 64비트 범위는 이 제안의 두 요소에만 적용합니다.
- 형식이 맞지 않는 요소가 있으면 그 방법은 일부 값만으로 제안하지 않습니다. 기본 모드와 해석 모드에서는 법령 판정과 다른 방법의 설명을 유지하고, `interpretation.invalidFactors`에 요소명·기대 형식·후보 슬롯·사용자 지정 여부를 표시합니다. 배분은 각 관계에서 따로 처리합니다. 탐색 모드에서 실제로 제안할 수 있는 미지정 후보가 남은 경우에만 해당 입력을 오류로 돌려줍니다. 비공개 요소는 어느 모드에서도 진단하지 않습니다.
- `interpretation.proposals`의 `evaluatedFactors`는 제공한 값, 참고 출처와 개별 근거를 보여 줍니다. 요소의 참고 문헌과 집계 방법의 출처를 구분합니다. 집계는 두 방법 모두 `pluginInternal`이며, 최종 권위는 요소와 집계 중 낮은 값인 `experimentalHeuristic`입니다.
- `status`는 `applied`, `withheldByMode`, `callerSpecified` 중 하나입니다. 직접 입력한 슬롯은 `suppliedSlots`에, 명시적 미결을 제외한 입력은 `callerAssertions`에 기록됩니다. 입력의 진정성은 확인하지 않습니다.
- 새로운 방법을 추가할 때는 슬롯 ID와 근거를 Rust 코드에 고정하고 모드별 허용 여부, 사용자 입력 우선순위와 간접 영향을 [통합 테스트](../../tests/interpretation.test.mjs)에서 확인합니다.

[법률 판단](../../docs/semantics/epistemic-semantics.md#법률-판단을-보류하는-경우)은 모든 모드에서 제안 대상에서 제외합니다. Lean은 법률 질문을 `proofSlotIds`에 넣지 않습니다. 보이는 응답은 `suppliedSlots[].assessment`에 입력자 주장으로 기록하고, 그 응답을 읽는 경로의 출처 상한은 `null`로 둡니다.

## 결과 읽기

[미정 상태와 순환](../../docs/semantics/well-founded-semantics.md#진단)은 Lean에서 판정합니다. Rust는 `convergence`와 `cycleDiagnostics`를 그대로 전달하고, 탐색으로 해당 결과가 달라졌을 때만 `strictConvergence`와 `strictCycleDiagnostics`에 각각 기존 값을 둡니다. `compare`의 `status`와 순환 진단은 논증망 자체의 결과입니다.

`lexctl eval`의 [공개 변환](mod.rs)은 해석을 마친 뒤 결과의 최상위, 일괄 심사의 `dispute`, 실패한 탐색의 `strictBaseline`에서 아래 네 필드를 제거합니다. 변경 전 결과를 비교할 때도 같은 목록을 제외합니다. 사용자 식별자와 근거 경로 안에 등장하는 같은 이름은 유지합니다.

| Lean 전달 필드 | 해석 어댑터의 용도 |
| --- | --- |
| `proofSlotIds` | 실제 증거 경로에서 제안을 받을 수 있는 슬롯을 고릅니다. |
| `admittedObservations` | 기준일에 보이지 않는 요소를 제외하고 제안에 쓰인 가장 늦은 적용일을 찾습니다. |
| `jointSlots` | 공동 사건에서 이미 구체화한 슬롯을 각 입력자의 주장에 대응시킵니다. |
| `relationSupport` | 배분의 각 행에서 보이는 관찰과 제안 가능한 슬롯을 해당 관계에 연결합니다. |

`heuristicDependent`와 `callerSlotDependent`는 규칙, 판단, 관계별 지위 및 충돌에 대해 도달 가능한 슬롯을 표시합니다. 준용, 반박, 배제와 판단의 간접 경로도 포함합니다. 판단의 `conservativeAuthorityCeiling`은 전체 의존 경로를, `effectiveAuthorityCeiling`은 [실제로 성립한 지지 경로](../../docs/semantics/justification.md)를 기준으로 합니다. `justifiedBy`에는 살아남은 근거 규칙이 들어갑니다. 이 표시는 사건 사실이나 증거의 신뢰도를 뜻하지 않습니다.

탐색 모드의 `changedByExploration`은 규칙과 판단의 전체 Lean 응답이 기본 응답과 달라졌는지 표시합니다. 변경된 항목에는 `strictBaseline`이 있습니다. 두 목록 전체를 중복해서 내보내지 않습니다.

그 밖의 결과는 Rust가 출처 설명을 붙이기 전에 Lean의 두 응답에서 각 필드를 직접 비교합니다. 바뀐 필드만 `strictTransitions`, `strictObligations`, `strictNormativeConflicts`, `strictSensitivity`처럼 이름 앞에 `strict`를 붙여 이전 값을 함께 반환합니다. 새 필드의 이전 값은 `null`입니다. 예를 들어 같은 임대차의 종료를 판단하는 두 규칙 중 하나만 지지를 얻어도 두 번째 전이의 공유 상태가 달라질 수 있습니다. 이 경우 두 번째 규칙 자체의 변경 표시와 별개로 `strictTransitions`에서 원래 상태를 확인합니다.

관계별 요청은 `interpretation.relations`에 근거를 분리하고, 변동이 있는 결과에만 `strictBoundEffects`, `strictBoundFindings`, `strictBoundValidities`, `strictConflicts`, `strictGroups`, `strictAllocations`, `strictMutexViolations`를 함께 반환합니다.

공동 배분의 `groups[].sharedSupport`는 구성원별 공동 판단의 의존성을 담습니다. 해석 어댑터는 슬롯 제안과 사용자 주장을 각 구성원의 근거에 먼저 대응시킨 뒤 공동 효과의 권위 상한을 계산합니다.

명단은 원자료로 Lean에 전달합니다. 해석 제안으로 명단의 소속이나 가중치를 덮어쓰지 않습니다.

사건의 선택 필드 `units`는 Lean의 수치 선언과 대조합니다. 해석 제안은 단위를 변경하지 않습니다.

[자녀 전원의 상속포기와 배우자](../../docs/semantics/competing-readings.md)는 동일한 사실에 대한 경쟁 논증을 compare 명령으로 비교한다. 법령 슬롯을 채우지 않는다.

## 결론과 근거의 범위

effectiveAuthorityCeiling은 해당 경로가 의존하는 출처의 상한이다. authorityScope는 sourceOnly다. 개별 경로의 interpretationReview는 직접 선언된 해석 전제의 상태를 나열하고 자연어와의 법적 동등성 검토를 별도로 남긴다. 다른 규칙에 의존하는 경우 해당 규칙의 지지 경로도 함께 검토해야 한다. 사실의 진위나 법적 결론 전체에 대한 인증을 나타내지 않는다.

배분에서 `relationSupport`는 각 관계의 공개 자료와 제안 가능한 증거 슬롯을 전달합니다. 어댑터는 개별 행을 다시 실행하지 않고 제안이 적용된 경우에만 배분 전체를 다시 요청합니다. 지위·행위 판단·행위 효력과 충돌 쌍의 `supportContext`는 개별 사건 또는 공동 집단 및 실제로 사용한 관계 ID를 기록합니다. `support.records`에는 각 결론에 대한 반박 경로와 공동 금액의 수권 근거까지 포함합니다.

날짜가 지정된 자료는 Lean이 기록 기준일에 허용한 관찰만 제안에 사용한다. 제안의 효력은 사용한 관찰의 가장 늦은 적용 시작일보다 앞서지 않는다. [기록 기준일과 적용일](../../docs/semantics/transitions.md)을 참조한다.

단일 사건의 [pathQuery](../../docs/semantics/reachability.md)는 Lean으로 전달합니다. 경로와 거리 계산에는 해석 제안을 사용하지 않습니다.

[재판관 임명 사건의 이유 비교](fixtures/appointment-review.json)는 [2025헌라1 결정](https://www.law.go.kr/헌재결정례/%282025헌라1%29)의 법정의견과 별개의견을 구분한다. 두 의견은 권한침해확인 청구가 적법하다는 결론을 공유한다. 절차에 관한 전제와 추인에 의존하는지는 다르다. 심사 근거를 바꾸어도 권한침해확인과 직접 임명명령 청구의 허용 여부를 혼동하지 않도록 [검사](../../tests/appointment-review.test.mjs)한다.

`compare`의 공격과 우선순위는 이유를 비교하기 위해 작성한 모형이다. `independentReview`의 미정은 해당 그래프가 채택할 이유를 고르지 못한다는 뜻이다. 실제 사건의 결론이 미정이라는 뜻은 아니다. 본안과 구제수단은 독립적으로 기록한 결정 내용이다. 이 자료는 임명권이나 의무의 성문법상 발생 근거로 입력되지 않는다.

공개되지 않은 관찰은 Lean의 허용 목록을 따라 값과 단위를 함께 제외한 뒤 탐색안을 다시 평가합니다.

`inquiries`는 Lean으로 그대로 전달합니다. 심사 범위와 미답변 여부는 Lean에서만 결정합니다.

차임 변동 지표의 제안은 증액·감액의 기초사실 슬롯에 한정됩니다. 변동이 조정을 정당화하는지에 관한 법률 평가는 별도의 이유가 필요합니다.
