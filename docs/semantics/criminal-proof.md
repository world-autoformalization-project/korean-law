# 불처벌 근거와 무죄 선고 의무

[형법 제9조](https://www.law.go.kr/법령/형법/(20211209,17571,20201208)/제9조)와 [제13조·제14조](https://law.go.kr/LSW/lsRvsDocListP.do?chrClsCd=010102&lsId=001692), [제21조 제1항](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0021&lsiSeq=290185&urlMode=lsScJoRltInfoR)은 법률 제17571호 시행본(2021-12-09)부터 다룬다. 기준 사건은 `criminalActDate`다. 생략하면 `asOf`가 쓰인다. [형사소송법 제307조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joNo=0307&joBrNo=00&lsiSeq=280441&urlMode=lsScJoRltInfoR)와 [제325조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joNo=0325&joBrNo=00&lsiSeq=280441&urlMode=lsScJoRltInfoR)는 [법률 제8496호 시행본](https://www.law.go.kr/LSW/lsInfoP.do?lsiSeq=79245)(2008-01-01)부터 재판 기준일 `asOf`로 조회한다. 각 시작일은 수록 범위의 하한이다. 그 전의 규정, 경과조치, 행위 후 법률 변경에 따른 신구법 선택은 다루지 않는다.

## 증명 부족의 반례

아래 한 줄을 `node scripts/run.mjs eval`에 입력한다. 한 피고인의 한 공소사실에 대한 본안판결 단계로 한정한다.

```json
{"timeline":{"asOf":"2026-06-01"},"procedure":"openRecord","facts":{"criminalMeritsDecisionDue":true,"chargedCaseNotCrime":false,"chargedFactsBasedOnEvidence":true},"slotInputs":{"CPA-SLOT-307-2-CHARGED-FACTS":{"kind":"proved","std":"highProbability"}}}
```

| 슬롯 입력만 변경 | 제307조 제2항 증거 층 | 같은 항 재판 층 | 제325조 재판 층 |
|---|---|---|---|
| 생략 또는 미결 | 미정 | 미정 | 미정 |
| 명시적 증명 실패 또는 위 예시의 증명도 미달 | 미정 | 거짓 | 참 |
| 요구 증명도에서 반증 | 거짓 | 거짓 | 참 |
| 요구 증명도에서 증명 | 참 | 참 | 거짓 |

[제307조 제1항](../../lean/LexKernel/Laws/Statutes/CriminalProcedureAct.lean)은 인정의 증거 기초를, 제2항은 그 기초와 증명도를 함께 요구한다. 제325조는 각 층에서 제2항 판단을 부정하는 경로와 법률상 범죄 불성립 경로를 둔다. 위 표 마지막 행에서 `chargedCaseNotCrime`만 참으로 바꿔도 무죄 선고 의무가 성립한다. 이 의무로 판결의 실제 선고나 확정을 추론할 수 없다. 의무가 도출되지 않아도 유죄가 도출되지는 않는다.

## 불처벌의 서로 다른 근거

[형법](../../lean/LexKernel/Laws/Statutes/CriminalAct.lean) 제9조의 행위 당시 만 나이와 제21조 제1항의 정당방위는 같은 부작위 의무를 따로 지지한다. 제9조는 형사책임 연령을, 제21조 제1항은 방위행위의 정당화를 다룬다. 13세 행위자가 타인을 방어했다면 침해의 현재성 평가를 뒤집어도 연령 경로는 남는다. 14세가 되면 그 경로만 사라진다. 제13조의 불인식은 인식 결여가 확인된 경우에 한하며 특별규정 검토 누락은 미정이다. 제14조는 주의 해태로 인한 불인식과 특별규정이 함께 확인되어도 처벌의 충분조건을 제공하지 않는다.

## 모형을 공격하는 질문

- **법적 평가가 증거의 강도인가?** 현재성·부당성·상당성은 외부 판단이다. 슬롯이 요구하는 최저 등급은 입력을 통과시키는 기술적 선택이다. `court`는 판단 주체를 가리킨다. 이 값으로 실체법상 증명책임을 읽으면 안 된다. 평가를 유보할 때는 `undecided`를 쓴다. `unproven`을 넣으면 재판 층에서 해당 경로가 실패한다.
- **불처벌이면 곧 제325조 전단인가?** 두 결론의 형식이 다르다. 이식한 요건 외에 공소사실의 범위와 적용 법률을 확인해야 하므로 법률상 범죄 불성립은 별도 입력으로 남겼다. 형법상 근거와 이 입력 사이의 모순은 자동 검출하지 않는다.
- **누가 증거의 신빙성을 판단했는가?** 제307조의 검사 부담은 모형의 전제다. 증거능력, 개별 증거의 충돌, 공소사실별 증명도 종합은 입력자가 평가한다. 입력한 부담자 이름으로 검사 부담을 바꿀 수 없다. `openRecord`는 민사 단서 종결을 피하며 독립된 형사절차 전체를 구현하지 않는다.
- **누락된 규칙도 증명 실패인가?** 판정에는 전체 등록 목록을 사용한다. 시험용 `--fixture`로 제307조를 잘라 내면 생산자가 없는 판단의 부정 때문에 제325조가 잘못 성립할 수 있다. [회귀검사](../../tests/criminal-proof.test.mjs)는 전체 목록을 사용한다.
