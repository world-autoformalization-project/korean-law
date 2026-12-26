# 대한민국헌법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-CONSTITUTION · 모듈 constitution/republic_of_korea
- 입력 조건 폐기 입력 justiceSelectionSatisfied · 대체 입력 justiceSeats, justiceElectedByAssembly, justiceNominatedByChief, justiceChosenByPresident

## RULE-KR-49-QUORUM · 제3장 국회 제49조 — 일반 의결의 재적의원 과반수 출석

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (헌법 또는 법률에 특별한 규정이 없는 표결 (assemblyOrdinaryVote · 부담 assembly) 그리고 명단 assemblyMembers의 ["yes","no","abstain"] 소속 인원 > 명단 assemblyMembers의 ["absent"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_ordinary_quorum(assembly, motion)
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 특별한 규정이 없는 한 → 특별규정 부재를 확인한 한 건의 표결을 입력 (특별규정 검토 누락을 일반 정족수의 적용 근거로 삼지 않음)
- 해석 선택 [modelingAssumption] 재적의원 과반수의 출석 → 출석자가 결석자보다 많은지 비교 (표결 당시 재적의원 명단에서 각 의원은 한 분류에만 속함)
- 대조 항목 ‘헌법 또는 법률에 특별한 규정이 없는 한’ → `/pre/args/0/args/0` = `assemblyOrdinaryVote` · 검토 대기
- 대조 항목 ‘재적의원 과반수’ → `/pre/args/1/args/0` = `gt` · 검토 대기
- 대조 항목 ‘출석’ → `/pre/args/1/args/1/args/1` = `["yes","no","abstain"]` · 검토 대기
- 대조 항목 ‘재적의원’ → `/pre/args/1/args/2/args/1` = `["absent"]` · 검토 대기

## RULE-KR-49-PASS · 제3장 국회 제49조 — 일반 의결의 출석의원 과반수 찬성

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-49-QUORUM
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 assembly_ordinary_quorum(assembly, motion) 그리고 명단 assemblyMembers의 ["yes"] 소속 인원 > 명단 assemblyMembers의 ["no","abstain"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_motion_passed(assembly, motion)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 assembly_ordinary_quorum(assembly, motion) · 도출 후보 RULE-KR-49-QUORUM · 외부 전제 불허
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 출석의원 과반수의 찬성 → 찬성 수가 반대와 기권의 합보다 커야 함 (기권한 출석의원도 출석의원 수에 포함함)
- 대조 항목 ‘재적의원 과반수의 출석’ → `/pre/args/0/args/0/args/0` = `assembly_ordinary_quorum` · 검토 대기
- 대조 항목 ‘출석의원 과반수’ → `/pre/args/1/args/0` = `gt` · 검토 대기
- 대조 항목 ‘찬성’ → `/pre/args/1/args/1/args/1` = `["yes"]` · 검토 대기
- 대조 항목 ‘출석의원’ → `/pre/args/1/args/2/args/1` = `["no","abstain"]` · 검토 대기

## RULE-KR-49-TIE · 제3장 국회 제49조 — 일반 의결의 가부동수 부결 의제

> 국회는 헌법 또는 법률에 특별한 규정이 없는 한 재적의원 과반수의 출석과 출석의원 과반수의 찬성으로 의결한다. 가부동수인 때에는 부결된 것으로 본다.

원문 KR-ART-49 · SHA-256 9bb71d086533dae5d462b21d977813d0f65adb5f67c872b45998769d7ea93d14

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-49-QUORUM
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 assembly_ordinary_quorum(assembly, motion) 그리고 명단 assemblyMembers의 ["yes"] 소속 인원 = 명단 assemblyMembers의 ["no"] 소속 인원)
- 예외 없음
- 명단 assemblyMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 assembly_motion_rejected_on_tie(assembly, motion)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 assembly_ordinary_quorum(assembly, motion) · 도출 후보 RULE-KR-49-QUORUM · 외부 전제 불허
- 간주 가부동수인 때에는 부결된 것으로 본다.
- 공통 원문 사유 한 조문의 출석정족수, 가결 요건, 동수 부결 의제를 별도 판단으로 추적
- 해석 선택 [modelingAssumption] 가부동수 → 출석정족수가 충족된 표결에서 찬성과 반대 수가 같은 경우로 한정 (기권은 가부 양쪽에서 제외하고 전원 기권도 수적 동수로 처리)
- 대조 항목 ‘가부동수’ → `/pre/args/1/args/0` = `eq` · 검토 대기
- 대조 항목 ‘가부동수’ → `/pre/args/1/args/2/args/1` = `["no"]` · 검토 대기
- 대조 항목 ‘부결된 것으로 본다’ → `/conclusions/0/args/0` = `assembly_motion_rejected_on_tie` · 검토 대기

## RULE-KR-53-1 · 제3장 국회 제53조 제1항 — 국회의 일반 의결을 거쳐 정부에 이송된 법률안의 공포 원칙

> ①국회에서 의결된 법률안은 정부에 이송되어 15일 이내에 대통령이 공포한다.

원문 KR-ART-53-1 · SHA-256 b78abca48f25762849c4eb7a9cea0c966bf36128d6c657c49c7bf477028d4690

- 헌법(위계 6) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-49-PASS
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 ((제49조 일반 의결 안건이 이 법률안임 (assemblyMotionIsBill) 그리고 주 분기 선택 조건 [관찰(courtPresidentConsentMotion) 중 하나라도 기록에 있음]에 해당하면 [부정(일반 표결의 안건이 해당 후보자의 임명동의안임 (courtPresidentConsentMotion))], 그 밖에는 [0(scalar) = 0(scalar)]) 그리고 (제도적 사실 assembly_motion_passed(assembly, motion) 그리고 (billGovernmentReceiptDate 기준 0~0개월 전 구간에 billGovernmentReceiptDate 발생(평가일까지) 그리고 (billVoteDate이(가) billGovernmentReceiptDate 당일 또는 그 이전 그리고 1988-02-25 ≤ billVoteDate))))
- 예외 없음
- 추적 의무 지위 의무 · president → assembly · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill] · 대상 bill · 관할 KR
- 발생 기준 billGovernmentReceiptDate + 0일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 16일
- 이행 경로 RULE-KR-53-1-PUBLISH · 제도적 사실 law_promulgated(bill)
- 이행 경로 RULE-KR-53-6-PUBLISH · 제도적 사실 law_promulgated(bill)
- 별도 소멸 경로 RULE-KR-53-2 · 제도적 사실 reconsideration_requested(bill)
- 별도 소멸 경로 RULE-KR-53-6-SPEAKER-PUBLISH · 제도적 사실 law_promulgated(bill)
- 위반 경로 RULE-KR-53-5 · 제도적 사실 initial_promulgation_deadline_missed(bill)
- 도출 제도적 사실 passed_bill_received(bill, government)
- 도출 지위 의무 · president → assembly · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]
- 도출 지위 권능 · president → assembly · 작위 promulgate_passed_bill [직위 presidency · 대상 변수 bill]
- 대조용 표준 지위 · 지위 청구권 · assembly → president · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]
- 대조용 대립 지위 · 지위 자유 · president → assembly · 부작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]
- 판단 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 assembly_motion_passed(assembly, motion) · 도출 후보 RULE-KR-49-PASS · 외부 전제 불허
- 공통 원문 사유 제1항의 정부 이송에 따른 공포 의무·권능과 공포일의 실제 행사를 구분함
- 해석 선택 [modelingAssumption] 국회에서 의결된 법률안 → 제49조 일반 의결을 거친 법률안 한 건의 의결일과 정부 이송일을 확인함 (이 헌법 시행 전 의결, 다른 의안의 가결이나 아직 이송되지 않은 법률안에 공포 기한을 적용하지 않음)
- 해석 선택 [modelingAssumption] 15일 이내 → 정부 수령일에 행사할 수 있고 수령일은 일수에서 제외하여 15일 뒤까지 허용함 (날짜 단위로 계산하며 이 조의 각 기간에서 주말·공휴일로 말일을 연장하지 않음)
- 해석 선택 [modelingAssumption] 대통령이 공포한다 → 유효한 환부 또는 의장 공포로 처음 의무가 해소되고 대통령의 늦은 공포는 기한 위반과 함께 기록함 (공포 의무의 발생과 지금도 이행해야 하는지, 기한 안에 이행했는지를 구분함)
- 대조 항목 ‘15일 이내’ → `/obligation/accrual/violationAfter` = `16` · 검토 대기
- 대조 항목 ‘정부에 이송되어’ → `/obligation/accrual/trigger/event` = `billGovernmentReceiptDate` · 검토 대기
- 대조 항목 ‘국회에서 의결된 법률안’ → `/pre/args/1/args/0/args/0/args/0` = `assembly_motion_passed` · 검토 대기
- 대조 항목 ‘정부에 이송되어’ → `/pre/args/1/args/1/args/0/args/0/window/event` = `billGovernmentReceiptDate` · 검토 대기
- 대조 항목 ‘15일 이내’ → `/conclusions/1/args/0/qualifiers/0/1` = `15` · 검토 대기

## RULE-KR-53-1-PUBLISH · 제3장 국회 제53조 제1항 — 최초 기한 내 대통령의 법률안 공포

> ①국회에서 의결된 법률안은 정부에 이송되어 15일 이내에 대통령이 공포한다.

원문 KR-ART-53-1 · SHA-256 b78abca48f25762849c4eb7a9cea0c966bf36128d6c657c49c7bf477028d4690

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-53-1, RULE-KR-65-2, RULE-KR-65-3, RULE-KR-71, RULE-NA-134-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-1의 지지 경로로 성립한 판단 (지위 권능 · president → assembly · 작위 promulgate_passed_bill [직위 presidency · 대상 변수 bill]) 그리고 ((billGovernmentReceiptDate이(가) billPromulgationDate 당일 또는 그 이전 그리고 (부정(billGovernmentReceiptDate + 16일 ≤ billPromulgationDate) 그리고 billPromulgationDate 기준 0~0개월 전 구간에 billPromulgationDate 발생(평가일까지))) 그리고 (주 분기 선택 조건 [관찰(billReturnDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ billReturnDate], 그 밖에는 [15일 기한 내 재의 요구 없음 (noBillReturnWithin15Days)] 그리고 (부정(이 법률의 공포 주체가 국회의장임 (billPromulgatedBySpeaker)) 그리고 (billPromulgationDate 기준 0~0개월 전 구간에 billPromulgationDate 발생(평가일까지) 그리고 ((주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [((주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (부정(((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (actingPresidencyStart이(가) billPromulgationDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billPromulgationDate + 1일 ≤ actingPresidencyEnd)]))) 그리고 주 분기 선택 조건 [관찰(promulgate_law.bySubstitute, promulgate_law.inActingScope, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [부정(법률 공포 행위자가 해당 대행 후보자임 (promulgate_law.bySubstitute))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]])], 그 밖에는 [주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]]] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음]에 해당하면 [부정(0(scalar) = 0(scalar))], 그 밖에는 [(부정(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer)) 그리고 소추 대상자와 다른 행위자에게 당시 법률 공포 권한이 확인됨 (billPublicationAlternativeAuthorized))] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion), 제도적 사실 acting_presidency_started(president, substitute, actingTerm)) 중 하나라도 값에 합의함]에 해당하면 [(법률 공포 행위자가 해당 대행 후보자임 (promulgate_law.bySubstitute) 그리고 (법률 공포 행위가 해당 대행 권한의 범위에 속함 (promulgate_law.inActingScope) 그리고 (주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer)) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 부정((((부정((billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billPromulgationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billPromulgationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))]) 그리고 법률 판단 대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가 (KR-SLOT-71-SUSPENSION · 근거와 이유 필요)))))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (제도적 사실 acting_presidency_started(president, substitute, actingTerm) 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billPromulgationDate + 1일 ≤ actingPresidencyEnd)]))))], 그 밖에는 [부정(0(scalar) = 0(scalar))] 그리고 actingPresidencyStart이(가) billPromulgationDate 당일 또는 그 이전))) 그리고 부정(주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 ((부정((billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billPromulgationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billPromulgationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))))))
- 예외 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 이 법률안의 공포가 없었음 (noBillPublicationAsOf)]
- 행사 당시 권능과 요건 billPromulgationDate
- 도출 제도적 사실 law_promulgated(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → assembly · 작위 promulgate_passed_bill [직위 presidency · 대상 변수 bill] · 도출 후보 RULE-KR-53-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/2/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 acting_presidency_started(president, substitute, actingTerm) · 도출 후보 RULE-KR-71 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 공통 원문 사유 제1항의 정부 이송에 따른 공포 의무·권능과 공포일의 실제 행사를 구분함
- 해석 선택 [modelingAssumption] 공포한다 → 공포일보다 늦은 환부는 이미 이루어진 공포에 영향을 주지 않으며 같은 날에는 환부가 먼저라고 봄 (하루 안의 선후는 직접 확인할 수 없어 재의 요구와 최초 공포에 같은 순서를 적용함)
- 대조 항목 ‘15일 이내에’ → `/pre/args/1/args/0/args/1/args/0/args/0/args/0/dayLE/days` = `16` · 검토 대기
- 대조 항목 ‘대통령이 공포한다’ → `/pre/args/0/args/1/args/0/action` = `promulgate_passed_bill` · 검토 대기
- 대조 항목 ‘공포한다’ → `/exerciseAt` = `billPromulgationDate` · 검토 대기

## RULE-KR-53-2-POWER · 제3장 국회 제53조 제2항 — 이의 있는 법률안 전부의 재의 요구 권능

> ②법률안에 이의가 있을 때에는 대통령은 제1항의 기간내에 이의서를 붙여 국회로 환부하고, 그 재의를 요구할 수 있다. 국회의 폐회 중에도 또한 같다.

원문 KR-ART-53-2 · SHA-256 1f52a9591c114d8e1d321f8f258fb07e2a284ff9aa1e76231a37b02686a82f06

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-53-1
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 passed_bill_received(bill, government) 그리고 (대통령이 해당 법률안에 이의가 있음 (billObjection) 그리고 부정(billGovernmentReceiptDate + 16일 ≤ 평가일)))
- 예외 없음
- 도출 지위 권능 · president → assembly · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill]
- 대조용 대립 지위 · 지위 면책 · assembly → president · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 passed_bill_received(bill, government) · 도출 후보 RULE-KR-53-1 · 외부 전제 불허
- 공통 원문 사유 재의 요구의 권능과 이미 행사한 요구의 기한·형식을 다른 시점에서 검사함
- 해석 선택 [modelingAssumption] 재의를 요구할 수 있다 → 정부 이송과 이의를 전제로 15일 말일까지의 권능을 확인함 (대통령직의 권능과 특정인의 실제 행사 가능성을 분리함)
- 대조 항목 ‘법률안에 이의가 있을 때’ → `/pre/args/1/args/0/args/0` = `billObjection` · 검토 대기
- 대조 항목 ‘재의를 요구할 수 있다’ → `/conclusions/0/args/0/action` = `request_reconsideration_of_bill` · 검토 대기
- 대조 항목 ‘기간내에’ → `/pre/args/1/args/1/args/0/args/0/dayLE/days` = `16` · 검토 대기

## RULE-KR-53-2 · 제3장 국회 제53조 제2항 — 이의서를 붙인 환부와 재의 요구

> ②법률안에 이의가 있을 때에는 대통령은 제1항의 기간내에 이의서를 붙여 국회로 환부하고, 그 재의를 요구할 수 있다. 국회의 폐회 중에도 또한 같다.

원문 KR-ART-53-2 · SHA-256 1f52a9591c114d8e1d321f8f258fb07e2a284ff9aa1e76231a37b02686a82f06

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-53-2-POWER, RULE-KR-53-3, RULE-KR-65-2, RULE-KR-65-3, RULE-KR-71, RULE-NA-134-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-2-POWER의 지지 경로로 성립한 판단 (지위 권능 · president → assembly · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill]) 그리고 (대통령이 해당 법률안에 이의가 있음 (billObjection) 그리고 ((billGovernmentReceiptDate이(가) billReturnDate 당일 또는 그 이전 그리고 (부정(billGovernmentReceiptDate + 16일 ≤ billReturnDate) 그리고 billReturnDate 기준 0~0개월 전 구간에 billReturnDate 발생(평가일까지))) 그리고 (이의서를 붙여 국회로 환부하고 재의를 요구함 (billReturnedWithWrittenObjection) 그리고 (부정(제도적 사실 partial_or_amended_return(bill)) 그리고 (주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate이(가) billPromulgationDate 당일 또는 그 이전], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (billReturnDate 기준 0~0개월 전 구간에 billReturnDate 발생(평가일까지) 그리고 ((주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, request_reconsideration_of_bill.bySubstitute, request_reconsideration_of_bill.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [((주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (부정(((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (actingPresidencyStart이(가) billReturnDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billReturnDate + 1일 ≤ actingPresidencyEnd)]))) 그리고 주 분기 선택 조건 [관찰(request_reconsideration_of_bill.bySubstitute, request_reconsideration_of_bill.inActingScope, billReturnAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [부정(재의 요구 행위자가 해당 대행 후보자임 (request_reconsideration_of_bill.bySubstitute))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 주 분기 선택 조건 [관찰(billReturnByImpeachedOfficer, billReturnAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(재의 요구 행위자가 이 탄핵소추 대상자와 동일함 (billReturnByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billReturnDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]])], 그 밖에는 [주 분기 선택 조건 [관찰(billReturnByImpeachedOfficer, billReturnAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(재의 요구 행위자가 이 탄핵소추 대상자와 동일함 (billReturnByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billReturnDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]]] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, request_reconsideration_of_bill.bySubstitute, request_reconsideration_of_bill.inActingScope) 중 하나라도 기록에 있음]에 해당하면 [부정(0(scalar) = 0(scalar))], 그 밖에는 [(부정(재의 요구 행위자가 이 탄핵소추 대상자와 동일함 (billReturnByImpeachedOfficer)) 그리고 소추 대상자와 다른 행위자에게 당시 재의 요구 권한이 확인됨 (billReturnAlternativeAuthorized))] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, request_reconsideration_of_bill.bySubstitute, request_reconsideration_of_bill.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion), 제도적 사실 acting_presidency_started(president, substitute, actingTerm)) 중 하나라도 값에 합의함]에 해당하면 [(재의 요구 행위자가 해당 대행 후보자임 (request_reconsideration_of_bill.bySubstitute) 그리고 (재의 요구 행위가 해당 대행 권한의 범위에 속함 (request_reconsideration_of_bill.inActingScope) 그리고 (주 분기 선택 조건 [관찰(billReturnByImpeachedOfficer, impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(재의 요구 행위자가 이 탄핵소추 대상자와 동일함 (billReturnByImpeachedOfficer)) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 부정((((부정((billReturnDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billReturnDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billReturnDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))]) 그리고 법률 판단 대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가 (KR-SLOT-71-SUSPENSION · 근거와 이유 필요)))))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (제도적 사실 acting_presidency_started(president, substitute, actingTerm) 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billReturnDate + 1일 ≤ actingPresidencyEnd)]))))], 그 밖에는 [부정(0(scalar) = 0(scalar))] 그리고 actingPresidencyStart이(가) billReturnDate 당일 또는 그 이전))) 그리고 부정(주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(재의 요구 행위자가 이 탄핵소추 대상자와 동일함 (billReturnByImpeachedOfficer) 그리고 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 ((부정((billReturnDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billReturnDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billReturnDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billReturnDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))))))))
- 예외 주 분기 선택 조건 [관찰(billReturnDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [15일 기한 내 재의 요구 없음 (noBillReturnWithin15Days)]
- 행사 당시 권능과 요건 billReturnDate
- 도출 제도적 사실 reconsideration_requested(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → assembly · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill] · 도출 후보 RULE-KR-53-2-POWER · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 partial_or_amended_return(bill) · 도출 후보 RULE-KR-53-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/2/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 acting_presidency_started(president, substitute, actingTerm) · 도출 후보 RULE-KR-71 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 공통 원문 사유 재의 요구의 권능과 이미 행사한 요구의 기한·형식을 다른 시점에서 검사함
- 해석 선택 [modelingAssumption] 기간내에 → 수령일부터 15일 기한 말일까지 원안 전부를 환부한 재의 요구의 행사 여부를 확인함 (폐회 중에도 같은 조건을 적용하고 환부일 당시의 기한 준수를 나중에도 조회함)
- 해석 선택 [modelingAssumption] 대통령은 → 공포 후의 환부를 배제하고 소추 사건 병합 시 환부 당시 행사자를 구별함 (소추 대상자의 권한행사 정지를 다른 행사자에게 확장하지 않음)
- 대조 항목 ‘재의를 요구할 수 있다’ → `/pre/args/0/args/1/args/0/action` = `request_reconsideration_of_bill` · 검토 대기
- 대조 항목 ‘이의서를 붙여’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `billReturnedWithWrittenObjection` · 검토 대기
- 대조 항목 ‘기간내에’ → `/pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0/dayLE/days` = `16` · 검토 대기
- 대조 항목 ‘대통령은’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/0/args/0` = `official_authority_suspended` · 검토 대기

## RULE-KR-53-3 · 제3장 국회 제53조 제3항 — 일부 또는 수정 재의 요구의 금지

> ③대통령은 법률안의 일부에 대하여 또는 법률안을 수정하여 재의를 요구할 수 없다.

원문 KR-ART-53-3 · SHA-256 c6202c1c267c49c23213fcfeba5bb03ab48bacb26cdef7eee10918a5538ce2c1

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-1
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 passed_bill_received(bill, government) 그리고 (법률안 일부만 재의 요구 (billReturnPartial) 또는 법률안을 수정하여 재의 요구 (billReturnAmended)))
- 예외 없음
- 도출 지위 무권능 · president → assembly · 작위 return_partial_or_amended_bill [직위 presidency · 대상 변수 bill]
- 도출 제도적 사실 partial_or_amended_return(bill)
- 대조용 표준 지위 · 지위 면책 · assembly → president · 작위 return_partial_or_amended_bill [직위 presidency · 대상 변수 bill]
- 대조용 대립 지위 · 지위 권능 · president → assembly · 작위 return_partial_or_amended_bill [직위 presidency · 대상 변수 bill]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 passed_bill_received(bill, government) · 도출 후보 RULE-KR-53-1 · 외부 전제 불허
- 대조 항목 ‘일부에 대하여’ → `/pre/args/1/args/0/args/0` = `billReturnPartial` · 검토 대기
- 대조 항목 ‘법률안을 수정하여’ → `/pre/args/1/args/1/args/0` = `billReturnAmended` · 검토 대기
- 대조 항목 ‘요구할 수 없다’ → `/conclusions/0/args/0/kind` = `disability` · 검토 대기

## RULE-KR-53-4-DUTY · 제3장 국회 제53조 제4항 — 재의 요구에 따른 국회의 재의 의무 발생

> ④재의의 요구가 있을 때에는 국회는 재의에 붙이고, 재적의원 과반수의 출석과 출석의원 3분의 2 이상의 찬성으로 전과 같은 의결을 하면 그 법률안은 법률로서 확정된다.

원문 KR-ART-53-4 · SHA-256 8a02486430a244ce59d7d2264a0662832a0579503bd7cb50da3da7818895d48c

- 헌법(위계 6) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-53-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 제도적 사실 reconsideration_requested(bill)
- 예외 없음
- 추적 의무 지위 의무 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill] · 대상 bill · 관할 KR
- 발생 기준 billReturnDate + 0일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 미지정
- 이행 경로 RULE-KR-53-4-RECONSIDER · 제도적 사실 bill_reconsidered(bill)
- 도출 지위 의무 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]
- 도출 지위 권능 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]
- 대조용 표준 지위 · 지위 청구권 · president → assembly · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]
- 대조용 대립 지위 · 지위 자유 · assembly → president · 부작위 reconsider_bill [직위 plenary · 대상 변수 bill]
- 판단 참조 /pre (긍정) · 제도적 사실 reconsideration_requested(bill) · 도출 후보 RULE-KR-53-2 · 외부 전제 불허
- 공통 원문 사유 제4항 재의 의무와 재표결 실시, 재의결에 의한 확정을 나누어 확인함
- 해석 선택 [modelingAssumption] 재의의 요구 → 적법한 환부일을 재의 의무 발생일로 둠 (뒤의 재표결과 그 결과를 발생 요건에 섞지 않음)
- 대조 항목 ‘재의의 요구’ → `/obligation/accrual/trigger/event` = `billReturnDate` · 검토 대기
- 대조 항목 ‘재의의 요구’ → `/pre/args/0/args/0` = `reconsideration_requested` · 검토 대기
- 대조 항목 ‘재의에 붙이고’ → `/conclusions/0/args/0/action` = `reconsider_bill` · 검토 대기

## RULE-KR-53-4-RECONSIDER · 제3장 국회 제53조 제4항 — 환부된 법률안의 국회 재표결

> ④재의의 요구가 있을 때에는 국회는 재의에 붙이고, 재적의원 과반수의 출석과 출석의원 3분의 2 이상의 찬성으로 전과 같은 의결을 하면 그 법률안은 법률로서 확정된다.

원문 KR-ART-53-4 · SHA-256 8a02486430a244ce59d7d2264a0662832a0579503bd7cb50da3da7818895d48c

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-4-DUTY
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-4-DUTY의 지지 경로로 성립한 판단 (지위 권능 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]) 그리고 (billReturnDate이(가) billRevoteDate 당일 또는 그 이전 그리고 전과 같은 법률안으로 재의결 (billRevoteSameText)))
- 예외 주 분기 선택 조건 [관찰(billRevoteDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 국회 재표결이 없었음 (noBillRevoteAsOf)]
- 행사 당시 권능과 요건 billRevoteDate
- 도출 제도적 사실 bill_reconsidered(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill] · 도출 후보 RULE-KR-53-4-DUTY · 외부 전제 불허
- 공통 원문 사유 제4항 재의 의무와 재표결 실시, 재의결에 의한 확정을 나누어 확인함
- 해석 선택 [modelingAssumption] 재의에 붙이고 → 같은 법률안의 재표결일을 재의 의무의 이행일로 봄 (재표결을 하여도 출석 또는 찬성 수가 부족하면 법률로 확정되지 않음)
- 대조 항목 ‘전과 같은 의결’ → `/pre/args/1/args/1/args/0` = `billRevoteSameText` · 검토 대기
- 대조 항목 ‘재의에 붙이고’ → `/exerciseAt` = `billRevoteDate` · 검토 대기

## RULE-KR-53-4 · 제3장 국회 제53조 제4항 — 재의에서 원안 재의결로 법률 확정

> ④재의의 요구가 있을 때에는 국회는 재의에 붙이고, 재적의원 과반수의 출석과 출석의원 3분의 2 이상의 찬성으로 전과 같은 의결을 하면 그 법률안은 법률로서 확정된다.

원문 KR-ART-53-4 · SHA-256 8a02486430a244ce59d7d2264a0662832a0579503bd7cb50da3da7818895d48c

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-2, RULE-KR-53-4-RECONSIDER
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 reconsideration_requested(bill) 그리고 (RULE-KR-53-4-RECONSIDER의 지지 경로로 성립한 판단 (제도적 사실 bill_reconsidered(bill)) 그리고 (명단 billRevoteMembers의 ["yes","no","abstain"] 소속 인원 > 명단 billRevoteMembers의 ["absent"] 소속 인원 그리고 명단 billRevoteMembers의 ["yes"] 소속 인원 ≥ 명단 billRevoteMembers의 ["no","abstain"] 소속 인원 × 2)))
- 예외 없음
- 명단 billRevoteMembers · 분류 ["yes","no","abstain","absent"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 law_confirmed_on_revote(bill)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 reconsideration_requested(bill) · 도출 후보 RULE-KR-53-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 bill_reconsidered(bill) · 도출 후보 RULE-KR-53-4-RECONSIDER · 외부 전제 불허
- 공통 원문 사유 제4항 재의 의무와 재표결 실시, 재의결에 의한 확정을 나누어 확인함
- 해석 선택 [modelingAssumption] 출석의원 3분의 2 이상의 찬성 → 재의 명단에서 찬성이 반대와 기권 합의 두 배 이상인지 확인함 (결석은 재적 분모에만 넣으며 최초 표결 명단을 재사용하지 않음)
- 대조 항목 ‘재의에 붙이고’ → `/pre/args/1/args/0/args/1/args/0` = `bill_reconsidered` · 검토 대기
- 대조 항목 ‘재적의원 과반수의 출석’ → `/pre/args/1/args/1/args/0/args/0` = `gt` · 검토 대기
- 대조 항목 ‘출석의원 3분의 2 이상’ → `/pre/args/1/args/1/args/1/args/2/args/1` = `2` · 검토 대기
- 대조 항목 ‘법률로서 확정된다’ → `/conclusions/0/args/0` = `law_confirmed_on_revote` · 검토 대기

## RULE-KR-53-5 · 제3장 국회 제53조 제5항 — 대통령의 공포와 재의 요구 없이 기간이 지난 법률안의 확정

> ⑤대통령이 제1항의 기간 내에 공포나 재의의 요구를 하지 아니한 때에도 그 법률안은 법률로서 확정된다.

원문 KR-ART-53-5 · SHA-256 2a68d302dc660ade39d9ade7bb5116c77f201eab1db750e79597a96e318c7770

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-1
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-1의 지지 경로로 성립한 판단 (지위 의무 · president → assembly · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]) 그리고 (billGovernmentReceiptDate + 16일 ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(billReturnDate) 중 하나라도 기록에 있음]에 해당하면 [billGovernmentReceiptDate + 16일 ≤ billReturnDate], 그 밖에는 [15일 기한 내 재의 요구 없음 (noBillReturnWithin15Days)] 그리고 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [billGovernmentReceiptDate + 16일 ≤ billPromulgationDate], 그 밖에는 [15일 기한 내 공포 없음 (noBillPublicationWithin15Days)])))
- 예외 없음
- 도출 제도적 사실 law_confirmed_by_inaction(bill)
- 도출 제도적 사실 initial_promulgation_deadline_missed(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 청구권 · assembly → president · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill] · 도출 후보 RULE-KR-53-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 공포나 재의의 요구를 하지 아니한 때 → 15일 기한의 말일 다음 날부터 두 부작위를 각각 확인함 (사건일이 있으면 그 날짜를 우선하고 누락만으로 부작위를 확정하지 않음)
- 해석 선택 [modelingAssumption] 기간내에 → 제1항의 기한 내 공포와 환부가 모두 없는 때 공포 기한 위반을 별도로 표시함 (기한 도과만을 가리키며 책임의 성립이나 사후 공포의 무효를 추론하지 않음)
- 대조 항목 ‘제1항의 기간 내에’ → `/conclusions/1/args/0` = `initial_promulgation_deadline_missed` · 검토 대기
- 대조 항목 ‘공포나’ → `/pre/args/1/args/1/args/1/args/2/args/0` = `noBillPublicationWithin15Days` · 검토 대기
- 대조 항목 ‘재의의 요구를 하지 아니한 때’ → `/pre/args/1/args/1/args/0/args/2/args/0` = `noBillReturnWithin15Days` · 검토 대기
- 대조 항목 ‘법률로서 확정된다’ → `/conclusions/0/args/0` = `law_confirmed_by_inaction` · 검토 대기
- 대조 항목 ‘공포나’ → `/pre/args/1/args/0/args/0/dayLE/days` = `16` · 검토 대기

## RULE-KR-53-6 · 제3장 국회 제53조 제6항 — 재의결 또는 부작위로 확정된 법률의 공포 의무 발생

> ⑥대통령은 제4항과 제5항의 규정에 의하여 확정된 법률을 지체없이 공포하여야 한다. 제5항에 의하여 법률이 확정된 후 또는 제4항에 의한 확정법률이 정부에 이송된 후 5일 이내에 대통령이 공포하지 아니할 때에는 국회의장이 이를 공포한다.

원문 KR-ART-53-6 · SHA-256 9b7c420bd0f78cfd271ee0e9c470a58e3211fb25f0018766906be7fe7c982659

- 헌법(위계 6) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-4, RULE-KR-53-5
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 law_confirmed_on_revote(bill) 또는 제도적 사실 law_confirmed_by_inaction(bill))
- 예외 없음
- 추적 의무 지위 의무 · president → assembly · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill] · 대상 bill · 관할 KR
- 발생 기준 billGovernmentReceiptDate + 16일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 미지정
- 15일 내 billReturnDate 기록 시 발생 기준 billRevoteDate + 0일
- 이행 경로 RULE-KR-53-6-PUBLISH · 제도적 사실 law_promulgated(bill)
- 별도 소멸 경로 RULE-KR-53-6-SPEAKER-PUBLISH · 제도적 사실 law_promulgated(bill)
- 도출 지위 의무 · president → assembly · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]
- 도출 제도적 사실 confirmed_law_requires_promulgation(bill)
- 도출 지위 권능 · president → assembly · 작위 promulgate_confirmed_law [직위 presidency · 대상 변수 bill]
- 대조용 표준 지위 · 지위 청구권 · assembly → president · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]
- 대조용 대립 지위 · 지위 자유 · president → assembly · 부작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 law_confirmed_on_revote(bill) · 도출 후보 RULE-KR-53-4 · 외부 전제 불허
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 law_confirmed_by_inaction(bill) · 도출 후보 RULE-KR-53-5 · 외부 전제 불허
- 공통 원문 사유 같은 제6항에서 대통령의 즉시 공포 의무와 별도 기한 경과 후 국회의장의 공포를 나누어 확인함
- 해석 선택 [modelingAssumption] 확정된 법률 → 기한 내 환부 기록이 있으면 재의결일, 그 밖에는 정부 수령 16일 뒤의 확정 여부를 검사함 (기한 도과 또는 재표결 일자만으로 확정되었다고 보지 않고 각 경로의 요건도 확인함)
- 대조 항목 ‘제5항’ → `/obligation/accrual/trigger/days` = `16` · 검토 대기
- 대조 항목 ‘제4항’ → `/obligation/accrual/alternative/trigger/event` = `billRevoteDate` · 검토 대기
- 대조 항목 ‘제4항’ → `/pre/args/0/args/0/args/0` = `law_confirmed_on_revote` · 검토 대기
- 대조 항목 ‘제5항’ → `/pre/args/1/args/0/args/0` = `law_confirmed_by_inaction` · 검토 대기
- 대조 항목 ‘지체없이 공포하여야 한다’ → `/conclusions/0/args/0/action` = `promulgate_without_delay` · 검토 대기

## RULE-KR-53-6-SPEAKER · 제3장 국회 제53조 제6항 — 5일의 공포 기한이 지난 뒤 국회의장의 공포

> ⑥대통령은 제4항과 제5항의 규정에 의하여 확정된 법률을 지체없이 공포하여야 한다. 제5항에 의하여 법률이 확정된 후 또는 제4항에 의한 확정법률이 정부에 이송된 후 5일 이내에 대통령이 공포하지 아니할 때에는 국회의장이 이를 공포한다.

원문 KR-ART-53-6 · SHA-256 9b7c420bd0f78cfd271ee0e9c470a58e3211fb25f0018766906be7fe7c982659

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 speaker
- 참조 RULE-KR-53-4, RULE-KR-53-5, RULE-KR-53-6
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-6의 지지 경로로 성립한 판단 (지위 의무 · president → assembly · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]) 그리고 ((((제도적 사실 law_confirmed_on_revote(bill) 그리고 (billRevoteDate이(가) confirmedBillReceiptDate 당일 또는 그 이전 그리고 confirmedBillReceiptDate 기준 0~0개월 전 구간에 confirmedBillReceiptDate 발생(평가일까지))) 그리고 (confirmedBillReceiptDate + 6일 ≤ 평가일 그리고 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [confirmedBillReceiptDate + 6일 ≤ billPromulgationDate], 그 밖에는 [0(scalar) = 0(scalar)])) 또는 (제도적 사실 law_confirmed_by_inaction(bill) 그리고 (billGovernmentReceiptDate + 22일 ≤ 평가일 그리고 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [billGovernmentReceiptDate + 22일 ≤ billPromulgationDate], 그 밖에는 [0(scalar) = 0(scalar)]))) 그리고 별도 5일 기한 내 대통령 공포가 없었음 (noPresidentialPublicationWithin5Days)))
- 예외 없음
- 추적 의무 지위 의무 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill] · 대상 bill · 관할 KR
- 발생 기준 billGovernmentReceiptDate + 22일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 미지정
- 15일 내 billReturnDate 기록 시 발생 기준 confirmedBillReceiptDate + 6일
- 이행 경로 RULE-KR-53-6-SPEAKER-PUBLISH · 제도적 사실 law_promulgated(bill)
- 별도 소멸 경로 RULE-KR-53-6-PUBLISH · 제도적 사실 law_promulgated(bill)
- 도출 지위 권능 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]
- 도출 지위 의무 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]
- 대조용 대립 지위 · 지위 면책 · assembly → speaker · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 청구권 · assembly → president · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill] · 도출 후보 RULE-KR-53-6 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/0/args/0/args/0 (긍정) · 제도적 사실 law_confirmed_on_revote(bill) · 도출 후보 RULE-KR-53-4 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/0 (긍정) · 제도적 사실 law_confirmed_by_inaction(bill) · 도출 후보 RULE-KR-53-5 · 외부 전제 불허
- 공통 원문 사유 같은 제6항에서 대통령의 즉시 공포 의무와 별도 기한 경과 후 국회의장의 공포를 나누어 확인함
- 해석 선택 [modelingAssumption] 5일 이내에 → 재이송일 또는 최초 수령 16일 뒤의 부작위 확정일을 제외하고 5일이 지나면 국회의장이 공포함 (기산 원인이 다르므로 재의결일을 정부 이송일로 간주하지 않음)
- 해석 선택 [modelingAssumption] 지체없이 → 별도 5일은 의장 권능의 발생 기준으로만 사용함 (대통령의 지체 여부를 이 기간으로 확정하거나 권능 이전을 추론하지 않음)
- 대조 항목 ‘5일 이내에’ → `/obligation/accrual/alternative/trigger/days` = `6` · 검토 대기
- 대조 항목 ‘5일 이내에’ → `/obligation/accrual/trigger/days` = `22` · 검토 대기
- 대조 항목 ‘5일 이내에’ → `/pre/args/1/args/1/args/0` = `noPresidentialPublicationWithin5Days` · 검토 대기
- 대조 항목 ‘국회의장이’ → `/conclusions/0/args/0/actor` = `speaker` · 검토 대기
- 대조 항목 ‘5일 이내에’ → `/pre/args/1/args/0/args/0/args/1/args/0/args/0/dayLE/days` = `6` · 검토 대기
- 대조 항목 ‘5일 이내에’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/dayLE/days` = `22` · 검토 대기

## RULE-KR-53-6-PUBLISH · 제3장 국회 제53조 제6항 — 확정된 법률의 대통령 공포

> ⑥대통령은 제4항과 제5항의 규정에 의하여 확정된 법률을 지체없이 공포하여야 한다. 제5항에 의하여 법률이 확정된 후 또는 제4항에 의한 확정법률이 정부에 이송된 후 5일 이내에 대통령이 공포하지 아니할 때에는 국회의장이 이를 공포한다.

원문 KR-ART-53-6 · SHA-256 9b7c420bd0f78cfd271ee0e9c470a58e3211fb25f0018766906be7fe7c982659

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-53-6, RULE-KR-53-4, RULE-KR-53-5, RULE-KR-65-2, RULE-KR-65-3, RULE-KR-71, RULE-NA-134-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-6의 지지 경로로 성립한 판단 (지위 권능 · president → assembly · 작위 promulgate_confirmed_law [직위 presidency · 대상 변수 bill]) 그리고 ((부정(이 법률의 공포 주체가 국회의장임 (billPromulgatedBySpeaker)) 그리고 (billPromulgationDate 기준 0~0개월 전 구간에 billPromulgationDate 발생(평가일까지) 그리고 ((주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [((주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (부정(((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (actingPresidencyStart이(가) billPromulgationDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billPromulgationDate + 1일 ≤ actingPresidencyEnd)]))) 그리고 주 분기 선택 조건 [관찰(promulgate_law.bySubstitute, promulgate_law.inActingScope, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [부정(법률 공포 행위자가 해당 대행 후보자임 (promulgate_law.bySubstitute))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]])], 그 밖에는 [주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, billPublicationAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]]] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음]에 해당하면 [부정(0(scalar) = 0(scalar))], 그 밖에는 [(부정(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer)) 그리고 소추 대상자와 다른 행위자에게 당시 법률 공포 권한이 확인됨 (billPublicationAlternativeAuthorized))] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, promulgate_law.bySubstitute, promulgate_law.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion), 제도적 사실 acting_presidency_started(president, substitute, actingTerm)) 중 하나라도 값에 합의함]에 해당하면 [(법률 공포 행위자가 해당 대행 후보자임 (promulgate_law.bySubstitute) 그리고 (법률 공포 행위가 해당 대행 권한의 범위에 속함 (promulgate_law.inActingScope) 그리고 (주 분기 선택 조건 [관찰(billPublicationByImpeachedOfficer, impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer)) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 부정((((부정((billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billPromulgationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billPromulgationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))]) 그리고 법률 판단 대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가 (KR-SLOT-71-SUSPENSION · 근거와 이유 필요)))))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (제도적 사실 acting_presidency_started(president, substitute, actingTerm) 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 billPromulgationDate + 1일 ≤ actingPresidencyEnd)]))))], 그 밖에는 [부정(0(scalar) = 0(scalar))] 그리고 actingPresidencyStart이(가) billPromulgationDate 당일 또는 그 이전))) 그리고 부정(주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(법률 공포 행위자가 이 탄핵소추 대상자와 동일함 (billPublicationByImpeachedOfficer) 그리고 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 ((부정((billPromulgationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [billPromulgationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ billPromulgationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) billPromulgationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))) 그리고 (((제도적 사실 law_confirmed_on_revote(bill) 그리고 (billRevoteDate이(가) confirmedBillReceiptDate 당일 또는 그 이전 그리고 confirmedBillReceiptDate 기준 0~0개월 전 구간에 confirmedBillReceiptDate 발생(평가일까지))) 그리고 confirmedBillReceiptDate이(가) billPromulgationDate 당일 또는 그 이전) 또는 (제도적 사실 law_confirmed_by_inaction(bill) 그리고 billGovernmentReceiptDate + 16일 ≤ billPromulgationDate))))
- 예외 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 이 법률안의 공포가 없었음 (noBillPublicationAsOf)]
- 행사 당시 권능과 요건 billPromulgationDate
- 도출 제도적 사실 law_promulgated(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → assembly · 작위 promulgate_confirmed_law [직위 presidency · 대상 변수 bill] · 도출 후보 RULE-KR-53-6 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/0/args/1/args/1/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/0/args/2/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 acting_presidency_started(president, substitute, actingTerm) · 도출 후보 RULE-KR-71 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/0 (긍정) · 제도적 사실 law_confirmed_on_revote(bill) · 도출 후보 RULE-KR-53-4 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 law_confirmed_by_inaction(bill) · 도출 후보 RULE-KR-53-5 · 외부 전제 불허
- 공통 원문 사유 같은 제6항에서 대통령의 즉시 공포 의무와 별도 기한 경과 후 국회의장의 공포를 나누어 확인함
- 해석 선택 [modelingAssumption] 확정된 법률 → 재의결의 경우 정부 재수령 후의 공포를 확인하고 의장의 권능 발생 뒤에도 대통령의 공포가 가능하다고 둠 (의장 권능의 발생만으로 대통령의 공포가 무효가 된다는 요건을 추가하지 않음)
- 대조 항목 ‘대통령은’ → `/pre/args/0/args/1/args/0/actor` = `president` · 검토 대기
- 대조 항목 ‘확정된 법률’ → `/pre/args/0/args/1/args/0/action` = `promulgate_confirmed_law` · 검토 대기
- 대조 항목 ‘공포하여야 한다’ → `/exerciseAt` = `billPromulgationDate` · 검토 대기

## RULE-KR-53-6-SPEAKER-PUBLISH · 제3장 국회 제53조 제6항 — 확정된 법률의 국회의장 공포

> ⑥대통령은 제4항과 제5항의 규정에 의하여 확정된 법률을 지체없이 공포하여야 한다. 제5항에 의하여 법률이 확정된 후 또는 제4항에 의한 확정법률이 정부에 이송된 후 5일 이내에 대통령이 공포하지 아니할 때에는 국회의장이 이를 공포한다.

원문 KR-ART-53-6 · SHA-256 9b7c420bd0f78cfd271ee0e9c470a58e3211fb25f0018766906be7fe7c982659

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 speaker
- 참조 RULE-KR-53-6-SPEAKER
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-53-6-SPEAKER의 지지 경로로 성립한 판단 (지위 권능 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]) 그리고 이 법률의 공포 주체가 국회의장임 (billPromulgatedBySpeaker))
- 예외 주 분기 선택 조건 [관찰(billPromulgationDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 이 법률안의 공포가 없었음 (noBillPublicationAsOf)]
- 행사 당시 권능과 요건 billPromulgationDate
- 도출 제도적 사실 law_promulgated(bill)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill] · 도출 후보 RULE-KR-53-6-SPEAKER · 외부 전제 불허
- 공통 원문 사유 같은 제6항에서 대통령의 즉시 공포 의무와 별도 기한 경과 후 국회의장의 공포를 나누어 확인함
- 대조 항목 ‘국회의장이’ → `/pre/args/0/args/1/args/0/actor` = `speaker` · 검토 대기
- 대조 항목 ‘이를 공포한다’ → `/pre/args/1/args/0` = `billPromulgatedBySpeaker` · 검토 대기
- 대조 항목 ‘공포한다’ → `/exerciseAt` = `billPromulgationDate` · 검토 대기

## RULE-KR-53-7 · 제3장 국회 제53조 제7항 — 특별규정이 없는 공포 법률의 효력 발생

> ⑦법률은 특별한 규정이 없는 한 공포한 날로부터 20일을 경과함으로써 효력을 발생한다.

원문 KR-ART-53-7 · SHA-256 f6b17dfc43adf583de7f9e77d4a587645eada5f12d04af251e22b0e9bea64f3f

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-53-1-PUBLISH, RULE-KR-53-6-PUBLISH, RULE-KR-53-6-SPEAKER-PUBLISH
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 law_promulgated(bill) 그리고 (효력 발생일의 특별규정이 없음 (noSpecialCommencement) 그리고 billPromulgationDate + 21일 ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 promulgated_law_in_force(bill)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 law_promulgated(bill) · 도출 후보 RULE-KR-53-1-PUBLISH, RULE-KR-53-6-PUBLISH, RULE-KR-53-6-SPEAKER-PUBLISH · 외부 전제 불허
- 해석 선택 [modelingAssumption] 공포한 날로부터 20일을 경과함으로써 → 공포 당일을 빼고 20일이 경과한 다음 날부터 효력이 발생함 (대통령직을 통한 공포는 소추 사건 병합 시 공포일의 행사 자격을 환부와 별도로 확인함)
- 대조 항목 ‘특별한 규정이 없는 한’ → `/pre/args/1/args/0/args/0` = `noSpecialCommencement` · 검토 대기
- 대조 항목 ‘20일을 경과’ → `/pre/args/1/args/1/args/0/dayLE/days` = `21` · 검토 대기
- 대조 항목 ‘효력을 발생한다’ → `/conclusions/0/args/0` = `promulgated_law_in_force` · 검토 대기
- 대조 항목 ‘공포한 날’ → `/pre/args/0/args/0/args/0` = `law_promulgated` · 검토 대기

## RULE-KR-65-1 · 제3장 국회 제65조 제1항 — 국회의 탄핵소추 의결 권능

> ①대통령ㆍ국무총리ㆍ국무위원ㆍ행정각부의 장ㆍ헌법재판소 재판관ㆍ법관ㆍ중앙선거관리위원회 위원ㆍ감사원장ㆍ감사위원 기타 법률이 정한 공무원이 그 직무집행에 있어서 헌법이나 법률을 위배한 때에는 국회는 탄핵의 소추를 의결할 수 있다.

원문 KR-ART-65-1 · SHA-256 822bef156df7597eb15de98a036bfb848a8fd2a058f181870f9b70a72ba2a874

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 ((대통령에 대한 탄핵소추 (impeachingPresident) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 제65조 제1항의 대통령 외 공무원에 해당함 (otherImpeachableOfficer))) 그리고 법률 판단 이 소추 대상자가 직무집행에서 헌법 또는 법률을 위배했는가 (KR-SLOT-65-1-VIOLATION · 근거와 이유 필요))
- 예외 없음
- 도출 지위 권능 · assembly → officer · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion]
- 대조용 대립 지위 · 지위 면책 · officer → assembly · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion]
- 해석 선택 [modelingAssumption] 그 직무집행에 있어서 헌법이나 법률을 위배한 때 → 직무집행에 관한 구체적 위배 여부는 적용 조항과 이유를 밝힌 법률 평가로 둠 (가결 사실이나 표결 수만으로 직무상 위배를 확정하지 않음)
- 대조 항목 ‘헌법이나 법률을 위배’ → `/pre/args/1/args/0` = `KR-SLOT-65-1-VIOLATION` · 검토 대기
- 대조 항목 ‘의결할 수 있다’ → `/conclusions/0/args/0/action` = `vote_impeachment` · 검토 대기

## RULE-KR-65-2 · 제3장 국회 제65조 제2항 — 탄핵소추안의 발의와 의결 정족수 충족

> ②제1항의 탄핵소추는 국회재적의원 3분의 1 이상의 발의가 있어야 하며, 그 의결은 국회재적의원 과반수의 찬성이 있어야 한다. 다만, 대통령에 대한 탄핵소추는 국회재적의원 과반수의 발의와 국회재적의원 3분의 2 이상의 찬성이 있어야 한다.

원문 KR-ART-65-2 · SHA-256 e0677caaf18c7a2029d710d92487374c9be1b74def7f6fa80ab5df22feaa89aa

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-65-1
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 ((1988-02-25 ≤ impeachmentVoteDate 그리고 impeachmentVoteDate 기준 0~0개월 전 구간에 impeachmentVoteDate 발생(평가일까지)) 그리고 (명단 impeachmentMembers의 ["signedYes","signedOther","unsignedYes","unsignedOther"] 소속 인원 > 0(scalar) 그리고 (((부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 제65조 제1항의 대통령 외 공무원에 해당함 (otherImpeachableOfficer)) 그리고 (명단 impeachmentMembers의 ["signedYes","signedOther"] 소속 인원 × 2 ≥ 명단 impeachmentMembers의 ["unsignedYes","unsignedOther"] 소속 인원 그리고 명단 impeachmentMembers의 ["signedYes","unsignedYes"] 소속 인원 > 명단 impeachmentMembers의 ["signedOther","unsignedOther"] 소속 인원)) 또는 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 (명단 impeachmentMembers의 ["signedYes","signedOther"] 소속 인원 > 명단 impeachmentMembers의 ["unsignedYes","unsignedOther"] 소속 인원 그리고 명단 impeachmentMembers의 ["signedYes","unsignedYes"] 소속 인원 ≥ 명단 impeachmentMembers의 ["signedOther","unsignedOther"] 소속 인원 × 2)))))
- 예외 없음
- 명단 impeachmentMembers · 분류 ["signedYes","signedOther","unsignedYes","unsignedOther"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)
- 공통 원문 사유 제2항의 형식상 소추 의결과 제1항의 실체적 근거까지 확인한 권능 행사를 구분
- 해석 선택 [modelingAssumption] 국회재적의원 → 발의와 의결의 재적 명단이 같은 한 건을 대상으로 발의자 여부와 찬성 여부를 교차 분류함 (발의와 찬성을 다른 사실로 세며 결석·기권도 재적 분모에 포함함)
- 해석 선택 [modelingAssumption] 탄핵소추 → 표결일과 정족수로 형식상 의결을 확인하고 실체적 위배 판단은 분리함 (위배 여부가 다투어져도 소추 의결과 후속 심판을 독립적으로 조회하기 위함)
- 대조 항목 ‘국회재적의원 3분의 1 이상’ → `/pre/args/1/args/1/args/0/args/1/args/0/args/1/args/1` = `2` · 검토 대기
- 대조 항목 ‘과반수의 찬성’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/0` = `gt` · 검토 대기
- 대조 항목 ‘대통령에 대한 탄핵소추’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `impeachingPresident` · 검토 대기
- 대조 항목 ‘과반수의 발의’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `gt` · 검토 대기
- 대조 항목 ‘3분의 2 이상의 찬성’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/2/args/1` = `2` · 검토 대기

## RULE-KR-65-2-EXERCISE · 제3장 국회 제65조 제2항 — 실체적 소추 근거와 특별정족수가 확인된 의결

> ②제1항의 탄핵소추는 국회재적의원 3분의 1 이상의 발의가 있어야 하며, 그 의결은 국회재적의원 과반수의 찬성이 있어야 한다. 다만, 대통령에 대한 탄핵소추는 국회재적의원 과반수의 발의와 국회재적의원 3분의 2 이상의 찬성이 있어야 한다.

원문 KR-ART-65-2 · SHA-256 e0677caaf18c7a2029d710d92487374c9be1b74def7f6fa80ab5df22feaa89aa

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-65-1, RULE-KR-65-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-65-1의 지지 경로로 성립한 판단 (지위 권능 · assembly → officer · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion]) 그리고 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))
- 예외 없음
- 도출 제도적 사실 impeachment_exercise_supported(assembly, officer, office, impeachmentMotion)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · assembly → officer · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion] · 도출 후보 RULE-KR-65-1 · 외부 전제 불허
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 공통 원문 사유 제2항의 형식상 소추 의결과 제1항의 실체적 근거까지 확인한 권능 행사를 구분
- 대조 항목 ‘제1항’ → `/pre/args/0/args/0` = `RULE-KR-65-1` · 검토 대기
- 대조 항목 ‘의결’ → `/pre/args/1/args/0/args/0` = `impeachment_resolution` · 검토 대기

## RULE-KR-65-3 · 제3장 국회 제65조 제3항 — 탄핵소추 의결 후 심판 전 권한행사의 정지

> ③탄핵소추의 의결을 받은 자는 탄핵심판이 있을 때까지 그 권한행사가 정지된다.

원문 KR-ART-65-3 · SHA-256 53a90e378359847c5263ad989d733dd7a7dd0e08d2a0772198e803c594b61c52

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-65-2, RULE-NA-134-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [(impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 부정(impeachmentDecisionDate 기준 0~0개월 전 구간에 impeachmentDecisionDate 발생(평가일까지)))], 그 밖에는 [기준일 현재 탄핵심판이 끝나지 않음 (impeachmentStillPending)]))
- 예외 없음
- 도출 지위 무권능 · officer → state · 작위 exercise_official_authority [직위 office · 대상 변수 impeachmentMotion]
- 도출 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)
- 대조용 표준 지위 · 지위 면책 · state → officer · 작위 exercise_official_authority [직위 office · 대상 변수 impeachmentMotion]
- 대조용 대립 지위 · 지위 권능 · officer → state · 작위 exercise_official_authority [직위 office · 대상 변수 impeachmentMotion]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 탄핵심판이 있을 때까지 → 소추 의결 후 국회법상 송달일부터 심판일 전날까지 정지로 표시하고 심판일 미입력 시 계속 중인지 확인함 (정지의 종기와 복귀를 구별하고 인용되지 않은 심판일의 다음 날부터 동일인의 행사를 인정함)
- 대조 항목 ‘탄핵소추의 의결’ → `/pre/args/0/args/0/args/0` = `impeachment_resolution` · 검토 대기
- 대조 항목 ‘탄핵심판이 있을 때까지’ → `/pre/args/1/args/1/args/0/0` = `impeachmentDecisionDate` · 검토 대기
- 대조 항목 ‘권한행사가 정지된다’ → `/conclusions/0/args/0/kind` = `disability` · 검토 대기
- 대조 항목 ‘권한행사가 정지된다’ → `/pre/args/1/args/0/args/1/args/0` = `impeachment_resolution_served` · 검토 대기

## RULE-KR-65-4 · 제3장 국회 제65조 제4항 — 탄핵결정에 따른 파면과 민사·형사책임 불면제

> ④탄핵결정은 공직으로부터 파면함에 그친다. 그러나, 이에 의하여 민사상이나 형사상의 책임이 면제되지는 아니한다.

원문 KR-ART-65-4 · SHA-256 f78d76a4407d3248ece1b22543f96f454848c0f8f081b6dc11aa10f74c2ed68e

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 constitutionalCourt
- 참조 RULE-KR-111-1-2, RULE-KR-113-1
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 ((RULE-KR-111-1-2의 지지 경로로 성립한 판단 (지위 권능 · constitutionalCourt → officer · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion]) 그리고 제도적 사실 impeachment_concurrence_threshold(officer, office, impeachmentMotion)) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate 기준 0~0개월 전 구간에 impeachmentDecisionDate 발생(평가일까지) 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))
- 예외 없음
- 도출 제도적 사실 removed_from_office(officer, office, impeachmentMotion)
- 도출 제도적 사실 no_civil_exemption_from_impeachment(officer, office, impeachmentMotion)
- 도출 제도적 사실 no_criminal_exemption_from_impeachment(officer, office, impeachmentMotion)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 지위 권능 · constitutionalCourt → officer · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion] · 도출 후보 RULE-KR-111-1-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 impeachment_concurrence_threshold(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-113-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 면제되지는 아니한다 → 탄핵결정 자체를 원인으로 한 책임 면제를 부정함 (민사·형사책임의 실제 성립은 각 요건에 따라 따로 심사함)
- 대조 항목 ‘탄핵결정’ → `/pre/args/1/args/1/args/1/args/0` = `impeachmentGranted` · 검토 대기
- 대조 항목 ‘파면’ → `/conclusions/0/args/0` = `removed_from_office` · 검토 대기
- 대조 항목 ‘민사상’ → `/conclusions/1/args/0` = `no_civil_exemption_from_impeachment` · 검토 대기
- 대조 항목 ‘형사상’ → `/conclusions/2/args/0` = `no_criminal_exemption_from_impeachment` · 검토 대기
- 대조 항목 ‘탄핵결정’ → `/pre/args/0/args/0/args/0` = `RULE-KR-111-1-2` · 검토 대기
- 대조 항목 ‘탄핵결정’ → `/pre/args/0/args/1/args/0/args/0` = `impeachment_concurrence_threshold` · 검토 대기

## RULE-KR-111-1-2 · 제6장 헌법재판소 제111조 제1항 — 소추된 사건의 헌법재판소 탄핵심판 관할

> ①헌법재판소는 다음 사항을 관장한다.
1. 법원의 제청에 의한 법률의 위헌여부 심판
2. 탄핵의 심판
3. 정당의 해산 심판
4. 국가기관 상호간, 국가기관과 지방자치단체간 및 지방자치단체 상호간의 권한쟁의에 관한 심판
5. 법률이 정하는 헌법소원에 관한 심판

원문 KR-ART-111-1 · SHA-256 8fd721513c84ef290c35e3d6d1b2c259901af878a870e03ead40622cb3e301e8

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 constitutionalCourt
- 참조 RULE-KR-65-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)
- 예외 없음
- 도출 지위 권능 · constitutionalCourt → officer · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion]
- 대조용 대립 지위 · 지위 면책 · officer → constitutionalCourt · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion]
- 판단 참조 /pre (긍정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 탄핵의 심판 → 제2호에 한하여 해당 소추 의결로 특정한 사건의 관할을 판단함 (소추 의결 사건의 사물관할만 표시하며 실제 접수·계속 여부나 종국결정 후 재심판 권한을 도출하지 않음)
- 대조 항목 ‘탄핵의 심판’ → `/pre/args/0/args/0` = `impeachment_resolution` · 검토 대기
- 대조 항목 ‘관장한다’ → `/conclusions/0/args/0/action` = `adjudicate_impeachment` · 검토 대기

## RULE-KR-111-2 · 제6장 헌법재판소 제111조 제2항 — 법관 자격과 대통령 임명을 갖춘 재판관 9인의 구성

> ②헌법재판소는 법관의 자격을 가진 9인의 재판관으로 구성하며, 재판관은 대통령이 임명한다.

원문 KR-ART-111-2 · SHA-256 c86a05fd9c27079051681c40cb3aea756706a85bc0bea8be6b86e1fd88738c79

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 constitutionalCourt
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (명단 전원이 법관 자격을 갖추고 대통령이 임명한 재판관 (justicesQualifiedAndAppointed) 그리고 명단 constitutionalJustices의 ["concur","other","notParticipating"] 소속 인원 = 9(scalar))
- 예외 없음
- 명단 constitutionalJustices · 분류 ["concur","other","notParticipating"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 full_constitutional_court(constitutionalCourt)
- 공통 원문 사유 재판관의 임명 권능, 개별 행사와 재판소 정원 충족의 판단 단위가 다름
- 해석 선택 [modelingAssumption] 9인의 재판관 → 제2항의 정원 충족과 명단의 자격·임명 사실만 확인함 (개별 선출·지명 절차와 결원 시 심판 가능 여부를 별도 문제로 둠)
- 대조 항목 ‘9인의 재판관’ → `/pre/args/1/args/2/args/0` = `9` · 검토 대기
- 대조 항목 ‘법관의 자격’ → `/pre/args/0/args/0` = `justicesQualifiedAndAppointed` · 검토 대기

## RULE-KR-111-4 · 제6장 헌법재판소 제111조 제4항 — 국회 동의를 받은 재판관의 헌법재판소장 임명 권능

> ④헌법재판소의 장은 국회의 동의를 얻어 재판관 중에서 대통령이 임명한다.

원문 KR-ART-111-4 · SHA-256 bbe6a345aa6d31b86c51f9e92125170e23546d7588fde924e6e3ed1e87514c40

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-49-PASS
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(assemblyMotionIsBill) 중 하나라도 기록에 있음]에 해당하면 [부정(제49조 일반 의결 안건이 이 법률안임 (assemblyMotionIsBill))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (일반 표결의 안건이 해당 후보자의 임명동의안임 (courtPresidentConsentMotion) 그리고 (소장 임명동의 대상자가 이미 헌법재판소 재판관임 (courtPresidentIsJustice) 그리고 (제도적 사실 assembly_motion_passed(assembly, motion) 그리고 (1988-02-25 ≤ courtPresidentConsentDate 그리고 courtPresidentConsentDate 기준 0~0개월 전 구간에 courtPresidentConsentDate 발생(평가일까지))))))
- 예외 없음
- 도출 지위 권능 · president → candidate · 작위 appoint_constitutional_court_president [직위 presidency · 대상 변수 motion]
- 대조용 대립 지위 · 지위 면책 · candidate → president · 작위 appoint_constitutional_court_president [직위 presidency · 대상 변수 motion]
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 assembly_motion_passed(assembly, motion) · 도출 후보 RULE-KR-49-PASS · 외부 전제 불허
- 해석 선택 [modelingAssumption] 국회의 동의 → 동의안에 일반 의결 요건이 적용되고 이 헌법 시행 이후 동의일이 도래한 경우를 연결함 (재판관 자격과 국회 동의가 있어도 대통령의 실제 임명은 별도로 확인해야 함)
- 대조 항목 ‘재판관 중에서’ → `/pre/args/1/args/1/args/0/args/0` = `courtPresidentIsJustice` · 검토 대기
- 대조 항목 ‘국회의 동의’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `assembly_motion_passed` · 검토 대기
- 대조 항목 ‘대통령이 임명한다’ → `/conclusions/0/args/0/action` = `appoint_constitutional_court_president` · 검토 대기

## RULE-KR-113-1 · 제6장 헌법재판소 제113조 제1항 — 탄핵결정에 필요한 재판관 6인 이상의 찬성

> ①헌법재판소에서 법률의 위헌결정, 탄핵의 결정, 정당해산의 결정 또는 헌법소원에 관한 인용결정을 할 때에는 재판관 6인 이상의 찬성이 있어야 한다.

원문 KR-ART-113-1 · SHA-256 b4cc054334dcc0979b0a778411b865718c2be230faf14289b5937db7d222da0d

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 constitutionalCourt
- 참조 RULE-KR-111-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (명단 전원이 법관 자격을 갖추고 대통령이 임명한 재판관 (justicesQualifiedAndAppointed) 그리고 (9(scalar) ≥ 명단 constitutionalJustices의 ["concur","other","notParticipating"] 소속 인원 그리고 명단 constitutionalJustices의 ["concur"] 소속 인원 ≥ 6(scalar)))
- 예외 없음
- 명단 constitutionalJustices · 분류 ["concur","other","notParticipating"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 impeachment_concurrence_threshold(officer, office, impeachmentMotion)
- 해석 선택 [modelingAssumption] 탄핵의 결정 → 입력 명단의 탄핵 인용 찬성 수만 확인하고 관할과 실제 결정은 파면 단계에서 확인함 (정원 초과 명단을 배제하고 결원 시에도 6인 기준은 유지하며 찬성 수만으로 결정의 선고를 추론하지 않음)
- 대조 항목 ‘재판관 6인 이상’ → `/pre/args/1/args/1/args/2/args/0` = `6` · 검토 대기
- 대조 항목 ‘찬성’ → `/pre/args/1/args/1/args/1/args/1` = `["concur"]` · 검토 대기
- 대조 항목 ‘탄핵의 결정’ → `/pre/args/0/args/0` = `justicesQualifiedAndAppointed` · 검토 대기

## RULE-KR-71 · 제4장 정부 제1절 대통령 제71조 — 대통령 권한대행의 개시와 순서

> 제71조 대통령이 궐위되거나 사고로 인하여 직무를 수행할 수 없을 때에는 국무총리, 법률이 정한 국무위원의 순서로 그 권한을 대행한다.

원문 KR-ART-71 · SHA-256 431214927ee90595c0e383854f73250de6134c405b70a7c34268b24ce6c7dcc4

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 substitute
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 ((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (((대행 후보자가 국무총리임 (substituteIsPrimeMinister) 그리고 국무총리가 대행할 수 있음 (primeMinisterAvailable)) 또는 (부정(대행 후보자가 국무총리임 (substituteIsPrimeMinister)) 그리고 (부정(국무총리가 대행할 수 있음 (primeMinisterAvailable)) 그리고 (대행 후보자가 국무위원임 (substituteIsCouncilMember) 그리고 법률상 국무위원 순서에서 후보자보다 앞서 대행할 수 있는 사람이 없음 (substituteNextInOrder))))) 그리고 (1988-02-25 ≤ actingPresidencyStart 그리고 (actingPresidencyStart ≤ 평가일 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)]))))
- 예외 없음
- 지위 개시 당시 요건 actingPresidencyStart
- 도출 제도적 사실 acting_presidency_started(president, substitute, actingTerm)
- 해석 선택 [modelingAssumption] 사고로 인하여 직무를 수행할 수 없을 때 → 개시일의 사고로 인한 직무수행 불능은 대행 후보자 부담의 고도 개연성 슬롯으로 둠 (소추 사실만으로 직무수행 불능이나 특정인의 대행 자격을 정하지 않음)
- 해석 선택 [modelingAssumption] 국무총리, 법률이 정한 국무위원의 순서 → 국무총리의 대행 가능성을 먼저 확인하고 후순위 국무위원의 법정 순위 충족은 개시일의 별도 입력으로 둠 (별도 법률의 직명별 순서를 가정하지 않음)
- 해석 선택 [modelingAssumption] 그 권한을 대행한다 → 개시일 당시의 원인과 순위를 확인하며 행사일은 개시일 이상이고 종료일 미만으로 제한함 (대행으로 직위가 이전되거나 모든 행위가 자동으로 허용되는 것으로 처리하지 않음)
- 해석 선택 [modelingAssumption] 그 권한을 대행한다 → 대행자 자신에 대한 비대통령 소추의 정지가 이 대행 권한에도 미치는지는 각 소추의 범위에 관한 독립된 법률 평가로 둠 (소추 대상자의 동일성만으로 별도 직위의 권한 정지 범위를 확정하지 않음)
- 대조 항목 ‘대통령이 궐위’ → `/pre/args/0/args/0/args/0` = `presidencyVacant` · 검토 대기
- 대조 항목 ‘사고로 인하여 직무를 수행할 수 없을 때’ → `/pre/args/0/args/1/args/0/args/0` = `KR-SLOT-71-INABILITY-FACTS` · 검토 대기
- 대조 항목 ‘사고로 인하여 직무를 수행할 수 없을 때’ → `/pre/args/0/args/1/args/1/args/0` = `KR-SLOT-71-INABILITY-ASSESSMENT` · 검토 대기
- 대조 항목 ‘국무총리’ → `/pre/args/1/args/0/args/0/args/1/args/0` = `primeMinisterAvailable` · 검토 대기
- 대조 항목 ‘법률이 정한 국무위원의 순서’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/1/args/0` = `substituteNextInOrder` · 검토 대기
- 대조 항목 ‘그 권한을 대행한다’ → `/conclusions/0/args/0` = `acting_presidency_started` · 검토 대기

## RULE-KR-75 · 제4장 정부 제75조 — 구체적으로 위임받은 사항에 대한 대통령령 발령 권능

> 대통령은 법률에서 구체적으로 범위를 정하여 위임받은 사항과 법률을 집행하기 위하여 필요한 사항에 관하여 대통령령을 발할 수 있다.

원문 KR-ART-75 · SHA-256 66b27c97f3c97538b08e7a3b6b2191598ef4681b154d7168a83b86153c360873

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 법률 판단 법률의 위임 범위가 구체적이고 이 대통령령안이 그 범위에 속하는가 (KR-SLOT-75-SPECIFIC · 근거와 이유 필요)
- 예외 없음
- 도출 지위 권능 · president → assembly · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree]
- 대조용 대립 지위 · 지위 면책 · assembly → president · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree]
- 해석 선택 [modelingAssumption] 구체적으로 범위를 정하여 위임받은 사항 → 위임 범위의 구체성과 해당 안건의 범위 내 해당성을 모두 확인한 법률 평가를 요구함 (위임명령 경로만 다루며 집행명령은 별도로 판단해야 함. 개별 법률의 수권 규칙은 해당 법률에서 확인함)
- 대조 항목 ‘구체적으로 범위를 정하여 위임받은 사항’ → `/pre/args/0` = `KR-SLOT-75-SPECIFIC` · 검토 대기
- 대조 항목 ‘대통령령을 발할 수 있다’ → `/effect/action` = `issue_delegated_decree` · 검토 대기

## RULE-KR-111-3 · 제6장 헌법재판소 제111조 제3항 — 헌법재판소 재판관 후보자의 자리별 선출·지명 요건

> ③제2항의 재판관중 3인은 국회에서 선출하는 자를, 3인은 대법원장이 지명하는 자를 임명한다.

원문 KR-ART-111-3 · SHA-256 3f40243fd2136ecc7e957b9867722e957895d91f49ddfd0837d8c872e7873728

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 candidate
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (3(scalar) ≥ 명단 justiceSeats의 ["assembly","assemblyCandidate"] 소속 인원 그리고 (3(scalar) ≥ 명단 justiceSeats의 ["chiefJustice","chiefJusticeCandidate"] 소속 인원 그리고 (3(scalar) ≥ 명단 justiceSeats의 ["residual","residualCandidate"] 소속 인원 그리고 (명단 justiceSeats의 ["assemblyCandidate","chiefJusticeCandidate","residualCandidate"] 소속 인원 = 1(scalar) 그리고 ((명단 justiceSeats의 ["assemblyCandidate"] 소속 인원 = 1(scalar) 그리고 해당 후보자가 국회에서 적법하게 선출됨 (justiceElectedByAssembly)) 또는 ((명단 justiceSeats의 ["chiefJusticeCandidate"] 소속 인원 = 1(scalar) 그리고 해당 후보자가 대법원장에 의해 적법하게 지명됨 (justiceNominatedByChief)) 또는 (명단 justiceSeats의 ["residualCandidate"] 소속 인원 = 1(scalar) 그리고 나머지 자리에 대통령이 해당 후보자를 선정함 (justiceChosenByPresident))))))))
- 예외 없음
- 명단 justiceSeats · 분류 ["assembly","chiefJustice","residual","assemblyCandidate","chiefJusticeCandidate","residualCandidate"] · 단일 구성원 분류 [] · 지분 가중치 []
- 도출 제도적 사실 justice_selection_supported(candidate, justiceSeat)
- 공통 원문 사유 제3항의 자리별 선정 요건과 선출·지명된 후보자에 대한 임명 의무를 별도로 확인함
- 해석 선택 [modelingAssumption] 제2항의 재판관중 3인 → 임명 예정자 한 명을 포함해 국회 선출·대법원장 지명·나머지 자리를 각각 3인 이내로 제한함 (9인 중 선출·지명 각 3인을 제외한 몫을 대통령 선정으로 보고 결원 중의 임명도 허용함)
- 해석 선택 [modelingAssumption] 국회에서 선출하는 자 → 자리의 구분과 후보자 본인의 적법한 선출·지명 사실을 따로 확인함 (선출·지명 절차 자체는 외부에서 확인하고 다른 표결이나 임명 사실로 대신하지 않음)
- 대조 항목 ‘3인은 국회에서’ → `/pre/args/0/args/1/args/0` = `3` · 검토 대기
- 대조 항목 ‘3인은 대법원장이’ → `/pre/args/1/args/0/args/1/args/0` = `3` · 검토 대기
- 대조 항목 ‘국회에서 선출하는 자’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `justiceElectedByAssembly` · 검토 대기
- 대조 항목 ‘대법원장이 지명하는 자’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `justiceNominatedByChief` · 검토 대기

## RULE-KR-111-2-APPOINT · 제6장 헌법재판소 제111조 제2항 — 헌법재판소 재판관에 대한 대통령의 임명 권능

> ②헌법재판소는 법관의 자격을 가진 9인의 재판관으로 구성하며, 재판관은 대통령이 임명한다.

원문 KR-ART-111-2 · SHA-256 c86a05fd9c27079051681c40cb3aea756706a85bc0bea8be6b86e1fd88738c79

- 헌법(위계 6) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-111-3
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (후보자에게 법관 자격이 있음 (justiceCandidateQualified) 그리고 (해당 재판관 자리에 임명이 가능함 (justiceSeatAvailable) 그리고 제도적 사실 justice_selection_supported(candidate, justiceSeat)))
- 예외 없음
- 도출 지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]
- 대조용 대립 지위 · 지위 면책 · candidate → president · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 justice_selection_supported(candidate, justiceSeat) · 도출 후보 RULE-KR-111-3 · 외부 전제 불허
- 공통 원문 사유 재판관의 임명 권능, 개별 행사와 재판소 정원 충족의 판단 단위가 다름
- 해석 선택 [modelingAssumption] 재판관은 대통령이 임명한다 → 임명 가능한 자리와 해당 후보자의 자격·선정 절차를 별도로 확인함 (대통령직의 권능으로 한정하며 특정인의 권한행사 가능성은 별도로 확인함)
- 대조 항목 ‘법관의 자격’ → `/pre/args/0/args/0` = `justiceCandidateQualified` · 검토 대기
- 대조 항목 ‘대통령이 임명한다’ → `/conclusions/0/args/0/action` = `appoint_constitutional_justice` · 검토 대기

## RULE-KR-111-3-DUTY · 제6장 헌법재판소 제111조 제3항 — 국회 선출·대법원장 지명 재판관 후보자에 대한 임명 의무

> ③제2항의 재판관중 3인은 국회에서 선출하는 자를, 3인은 대법원장이 지명하는 자를 임명한다.

원문 KR-ART-111-3 · SHA-256 3f40243fd2136ecc7e957b9867722e957895d91f49ddfd0837d8c872e7873728

- 헌법(위계 6) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 candidate
- 참조 RULE-KR-111-2-APPOINT, RULE-KR-111-3
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-111-2-APPOINT의 지지 경로로 성립한 판단 (지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]) 그리고 (명단 justiceSeats의 ["assemblyCandidate"] 소속 인원 = 1(scalar) 또는 명단 justiceSeats의 ["chiefJusticeCandidate"] 소속 인원 = 1(scalar)))
- 예외 없음
- 명단 justiceSeats · 분류 ["assembly","chiefJustice","residual","assemblyCandidate","chiefJusticeCandidate","residualCandidate"] · 단일 구성원 분류 [] · 지분 가중치 []
- 추적 의무 지위 의무 · president → constitutionalCourt · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] · 대상 justiceSeat · 관할 KR
- 이행 경로 RULE-KR-111-2-EXERCISE · 제도적 사실 justice_appointment_supported(candidate, justiceSeat, justiceAppointment)
- 도출 지위 의무 · president → constitutionalCourt · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]
- 대조용 표준 지위 · 지위 청구권 · constitutionalCourt → president · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]
- 대조용 대립 지위 · 지위 자유 · president → constitutionalCourt · 부작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] · 도출 후보 RULE-KR-111-2-APPOINT · 외부 전제 불허
- 공통 원문 사유 제3항의 자리별 선정 요건과 선출·지명된 후보자에 대한 임명 의무를 별도로 확인함
- 해석 선택 [openForPlane2] 임명한다 → 두 지정 몫의 적법한 후보자에 대한 대통령직의 구성상 임명 의무로 읽음 (구성의 수혜 기관을 의무 상대방으로 두는 모형이므로 상관적 청구 지위도 그 기관에 귀속됨. 독립된 소송상 청구권, 후보자 개인의 청구권, 이행 기한이나 대행자 개인의 의무를 확정하지 않음)
- 대조 항목 ‘제2항의 재판관’ → `/pre/args/0/args/0` = `RULE-KR-111-2-APPOINT` · 검토 대기
- 대조 항목 ‘임명한다’ → `/conclusions/0/args/0/kind` = `duty` · 검토 대기

## RULE-KR-111-2-EXERCISE · 제6장 헌법재판소 제111조 제2항 — 재판관 임명일의 권능 행사 확인

> ②헌법재판소는 법관의 자격을 가진 9인의 재판관으로 구성하며, 재판관은 대통령이 임명한다.

원문 KR-ART-111-2 · SHA-256 c86a05fd9c27079051681c40cb3aea756706a85bc0bea8be6b86e1fd88738c79

- 헌법(위계 6) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-111-2-APPOINT, RULE-KR-71, RULE-KR-65-2, RULE-KR-65-3, RULE-NA-134-2
- 적용 기준 asOf · 1988-02-25부터 (종료일 미정)
- 요건 (RULE-KR-111-2-APPOINT의 지지 경로로 성립한 판단 (지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment]) 그리고 (해당 후보자에 대한 재판관 임명 행위가 기록됨 (justiceAppointmentRecorded) 그리고 (justiceAppointmentDate 기준 0~0개월 전 구간에 justiceAppointmentDate 발생(평가일까지) 그리고 ((주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, appoint_constitutional_justice.bySubstitute, appoint_constitutional_justice.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [((주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (부정(((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (actingPresidencyStart이(가) justiceAppointmentDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 justiceAppointmentDate + 1일 ≤ actingPresidencyEnd)]))) 그리고 주 분기 선택 조건 [관찰(appoint_constitutional_justice.bySubstitute, appoint_constitutional_justice.inActingScope, justiceAppointmentAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [부정(재판관 임명 행위자가 해당 대행 후보자임 (appoint_constitutional_justice.bySubstitute))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 주 분기 선택 조건 [관찰(justiceAppointmentByImpeachedOfficer, justiceAppointmentAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(재판관 임명 행위자가 이 탄핵소추 대상자와 동일함 (justiceAppointmentByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (justiceAppointmentDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]])], 그 밖에는 [주 분기 선택 조건 [관찰(justiceAppointmentByImpeachedOfficer, justiceAppointmentAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(재판관 임명 행위자가 이 탄핵소추 대상자와 동일함 (justiceAppointmentByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (justiceAppointmentDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]]] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, appoint_constitutional_justice.bySubstitute, appoint_constitutional_justice.inActingScope) 중 하나라도 기록에 있음]에 해당하면 [부정(0(scalar) = 0(scalar))], 그 밖에는 [(부정(재판관 임명 행위자가 이 탄핵소추 대상자와 동일함 (justiceAppointmentByImpeachedOfficer)) 그리고 소추 대상자와 다른 행위자에게 당시 재판관 임명 권한이 확인됨 (justiceAppointmentAlternativeAuthorized))] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, appoint_constitutional_justice.bySubstitute, appoint_constitutional_justice.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion), 제도적 사실 acting_presidency_started(president, substitute, actingTerm)) 중 하나라도 값에 합의함]에 해당하면 [(재판관 임명 행위자가 해당 대행 후보자임 (appoint_constitutional_justice.bySubstitute) 그리고 (재판관 임명 행위가 해당 대행 권한의 범위에 속함 (appoint_constitutional_justice.inActingScope) 그리고 (주 분기 선택 조건 [관찰(justiceAppointmentByImpeachedOfficer, impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(재판관 임명 행위자가 이 탄핵소추 대상자와 동일함 (justiceAppointmentByImpeachedOfficer)) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 부정((((부정((justiceAppointmentDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ justiceAppointmentDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) justiceAppointmentDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))]) 그리고 법률 판단 대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가 (KR-SLOT-71-SUSPENSION · 근거와 이유 필요)))))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (제도적 사실 acting_presidency_started(president, substitute, actingTerm) 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 justiceAppointmentDate + 1일 ≤ actingPresidencyEnd)]))))], 그 밖에는 [부정(0(scalar) = 0(scalar))] 그리고 actingPresidencyStart이(가) justiceAppointmentDate 당일 또는 그 이전))) 그리고 부정(주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(재판관 임명 행위자가 이 탄핵소추 대상자와 동일함 (justiceAppointmentByImpeachedOfficer) 그리고 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 ((부정((justiceAppointmentDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [justiceAppointmentDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ justiceAppointmentDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) justiceAppointmentDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))))
- 예외 없음
- 행사 당시 권능과 요건 justiceAppointmentDate
- 도출 제도적 사실 justice_appointment_supported(candidate, justiceSeat, justiceAppointment)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] · 도출 후보 RULE-KR-111-2-APPOINT · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/2/args/2/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 acting_presidency_started(president, substitute, actingTerm) · 도출 후보 RULE-KR-71 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-3 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 공통 원문 사유 재판관의 임명 권능, 개별 행사와 재판소 정원 충족의 판단 단위가 다름
- 해석 선택 [modelingAssumption] 대통령이 임명한다 → 임명일의 개별 권한행사 자격과 임명 기록을 함께 확인함 (직위의 권능이나 의무만으로 임명 행위를 인정하지 않음)
- 대조 항목 ‘대통령이 임명한다’ → `/pre/args/0/args/0` = `RULE-KR-111-2-APPOINT` · 검토 대기
- 대조 항목 ‘임명한다’ → `/pre/args/1/args/0/args/0` = `justiceAppointmentRecorded` · 검토 대기
