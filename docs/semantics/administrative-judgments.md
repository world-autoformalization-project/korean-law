# 처분 취소의 효력과 제3자의 재심

[행정소송법 제29~31조](https://www.law.go.kr/lsLinkCommonInfo.do?chrClsCd=010202&lsJoLnkSeq=1033135791) 법률 제21615호의 2026년 5월 12일 시행본을 따른다. [원문](../../src/laws/statutes/administrative_litigation_act/source_texts.json), [실행 사례](../../tests/vectors/administrative_litigation_act.json), [경계 검사](../../tests/administrative-judgments.test.mjs)를 대조할 수 있다.

## 한 번에 평가하는 범위

처분 하나, 나눌 수 있는 부분 하나, 이 부분을 판단한 재판 하나를 고른다. 후속 처분의 여러 사유나 기간이 일부만 중복되면 나누어 조회한다. `administrativeJudgment` 프로필은 `disposition`, `judicialAct`, `laterDisposition`, `priorApplication`을 행위로, `part`를 범위로, `agency`, `applicant`, `boundAgency`, `thirdParty`를 사람 또는 기관으로 고정한다. `agency`는 원처분청, `boundAgency`는 별도로 기속 여부를 묻는 행정청이다. [처분과 제소기간](administrative-remedies.md)의 일반 프로필은 별개다. 한 요청의 제15조 결과는 해당 요청에서 고른 처분 부분에만 사용한다.

| 판단 | 근거와 한계 |
|---|---|
| 제29조 제1항 | `adminJudgmentDate`부터 `adminFinalDate`까지 날짜 순서, 실제 취소판결, 확정과 효력 유지, 주문에 포함된 부분을 확인한다. 모두 충족하면 그 부분은 제15조의 유효 통용에서 제외된다. `noAnnulment`는 별도 심사하는 이 재판 외의 취소 부존재다. 제20조의 기간 충족과 실제 제소만으로 취소를 인정하지 않는다. |
| 제29조 제2항 | 집행정지결정과 정지결정의 취소에 제3자 효력을 각각 준용한다. 해당 결정의 존재·대상·효력은 검토한 자료로 받는다. 집행정지의 개시 요건이나 실제 집행 가능성은 도출하지 않는다. |
| 제30조 제1항 | 당사자인 행정청과 그 밖의 관계행정청을 구별한다. 후속 처분의 해당 사유가 기초 사실과 기간에서 중복되는지와 판결에 저촉되는지는 별도 슬롯이다. [Lean 반례](../../lean/LexKernel/AdministrativeJudgmentTests.lean)는 본안 자료가 같아도 일부 사유만 저촉될 수 있음을 검사한다. 새 소송의 기판력은 판단하지 않는다. |
| 제30조 제2·3항 | 거부처분 취소와 신청에 따른 처분의 절차 위법 취소가 겹쳐도 이전 신청에 대한 의무는 하나다. 확정일에 기록한 의무는 같은 신청에 대해 권한 있는 처분청이 판결 취지에 맞게 다시 처분해야 이행된다. 해당 처분이 없었다면 `adminNoReconsideration`을 명시한다. 신청 인용이나 이행 기한은 정하지 않는다. |
| 제31조 | 취소판결로 인한 침해, 제3자의 무귀책 참가 불능, 그로 인한 공격·방어방법 누락, 결과에 미칠 가능성을 확인한다. `adminFinalKnownDate`부터 30일과 확정일부터 1년은 각각 초일을 빼고 검토한 말일 연장을 적용한다. 인지일 이전 청구는 평가 대상에서 제외한다. 두 불변기간과 사유는 `adminRetrialDate` 당시에도 검사한다. 재심청구만으로 처분이 살아나지 않는다. |

확정일과 같은 날의 후속 처분은 입력에서 시간 순서를 확인한다. 사실의 동일성, 실체적 권한과 제3자의 피해는 별도 검토가 필요하다. 자동으로 법원 기록을 해석하거나 소급 범위, 확정판결의 사후 취소, 재심 인용과 그에 따른 원상회복, 추후보완을 계산하지 않는다.
