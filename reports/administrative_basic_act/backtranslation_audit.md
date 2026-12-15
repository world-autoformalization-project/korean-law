# 행정기본법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-ADMIN-BASIC · 모듈 statutes/administrative_basic_act

## RULE-ADMIN-15-RECORD · 제15조 — 처분의 존재 및 기준일 도래

> 처분은 권한이 있는 기관이 취소 또는 철회하거나 기간의 경과 등으로 소멸되기 전까지는 유효한 것으로 통용된다. 다만, 무효인 처분은 처음부터 그 효력이 발생하지 아니한다.

원문 ADMIN-ART-15 · SHA-256 7cf6cee64c25a4dfcd8186984c1c4b9d3e4a3f97915711858ec296db35fa2e1e

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-ROAD-61-1-PERMIT
- 적용 기준 asOf · 2021-03-23부터 (종료일 미정)
- 요건 (dispositionDate ≤ 평가일 그리고 (외부에 표시된 이 처분을 독립적으로 확인함 (dispositionObserved) 또는 주 분기 선택 조건 [관찰(sameRoadPermit) 중 하나라도 기록에 있음]에 해당하면 [(해당 기관·수신인·처분이 이 도로점용허가와 일치함 (sameRoadPermit) 그리고 (roadPermitDate이(가) dispositionDate 당일 또는 그 이전 그리고 ((dispositionDate이(가) roadPermitDate 당일 또는 그 이전 또는 이 허가가 허가일 뒤 지정한 처분일에 도달함을 확인함 (laterPermitDelivery)) 그리고 RULE-ROAD-61-1-PERMIT의 지지 경로로 성립한 판단 (제도적 사실 road_occupation_permit_issued(roadAuthority, applicant, facility, roadApplication)))))], 그 밖에는 [0(scalar) = 1(scalar)]))
- 예외 없음
- 도출 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 road_occupation_permit_issued(roadAuthority, applicant, facility, roadApplication) · 도출 후보 RULE-ROAD-61-1-PERMIT · 외부 전제 불허
- 공통 원문 사유 처분의 존재와 유효 통용, 처음부터 무효인 경우를 각각 독립된 판단으로 추적함
- 해석 선택 [modelingAssumption] 처분은 → 처분이 있은 날과 처분의 존재를 확인함. 도로점용허가 경로는 기관·수신인·처분의 동일성을 요구하고 허가일보다 늦은 처분일은 별도 도달 확인을 요구함 (권능의 입증이 부족해도 별도 관찰에 따른 처분의 존재를 판단할 수 있음. 도달과 처분일 검토는 입력의 전제임)
- 대조 항목 ‘처분은’ → `/pre/args/0/args/0/dayLE/earlier/event/key` = `dispositionDate` · 검토 대기
- 대조 항목 ‘처분은’ → `/pre/args/1/args/0/args/0` = `dispositionObserved` · 검토 대기

## RULE-ADMIN-15-VOID · 제15조 — 무효인 처분의 처음부터 효력 불발생

> 처분은 권한이 있는 기관이 취소 또는 철회하거나 기간의 경과 등으로 소멸되기 전까지는 유효한 것으로 통용된다. 다만, 무효인 처분은 처음부터 그 효력이 발생하지 아니한다.

원문 ADMIN-ART-15 · SHA-256 7cf6cee64c25a4dfcd8186984c1c4b9d3e4a3f97915711858ec296db35fa2e1e

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 challenger
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2021-03-23부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 법률 판단 처분이 처음부터 무효임 (ADMIN-SLOT-15-NULLITY · 근거와 이유 필요))
- 예외 없음
- 도출 제도적 사실 administrative_disposition_void_initially(agency, recipient, disposition)
- 도출 법률행위 효력 disposition · void
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 공통 원문 사유 처분의 존재와 유효 통용, 처음부터 무효인 경우를 각각 독립된 판단으로 추적함
- 해석 선택 [modelingAssumption] 무효인 처분 → 처분의 하자에 관한 자료와 구별하여 원시무효 여부는 근거와 이유가 있는 법률 판단으로 받음 (개별 처분의 위법이나 수권 경로 실패만으로 무효를 단정하지 않음)
- 대조 항목 ‘무효인 처분’ → `/pre/args/1/args/0` = `ADMIN-SLOT-15-NULLITY` · 검토 대기
- 대조 항목 ‘처음부터’ → `/conclusions/1/args/1` = `void` · 검토 대기

## RULE-ADMIN-15 · 제15조 — 행정처분이 현재 유효한 것으로 통용되는지 여부

> 처분은 권한이 있는 기관이 취소 또는 철회하거나 기간의 경과 등으로 소멸되기 전까지는 유효한 것으로 통용된다. 다만, 무효인 처분은 처음부터 그 효력이 발생하지 아니한다.

원문 ADMIN-ART-15 · SHA-256 7cf6cee64c25a4dfcd8186984c1c4b9d3e4a3f97915711858ec296db35fa2e1e

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2021-03-23부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (부정(법률 판단 처분이 처음부터 무효임 (ADMIN-SLOT-15-NULLITY · 근거와 이유 필요)) 그리고 (주 분기 선택 조건 [관찰(adminJudgmentDate, adminFinalDate, adminAnnuls, adminFinal, adminPartCovered) 중 하나라도 기록에 있음 또는 판단(제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)) 중 하나라도 값에 합의함]에 해당하면 [(부정(제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)) 또는 (부정(이 처분을 취소하는 종국판결임 (adminAnnuls)) 또는 (부정(그 판결의 확정과 효력 유지를 확인함 (adminFinal)) 또는 부정(평가하는 처분의 이 부분이 취소 주문에 포함됨 (adminPartCovered)))))], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(annulmentEffectiveDate) 중 하나라도 기록에 있음]에 해당하면 [(평가일 + 1일 ≤ annulmentEffectiveDate 또는 부정(해당 소멸 행위를 한 기관에 권한이 있음 (competentAnnulment)))], 그 밖에는 [기준일까지 별도 심사하는 판결 외에 취소 없음 (noAnnulment)] 그리고 (주 분기 선택 조건 [관찰(withdrawalEffectiveDate) 중 하나라도 기록에 있음]에 해당하면 [(평가일 + 1일 ≤ withdrawalEffectiveDate 또는 부정(해당 소멸 행위를 한 기관에 권한이 있음 (competentWithdrawal)))], 그 밖에는 [기준일까지 철회 없음 (noWithdrawal)] 그리고 주 분기 선택 조건 [관찰(dispositionExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [평가일 + 1일 ≤ dispositionExpiryDate], 그 밖에는 [기준일까지 기간 만료 등 다른 소멸 사유 없음 (noOtherExpiry)])))))
- 예외 없음
- 도출 제도적 사실 administrative_disposition_operative(agency, recipient, disposition)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/1/args/0/args/0 (부정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 처분의 존재와 유효 통용, 처음부터 무효인 경우를 각각 독립된 판단으로 추적함
- 해석 선택 [modelingAssumption] 취소 → 취소판결 기록이 있는 경우 이 처분 부분을 취소한 확정판결도 확인함 (판본 공백을 취소 부존재로 보지 않음. 해당 부분이 취소되지 않은 자료와 그 밖의 취소 부존재를 따로 확인함)
- 해석 선택 [modelingAssumption] 소멸되기 전까지는 → 취소·철회의 권한과 효력일 및 기타 소멸일을 분리하여 각 효력일 전날까지만 통용을 인정함 (평가 단위 밖의 소멸, 효력정지, 소급 범위는 별도 검토하며 제소나 제소기간 경과만으로 효과를 바꾸지 않음)
- 해석 선택 [modelingAssumption] 유효한 것으로 통용된다 → 처분의 적법성과 구별하고 무효 여부 미정은 그대로 보존함 (단서의 입증 부족만으로 처음부터 효력이 있다고 확정하지 않음)
- 대조 항목 ‘취소’ → `/pre/args/1/args/1/args/1/args/0/args/0/0` = `annulmentEffectiveDate` · 검토 대기
- 대조 항목 ‘취소’ → `/pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기
- 대조 항목 ‘철회’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/0` = `withdrawalEffectiveDate` · 검토 대기
- 대조 항목 ‘기간의 경과’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/0` = `dispositionExpiryDate` · 검토 대기
- 대조 항목 ‘유효한 것으로 통용된다’ → `/conclusions/0/args/0` = `administrative_disposition_operative` · 검토 대기
