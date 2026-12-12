# 유한 상태 모형

`protocols.json`은 법령 규칙에 연결한 시간 경합 시나리오입니다. Rust가 동일 선언을 BFS로 탐색하고 TLC 입력을 생성합니다. `NormsBody.tla.in`은 모듈 안에서 배제·충돌에 관여하는 규칙 집합의 부분집합을 검사합니다. 전체 사건의 증명책임과 금액은 Lean에서 검증합니다.

`npm run sync-projections` 후 `npm run tla:check`를 실행합니다. Java 21과 `TLA_JAR` 또는 루트의 `tla2tools.jar`가 필요합니다. 격리된 임시 폴더에서 각 모델을 실행합니다. 반례 예상 모델은 TLC의 불변식 위반 종료 코드와 정확한 불변식 이름을 모두 요구합니다. 별도 규범 모형에는 `TypeOK`와 `NoUnresolvedNormConflict`를 요구합니다.

| 모형 | 예상 |
|---|---|
| HousingLeaseProtocol | NoJeonseFraudRace 위반 |
| HousingLeaseAmendmentPartialFiling | NoGapBeforeDeliveryRace 위반 |
| HousingLeaseAmendment, HousingLeaseRenewalLifecycle | 위반 없음 |

개정 모형은 가정에 따른 비교 실험입니다. `generated/`는 직접 수정하지 않습니다.
