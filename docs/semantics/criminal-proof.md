# 불처벌 근거와 무죄 선고 의무

## 날짜와 사건 단위

[형법 제9조](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1026790571), [제13조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0013&lsiSeq=284025&urlMode=lsScJoRltInfoR), [제14조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0014&lsiSeq=284025&urlMode=lsScJoRltInfoR), [제21조 제1항](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1027547981)은 법률 제17571호 시행본(2021-12-09)부터 다룬다. 행위일 `timeline.events.criminalActDate`로 판본을 고른다. [형사소송법 제307조](https://www.law.go.kr/lsLinkCommonInfo.do?lsJoLnkSeq=1009267611)와 [제325조](https://www.law.go.kr/LSW/lsLinkProc.do?efYd=20240508&joNo=032500&lsNm=형사소송법&mode=11&print=print)는 법률 제8496호 시행본(2008-01-01)부터 재판 기준일 `timeline.asOf`로 판본을 고른다. 이보다 앞선 판본과 신구법 선택은 다루지 않는다.

한 요청은 피고인 한 명의 공소사실 한 건을 다룬다. 형사소송법에서 행위일은 공소사실에 적힌 날짜다. 그 입력만으로 실제 행위를 인정하지 않는다. 날짜가 미래이면 두 법률 모두 이 모형의 적용 요건을 충족하지 못한다. 생략하거나 기준일 이후에 기록된 행위일은 미정이다. 제325조는 행위일을 독립적으로 확인한다. 장래 사건에 관해 제307조가 성립하지 않는다는 이유로 무죄 선고 의무를 만들지 않는다.

## 법률평가와 사실의 구별

아래 세 법률평가는 [외부 판단](epistemic-semantics.md#외부에서-정하는-판단)으로 명시한다. `stipulatedJudgments`의 각 항목은 요청자가 이 사건에서 가정한 판단이다. `value`를 문자열 `"true"`, `"false"`, `"unknown"`으로 적는다. 입력하지 않으면 미정이다. 법률평가에 증거의 등급이나 증명책임자를 붙이지 않는다. 판단 대상인 당사자나 행위가 다르면 사건을 나누어야 한다. 역할 이름과 순서만으로 실제 신원을 검증하지 않는다.

| 판단 이름 | 순서대로 넣을 역할 | 확인하는 법률평가 |
|---|---|---|
| `ca_13_unawareness_exception` | `defendant`, `chargedAct`, `offenceElement` | 이 피고인이 해당 성립요소인 사실을 인식하지 못한 경우에도 불처벌의 예외가 적용되는가 |
| `ca_14_negligence_penalty` | `defendant`, `chargedAct`, `offenceElement` | 해당 사실을 주의 해태로 인식하지 못한 이 행위를 처벌하는 특별규정이 적용되는가 |
| `cpa_325_case_not_criminal` | `defendant`, `chargedFacts` | 이 피고사건이 법률상 범죄로 되지 않는가 |

제13조는 예외 부재가 확인되어야 한다. 제14조는 위 두 형법 판단이 모두 참이어야 한다. 두 판단이 모순되어도 제14조가 제13조의 예외 부재를 뒤집지 않는다. 하나의 성립요소에 관한 예외를 다른 요소나 다른 죄의 과실처벌 근거로 돌려 쓰지 않는다. [형법 예시](../../tests/vectors/criminal_act.json)와 [형사소송법 예시](../../tests/vectors/criminal_procedure_act.json)는 각 키의 사용법을 보여준다.

기존 `facts.criminalSpecialProvisionApplies`와 `facts.chargedCaseNotCrime`은 사용하지 않는다. 종전의 특별규정 입력 한 개로는 두 법률평가를 자동으로 복원할 수 없다. 적용 판본이 없어 해당 판단을 읽는 규칙이 없는 사건에서는 그 판단을 지정하지 않는다.

## 증명 부족의 반례

아래 한 줄을 `node scripts/run.mjs eval`에 입력한다. 한 피고인의 한 공소사실에 대한 본안판결 단계로 한정한다.

```json
{"timeline":{"asOf":"2026-06-01","events":{"criminalActDate":"2026-04-03"}},"procedure":"openRecord","facts":{"criminalMeritsDecisionDue":true,"chargedFactsBasedOnEvidence":true},"stipulatedJudgments":[{"key":{"kind":"institutionalFact","predicateId":"cpa_325_case_not_criminal","args":["defendant","chargedFacts"]},"value":"false"}],"slotInputs":{"CPA-SLOT-307-2-CHARGED-FACTS":{"kind":"proved","std":"highProbability"}}}
```

| 슬롯 입력만 변경 | 제307조 제2항 증거 층 | 같은 항 재판 층 | 제325조 재판 층 |
|---|---|---|---|
| 생략 또는 미결 | 미정 | 미정 | 미정 |
| 명시적 증명 실패 또는 위 예시의 증명도 미달 | 미정 | 거짓 | 참 |
| 요구 증명도에서 반증 | 거짓 | 거짓 | 참 |
| 요구 증명도에서 증명 | 참 | 참 | 거짓 |

[제307조 제1항](../../lean/LexKernel/Laws/Statutes/CriminalProcedureAct.lean)은 인정의 증거 기초를, 제2항은 그 기초와 증명도를 함께 요구한다. 제325조는 각 층에서 제2항 판단을 부정하는 경로와 법률상 범죄 불성립 경로를 둔다. 위 표 마지막 행에서 `cpa_325_case_not_criminal`만 참으로 바꿔도 무죄 선고 의무가 성립한다. 이 의무로 판결의 실제 선고나 확정을 추론할 수 없다. 의무가 도출되지 않아도 유죄가 도출되지는 않는다.

## 불처벌의 서로 다른 근거

[형법](../../lean/LexKernel/Laws/Statutes/CriminalAct.lean) 제9조의 행위 당시 만 나이와 제21조 제1항의 정당방위는 같은 부작위 의무를 따로 지지한다. 제9조는 형사책임 연령을, 제21조 제1항은 방위행위의 정당화를 다룬다. 13세 행위자가 타인을 방어했다면 침해의 현재성 평가를 뒤집어도 연령 경로는 남는다. 14세가 되면 그 경로만 사라진다. 제13조의 불인식은 인식 결여가 확인된 경우에 한하며 특별규정 검토 누락은 미정이다. 제14조는 주의 해태로 인한 불인식과 특별규정이 함께 확인되어도 처벌의 충분조건을 제공하지 않는다.

제21조 제1항은 방위행위 한 건과 그 대상인 침해 한 건을 전제로 한다. `slotInputs`에서 `CA-SLOT-21-1-PRESENT-FACTS`는 방위와 침해에 관한 시점 자료를 받는다. 현재성의 시간적 경계와 행위 단위를 검토한 판단은 `CA-SLOT-21-1-PRESENT-ASSESSMENT`에 이유와 함께 기록한다. 이 증거 슬롯의 `court`와 `primaFacie`는 입력 처리 설정이다. 피고인의 증명책임이나 법정 증명도를 정하지 않는다.

같은 침해의 부당성(`CA-SLOT-21-1-UNLAWFUL`)과 방위행위의 상당한 이유(`CA-SLOT-21-1-REASONABLE`)는 별개의 법률 판단이다. 두 슬롯에는 각각 아래 형식으로 답한다. 예시는 부당성을 긍정하는 경우다.

```json
{"kind":"assessment","value":true,"basis":"형법 제21조 제1항","reason":"해당 침해를 허용할 근거가 없음"}
```

## 모형을 공격하는 질문

- **법적 평가가 증거의 강도인가?** 부당성과 상당성에 종전의 `proved`, `disproved`, `unproven`을 넣으면 거절한다. 판단을 유보하면 해당 입력을 생략하거나 `"undecided"`로 두어 세 층에서 미정으로 유지한다. 명시적으로 부정할 때는 `value`에 불리언 `false`를 쓰고 근거와 이유를 함께 적는다.
- **불처벌이면 곧 제325조 전단인가?** 두 결론의 형식이 다르다. 이식한 요건 외에 공소사실의 범위와 적용 법률을 확인해야 하므로 법률상 범죄 불성립은 별도 입력으로 남겼다. 형법상 근거와 이 입력 사이의 모순은 자동 검출하지 않는다.
- **누가 증거의 신빙성을 판단했는가?** 제307조의 검사 부담은 모형의 전제다. 증거능력, 개별 증거의 충돌, 공소사실별 증명도 종합은 입력자가 평가한다. 입력한 부담자 이름으로 검사 부담을 바꿀 수 없다. `openRecord`는 민사 단서 종결을 피하며 독립된 형사절차 전체를 구현하지 않는다.
- **누락된 규칙도 증명 실패인가?** 판정에는 전체 등록 목록을 사용한다. 시험용 `--fixture`로 제307조를 잘라 내면 생산자가 없는 판단의 부정 때문에 제325조가 잘못 성립할 수 있다. [회귀검사](../../tests/criminal-proof.test.mjs)는 전체 목록을 사용한다.

종전의 `criminalSpecialProvisionApplies`와 `chargedCaseNotCrime`은 사실란에 제공하면 거절한다. 어떤 판단을 전제할 것인지 새로 확인해야 한다.
