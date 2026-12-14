# 민사소송의 추후보완, 기판력과 가집행의 인적 범위

[민사소송법 제216조](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1027304865), [제218조](https://www.law.go.kr/lsLinkProc.do?joNo=021800&lsClsCd=L&lsId=001700&lsNm=%EB%AF%BC%EC%82%AC%EC%86%A1%EB%B2%95&mode=4), [제498조](https://www.law.go.kr/LSW/lsInfoP.do?efYd=20261002&lsiSeq=290113)를 사용한다. 법률 제21993호 시행본을 기준으로 2026년 10월 2일 이후 선고한 국내 민사판결 중 상소 가능한 부분 하나를 다룬다. 시행일은 이식 판본의 경계이며 각 조문이 처음 생긴 날을 뜻하지 않는다. 원문은 [조항별 기록](../../src/laws/statutes/civil_procedure_act/source_texts.json)에 보존했다.

[기본 사례](../../tests/vectors/civil_procedure_act.json)의 첫 요청은 12월 7일 선고한 판결의 상소기간 말일을 12월 21일로 주고 22일에 조회한다. `node scripts/run.mjs eval`로 요청을 한 줄씩 실행할 수 있다. `civilJudgment` 프로필은 판결 `decision`(action), 해당 청구 부분 `claim`(right), 효력 대상자 `affected`(party)를 후소 범위 `scope`에서 결합한다. 독립된 청구나 금액 부분에는 각각 다른 식별자를 사용한다.

| 질문 | 필요한 자료와 처리 |
|---|---|
| [판결의 확정](../../lean/LexKernel/Laws/Statutes/CivilProcedureAct/Finality.lean) | 선고일 `civilJudgmentDate`와 별도로 산정한 상소기간 말일 `civilAppealLastDay`가 필요하다. 말일까지 확정을 차단한다. 기록한 상소가 한 건이면 실제 제기일 `civilAppealDate`와 적법성 슬롯을 심사한다. 날짜가 없으면 `civilNoTimelyAppeal`에 대한 명시적 자료가 필요하다. 다른 확정 요건 충족과 효력 유지도 `civilOtherFinalityRequirements`에서 확인한다. |
| [객관적 범위](../../lean/LexKernel/Laws/Statutes/CivilProcedureAct/Binding.lean) | 일반 경로는 주문 포함 여부를 슬롯으로 확인한다. 상계의 경우 `civilSetOffIssue`와 성립 여부의 실제 판단 `civilSetOffDecided`를 요구한다. 성립 또는 불성립 어느 쪽을 판단해도 적용한다. `civilSetOffCoveredWon`은 대항액과 조회액 중 작은 값이다. 조회액이 더 크면 일부는 포섭돼도 전액에 대한 구속은 거짓이다. 금액은 청구의 처음부터 조회하는 원화 정수로 한정한다. |
| [주관적 범위](../../lean/LexKernel/Laws/Statutes/CivilProcedureAct/Persons.lean) | 당사자, 승계인, 목적물 소지자, 타인을 위한 소송의 그 타인을 분리한다. 승계일은 변론 종결일 뒤여야 한다. 변론이 없으면 선고일로 바꾼다. 같은 날은 `civilLaterSameDay`로 선후를 확인한다. 소지자·수익자 등 대체 경로가 미정이면 해당 경로를 배제할 수 없다. |
| 승계 시기의 추정 | 실제 승계일을 주면 그 날짜를 우선한다. 일자가 없을 때도 이미 승계했다는 사실과 법정 기준시각까지 미진술이 확인돼야 한다. 최초 진술일이 기준일과 같으면 `civilStatementLaterSameDay`가 필요하다. 반증인 `civilEarlierSuccessionEstablished`는 단서로 처리하므로 그 자료가 없을 때 증거 층과 민사 종결 층이 달라질 수 있다. |
| 가집행 | `civilProvisionalEnforcement`는 이 부분의 가집행 선고와 효력 유지를 뜻한다. 제218조 제4항에서 세 항을 각각 준용한다. `RULE-CIVPROC-218-4`는 준용 경로만, `RULE-CIVPROC-216-BIND`는 확정판결 경로만 사용한다. 두 시기 추정 경로 중 하나만 배제한 경우도 구별한다. |

`civil_res_judicata`는 같은 당사자 범위와 동일한 쟁점에 관해 후소에서 전소 판단과 저촉되는 판단을 할 수 없는 범위를 나타낸다. 전소 판단의 내용이나 후소 승패는 출력하지 않는다. 시점 사이에 법률관계가 달라진 경우 등 쟁점 동일성은 `CIVPROC-216-IDENTITY`에서 별도 판단한다. [후속 판단 실험](../../lean/LexKernel/CivilProcedureTests.lean)은 같은 반대 자료가 있어도 확정과 구속 여부에 따라 반대 판단이 가능한지가 달라지는 가상 사례다. 같은 파일의 `set_off_limit`은 실제 원화 출력식이 어느 쪽 금액도 넘지 않음을 보인다.

상소 포기·취하, 상급심의 재판 결과, 재심, 외국재판의 승인, 집행정지와 후소 판결 형식은 이 범위에서 도출하지 않는다. 슬롯의 질문과 증명 기준, 같은 날의 순서와 미진술 처리에는 별도 법률 검토가 필요하다. [CLI 경계 검사](../../tests/civil-procedure.test.mjs)를 함께 확인한다.

## 법률 판단과 기초사실을 입력하는 방법

아래 표에서 법률 판단은 모두 `slotInputs`의 `assessment`다. 근거와 해당 사건의
적용 이유를 적는다. 판단을 보류하면 세 평가 층에서 해당 판단은 미정이다.
저조한 증명도나 증명 실패로 법률 평가를 대신할 수 없으며, 독립된 다른 요건이
거짓이거나 대체 근거가 참이면 규칙 전체의 결과는 이미 정해질 수 있다.

| 조문 | 사실 자료 또는 증명 슬롯 | 법률 판단 |
|---|---|---|
| 제173조 제1항 | 기간 안에 행위를 막은 장애 `CIVPROC-173-OBSTACLE` | 당사자에게 귀책이 없는 사유인지 `CIVPROC-173-UNAVOIDABLE` |
| 제216조 제1항 | 주문의 문언 `CIVPROC-216-ORDER-TEXT` | 판단이 주문에 포함되는지 `CIVPROC-216-OPERATIVE` |
| 제216조 | 특정한 청구 부분, 대상자, 기준일, 상계 대항액 등 | 전소와 후소의 쟁점 동일성 `CIVPROC-216-IDENTITY` |
| 제218조 제1항 | 승계일 또는 승계 사실과 시기 추정 자료 | 해당 당사자의 승계인인지 `CIVPROC-218-SUCCESSOR` |
| 제218조 제1항 | 목적물 소지 `CIVPROC-218-POSSESSION` | 당사자 또는 승계인을 위한 소지인지 `CIVPROC-218-HOLDER` |
| 제218조 제3항 | 다른 사람의 소송수행 `CIVPROC-218-LITIGANT` | 효력 대상자를 위한 소송인지 `CIVPROC-218-BENEFICIARY` |
| 제498조 | 기록된 상소의 제기일과 상소기간 말일 | 해당 부분 상소제기의 적법성 `CIVPROC-498-ADMISSIBLE` |

이전 입력에서 위 법률 판단 키에 적은 `proved`·`disproved`는 거부한다. 혼합 질문에서는
사실에 관한 증명만 새 증명 슬롯으로 옮긴다. 기존의 증명도와 부담자를 그 사실에 유지했다.
법률 판단은 자료와 이유를 검토한 뒤 별도로 입력한다. 예를 들어 주문 경로라면 다음 두 입력이 필요하다.

```json
{
  "CIVPROC-216-ORDER-TEXT": {"kind":"proved","std":"highProbability"},
  "CIVPROC-216-OPERATIVE": {
    "kind":"assessment","value":true,"basis":"민사소송법 제216조 제1항",
    "reason":"전소 주문에서 지급을 명한 대여금 원금 자체가 후소의 대상이다."
  }
}
```

[법률 판단의 입력 규약](epistemic-semantics.md)과
[상소 및 인적 범위 사례](../../tests/civil-procedure.test.mjs)에서
공개일이 늦은 자료와 미제출, 명시적 부정을 구분한다.

## 불변기간을 놓친 소송행위의 추후보완

[민사소송법 제173조](https://www.law.go.kr/LSW/lsSideInfoP.do?docCls=jo&joBrNo=00&joNo=0173&lsiSeq=290113&urlMode=lsScJoRltInfoR)는 [2025년 3월 1일 시행본](https://www.law.go.kr/LSW/lsInfoP.do?ancYnChk=&chrClsCd=010202&efYd=20250301&lsiSeq=258669&urlMode=lsInfoP)부터 같은 문언이 이어진다. [개정 연혁](https://law.go.kr/LSW/lsRvsRsnListP.do?chrClsCd=010102&lsId=001700) 중 2025년 7월 12일의 개인정보 보호와 2026년 10월 2일의 형사사법체계 정비는 이 조를 변경하지 않았다. 이식 범위의 시작은 제173조에 한해 2025년 3월 1일로 두었다.

[규칙](../../lean/LexKernel/Laws/Statutes/CivilProcedureAct/Cure.lean)은 `proceduralCure` 프로필로 당사자 `cureApplicant`와 놓친 소송행위 `missedAct`를 고른다. 민사소송의 해당 불변기간을 지키지 못한 기록은 `civilPeremptoryMissed`와 검토한 원래 말일 `civilPeremptoryLastDay`로 확인한다.

기간을 지킬 수 없었던 사유가 그 당사자에게 책임 없는지는 `CIVPROC-173-UNAVOIDABLE`에서 판단한다. 장애가 없어진 `cureObstacleEndedDate`를 제외하여 14일째까지, 그때 당사자가 외국에 있었다면 30일째까지를 검토한다. `curePartyAbroadAtRemoval`은 그 시점의 소재를 나타낸다. 말일의 휴일 연장은 `cureTwoWeeksExtended`와 `cureTwoWeeksAdjustedEnd`, 또는 `cureThirtyExtended`와 `cureThirtyAdjustedEnd`로 확인한다. 법원이 기간을 늘이거나 부가기간을 정하는 제172조의 적용은 제173조 제2항에서 배제한다.

이 결과는 조회일의 추후보완 가능성이다. 실제 보완, 놓친 행위의 적법성 또는 확정판결의 효력 변화까지 판단하지 않는다.
