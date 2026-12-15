# 도로법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-ROAD · 모듈 statutes/road_act

## RULE-ROAD-61-3 · 제6장 도로의 점용 제61조 제3항 — 도로점용허가 대상 시설 종류에 관한 위임

> ③ 제1항에 따라 허가를 받아 도로를 점용할 수 있는 공작물ㆍ물건, 그 밖의 시설의 종류와 허가의 기준 등에 관하여 필요한 사항은 대통령령으로 정한다.

원문 ROAD-ART-61-3 · SHA-256 48b361a0513331b8ab50373d9c6f84be02f0a132262dea67dc6bb240e6075184

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-KR-75
- 위임 사항 roadFacilityKinds
- 적용 기준 asOf · 2025-08-01부터 (종료일 미정)
- 요건 (RULE-KR-75의 지지 경로로 성립한 판단 (지위 권능 · president → assembly · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree]) 그리고 안건은 이 조의 도로점용허가 대상 시설 종류에 관한 대통령령임 (decreeConcernsRoadFacilityKinds))
- 예외 없음
- 도출 지위 권능 · president → assembly · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree]
- 대조용 대립 지위 · 지위 면책 · assembly → president · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree]
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → assembly · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree] · 도출 후보 RULE-KR-75 · 외부 전제 불허
- 공통 원문 사유 시설 종류에 관한 위임과 그 행사, 일반 기간 경과에 따른 시행을 구별하여 같은 안건에 연결함
- 해석 선택 [modelingAssumption] 시설의 종류와 허가의 기준 → 시설 종류에 관한 위임만 이 권능에 연결함 (허가 기준이나 다른 조항의 위임은 별도 수권 검토가 필요함)
- 대조 항목 ‘시설의 종류’ → `/authorizes/0` = `roadFacilityKinds` · 검토 대기
- 대조 항목 ‘대통령령으로 정한다’ → `/pre/args/0/args/0` = `RULE-KR-75` · 검토 대기

## RULE-ROAD-61-3-ISSUE · 제6장 도로의 점용 제61조 제3항 — 위임받은 도로점용 대상 시설 종류에 관한 대통령령 공포

> ③ 제1항에 따라 허가를 받아 도로를 점용할 수 있는 공작물ㆍ물건, 그 밖의 시설의 종류와 허가의 기준 등에 관하여 필요한 사항은 대통령령으로 정한다.

원문 ROAD-ART-61-3 · SHA-256 48b361a0513331b8ab50373d9c6f84be02f0a132262dea67dc6bb240e6075184

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-ROAD-61-3, RULE-KR-71, RULE-KR-65-3, RULE-NA-134-2
- 적용 기준 asOf · 2025-08-01부터 (종료일 미정)
- 요건 (RULE-ROAD-61-3의 지지 경로로 성립한 판단 (지위 권능 · president → assembly · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree]) 그리고 (심사한 대통령령안과 같은 내용의 발령·공포 및 공포 절차 확인 (roadDecreePublished) 그리고 (decreePublicationDate 기준 0~0개월 전 구간에 decreePublicationDate 발생(평가일까지) 그리고 ((주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, issue_road_facility_decree.bySubstitute, issue_road_facility_decree.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [((주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [actingPresidencyStart + 1일 ≤ actingPresidencyEnd], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (부정(((대통령 궐위 (presidencyVacant) 또는 (미결 판단 대통령의 직무 수행을 방해한 것으로 주장된 사정이 발생함 (KR-SLOT-71-INABILITY-FACTS · highProbability · 부담 substitute) 그리고 법률 판단 그 사정으로 제71조의 사고로 인한 직무 수행 불능이 인정되는가 (KR-SLOT-71-INABILITY-ASSESSMENT · 근거와 이유 필요))) 그리고 (actingPresidencyStart이(가) decreePublicationDate 당일 또는 그 이전 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 decreePublicationDate + 1일 ≤ actingPresidencyEnd)]))) 그리고 주 분기 선택 조건 [관찰(issue_road_facility_decree.bySubstitute, issue_road_facility_decree.inActingScope, decreeAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [부정(대통령령 공포 행위자가 해당 대행 후보자임 (issue_road_facility_decree.bySubstitute))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 주 분기 선택 조건 [관찰(decreeByImpeachedOfficer, decreeAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(대통령령 공포 행위자가 이 탄핵소추 대상자와 동일함 (decreeByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (decreePublicationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]])], 그 밖에는 [주 분기 선택 조건 [관찰(decreeByImpeachedOfficer, decreeAlternativeAuthorized) 중 하나라도 기록에 있음]에 해당하면 [(대통령령 공포 행위자가 이 탄핵소추 대상자와 동일함 (decreeByImpeachedOfficer) 그리고 대통령에 대한 탄핵소추 (impeachingPresident))], 그 밖에는 [주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령에 대한 탄핵소추 (impeachingPresident)) 또는 (decreePublicationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)])))], 그 밖에는 [0(scalar) = 0(scalar)]]] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, issue_road_facility_decree.bySubstitute, issue_road_facility_decree.inActingScope) 중 하나라도 기록에 있음]에 해당하면 [부정(0(scalar) = 0(scalar))], 그 밖에는 [(부정(대통령령 공포 행위자가 이 탄핵소추 대상자와 동일함 (decreeByImpeachedOfficer)) 그리고 소추 대상자와 다른 행위자에게 당시 대통령령 공포 권한이 확인됨 (decreeAlternativeAuthorized))] 또는 (주 분기 선택 조건 [관찰(actingPresidencyStart, actingPresidencyEnd, presidencyVacant, KR-SLOT-71-INABILITY-FACTS, substituteIsPrimeMinister, primeMinisterAvailable, substituteIsCouncilMember, substituteNextInOrder, actingPresidencyContinues, issue_road_facility_decree.bySubstitute, issue_road_facility_decree.inActingScope) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion), 제도적 사실 acting_presidency_started(president, substitute, actingTerm)) 중 하나라도 값에 합의함]에 해당하면 [(대통령령 공포 행위자가 해당 대행 후보자임 (issue_road_facility_decree.bySubstitute) 그리고 (대통령령 공포 행위가 해당 대행 권한의 범위에 속함 (issue_road_facility_decree.inActingScope) 그리고 (주 분기 선택 조건 [관찰(decreeByImpeachedOfficer, impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(부정(대통령령 공포 행위자가 이 탄핵소추 대상자와 동일함 (decreeByImpeachedOfficer)) 또는 (부정(대통령에 대한 탄핵소추 (impeachingPresident)) 그리고 부정((((부정((decreePublicationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ decreePublicationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) decreePublicationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))]) 그리고 법률 판단 대행자 본래 직위의 권한행사 정지가 이 대행 권한에도 미치는가 (KR-SLOT-71-SUSPENSION · 근거와 이유 필요)))))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 (제도적 사실 acting_presidency_started(president, substitute, actingTerm) 그리고 주 분기 선택 조건 [관찰(actingPresidencyEnd) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ actingPresidencyEnd], 그 밖에는 [(개시된 대통령 권한대행이 기준일까지 계속됨 (actingPresidencyContinues) 또는 decreePublicationDate + 1일 ≤ actingPresidencyEnd)]))))], 그 밖에는 [부정(0(scalar) = 0(scalar))] 그리고 actingPresidencyStart이(가) decreePublicationDate 당일 또는 그 이전))) 그리고 부정(주 분기 선택 조건 [관찰(impeachmentVoteDate, impeachmentServiceDate, impeachmentDecisionDate, impeachingPresident, otherImpeachableOfficer, impeachmentStillPending, impeachmentGranted, impeachmentNotServed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion), 제도적 사실 official_authority_suspended(officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(대통령령 공포 행위자가 이 탄핵소추 대상자와 동일함 (decreeByImpeachedOfficer) 그리고 (대통령에 대한 탄핵소추 (impeachingPresident) 그리고 ((부정((decreePublicationDate + 1일 ≤ impeachmentVoteDate 또는 ((1988-02-25 ≤ impeachmentVoteDate 그리고 부정(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion))) 또는 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [decreePublicationDate + 1일 ≤ impeachmentServiceDate], 그 밖에는 [기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed)]))) 그리고 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 (제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) 또는 부정((impeachmentDecisionDate + 1일 ≤ decreePublicationDate 그리고 부정(해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))))) 또는 주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentDecisionDate 당일 또는 그 이전 그리고 (impeachmentDecisionDate이(가) decreePublicationDate 당일 또는 그 이전 그리고 해당 공직자에 대하여 탄핵 인용결정이 선고됨 (impeachmentGranted))))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))], 그 밖에는 [부정(0(scalar) = 0(scalar))])))))
- 예외 없음
- 행사 당시 권능과 요건 decreePublicationDate
- 도출 제도적 사실 road_decree_published(decree)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · president → assembly · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree] · 도출 후보 RULE-ROAD-61-3 · 외부 전제 불허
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
- 공통 원문 사유 시설 종류에 관한 위임과 그 행사, 일반 기간 경과에 따른 시행을 구별하여 같은 안건에 연결함
- 해석 선택 [modelingAssumption] 대통령령으로 정한다 → 같은 날 발령·공포된 한 안건에서 대통령직의 행사 자격을 공포일에 판단함 (국무회의 심의 등 별도 절차의 충족은 검토 기록으로 받음)
- 대조 항목 ‘대통령령으로 정한다’ → `/pre/args/0/args/0` = `RULE-ROAD-61-3` · 검토 대기
- 대조 항목 ‘대통령령’ → `/pre/args/1/args/0/args/0` = `roadDecreePublished` · 검토 대기

## RULE-ROAD-61-3-START · 제6장 도로의 점용 제61조 제3항 — 도로점용 대상 시설 종류에 관한 위임명령의 일반 시행 경로

> ③ 제1항에 따라 허가를 받아 도로를 점용할 수 있는 공작물ㆍ물건, 그 밖의 시설의 종류와 허가의 기준 등에 관하여 필요한 사항은 대통령령으로 정한다.

원문 ROAD-ART-61-3 · SHA-256 48b361a0513331b8ab50373d9c6f84be02f0a132262dea67dc6bb240e6075184

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 참조 RULE-ROAD-61-3-ISSUE, RULE-PROM-13
- 적용 기준 asOf · 2025-08-01부터 (종료일 미정)
- 요건 (RULE-ROAD-61-3-ISSUE의 지지 경로로 성립한 판단 (제도적 사실 road_decree_published(decree)) 그리고 RULE-PROM-13의 지지 경로로 성립한 판단 (제도적 사실 decree_default_wait_elapsed(decree)))
- 예외 없음
- 도출 제도적 사실 road_decree_in_force(decree)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 road_decree_published(decree) · 도출 후보 RULE-ROAD-61-3-ISSUE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 decree_default_wait_elapsed(decree) · 도출 후보 RULE-PROM-13 · 외부 전제 불허
- 공통 원문 사유 시설 종류에 관한 위임과 그 행사, 일반 기간 경과에 따른 시행을 구별하여 같은 안건에 연결함
- 해석 선택 [modelingAssumption] 대통령령으로 정한다 → 위임에 따른 공포와 법령 등 공포에 관한 법률 제13조의 일반 시행 기간을 함께 요구함 (특별 시행일이 정해진 대통령령의 효력은 이 경로에서 판단하지 않음)
- 대조 항목 ‘대통령령으로 정한다’ → `/pre/args/0/args/0` = `RULE-ROAD-61-3-ISSUE` · 검토 대기
- 대조 항목 ‘대통령령으로 정한다’ → `/pre/args/1/args/0` = `RULE-PROM-13` · 검토 대기

## RULE-ROAD-61-1 · 제6장 도로의 점용 제61조 제1항 — 민간의 신규 점용신청에 대한 도로관리청의 허가 권능

> ① 공작물ㆍ물건, 그 밖의 시설을 신설ㆍ개축ㆍ변경 또는 제거하거나 그 밖의 사유로 도로(도로구역을 포함한다. 이하 이 장에서 같다)를 점용하려는 자는 도로관리청의 허가를 받아야 한다. 허가받은 기간을 연장하거나 허가받은 사항을 변경(허가받은 사항 외에 도로 구조나 교통안전에 위험이 되는 물건을 새로 설치하는 행위를 포함한다)하려는 때에도 같다.

원문 ROAD-ART-61-1 · SHA-256 4835d0a9640cb49d73de50d72e9728c55de0bc0ec4a9cf4eea8b86387e39bd71

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-ROAD-61-3
- 적용 기준 asOf · 2025-08-01부터 (종료일 미정)
- 요건 (민간의 시설 신설을 위한 신규 도로점용허가 신청 (newPrivateRoadOccupation) 그리고 (신청 도로를 관할하는 도로관리청 (competentRoadAuthority) 그리고 (제도적 사실 road_listed_facility(facility, roadApplication) 그리고 (미결 판단 신청된 점용의 구체적 내용과 신청·처리 경과가 주장한 사실과 일치함 (ROAD-SLOT-61-CONDITIONS-FACTS · highProbability · 부담 applicant) 그리고 법률 판단 별도로 판단한 요건을 제외한 이 허가의 적용 기준과 절차 요건을 모두 충족하는가 (ROAD-SLOT-61-CONDITIONS-ASSESSMENT · 근거와 이유 필요)))))
- 예외 없음
- 도출 지위 권능 · roadAuthority → applicant · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication]
- 대조용 대립 지위 · 지위 면책 · applicant → roadAuthority · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication]
- 판단 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 road_listed_facility(facility, roadApplication) · 도출 후보 RULE-ROAD-DEC-55-1 · 외부 전제 불허
- 공통 원문 사유 신규 점용허가 권능의 요건과 신청인에 대한 실제 허가 처분을 나눔
- 해석 선택 [modelingAssumption] 도로관리청의 허가 → 시설 종류는 시행령 제55조제1호 경로에서 확인하고 나머지 허가 요건은 신청인 부담 슬롯으로 둠 (허가 대상 시설 해당만으로 허가 의무나 허가 처분을 인정하지 않음. 기간 연장·변경은 범위 밖임)
- 대조 항목 ‘도로관리청’ → `/pre/args/1/args/0/args/0` = `competentRoadAuthority` · 검토 대기
- 대조 항목 ‘허가를 받아야 한다’ → `/effect/action` = `permit_road_occupation` · 검토 대기

## RULE-ROAD-61-1-PERMIT · 제6장 도로의 점용 제61조 제1항 — 신규 도로점용허가 처분의 행사 근거

> ① 공작물ㆍ물건, 그 밖의 시설을 신설ㆍ개축ㆍ변경 또는 제거하거나 그 밖의 사유로 도로(도로구역을 포함한다. 이하 이 장에서 같다)를 점용하려는 자는 도로관리청의 허가를 받아야 한다. 허가받은 기간을 연장하거나 허가받은 사항을 변경(허가받은 사항 외에 도로 구조나 교통안전에 위험이 되는 물건을 새로 설치하는 행위를 포함한다)하려는 때에도 같다.

원문 ROAD-ART-61-1 · SHA-256 4835d0a9640cb49d73de50d72e9728c55de0bc0ec4a9cf4eea8b86387e39bd71

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-ROAD-61-1
- 적용 기준 asOf · 2025-08-01부터 (종료일 미정)
- 요건 (RULE-ROAD-61-1의 지지 경로로 성립한 판단 (지위 권능 · roadAuthority → applicant · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication]) 그리고 그 도로관리청이 이 신청인에게 해당 시설의 점용허가 처분을 함 (roadPermitIssued))
- 예외 없음
- 행사 당시 권능과 요건 roadPermitDate
- 도출 제도적 사실 road_occupation_permit_issued(roadAuthority, applicant, facility, roadApplication)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · roadAuthority → applicant · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication] · 도출 후보 RULE-ROAD-61-1 · 외부 전제 불허
- 공통 원문 사유 신규 점용허가 권능의 요건과 신청인에 대한 실제 허가 처분을 나눔
- 해석 선택 [modelingAssumption] 허가를 받아야 한다 → 처분일의 권능과 개별 처분을 확인함 (처분의 도달·무효·취소나 효력 존속은 이 판단만으로 확정하지 않음)
- 대조 항목 ‘도로관리청의 허가’ → `/pre/args/0/args/0` = `RULE-ROAD-61-1` · 검토 대기
- 대조 항목 ‘허가를 받아야 한다’ → `/pre/args/1/args/0` = `roadPermitIssued` · 검토 대기
