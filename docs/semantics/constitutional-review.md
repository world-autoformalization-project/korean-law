# 위헌결정과 규범의 시간적 효력

[헌법재판소법 제47조](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1014324681)는 2026년 3월 12일 시행본에서 다섯 항을 옮겼다. [형사소송법 제423조](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=281865)는 2026년 7월 1일 시행본을 사용한다. 각 시작일은 이식한 판본 하한이며 해당 문언의 최초 시행일을 뜻하지 않는다.

| 질문 | 독립된 판단과 가정 |
|---|---|
| 누가 기속되는가 | 입력된 위헌결정이 대상으로 삼은 법률·조항과 법원, 그 밖의 국가기관, 지방자치단체 중 하나를 연결한다. 이유 전체의 일반적 권위를 부여하지 않는다. |
| 언제부터 효력을 잃는가 | 비형벌 규정은 결정일을 포함한다. 형벌 관련 여부는 외부 판단을 받는다. 자료가 없으면 제2항의 경로도 보류한다. |
| 어디까지 소급하는가 | 해당 대상에 관한 종전 합헌결정이 없다고 확인한 때만 전부 소급한다. 해당 결정이 있으면 그 다음 날을 적용한다. 복수 결정 중 어떤 것이 같은 조항에 해당하는지는 입력 단계에서 확인한다. |
| 확정판결은 어떻게 되는가 | 형벌에 관한 위헌결정과 그 대상에 근거한 확정 유죄판결을 재심 청구 사유로 연결한다. 형사재판의 심증, 유죄판결의 취소, 무죄 및 집행정지로 전파하지 않는다. |
| 어디에 청구하는가 | 결정과 확정 뒤에 청구하면 형사소송법상 원판결 법원의 관할을 준용한다. 일반 재심의 청구 근거만 교체한다. 다른 재심 절차의 요건은 범위 밖이다. |

[규칙](../../lean/LexKernel/Laws/Statutes/ConstitutionalCourtAct.lean)은 위헌결정의 존재를 사건 기록에서 받는다. 심판청구의 적법성, 심판부의 구성, 정족수 충족과 주문 유형을 재구성하지 않는다. 기록의 오류는 정정할 수 있다. 형벌 관련성의 판단은 열린 슬롯에 두고, 단순위헌 이외의 결정 유형과 구체적 사건에 대한 예외적 소급 문제는 이 모델로 단정하지 않는다.

[실행 반례](../../tests/constitutional-review.test.mjs)에는 기속기관과 무관한 효력 상실, 선행 결정일의 누락, 청구와 확정의 순서, 준용 경로와 일반 관할의 독립성이 포함된다.

## 판본의 실제 적용을 다시 평가하기

`normReview`는 단일 사건의 명시적 요청에서만 작동한다. `constitutionalReview` 프로필의 `reviewedNorm`과 `sourceId`가 일치해야 한다. `sourceId`를 생략하면 프로필에 법률 ID를 주고 그 법률의 등록된 판본 전체를 지정한다. 원자료와 해시를 바꾸거나 재심판단을 심증으로 덮어쓰지 않는다.

다음은 **가상의** 결정에 대한 회귀 시험이다. 실제로 형법 제9조에 위헌결정이 있었다는 사례가 아니다. 2025년 2월 28일에 선행 합헌결정이 있었다고 주고, 해당 대상이 형벌에 관한 조항이라고 가정한다.

```json
{"timeline":{"asOf":"2026-10-03","events":{"unconstitutionalityDate":"2026-09-30","priorConstitutionalityDate":"2025-02-28","criminalActDate":"2025-03-01"}},"facts":{"completedAgeAtActYears":13,"normDeclaredUnconstitutional":true,"priorConstitutionality":true},"slotInputs":{"CCA-SLOT-47-PENAL":{"kind":"proved","std":"highProbability"}},"normReview":{"statuteId":"KR-LAW-CRIMINAL-ACT","sourceId":"CA-ART-9"},"grounding":{"profile":"constitutionalReview","scope":"docket-1","bindings":[{"role":"decision","kind":"action","id":"D"},{"role":"reviewedNorm","kind":"scope","id":"CA-ART-9"},{"role":"body","kind":"party","id":"K"},{"role":"conviction","kind":"action","id":"V"},{"role":"originalCourt","kind":"party","id":"C"},{"role":"retrial","kind":"action","id":"R"}]}}
```

`node scripts/run.mjs eval`에 한 줄로 입력하면 `normReview.editions`에서 근거 규칙과 배타적 종료일을 확인할 수 있다. 종료일은 3월 1일이다. 행위일을 2월 28일로 바꾸면 해당 판본은 다시 평가 대상이 된다. 적용 대상에서 빠진 규정만으로 처벌의 정당성을 추론할 수 없다.

결정 근거를 확인한 첫 평가에서 인식 층과 절차 종결 층의 지지가 모두 참인 경로만 채택한다. 여러 경로가 충돌하거나 기산점이 불명확하거나 평가 대상이 효력 상실 판단 자체의 근거 조항을 포함하면 재평가를 거부한다. 이 경우 `normReview`를 빼고 일반 평가로 각 전제의 불확실성을 확인할 수 있다. 다른 법률이 준용한 조항의 실효가 준용 법률에 자동으로 파급되는지, 경과조치, 재심개시·무죄 여부는 별도 근거가 필요하다.

효력을 잃은 증명 근거는 자료 공백으로 남는다. 형사소송법 제307조의 증명 규칙이 빠졌다는 이유만으로 제325조의 무죄 선고 의무를 도출하지 않는다. 조항 선택에는 각 규칙의 `anchor`가 적용된다. `establishedAt`은 전제를 과거 시점에서 읽으며 그 시점의 조항이 현재에도 유효하다고 가정하지 않는다.
