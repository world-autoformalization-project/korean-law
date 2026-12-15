# 성문법 이식 절차

## 1. 범위와 시점

원문 출처, 적용하려는 조항, 효력 시작일과 종료일, 기준 사건을 확인합니다. `constitution`, `statutes`, `decrees`, `ministerial_rules` 중 계층을 선택합니다. 범위 밖의 조문이나 개정 시기를 문서에 남깁니다.

## 2. 골격과 원문

```sh
npm run port-law -- --tier statutes --id labor_standards --statute-id KR-LAW-LABOR --title "근로기준법" --regime protectiveTeleological
```

기존 파일과 이름이 겹치면 중단합니다. `src/laws/<tier>/<slug>/source_texts.json`에 원문을 보관합니다. `npm run port-law -- --lock-all`은 줄 끝을 LF로 통일하고 양 끝 공백을 제거한 UTF-8 문자열의 SHA-256을 기록합니다. 변경된 해시를 검토하고 Lean 출처에 직접 반영합니다.

## 3. 규칙 작성

[예시](../lean/LexKernel/Laws/Statutes/HousingLease/Opposability.lean)를 따라 `규범`을 작성합니다. `사실`은 관찰, `판단`은 별도 규칙의 법적 결론입니다. 한 항을 하나의 규칙으로 두고 공통 원문을 쓰는 경우 `coupledArticleJustification`에 사유를 씁니다. 수권 주체와 주제, 시행 기간, 행위의 방향, 권리 주체와 상대방을 확인합니다.

첫 결론은 `primary`에 쓰고 나머지는 `additional`에 넣습니다. 예를 들어 갱신 성립은 `.institution`, 해지 통지 권능은 `.position (.power …)`, 특정 약정의 무효는 `.validity … .void`입니다. 지위를 요구하지 않는 단계에서는 제도적 사실만 선언합니다. 동일 명제에 여러 근거가 있을 때 특정 근거가 꼭 필요하면 `.supportedBy`를 사용합니다.

## 4. 해석 경계

증명할 요건은 `Slot`에 증명도와 부담자를 선언합니다. 적용 범위 등 외부에 맡긴 [법률 판단](semantics/epistemic-semantics.md#법률-판단을-보류하는-경우)은 `Slot.legal`에 질문을 선언합니다. 시간 계산, 단위 절사, 간주와 추정의 구분은 명시합니다. `interpretiveCommitments`에 문구, 선택, 이유를 기록합니다. 숫자는 `ValueExpr`, 기간은 `TemporalEffect`, 준용은 `MutatisMutandis`를 사용합니다.

## 5. 등록과 반례

[Registry](../lean/LexKernel/Laws/Registry.lean)에 import와 패키지를 추가합니다. `tests/vectors/<slug>.json`에 원문에서 독립적으로 정한 기대값을 넣습니다. 원칙·예외·미정, 경계 전후, 반박이 한 경로에만 작용하는 경우를 확인합니다. 시간 모형이 필요하면 `tla/protocols.json`에 출처와 예상 불변식을 명시합니다.

## 6. 의미 대조

`npm run build` 후 `lean/.lake/build/bin/lexkernel export`로 실행식 트리를 확인합니다. `tests/trace.json`에 원문 그대로의 문구, 규칙 내부 JSON Pointer, 독립 기대값을 연결합니다. 예를 들어 `/outputs/halfHouseValueCapWon/args/1`의 분모는 2입니다. 준용 후 규칙도 따로 검토합니다. 포인터 기대값은 자동 갱신하지 않습니다.

## 7. 검증과 검토

`npm run sync-projections`로 대조표, 관계 그래프, TLC 입력을 갱신합니다. `npm run harness:strict`를 실행한 뒤, 변경 전후 사례와 `reports/<slug>/backtranslation_audit.md`를 원문과 직접 대조합니다. 누락된 단서, 잘못된 지위, 적용 시점, 위임 범위의 과도한 해석을 별도로 검토합니다.

[검토 대기 목록](../reports/review_queue.md)에서 각 규칙의 비교표를 내보냅니다. [검토자가 근거를 기록하고 서명하는 절차](../rust/README.md#독립-검토용-비교표)에 따라 검토 결과를 제출합니다. 기존에 승인된 규칙도 검토 자료가 변경되면 다시 검토합니다.
