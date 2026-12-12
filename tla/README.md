# 유한 상태 모형

`protocols.json`은 법령 규칙에 연결한 시간 경합 시나리오입니다. Rust가 동일 선언을 BFS로 탐색하고 TLC 입력을 생성합니다. `NormsBody.tla.in`은 모듈 안에서 배제·충돌에 관여하는 규칙 집합의 부분집합을 검사합니다. 전체 사건의 증명책임과 금액은 Lean에서 검증합니다.

`npm run sync-projections` 후 `npm run tla:check`를 실행합니다. Java 21과 `TLA_JAR` 또는 루트의 `tla2tools.jar`가 필요합니다. 격리된 임시 폴더에서 각 모델을 실행합니다. 반례 예상 모델은 TLC의 불변식 위반 종료 코드와 정확한 불변식 이름을 모두 요구합니다. 별도 규범 모형에는 `TypeOK`와 `NoUnresolvedNormConflict`를 요구합니다.

| 모형 | 예상 |
|---|---|
| HousingLeaseProtocol | NoJeonseFraudRace 위반 |
| HousingLeaseAmendmentPartialFiling | NoGapBeforeDeliveryRace 위반 |
| HousingLeaseAmendment, HousingLeaseRenewalLifecycle | 위반 없음 |

개정 모형은 가정에 따른 비교 실험입니다. `generated/`는 직접 수정하지 않습니다.

## 공포와 시행의 순서

[InstitutionalAuthority](research/InstitutionalAuthority.tla)는 법률안 하나와 대통령직을 대상으로 한 별도 연구 모형입니다. 의결정족수 충족 여부, 대통령 소추 가결, 유효한 송달, 특정 대행자의 해당 행위 권한, 공포 뒤 시행 요건 충족을 독립적인 입력 또는 사건으로 둡니다. 실제 정족수·대행 순서·기간 및 열린 요건은 [Lean 법령 규칙](../docs/semantics/constitutional-institutions.md)이 판단합니다. TLC는 이 판단을 호출하거나 인증하지 않습니다.

| 안전성 조건 | 검사 대상 |
|---|---|
| `PassageRequiresQuorum` | 정족수 미달 상태에서 법률안 가결 금지 |
| `BeforeService` | 가결된 법률안에 대해 소추 가결 뒤 송달 전까지 본인의 공포 가능 |
| `SuspensionRespected` | 송달 후 정지 중인 본인의 공포 금지 |
| `SubstituteNeedsGrant`, `SeparateSubstitute` | 대행 권한이 없으면 공포 금지, 해당 권한이 있는 대행자는 본인 정지 후에도 공포 가능 |
| `CommencementRequired`, `OnlyReviewedText` | 가결·공포·시행 요건을 거친 해당 검토본만 활성화 |
| `PriorPublication` | 공포 후 송달되어도 이미 권한을 갖추고 공포한 법률의 시행 가능 |

`npm run tla:check`는 [기본 설정](research/InstitutionalAuthority.cfg)으로 탐색한 뒤, 형식 검사 이외의 각 불변식 이름을 임시 설정의 `Fault` 값으로 지정합니다. 이때 해당 전이의 조건 한 곳을 바꿉니다. 예를 들어 `BeforeService`는 송달 전부터 공포를 차단하고 `OnlyReviewedText`는 다른 판본도 허용합니다. 각 변형에서 TLC가 지정한 불변식의 위반을 보고해야 검사가 통과합니다.

권한은 공포 당시의 상태로 기록합니다. 소추 사건과 대행 권한 부여는 각각 한 번까지이며 정지 해제·대행 종료·국회의장 공포·재의 절차는 제외했습니다. `ENABLED`는 그 상태에서 전이를 선택할 수 있는지를 검사합니다. 실제 진행, 교착 해소 또는 헌법 전체의 안전성까지 증명하지 않습니다.
