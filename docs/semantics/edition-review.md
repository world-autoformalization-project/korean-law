# 교체 이력에서 효력 상실 대상 정하기

[입법 이력](enactment.md)과 [효력 상실 판단](constitutional-review.md)을 결합할 때는 `Enactment.run` 결과의 `packages`가 확정되어야 한다. 이 목록에는 교체된 구판도 남는다. [Application.normReviews](../../lean/LexKernel/Application/NormReview.lean)는 그 목록의 평가 사본을 만들며, 남은 사건은 새 목록으로 다시 컴파일한다. 입법 당시의 수권을 다시 판단하거나 교체 전 판본을 부활시키지 않는다.

한 기록의 판정과 다른 기록의 종료일을 섞지 않도록 `Assessment.resolveReview`는 전체 법령과 사건 자료를 검증한 실행 한 건에서 두 값을 읽는다. 예를 들어 5일의 결정만 지지를 얻었다면 2일의 다른 기록으로 그 결정을 소급할 수 없다. `Application.reviewFinding`이 돌려주는 `ReviewedFinding laws paths asOf`는 원래 기록과 검증 결과를 함께 보존한다. `Application.projectReviewed`에 별도의 법령 목록을 넘길 수 없다. 동일한 조문 번호와 시행일을 유지해도 원문 해시나 규칙 본문이 바뀌면 새 목록으로 다시 심사한다.

[심사 기록 검사](../../lean/LexKernel/Application/NormReview.lean)는 심사 사유와 무관한 판단을 포함해 합의로 가정한 판단이 하나라도 있는 기록을 거부한다. `Assessment.resolveReview_unstipulated`는 심사에 성공한 원기록의 합의 목록이 비어 있음을 보인다. 일반 사건은 등록한 판단을 합의로 입력할 수 있으므로, 합의가 필요한 후속 사건은 심사 기록과 분리해 제출한다. `projectReviewed_singleton`은 판본 전체에 대한 한 건의 검증된 종료 효과를 일괄 적용했을 때 같은 종료 효과의 단건 투영과 법령 목록 전체가 일치함을 보인다.

## 대상의 동일성

- 법률 ID와 선택적 원문 ID에 `editionFrom`을 더해 이식한 판본의 시작일을 지정한다. 종료일은 이후에 바뀌어도 대상의 동일성에 영향을 주지 않는다. 문언과 해시가 같아도 시행일이 다르면 별개다.
- 일치하는 묶음이 하나여야 한다. 한 원문에서 여러 규칙을 나눈 경우 원문 ID, 조문명, 시작일, 해시가 모두 일치해야 한다. 이를 충족하지 않으면 요청을 거부한다.
- 원문 ID를 생략하면 묶음 전체를 지정한다. 단일 묶음에서 조문별 시작일이 다른 경우 시행일 하나로 그 일부만 고를 수 없다. 기존처럼 시행일을 생략하면 원문별 판본이 유일한 묶음 전체가 대상이다.

`eval`에서 `reviewedNorm` 역할의 ID는 `JSON.stringify([statuteId, sourceId ?? null, editionFrom ?? null])`이다. 시행일이 없고 이름이 법령이나 원문 하나를 분명히 가리키면 종전처럼 원문 ID나 법령 전체의 ID만 쓸 수 있다. 법령 ID와 원문 ID가 겹치거나 서로 다른 법령이 같은 원문 ID를 쓰면 배열 형식을 쓴다. [CLI 검사](../../tests/constitutional-review.test.mjs)는 법률 전체·조항 각각의 지정과 바인딩 불일치를 검증한다. 등록된 법령 이외의 판본과 외부에서 제공한 종료일은 입력할 수 없다.

## 원문 판본과 본안의 선택 경로

단건 심사의 `normReview.editions`와 [일괄 심사](review-batch.md)의 `original`·`projected`는 원문에 직접 선언한 규칙의 판본을 기록한다. 이 목록에서 `anchor`는 선언한 기준일 키다. 준용으로 생성된 규칙을 별도의 원문으로 세지 않는다.

두 응답의 `evaluationPaths`에는 심사 대상의 원문 규칙과 그 선언에서 전개한 경로가 함께 들어간다. 각 경로의 `rule`과 `sourceId`는 실행 규칙과 원문을 가리킨다. `derivedFrom`은 빌려온 규칙의 ID다. `anchorKey`는 경로의 기준일 키, `anchor`는 본안에 적용한 날짜, `anchorDefaulted`는 사건일이 없어 기준일로 대체했는지를 나타낸다.

`selected`는 모든 종료 효과를 반영한 본안에서 해당 경로를 선택했는지 나타낸다. 선택된 경로의 성립 여부는 본안의 `rules[rule]`에서 확인한다. [준용 경로](normative-semantics.md)는 준용을 선언한 조문의 판본 기준일을 따른다. [회귀 검사](../../tests/review-batch.test.mjs)는 통지 도달일을 바꾸어 원형 규칙의 판본 기준일만 바뀌는지 확인한다. 별도의 행위일 기준 조문에서는 종료일 직전, 당일, 행위일 누락을 비교한다.

## 같은 판본에서 특정 규범만 지정하기

Lean의 [Application.normReviews](../../lean/LexKernel/Application/NormReview.lean)에서 작성자는 `ReviewRecord.edition`의 `norm`에 기존 `NormId`를 지정할 수 있다. 예를 들어 `{ target := ⟨"permit",some "shared"⟩, fromDate := some start, norm := some ⟨"power-A"⟩ }`는 해당 원문과 시행일에서 `power-A`를 지지하는 모든 규칙을 선택한다. 규칙 ID만 일치하면 선택되지 않는다. `norm`의 기본값은 `none`이며 기존 JSON 입력과 단건 평가는 판본 단위 선택을 유지한다. Lean의 위치 인자 생성자에는 마지막 인자로 `none`을 더한다.

이 선택은 원문 ID와 시행일이 모두 있어야 한다. [검증기](../../lean/LexKernel/Semantics/Cessation.lean)는 원문 전체의 동일성을 먼저 확인한다. 해당 판본의 모든 규칙이 각각 이름 붙은 규범 하나와 그에 대응하는 주결론 하나를 선언해야 한다. 추가 결론이나 준용 전개를 함께 선언한 규칙, 일치하는 규범이 없는 지정은 거부한다. 하나의 규칙 안에서 문구나 요건을 임의로 잘라낼 수 없다. 해당 원문에 심사 권한의 근거가 있으면 다른 부분만 지정해도 자기 심사로 거부한다.

[가상 처분 검사](../../lean/LexKernel/PartialReviewTests.lean)는 같은 원문에 권능 A의 근거 두 개와 권능 B의 근거 하나를 둔다. A만 5일부터 효력을 잃는다고 가정하고 9일의 기록으로 행사일을 다시 평가한다.

| 행사일 | A에 근거한 처분과 그 처분을 요구하는 후속 판단 | B에 근거한 처분과 후속 판단 |
|---|---|---|
| 4일 | 참 | 참 |
| 5일 이후 | 미정 | 참 |
| 원문 전체에 별도 종료 효과가 있는 7일부터 | 미정 | 미정 |

마지막 행은 두 번째 결정을 추가한 경우다. `Edition.other_norm`은 대상 밖 규칙의 선언 전체가 보존됨을 증명한다. 후속 판단의 결과는 그 판단이 실제로 읽는 전제에도 의존한다. [limits_open_gap과 missing_path_open](../../lean/LexKernel/Semantics/CessationSet.lean)은 종전에 열려 있던 날짜를 잘라 내면 그 경로가 공백으로 남음을 보인다. 전체 프로그램에 변경한 판본이 등록돼 있고 현재 생산자와 별도 발생 이력이 없는 경우, 해당 `supportedBy`는 모든 층과 극성에서 미정을 읽는다. 다른 근거의 성립 여부와 처분 자체의 무효·취소 여부는 별도 규칙으로 판단해야 한다. 이 검사는 실제 결정의 대상과 법적 효력을 확정하지 않는다.

## 소급 범위와 지지의 공백

시행일을 S, 기존 배타적 종료일을 U, 판단에서 얻은 기준일을 B라 하자. 종료일이 없으면 U는 무한대, 처음부터 효력이 상실되면 B는 S로 둔다. 새 구간은 [S, min(U, max(S, B)))이다. 응답의 `normReview.boundary`는 판단 자체의 기준일이며 처음부터 상실이면 `null`이다. `editions[].fromInclusive`와 `untilExclusive`는 판본에 실제로 적용한 구간이다.

`Edition.other_start`는 다른 시작일의 규칙 전체가 그대로임을 보인다. `Edition.empty_at_inception`은 기존 구간이 정렬되어 있고 기준일이 시작일 이하면 새 구간이 비어 있음을 보인다. 기간이 실제로 단축된 근거는 `closedHistory`를 해제한다. [교체 이력 검사](../../lean/LexKernel/EnactmentTests.lean)는 과거 신청의 근거만 사라진 경우 과거 판단은 미정이 되고 현재의 독립 판단은 유지됨을 확인한다. 이 검사는 입력 기록의 진위와 법률적 타당성을 보증하지 않는다.

## 복수의 종료 효과

Lean의 [Application.normReviews](../../lean/LexKernel/Application/NormReview.lean)는 공통 기준일과 각 종료 효과의 식별자, 대상, 사건 기록을 받는다. 각 사건을 변경 전 목록에서 독립적으로 평가하고, 단일 요청과 같은 지지 경로 검사를 통과한 결과만 묶는다. 지지가 없거나 미정인 기록, 기준일 뒤의 기록, 자기 심사, 특정되지 않은 판본이 하나라도 있으면 묶음 전체를 보류한다. 평가 사본과 함께 입력 순서대로 근거와 기준일을 반환한다. 단건 JSONL 계약은 그대로 둔다.

식별자는 종료 효과 한 건을 가리킨다. 한 결정에 독립된 주문이 여러 개면 서로 다른 식별자를 부여한다. 같은 식별자의 대상, 기록 기준일, 근거 경로, 소급 기준일 중 하나라도 다르면 충돌이다. 이 네 값과 식별자가 모두 같으면 투영에서 중복으로 취급한다. 사건의 원자료가 동일한지는 비교하지 않는다. 각 기록의 진위, 대상과의 대응, 여러 결정이 서로 독립적으로 유효하다는 전제는 호출자가 확인한다. 서로 다른 결정 사이의 취소·변경·우선관계는 계산하지 않는다.

[검증한 성질](../../lean/LexKernel/Semantics/CessationSet.lean)은 다음과 같다.

| 정리 | 보장 |
|---|---|
| `admissible.unique` | 허용한 목록에서 같은 식별자는 같은 종료 효과다. |
| `limits_before` | 기존 종료일과 대상에 해당하는 모든 경계보다 앞선 날짜만 새 종료일보다 앞선다. |
| `limits_origin`, `limits_outside` | 실제로 바뀐 규칙은 해당 종료 효과의 날짜와 공백 표시만 바뀐다. 비대상 규칙은 원래 값과 같다. |
| `projectMany_ext` | 같은 효과의 순서와 중복 횟수가 달라도 검증과 패키지 전체의 투영 결과는 같다. |
| `projectMany_repeat` | 같은 묶음의 연속 투영이 모두 검사를 통과하면 두 번째 결과는 첫 번째와 같다. |

`Cessation.Hypothetical.project`와 `Cessation.Hypothetical.projectMany`는 가정한 종료 효과의 기간을 계산한다. 이 함수들은 심사 권한이나 종료일의 근거를 검증하지 않는다. 위 정리들은 사건 증거를 바꾸거나 수정된 목록에서 지지 경로를 재평가해도 같은 결론이 나온다는 보장을 포함하지 않는다.
