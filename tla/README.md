# 유한 상태 모형

`protocols.json`은 법령 규칙에 연결한 시간 경합 시나리오입니다. Rust가 동일 선언을 BFS로 탐색하고 TLC 입력을 생성합니다. `NormsBody.tla.in`은 모듈 전체 규칙을 수록합니다. 모듈 내부의 배제·충돌에 관여한 규칙은 모든 부분집합을, 나머지는 한 규칙씩 활성화해 효력이 보존되는지 검사합니다. 전자 n개, 후자 m개이면 서로 다른 상태 수는 2ⁿ + m입니다. 충돌쌍이 없는 모듈에서는 충돌 불변식이 자명하게 성립합니다. 이 검사는 누락된 충돌 관계를 발견하거나 모듈 사이의 우선순위를 검증하지 않습니다. 전체 사건의 증명책임과 금액은 Lean에서 검증합니다.

`npm run sync-projections` 후 `npm run tla:check`를 실행합니다. Lean 4 저장소 도구 체인, Java 21과 `TLA_JAR` 또는 루트의 `tla2tools.jar`가 필요합니다. 격리된 임시 폴더에서 각 모델을 실행합니다. 반례 예상 모델은 TLC의 불변식 위반 종료 코드와 정확한 불변식 이름을 모두 요구합니다. 별도 규범 모형에는 `TypeOK`와 `NoUnresolvedNormConflict`를 요구합니다.

프로토콜의 각 식과 갱신은 도달 가능성과 무관하게 먼저 검사합니다. 알 수 없는 필드, 선언하지 않은 변수와 TLA+ 예약어를 거부합니다. 갱신의 우변은 모두 전이 전의 상태를 읽습니다. `terminalCondition`은 정지 전이를 허용하고 다른 전이도 계속 허용합니다. 정수는 TLC와 호환되는 부호 있는 32비트로 검사합니다. 최솟값은 `(-2147483647 - 1)`로 내보내며, 도달하는 덧셈에서 범위를 벗어나면 검증에 실패합니다.

| 모형 | 예상 |
|---|---|
| HousingLeaseProtocol | NoJeonseFraudRace 위반 |
| HousingLeaseAmendmentPartialFiling | NoGapBeforeDeliveryRace 위반 |
| HousingLeaseAmendment, HousingLeaseRenewalLifecycle | 위반 없음 |

개정 모형은 가정에 따른 비교 실험입니다. `generated/`는 직접 수정하지 않습니다.

## 공포와 시행의 순서

[InstitutionalAuthority](research/InstitutionalAuthority.tla)는 법률안 하나와 대통령직을 대상으로 한 별도 연구 모형입니다. 의결정족수 충족 여부, 대통령 소추 가결, 유효한 송달, 특정 대행자의 해당 행위 권한, 공포 뒤 시행 요건 충족을 독립적인 입력 또는 사건으로 둡니다. 실제 정족수·대행 순서·기간 및 열린 요건은 [Lean 법령 규칙](../docs/semantics/constitutional-institutions.md)이 판단합니다. 기본 모형은 가능한 전이 전체를 탐색하고, 아래의 공동 검사는 실제 Lean 판정에서 추출한 이력을 같은 전이와 대조합니다.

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

## 성문법 판정과 프로토콜의 대조

`npm run tla:check`는 [lexrefine](../lean/RefinementMain.lean)을 빌드하고 [Lean 상태 투영](../lean/LexKernel/AuthorityRefinement.lean)의 결과를 임시 [재생 모형](research/AuthorityReplay.tla.in)에 넣습니다. 이력만 보려면 `lean/`에서 `lake exe lexrefine`을 실행합니다. 각 전이에는 전후 상태, 사건, 조회일이 있습니다.

| 필드 | Lean에서 확인한 근거 |
|---|---|
| quorum, passed | 제49조의 출석과 찬성 판단 |
| stage | 제65조 제2항의 의결과 국회법 제134조 제2항의 송달. 송달과 제65조 제3항의 정지가 일치하는 계속 중 사건에 한정 |
| acting | 제71조의 개시일 당시 자격. 이 실험은 한 대행 행위의 범위와 기간을 고정 |
| publication | 제53조 제1항의 실제 공포 경로. 공포일 당시의 소추 단계와 대행 자격 유지 |
| elapsed | 제53조 제7항의 시행 요건을 충족한 판단 |
| active | `Enactment.run`이 생성한 가상 법률 판본. 다른 의안 번호로 제출한 기록은 거절해야 함 |

고정점에서 인식 층과 절차 층이 함께 지지한 경로를 사용합니다. 미정인 입력으로 단계가 정해지지 않거나 공포자의 신원이 달라지면 검사를 중지합니다. `project_next`는 계속 중 사건이라는 조건에서 위 경로로 정한 전이 조건이 Lean으로 쓴 프로토콜 조건과 일치함을 보입니다. 각 전후 상태가 관찰 조건을 만족하는지 실행 중 검사합니다. 이 조건 아래 `forward`는 상태 변화의 보존을, `disabled`는 거부된 시도의 상태 유지를, `substitute_has_grant`는 대행자 공포에 필요한 제71조 경로의 양 층 지지를 보입니다.

TLC는 [같은 전이 정의](research/InstitutionalAuthority.tla)를 직접 불러와 초기 상태와 이력의 연속성을 확인합니다. 상태가 변하면 같은 이름의 전이와 `Next`가 두 상태를 연결해야 합니다. 거부된 시도에서는 해당 행위가 가능해도 실패합니다. 독립 모형에서 검사한 여덟 가지 변형은 재생 모형에서도 각각 `Refinement` 위반으로 검출해야 합니다.

시험 영역은 출석 명단 2가지, 의결·송달과 공포의 순서 3가지, 본인 또는 자격이 있거나 없는 대행자 3가지의 조합입니다. 각 이력에 시행 전 신청, 다른 의안 기록, 시행일 신청을 포함합니다. 표결이 있으면 출석자가 모두 찬성하고, 공포는 최초 기한 안에 시도하며, 공포 범위의 추가 제한은 없습니다. 송달 뒤 정지 해제, 대행 종료, 다른 공포 경로, 여러 의안의 동시 의존성은 이 프로토콜에서 검증하지 않습니다. Lean과 TLA+ 구문 사이의 일반적 의미 동등성은 증명하지 않았습니다.
