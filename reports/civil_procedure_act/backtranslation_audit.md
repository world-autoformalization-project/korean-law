# 민사소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CIVIL-PROCEDURE-ACT · 모듈 statutes/civil_procedure_act
- 입력 조건 RULE-CIVPROC-216-2 · 음수 금지 civilSetOffOpposedWon, civilSetOffQueryWon

## RULE-CIVPROC-173-1-START · 제173조 제1항 — 추후보완의 장애 사유가 없어진 날의 도래

> ①당사자가 책임질 수 없는 사유로 말미암아 불변기간을 지킬 수 없었던 경우에는 그 사유가 없어진 날부터 2주 이내에 게을리 한 소송행위를 보완할 수 있다. 다만, 그 사유가 없어질 당시 외국에 있던 당사자에 대하여는 이 기간을 30일로 한다.

원문 CIVPROC-ART-173-1 · SHA-256 ddd4f6def38d16c0890bfb92f3a32e35a5a7c92a500e272a4b92d6306188f786

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 적용 기준 cureObstacleEndedDate · 2025-03-01부터 (종료일 미정)
- 요건 cureObstacleEndedDate ≤ 평가일
- 예외 없음
- 도출 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)
- 공통 원문 사유 사유 소멸 시점에 적용할 조항과 해당 소송행위의 추후보완 가능성을 분리함
- 해석 선택 [modelingAssumption] 그 사유가 없어진 날 → 사유 소멸일에 적용되는 조항에서 해당 사건의 기산 원인을 확인함 (준용을 정하는 법률이 먼저 시행된 경우에도 이 조의 판본 공백을 유지함)
- 대조 항목 ‘그 사유가 없어진 날’ → `/pre/args/0/dayLE/earlier/event/key` = `cureObstacleEndedDate` · 검토 대기

## RULE-CIVPROC-173-1 · 제173조 제1항 — 불변기간을 놓친 당사자의 소송행위 추후보완 가능성

> ①당사자가 책임질 수 없는 사유로 말미암아 불변기간을 지킬 수 없었던 경우에는 그 사유가 없어진 날부터 2주 이내에 게을리 한 소송행위를 보완할 수 있다. 다만, 그 사유가 없어질 당시 외국에 있던 당사자에 대하여는 이 기간을 30일로 한다.

원문 CIVPROC-ART-173-1 · SHA-256 ddd4f6def38d16c0890bfb92f3a32e35a5a7c92a500e272a4b92d6306188f786

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-1-START
- 적용 기준 cureObstacleEndedDate · 2025-03-01부터 (종료일 미정)
- 요건 ((미결 판단 해당 장애 때문에 당사자가 기간 안에 이 소송행위를 할 수 없었음 (CIVPROC-173-OBSTACLE · highProbability · 부담 cureApplicant) 그리고 법률 판단 이 장애가 당사자에게 책임을 돌릴 수 없는 사유에 해당하는가 (CIVPROC-173-UNAVOIDABLE · 근거와 이유 필요)) 그리고 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 (((이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed) 그리고 (주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 civilPeremptoryLastDay + 1일 ≤ 평가일) 그리고 (부정(cureObstacleEndedDate + 15일 ≤ 평가일) 또는 (((부정(사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval)) 또는 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd))) 그리고 (2주 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureTwoWeeksExtended) 그리고 평가일 ≤ cureTwoWeeksAdjustedEnd)) 또는 (사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval) 그리고 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd)))))) [period]))
- 예외 없음
- 도출 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 공통 원문 사유 사유 소멸 시점에 적용할 조항과 해당 소송행위의 추후보완 가능성을 분리함
- 해석 선택 [openForPlane2] 책임질 수 없는 사유 → 해당 장애로 기간을 지킬 수 없었던 사실과 그 사유의 귀책에 관한 법률 판단을 구분함 (장애의 증명만으로 무귀책을 인정하지 않으며 귀책 판단에 증명책임을 적용하지 않음)
- 해석 선택 [modelingAssumption] 그 사유가 없어진 날부터 → 사유 소멸일을 제외한 14일 또는 30일과 확인된 휴일 연장을 적용함 (불변기간의 원래 말일과 추후보완 기간의 기산 원인을 구별함. 실제 보완이나 상소의 적법성은 별도임)
- 해석 선택 [modelingAssumption] 외국에 있던 당사자 → 사유 소멸 당시 해당 당사자의 소재를 확인함 (주소·거소, 신청 시점의 체류와 구분함)
- 대조 항목 ‘책임질 수 없는 사유’ → `/pre/args/0/args/1/args/0` = `CIVPROC-173-UNAVOIDABLE` · 검토 대기
- 대조 항목 ‘그 사유가 없어진 날부터’ → `/anchor` = `cureObstacleEndedDate` · 검토 대기
- 대조 항목 ‘2주 이내’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `15` · 검토 대기
- 대조 항목 ‘외국에 있던 당사자’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `curePartyAbroadAtRemoval` · 검토 대기
- 대조 항목 ‘30일’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `31` · 검토 대기
- 대조 항목 ‘책임질 수 없는 사유’ → `/pre/args/0/args/0/args/0` = `CIVPROC-173-OBSTACLE` · 검토 대기

## RULE-CIVPROC-173-2 · 제173조 제2항 — 추후보완 기간에 대한 제172조 적용 배제

> ②제1항의 기간에 대하여는 제172조의 규정을 적용하지 아니한다.

원문 CIVPROC-ART-173-2 · SHA-256 0f9555cc77a4f814ac6c056c132fc2a6dd8f9bdb6c3a2775f3c289f4713568fe

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-1, RULE-CIVPROC-173-1-START
- 적용 기준 cureObstacleEndedDate · 2025-03-01부터 (종료일 미정)
- 요건 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 ((이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed) 그리고 (주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 civilPeremptoryLastDay + 1일 ≤ 평가일) [missed])
- 예외 없음
- 도출 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제1항의 기간 → 추후보완 기간에 한해 신축 및 부가기간 규정의 적용 배제를 표시함 (원래의 불변기간이나 휴일에 따른 말일 계산에 전이하지 않음)
- 대조 항목 ‘제172조의 규정을 적용하지 아니한다’ → `/conclusions/0/args/0` = `procedural_cure_excludes_court_adjustment` · 검토 대기

## RULE-CIVPROC-498-BAR · 제498조 — 상소기간 또는 기간 내 적법한 상소에 따른 확정 차단

> 판결은 상소를 제기할 수 있는 기간 또는 그 기간 이내에 적법한 상소제기가 있을 때에는 확정되지 아니한다.

원문 CIVPROC-ART-498 · SHA-256 696f17d25eecef7e83fea2b99190753040e01d499b035f6964a3b549898c035c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 appellant
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (((2026-10-02 ≤ civilJudgmentDate 그리고 civilJudgmentDate ≤ 평가일) 그리고 civilJudgmentDate이(가) civilAppealLastDay 당일 또는 그 이전) 그리고 (부정(civilAppealLastDay + 1일 ≤ 평가일) 또는 주 분기 선택 조건 [관찰(civilAppealDate) 중 하나라도 기록에 있음]에 해당하면 [((civilAppealDate ≤ 평가일 그리고 (civilJudgmentDate이(가) civilAppealDate 당일 또는 그 이전 그리고 (civilAppealDate이(가) civilAppealLastDay 당일 또는 그 이전 그리고 법률 판단 선고된 이 부분에 대한 상소제기가 적법한가 (CIVPROC-498-ADMISSIBLE · 근거와 이유 필요)))) 또는 (부정(civilAppealDate ≤ 평가일) 그리고 부정(상소기간 내 이 부분에 대한 적법한 상소제기가 없었음 (civilNoTimelyAppeal))))], 그 밖에는 [부정(상소기간 내 이 부분에 대한 적법한 상소제기가 없었음 (civilNoTimelyAppeal))]))
- 예외 없음
- 도출 제도적 사실 civil_finality_bar(decision, claim)
- 공통 원문 사유 상소로 인한 확정 장애와 기간 도과 후의 제한된 확정 판단을 구별함
- 해석 선택 [modelingAssumption] 상소를 제기할 수 있는 기간 → 상소 가능한 부분 하나에 대해 계산을 마친 상소기간 말일을 받아 당일까지 확정 장애로 둠 (송달·불변기간·휴일 조정과 포기 여부는 별도의 심사가 필요함)
- 해석 선택 [openForPlane2] 적법한 상소제기 → 이 부분의 상소 한 건에 관해 실제 제기일을 우선하고 적법성은 별도 법률 판단으로 받음 (기간 내 제기한 적법한 상소의 취하나 상급심 재판은 이 경로의 범위 밖임)
- 대조 항목 ‘상소를 제기할 수 있는 기간’ → `/pre/args/0/args/1/args/0/onOrBefore/later` = `civilAppealLastDay` · 검토 대기
- 대조 항목 ‘적법한 상소제기’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0` = `CIVPROC-498-ADMISSIBLE` · 검토 대기

## RULE-CIVPROC-498 · 제498조 — 상소기간이 지난 민사판결 부분의 확정 확인

> 판결은 상소를 제기할 수 있는 기간 또는 그 기간 이내에 적법한 상소제기가 있을 때에는 확정되지 아니한다.

원문 CIVPROC-ART-498 · SHA-256 696f17d25eecef7e83fea2b99190753040e01d499b035f6964a3b549898c035c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498-BAR
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (((2026-10-02 ≤ civilJudgmentDate 그리고 civilJudgmentDate ≤ 평가일) 그리고 civilJudgmentDate이(가) civilAppealLastDay 당일 또는 그 이전) 그리고 (civilAppealLastDay + 1일 ≤ 평가일 그리고 (부정(주 분기 선택 조건 [관찰(civilAppealDate) 중 하나라도 기록에 있음]에 해당하면 [((civilAppealDate ≤ 평가일 그리고 (civilJudgmentDate이(가) civilAppealDate 당일 또는 그 이전 그리고 (civilAppealDate이(가) civilAppealLastDay 당일 또는 그 이전 그리고 법률 판단 선고된 이 부분에 대한 상소제기가 적법한가 (CIVPROC-498-ADMISSIBLE · 근거와 이유 필요)))) 또는 (부정(civilAppealDate ≤ 평가일) 그리고 부정(상소기간 내 이 부분에 대한 적법한 상소제기가 없었음 (civilNoTimelyAppeal))))], 그 밖에는 [부정(상소기간 내 이 부분에 대한 적법한 상소제기가 없었음 (civilNoTimelyAppeal))]) 그리고 (부정(제도적 사실 civil_finality_bar(decision, claim)) 그리고 (이 부분에 대한 그 밖의 확정 요건을 충족하고 확정 효력이 유지됨 (civilOtherFinalityRequirements) 그리고 주 분기 선택 조건 [관찰(civilAppealDate) 중 하나라도 기록에 있음]에 해당하면 [civilJudgmentDate이(가) civilAppealDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])))))
- 예외 없음
- 도출 제도적 사실 civil_final_judgment(decision, claim)
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 civil_finality_bar(decision, claim) · 도출 후보 RULE-CIVPROC-498-BAR · 외부 전제 불허
- 공통 원문 사유 상소로 인한 확정 장애와 기간 도과 후의 제한된 확정 판단을 구별함
- 해석 선택 [modelingAssumption] 확정되지 아니한다 → 상소기간 도과와 적법한 상소가 없다는 자료 및 나머지 요건을 모두 요구함 (장애 경로가 배제되거나 자료가 없는 경우 그 사실만으로 확정을 인정하지 않음)
- 대조 항목 ‘그 기간 이내에’ → `/pre/args/1/args/0/args/0/dayLE/days` = `1` · 검토 대기
- 대조 항목 ‘확정되지 아니한다’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/args/0` = `civil_finality_bar` · 검토 대기

## RULE-CIVPROC-216-1 · 제216조 제1항 — 확정판결의 주문에 포함된 판단

> ①확정판결(確定判決)은 주문에 포함된 것에 한하여 기판력(旣判力)을 가진다.

원문 CIVPROC-ART-216-1 · SHA-256 cc2420fed42ff6e03008197d3d5af73c01f612d055e718ee90547969f9e8b225

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-498의 지지 경로로 성립한 판단 (제도적 사실 civil_final_judgment(decision, claim)) 그리고 (부정(조회 대상은 상계를 주장한 청구의 성립 여부임 (civilSetOffIssue)) 그리고 (미결 판단 전소 판결의 주문 문언이 확인됨 (CIVPROC-216-ORDER-TEXT · highProbability · 부담 proponent) 그리고 법률 판단 후소에서 다투는 이 판단이 전소 주문의 객관적 범위에 포함되는가 (CIVPROC-216-OPERATIVE · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 civil_operative_scope(decision, claim)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_final_judgment(decision, claim) · 도출 후보 RULE-CIVPROC-498 · 외부 전제 불허
- 공통 원문 사유 주문 범위와 특정 후소 당사자에 대한 구속을 분리함
- 해석 선택 [openForPlane2] 주문에 포함된 것 → 주문 문언의 증명과 그 범위에 관한 법률 판단을 나누고 상계 판단은 제2항 경로로 별도 심사함 (이유에 언급되는 모든 사실에 효력을 확장하거나 상계의 한도를 우회하지 않음)
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/0` = `RULE-CIVPROC-498` · 검토 대기
- 대조 항목 ‘주문에 포함된 것’ → `/pre/args/1/args/1/args/1/args/0` = `CIVPROC-216-OPERATIVE` · 검토 대기
- 대조 항목 ‘주문에 포함된 것’ → `/pre/args/1/args/1/args/0/args/0` = `CIVPROC-216-ORDER-TEXT` · 검토 대기

## RULE-CIVPROC-216-2 · 제216조 제2항 — 상계로 대항한 금액 한도 내의 기판력

> ②상계를 주장한 청구가 성립되는지 아닌지의 판단은 상계하자고 대항한 액수에 한하여 기판력을 가진다.

원문 CIVPROC-ART-216-2 · SHA-256 574c92b2609333208cd9e1c4e6740c28b1f293495053606cb25c07a8fdce038b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-498의 지지 경로로 성립한 판단 (제도적 사실 civil_final_judgment(decision, claim)) 그리고 (조회 대상은 상계를 주장한 청구의 성립 여부임 (civilSetOffIssue) 그리고 (상계로 주장한 이 청구의 성립 여부를 실제로 판단함 (civilSetOffDecided) 그리고 (civilSetOffOpposedWon(won) > 0(won) 그리고 civilSetOffQueryWon(won) > 0(won)))))
- 예외 없음
- 도출 제도적 사실 civil_set_off_scope(decision, claim)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_final_judgment(decision, claim) · 도출 후보 RULE-CIVPROC-498 · 외부 전제 불허
- 산식 civilSetOffCoveredWon = 최솟값(civilSetOffQueryWon(won), civilSetOffOpposedWon(won))
- 공통 원문 사유 조회액 중 구속되는 액수와 조회액 전부의 포섭을 분리함
- 해석 선택 [modelingAssumption] 대항한 액수에 한하여 → 상계 청구의 처음부터 산정한 조회액과 대항액 중 작은 원화 금액만 객관적으로 포섭함 (상계 주장이 인용되었는지와 청구의 성립 여부가 판단되었는지를 구분함)
- 대조 항목 ‘성립되는지 아닌지의 판단’ → `/pre/args/1/args/1/args/0/args/0` = `civilSetOffDecided` · 검토 대기
- 대조 항목 ‘대항한 액수에 한하여’ → `/outputs/civilSetOffCoveredWon/op` = `min` · 검토 대기
- 대조 항목 ‘대항한 액수’ → `/outputs/civilSetOffCoveredWon/args/1/args/0` = `civilSetOffOpposedWon` · 검토 대기

## RULE-CIVPROC-216-2-FULL · 제216조 제2항 — 상계 청구 조회액 전부에 관한 기판력의 객관적 범위

> ②상계를 주장한 청구가 성립되는지 아닌지의 판단은 상계하자고 대항한 액수에 한하여 기판력을 가진다.

원문 CIVPROC-ART-216-2 · SHA-256 574c92b2609333208cd9e1c4e6740c28b1f293495053606cb25c07a8fdce038b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-216-2
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-216-2의 지지 경로로 성립한 판단 (제도적 사실 civil_set_off_scope(decision, claim)) 그리고 civilSetOffQueryWon(won) ≤ civilSetOffOpposedWon(won))
- 예외 없음
- 도출 제도적 사실 civil_set_off_portion_covered(decision, claim)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_set_off_scope(decision, claim) · 도출 후보 RULE-CIVPROC-216-2 · 외부 전제 불허
- 공통 원문 사유 조회액 중 구속되는 액수와 조회액 전부의 포섭을 분리함
- 대조 항목 ‘액수에 한하여’ → `/pre/args/1/args/0` = `le` · 검토 대기

## RULE-CIVPROC-218-1 · 제218조 제1항 — 당사자·기준시점 후 승계인·목적물 소지자에 대한 효력

> ①확정판결은 당사자, 변론을 종결한 뒤의 승계인(변론 없이 한 판결의 경우에는 판결을 선고한 뒤의 승계인) 또는 그를 위하여 청구의 목적물을 소지한 사람에 대하여 효력이 미친다.

원문 CIVPROC-ART-218-1 · SHA-256 f3b892e278665b939b304b59443774ed7a8dbf9cfeebe8d6ead4b764c3d983bf

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498, RULE-CIVPROC-218-2
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 ((RULE-CIVPROC-498의 지지 경로로 성립한 판단 (제도적 사실 civil_final_judgment(decision, claim)) 그리고 ((이 효력 대상자가 소송의 당사자임 (civilNamedParty) 또는 (미결 판단 효력 대상자가 이 청구의 목적물을 소지하고 있음 (CIVPROC-218-POSSESSION · highProbability · 부담 proponent) 그리고 법률 판단 이 소지는 당사자 또는 효력이 미치는 승계인을 위한 소지에 해당하는가 (CIVPROC-218-HOLDER · 근거와 이유 필요))) 또는 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionDate 또는 (civilJudgmentDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay))))) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionDate 또는 (civilArgumentCloseDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay)))))))], 그 밖에는 [RULE-CIVPROC-218-2의 지지 경로로 성립한 판단 (제도적 사실 civil_succession_presumed_later(decision, claim, affected))])) [instrument] 그리고 ((이 효력 대상자가 소송의 당사자임 (civilNamedParty) 또는 (미결 판단 효력 대상자가 이 청구의 목적물을 소지하고 있음 (CIVPROC-218-POSSESSION · highProbability · 부담 proponent) 그리고 법률 판단 이 소지는 당사자 또는 효력이 미치는 승계인을 위한 소지에 해당하는가 (CIVPROC-218-HOLDER · 근거와 이유 필요))) 또는 (법률 판단 효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당하는가 (CIVPROC-218-SUCCESSOR · 근거와 이유 필요) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [civilSuccessionDate ≤ 평가일], 그 밖에는 [기준일까지 이 청구에 관하여 승계가 이루어짐 (civilSuccessionOccurred)])))
- 예외 없음
- 도출 제도적 사실 civil_effect_reaches_person(decision, claim, affected)
- 지지 경로 참조 /pre/args/0/args/1/args/0 (긍정) · 제도적 사실 civil_final_judgment(decision, claim) · 도출 후보 RULE-CIVPROC-498 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1/args/1/args/1/args/2 (긍정) · 제도적 사실 civil_succession_presumed_later(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 종결한 뒤 → 변론 종결 뒤인지 확인하고 변론 없는 판결은 선고 시각을 기준으로 삼음 (승계일이 기준일과 같으면 시각의 선후를 추가 확인함)
- 해석 선택 [openForPlane2] 승계인 → 승계인 해당성은 법률 판단으로 받고 승계사실 및 발생 시기와 구분함 (승계의 발생이나 시기의 추정이 곧 효력 대상자 자격을 정하지 않음)
- 해석 선택 [openForPlane2] 그를 위하여 → 소지 사실을 증명한 뒤 당사자나 효력이 미치는 승계인을 위한 것인지 별도 법률 판단으로 받음 (현실적인 점유만으로 효력 범위를 넓히지 않음)
- 대조 항목 ‘당사자’ → `/pre/args/1/args/0/args/0/args/0` = `civilNamedParty` · 검토 대기
- 대조 항목 ‘승계인’ → `/pre/args/1/args/1/args/0/args/0` = `CIVPROC-218-SUCCESSOR` · 검토 대기
- 대조 항목 ‘종결한 뒤’ → `/pre/args/0/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `civilArgumentCloseDate` · 검토 대기
- 대조 항목 ‘판결을 선고한 뒤’ → `/pre/args/0/args/1/args/1/args/1/args/1/args/0/args/1/args/0/args/0/dayLE/earlier/event/key` = `civilJudgmentDate` · 검토 대기
- 대조 항목 ‘청구의 목적물을 소지한 사람’ → `/pre/args/1/args/0/args/1/args/1/args/0` = `CIVPROC-218-HOLDER` · 검토 대기
- 대조 항목 ‘승계인’ → `/pre/args/0/args/1/args/1/args/1/args/2/args/0` = `RULE-CIVPROC-218-2` · 검토 대기
- 대조 항목 ‘청구의 목적물을 소지한 사람’ → `/pre/args/1/args/0/args/1/args/0/args/0` = `CIVPROC-218-POSSESSION` · 검토 대기

## RULE-CIVPROC-218-2 · 제218조 제2항 — 승계사실 미진술에 따른 승계 시기의 추정

> ②제1항의 경우에 당사자가 변론을 종결할 때(변론 없이 한 판결의 경우에는 판결을 선고할 때)까지 승계사실을 진술하지 아니한 때에는 변론을 종결한 뒤(변론 없이 한 판결의 경우에는 판결을 선고한 뒤)에 승계한 것으로 추정한다.

원문 CIVPROC-ART-218-2 · SHA-256 6529674ce959322112c5f80bca34f86b4e5357c44a0d106cdb1a4802a355a7f2

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-498의 지지 경로로 성립한 판단 (제도적 사실 civil_final_judgment(decision, claim)) [instrument] 그리고 ((법률 판단 효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당하는가 (CIVPROC-218-SUCCESSOR · 근거와 이유 필요) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [civilSuccessionDate ≤ 평가일], 그 밖에는 [기준일까지 이 청구에 관하여 승계가 이루어짐 (civilSuccessionOccurred)]) 그리고 (((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 주 분기 선택 조건 [관찰(civilSuccessionStatementDate) 중 하나라도 기록에 있음]에 해당하면 [(civilSuccessionStatementDate ≤ 평가일 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionStatementDate 또는 (civilJudgmentDate이(가) civilSuccessionStatementDate 당일 또는 그 이전 그리고 (civilSuccessionStatementDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 최초 진술이 같은 날의 법정 기준시각보다 뒤임 (civilStatementLaterSameDay)))))], 그 밖에는 [해당 기준시각까지 당사자가 이 승계사실을 진술하지 않았음 (civilSuccessionNotStated)]) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(civilSuccessionStatementDate) 중 하나라도 기록에 있음]에 해당하면 [(civilSuccessionStatementDate ≤ 평가일 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionStatementDate 또는 (civilArgumentCloseDate이(가) civilSuccessionStatementDate 당일 또는 그 이전 그리고 (civilSuccessionStatementDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 최초 진술이 같은 날의 법정 기준시각보다 뒤임 (civilStatementLaterSameDay)))))], 그 밖에는 [해당 기준시각까지 당사자가 이 승계사실을 진술하지 않았음 (civilSuccessionNotStated)]))) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionDate 또는 (civilJudgmentDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay))))) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionDate 또는 (civilArgumentCloseDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay)))))))], 그 밖에는 [1(scalar) = 1(scalar)])))
- 예외 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준시각 이전 또는 그 시각에 이미 승계한 것으로 확인됨 (civilEarlierSuccessionEstablished)]
- 도출 제도적 사실 civil_succession_presumed_later(decision, claim, affected)
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 civil_final_judgment(decision, claim) · 도출 후보 RULE-CIVPROC-498 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 진술하지 아니한 때 → 진술 날짜를 제시하면 최초 진술의 실제 일시로 확인함 (예정된 진술이나 당일의 불명확한 선후로 미진술을 확정하지 않음)
- 해석 선택 [modelingAssumption] 추정한다 → 승계 자체와 미진술을 먼저 확인하고 승계 시기에 대한 반증을 허용함 (이미 확정된 승계일을 추정으로 바꾸지 않으며 무자료를 진술 부재로 읽지 않음)
- 대조 항목 ‘승계사실을 진술하지 아니한 때’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/1/args/2/args/0` = `civilSuccessionNotStated` · 검토 대기
- 대조 항목 ‘추정한다’ → `/conclusions/0/args/0` = `civil_succession_presumed_later` · 검토 대기

## RULE-CIVPROC-218-3 · 제218조 제3항 — 다른 사람을 위한 소송의 그 다른 사람에 대한 효력

> ③다른 사람을 위하여 원고나 피고가 된 사람에 대한 확정판결은 그 다른 사람에 대하여도 효력이 미친다.

원문 CIVPROC-ART-218-3 · SHA-256 8f428bf11ec51ca97a42300ed1c479c5906b2251a44d7c58be1d89f5ae6c172c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-498
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-498의 지지 경로로 성립한 판단 (제도적 사실 civil_final_judgment(decision, claim)) [instrument] 그리고 (미결 판단 다른 사람이 이 사건의 원고 또는 피고로 소송을 수행함 (CIVPROC-218-LITIGANT · highProbability · 부담 proponent) 그리고 법률 판단 그 소송수행이 이 효력 대상자를 위한 소송에 해당하는가 (CIVPROC-218-BENEFICIARY · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 civil_effect_reaches_person(decision, claim, affected)
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 civil_final_judgment(decision, claim) · 도출 후보 RULE-CIVPROC-498 · 외부 전제 불허
- 해석 선택 [openForPlane2] 다른 사람을 위하여 → 소송수행 사실과 그 소송이 해당 타인을 위한 것인지에 관한 법률 판단을 구분함 (일반적 이해관계만으로 타인의 소송에 구속되지 않도록 함)
- 대조 항목 ‘다른 사람을 위하여’ → `/pre/args/1/args/1/args/0` = `CIVPROC-218-BENEFICIARY` · 검토 대기
- 대조 항목 ‘다른 사람을 위하여’ → `/pre/args/1/args/0/args/0` = `CIVPROC-218-LITIGANT` · 검토 대기

## RULE-CIVPROC-218-4-1 · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제1항

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-1
- 준용 대상 RULE-CIVPROC-218-1 · 대체할 요건 instrument · 전개 규칙 RULE-CIVPROC-218-4-1-APPLIED
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (((2026-10-02 ≤ civilJudgmentDate 그리고 civilJudgmentDate ≤ 평가일) 그리고 이 부분에 가집행 선고가 있고 그 효력이 유지됨 (civilProvisionalEnforcement)) 그리고 ((이 효력 대상자가 소송의 당사자임 (civilNamedParty) 또는 (미결 판단 효력 대상자가 이 청구의 목적물을 소지하고 있음 (CIVPROC-218-POSSESSION · highProbability · 부담 proponent) 그리고 법률 판단 이 소지는 당사자 또는 효력이 미치는 승계인을 위한 소지에 해당하는가 (CIVPROC-218-HOLDER · 근거와 이유 필요))) 또는 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionDate 또는 (civilJudgmentDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay))))) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionDate 또는 (civilArgumentCloseDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay)))))))], 그 밖에는 [RULE-CIVPROC-218-4-2-APPLIED의 지지 경로로 성립한 판단 (제도적 사실 civil_succession_presumed_later(decision, claim, affected))]))
- 예외 없음
- 도출 제도적 사실 civil_provisional_timing_for_person(decision, claim, affected)
- 지지 경로 참조 /pre/args/1/args/1/args/2 (긍정) · 제도적 사실 civil_succession_presumed_later(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-4-2-APPLIED · 외부 전제 불허
- 공통 원문 사유 준용 대상인 제1항·제2항·제3항의 전개 경로와 적용 결과를 구분함
- 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 대조 항목 ‘제1항 내지 제3항’ → `/mutatis/targetRuleId` = `RULE-CIVPROC-218-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/replaceClause` = `instrument` · 검토 대기
- 대조 항목 ‘가집행의 선고’ → `/pre/args/0/args/1/args/0` = `civilProvisionalEnforcement` · 검토 대기
- 대조 항목 ‘제1항 내지 제3항’ → `/pre/args/1/args/1/args/2/args/0` = `RULE-CIVPROC-218-4-2-APPLIED` · 검토 대기

## RULE-CIVPROC-218-4-2 · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제2항

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-2
- 준용 대상 RULE-CIVPROC-218-2 · 대체할 요건 instrument · 전개 규칙 RULE-CIVPROC-218-4-2-APPLIED
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 ((2026-10-02 ≤ civilJudgmentDate 그리고 civilJudgmentDate ≤ 평가일) 그리고 이 부분에 가집행 선고가 있고 그 효력이 유지됨 (civilProvisionalEnforcement))
- 예외 없음
- 도출 제도적 사실 civil_provisional_timing(decision, claim)
- 공통 원문 사유 준용 대상인 제1항·제2항·제3항의 전개 경로와 적용 결과를 구분함
- 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 대조 항목 ‘제1항 내지 제3항’ → `/mutatis/targetRuleId` = `RULE-CIVPROC-218-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/replaceClause` = `instrument` · 검토 대기
- 대조 항목 ‘가집행의 선고’ → `/pre/args/1/args/0` = `civilProvisionalEnforcement` · 검토 대기

## RULE-CIVPROC-218-4-3 · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제3항

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-3
- 준용 대상 RULE-CIVPROC-218-3 · 대체할 요건 instrument · 전개 규칙 RULE-CIVPROC-218-4-3-APPLIED
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 ((2026-10-02 ≤ civilJudgmentDate 그리고 civilJudgmentDate ≤ 평가일) 그리고 이 부분에 가집행 선고가 있고 그 효력이 유지됨 (civilProvisionalEnforcement))
- 예외 없음
- 도출 제도적 사실 civil_provisional_beneficiary(decision, claim)
- 공통 원문 사유 준용 대상인 제1항·제2항·제3항의 전개 경로와 적용 결과를 구분함
- 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 대조 항목 ‘제1항 내지 제3항’ → `/mutatis/targetRuleId` = `RULE-CIVPROC-218-3` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/replaceClause` = `instrument` · 검토 대기
- 대조 항목 ‘가집행의 선고’ → `/pre/args/1/args/0` = `civilProvisionalEnforcement` · 검토 대기

## RULE-CIVPROC-218-4 · 제218조 제4항 — 이 사람에 대한 가집행 선고의 인적 효력 확인

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-4-1-APPLIED, RULE-CIVPROC-218-4-3-APPLIED
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-218-4-1-APPLIED의 지지 경로로 성립한 판단 (제도적 사실 civil_effect_reaches_person(decision, claim, affected)) 또는 RULE-CIVPROC-218-4-3-APPLIED의 지지 경로로 성립한 판단 (제도적 사실 civil_effect_reaches_person(decision, claim, affected)))
- 예외 없음
- 도출 제도적 사실 civil_provisional_effect(decision, claim, affected)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_effect_reaches_person(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-4-1-APPLIED · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 civil_effect_reaches_person(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-4-3-APPLIED · 외부 전제 불허
- 공통 원문 사유 준용 대상인 제1항·제2항·제3항의 전개 경로와 적용 결과를 구분함
- 대조 항목 ‘가집행의 선고’ → `/conclusions/0/args/0` = `civil_provisional_effect` · 검토 대기

## RULE-CIVPROC-216-BIND · 제216조 제1항 — 해당 후소의 사람과 쟁점 전부에 대한 기판력 확인

> ①확정판결(確定判決)은 주문에 포함된 것에 한하여 기판력(旣判力)을 가진다.

원문 CIVPROC-ART-216-1 · SHA-256 cc2420fed42ff6e03008197d3d5af73c01f612d055e718ee90547969f9e8b225

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-216-1, RULE-CIVPROC-216-2-FULL, RULE-CIVPROC-218-1, RULE-CIVPROC-218-3
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 ((RULE-CIVPROC-216-1의 지지 경로로 성립한 판단 (제도적 사실 civil_operative_scope(decision, claim)) 또는 RULE-CIVPROC-216-2-FULL의 지지 경로로 성립한 판단 (제도적 사실 civil_set_off_portion_covered(decision, claim))) 그리고 ((RULE-CIVPROC-218-1의 지지 경로로 성립한 판단 (제도적 사실 civil_effect_reaches_person(decision, claim, affected)) 또는 RULE-CIVPROC-218-3의 지지 경로로 성립한 판단 (제도적 사실 civil_effect_reaches_person(decision, claim, affected))) 그리고 법률 판단 해당 판단과 저촉되는 후소 쟁점이 동일한 대상과 기준시점의 권리관계에 관한 것인가 (CIVPROC-216-IDENTITY · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 civil_res_judicata(decision, claim, affected)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 civil_operative_scope(decision, claim) · 도출 후보 RULE-CIVPROC-216-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 civil_set_off_portion_covered(decision, claim) · 도출 후보 RULE-CIVPROC-216-2-FULL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0 (긍정) · 제도적 사실 civil_effect_reaches_person(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 civil_effect_reaches_person(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-3 · 외부 전제 불허
- 공통 원문 사유 주문 범위와 특정 후소 당사자에 대한 구속을 분리함
- 해석 선택 [openForPlane2] 기판력 → 전소 판단과 저촉되는 후소 쟁점의 동일성은 증명도와 별개인 법률 판단으로 받음 (선행 판단의 정당성이나 후소의 구체적 재판 형식을 이 판단에서 도출하지 않음)
- 대조 항목 ‘기판력’ → `/pre/args/1/args/1/args/0` = `CIVPROC-216-IDENTITY` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/1/args/0/args/0/args/0` = `RULE-CIVPROC-218-1` · 검토 대기

## RULE-CIVPROC-218-4-1-APPLIED · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제1항 (준용 전개)

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-1, RULE-CIVPROC-218-4-1
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-218-4-1의 지지 경로로 성립한 판단 (제도적 사실 civil_provisional_timing_for_person(decision, claim, affected)) 그리고 ((이 효력 대상자가 소송의 당사자임 (civilNamedParty) 또는 (미결 판단 효력 대상자가 이 청구의 목적물을 소지하고 있음 (CIVPROC-218-POSSESSION · highProbability · 부담 proponent) 그리고 법률 판단 이 소지는 당사자 또는 효력이 미치는 승계인을 위한 소지에 해당하는가 (CIVPROC-218-HOLDER · 근거와 이유 필요))) 또는 (법률 판단 효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당하는가 (CIVPROC-218-SUCCESSOR · 근거와 이유 필요) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [civilSuccessionDate ≤ 평가일], 그 밖에는 [기준일까지 이 청구에 관하여 승계가 이루어짐 (civilSuccessionOccurred)])))
- 예외 없음
- 도출 제도적 사실 civil_effect_reaches_person(decision, claim, affected)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_provisional_timing_for_person(decision, claim, affected) · 도출 후보 RULE-CIVPROC-218-4-1 · 외부 전제 불허
- 원규칙 RULE-CIVPROC-218-1
- 준용을 정한 규칙 RULE-CIVPROC-218-4-1 · 원문 CIVPROC-ART-218-4 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 준용한 원규칙 RULE-CIVPROC-218-1 · 원문 CIVPROC-ART-218-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 종결한 뒤 → 변론 종결 뒤인지 확인하고 변론 없는 판결은 선고 시각을 기준으로 삼음 (승계일이 기준일과 같으면 시각의 선후를 추가 확인함)
- 원형 해석 참고 [openForPlane2] 승계인 → 승계인 해당성은 법률 판단으로 받고 승계사실 및 발생 시기와 구분함 (승계의 발생이나 시기의 추정이 곧 효력 대상자 자격을 정하지 않음)
- 원형 해석 참고 [openForPlane2] 그를 위하여 → 소지 사실을 증명한 뒤 당사자나 효력이 미치는 승계인을 위한 것인지 별도 법률 판단으로 받음 (현실적인 점유만으로 효력 범위를 넓히지 않음)
- 대조 항목 ‘제1항 내지 제3항’ → `/derivedFrom` = `RULE-CIVPROC-218-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CIVPROC-218-4-1` · 검토 대기

## RULE-CIVPROC-218-4-2-APPLIED · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제2항 (준용 전개)

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-2, RULE-CIVPROC-218-4-2
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-218-4-2의 지지 경로로 성립한 판단 (제도적 사실 civil_provisional_timing(decision, claim)) 그리고 ((법률 판단 효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당하는가 (CIVPROC-218-SUCCESSOR · 근거와 이유 필요) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [civilSuccessionDate ≤ 평가일], 그 밖에는 [기준일까지 이 청구에 관하여 승계가 이루어짐 (civilSuccessionOccurred)]) 그리고 (((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 주 분기 선택 조건 [관찰(civilSuccessionStatementDate) 중 하나라도 기록에 있음]에 해당하면 [(civilSuccessionStatementDate ≤ 평가일 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionStatementDate 또는 (civilJudgmentDate이(가) civilSuccessionStatementDate 당일 또는 그 이전 그리고 (civilSuccessionStatementDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 최초 진술이 같은 날의 법정 기준시각보다 뒤임 (civilStatementLaterSameDay)))))], 그 밖에는 [해당 기준시각까지 당사자가 이 승계사실을 진술하지 않았음 (civilSuccessionNotStated)]) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(civilSuccessionStatementDate) 중 하나라도 기록에 있음]에 해당하면 [(civilSuccessionStatementDate ≤ 평가일 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionStatementDate 또는 (civilArgumentCloseDate이(가) civilSuccessionStatementDate 당일 또는 그 이전 그리고 (civilSuccessionStatementDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 최초 진술이 같은 날의 법정 기준시각보다 뒤임 (civilStatementLaterSameDay)))))], 그 밖에는 [해당 기준시각까지 당사자가 이 승계사실을 진술하지 않았음 (civilSuccessionNotStated)]))) 그리고 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [((변론 없이 선고한 판결임 (civilWithoutArgument) 그리고 (civilJudgmentDate + 1일 ≤ civilSuccessionDate 또는 (civilJudgmentDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay))))) 또는 (부정(변론 없이 선고한 판결임 (civilWithoutArgument)) 그리고 (civilArgumentCloseDate이(가) civilJudgmentDate 당일 또는 그 이전 그리고 (civilArgumentCloseDate + 1일 ≤ civilSuccessionDate 또는 (civilArgumentCloseDate이(가) civilSuccessionDate 당일 또는 그 이전 그리고 (civilSuccessionDate이(가) civilArgumentCloseDate 당일 또는 그 이전 그리고 승계가 같은 날의 법정 기준시각보다 뒤임 (civilLaterSameDay)))))))], 그 밖에는 [1(scalar) = 1(scalar)])))
- 예외 주 분기 선택 조건 [관찰(civilSuccessionDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준시각 이전 또는 그 시각에 이미 승계한 것으로 확인됨 (civilEarlierSuccessionEstablished)]
- 도출 제도적 사실 civil_succession_presumed_later(decision, claim, affected)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_provisional_timing(decision, claim) · 도출 후보 RULE-CIVPROC-218-4-2 · 외부 전제 불허
- 원규칙 RULE-CIVPROC-218-2
- 준용을 정한 규칙 RULE-CIVPROC-218-4-2 · 원문 CIVPROC-ART-218-4 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 준용한 원규칙 RULE-CIVPROC-218-2 · 원문 CIVPROC-ART-218-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 진술하지 아니한 때 → 진술 날짜를 제시하면 최초 진술의 실제 일시로 확인함 (예정된 진술이나 당일의 불명확한 선후로 미진술을 확정하지 않음)
- 원형 해석 참고 [modelingAssumption] 추정한다 → 승계 자체와 미진술을 먼저 확인하고 승계 시기에 대한 반증을 허용함 (이미 확정된 승계일을 추정으로 바꾸지 않으며 무자료를 진술 부재로 읽지 않음)
- 대조 항목 ‘제1항 내지 제3항’ → `/derivedFrom` = `RULE-CIVPROC-218-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CIVPROC-218-4-2` · 검토 대기

## RULE-CIVPROC-218-4-3-APPLIED · 제218조 제4항 — 가집행 선고에 대한 준용 · 제218조 제3항 (준용 전개)

> ④가집행의 선고에는 제1항 내지 제3항의 규정을 준용한다.

원문 CIVPROC-ART-218-4 · SHA-256 0b73ce62e8aae014aac9b29d1d7690ef17a5be9a3f06b36ab18080d29395d4fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 proponent
- 참조 RULE-CIVPROC-218-3, RULE-CIVPROC-218-4-3
- 적용 기준 asOf · 2026-10-02부터 (종료일 미정)
- 요건 (RULE-CIVPROC-218-4-3의 지지 경로로 성립한 판단 (제도적 사실 civil_provisional_beneficiary(decision, claim)) 그리고 (미결 판단 다른 사람이 이 사건의 원고 또는 피고로 소송을 수행함 (CIVPROC-218-LITIGANT · highProbability · 부담 proponent) 그리고 법률 판단 그 소송수행이 이 효력 대상자를 위한 소송에 해당하는가 (CIVPROC-218-BENEFICIARY · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 civil_effect_reaches_person(decision, claim, affected)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_provisional_beneficiary(decision, claim) · 도출 후보 RULE-CIVPROC-218-4-3 · 외부 전제 불허
- 원규칙 RULE-CIVPROC-218-3
- 준용을 정한 규칙 RULE-CIVPROC-218-4-3 · 원문 CIVPROC-ART-218-4 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 가집행의 선고 → 확정판결 요건을 현존하는 가집행 선고로 바꾸어 인적 범위만 확인함 (가집행으로 확정판결의 기판력이 생긴다고 보지 않음)
- 준용한 원규칙 RULE-CIVPROC-218-3 · 원문 CIVPROC-ART-218-3 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [openForPlane2] 다른 사람을 위하여 → 소송수행 사실과 그 소송이 해당 타인을 위한 것인지에 관한 법률 판단을 구분함 (일반적 이해관계만으로 타인의 소송에 구속되지 않도록 함)
- 대조 항목 ‘제1항 내지 제3항’ → `/derivedFrom` = `RULE-CIVPROC-218-3` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CIVPROC-218-4-3` · 검토 대기
