# 국회법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-NATIONAL-ASSEMBLY-ACT · 모듈 statutes/national_assembly_act

## RULE-NA-134-1 · 제11장 탄핵소추 제134조 제1항 — 탄핵소추 의결에 따른 국회의장의 소추의결서 정본·등본 송달 의무 발생

> ① 탄핵소추가 의결되었을 때에는 의장은 지체 없이 소추의결서 정본(正本)을 법제사법위원장인 소추위원에게 송달하고, 그 등본(謄本)을 헌법재판소, 소추된 사람과 그 소속 기관의 장에게 송달한다.

원문 NA-ART-134-1 · SHA-256 b1b42d209d032e3be3b93212c61de6a15056a70884979b8e3711e5d04c87d422

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-65-2
- 적용 기준 impeachmentVoteDate · 2018-04-17부터 (종료일 미정)
- 요건 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion)
- 예외 없음
- 도출 지위 의무 · speaker → legislationAndJudiciaryChairAsProsecutor · 작위 serve_impeachment_resolution (document=정본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 도출 지위 의무 · speaker → constitutionalCourt · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 도출 지위 의무 · speaker → officer · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 도출 지위 의무 · speaker → agencyHead · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 대조용 표준 지위 · 지위 청구권 · legislationAndJudiciaryChairAsProsecutor → speaker · 작위 serve_impeachment_resolution (document=정본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 대조용 대립 지위 · 지위 자유 · speaker → legislationAndJudiciaryChairAsProsecutor · 부작위 serve_impeachment_resolution (document=정본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)
- 판단 참조 /pre (긍정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 지체 없이 → 국회의장의 송달 의무 발생을 문서 종류와 수신자별로 표시하고 이행 시한을 일수로 환산하지 않음 (정본 한 경로와 등본 세 경로의 송달 방식·도달·지체 여부를 의결만으로 확정하지 않음)
- 대조 항목 ‘탄핵소추가 의결되었을 때’ → `/pre/args/0/args/0` = `impeachment_resolution` · 검토 대기
- 대조 항목 ‘의장은’ → `/conclusions/0/args/0/actor` = `speaker` · 검토 대기
- 대조 항목 ‘지체 없이’ → `/conclusions/0/args/0/qualifiers/1/1` = `withoutDelay` · 검토 대기
- 대조 항목 ‘소추의결서 정본’ → `/conclusions/0/args/0/qualifiers/0/1` = `정본` · 검토 대기
- 대조 항목 ‘법제사법위원장인 소추위원’ → `/conclusions/0/args/0/counterparty` = `legislationAndJudiciaryChairAsProsecutor` · 검토 대기
- 대조 항목 ‘그 등본’ → `/conclusions/1/args/0/qualifiers/0/1` = `등본` · 검토 대기
- 대조 항목 ‘헌법재판소’ → `/conclusions/1/args/0/counterparty` = `constitutionalCourt` · 검토 대기
- 대조 항목 ‘소추된 사람’ → `/conclusions/2/args/0/counterparty` = `officer` · 검토 대기
- 대조 항목 ‘그 소속 기관의 장’ → `/conclusions/3/args/0/counterparty` = `agencyHead` · 검토 대기

## RULE-NA-134-2 · 제11장 탄핵소추 제134조 제2항 — 소추의결서 송달에 따른 권한행사 정지의 기산

> ② 소추의결서가 송달되었을 때에는 소추된 사람의 권한 행사는 정지되며, 임명권자는 소추된 사람의 사직원을 접수하거나 소추된 사람을 해임할 수 없다.

원문 NA-ART-134-2 · SHA-256 9fab826e4a50ad3e4bf2f8bdae4cbdd93e0ebf534ffb7041445a2c227a3e0c07

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 assembly
- 참조 RULE-KR-65-2
- 적용 기준 impeachmentServiceDate · 2018-04-17부터 (종료일 미정)
- 요건 (제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) 그리고 (impeachmentVoteDate이(가) impeachmentServiceDate 당일 또는 그 이전 그리고 (impeachmentServiceDate ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(impeachmentDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [impeachmentServiceDate이(가) impeachmentDecisionDate 당일 또는 그 이전], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(impeachmentServiceDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 0(scalar)], 그 밖에는 [부정(기준일까지 이 소추의결서가 송달되지 않음 (impeachmentNotServed))]))))
- 예외 없음
- 도출 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) · 도출 후보 RULE-KR-65-2 · 외부 전제 불허
- 공통 원문 사유 같은 송달로 인한 정지 기산과 해당 임명권자에게 발생하는 두 금지의 적용 대상을 구별함
- 해석 선택 [modelingAssumption] 소추의결서가 송달되었을 때 → 해당 의결 이후 정지 효력의 요건을 갖춘 송달일을 입력하고 그날을 포함함 (송달 대상별 도달의 효력과 당일 시각은 판정하지 않으며 의결일로 송달일을 대신하지 않음)
- 해석 선택 [modelingAssumption] 소추된 사람의 권한 행사는 정지되며 → 정지 개시 원인만 이식하고 종기는 헌법 제65조 제3항으로 확인함 (권한행사 정지의 종기를 임명권자의 행위 제한에 그대로 적용하지 않음)
- 대조 항목 ‘소추의결서’ → `/pre/args/0/args/0/args/0` = `impeachment_resolution` · 검토 대기
- 대조 항목 ‘송달되었을 때’ → `/pre/args/1/args/0/args/0/onOrBefore/later` = `impeachmentServiceDate` · 검토 대기
- 대조 항목 ‘권한 행사는 정지되며’ → `/conclusions/0/args/0` = `impeachment_resolution_served` · 검토 대기

## RULE-NA-134-2-PROHIBITIONS · 제11장 탄핵소추 제134조 제2항 — 송달에 따른 임명권자의 사직원 접수 금지와 해임 금지 발생

> ② 소추의결서가 송달되었을 때에는 소추된 사람의 권한 행사는 정지되며, 임명권자는 소추된 사람의 사직원을 접수하거나 소추된 사람을 해임할 수 없다.

원문 NA-ART-134-2 · SHA-256 9fab826e4a50ad3e4bf2f8bdae4cbdd93e0ebf534ffb7041445a2c227a3e0c07

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 state
- 참조 RULE-NA-134-2
- 적용 기준 impeachmentServiceDate · 2018-04-17부터 (종료일 미정)
- 요건 (RULE-NA-134-2의 지지 경로로 성립한 판단 (제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion)) 그리고 해당 소추 대상 직위에 관하여 이 주체가 임명권자임 (appointsImpeachedOfficer))
- 예외 없음
- 도출 지위 의무 · appointingAuthority → state · 부작위 receive_resignation (motion=impeachmentMotion, officer=officer, office=office)
- 도출 지위 의무 · appointingAuthority → state · 부작위 dismiss_impeached_officer (motion=impeachmentMotion, officer=officer, office=office)
- 대조용 표준 지위 · 지위 청구권 · state → appointingAuthority · 부작위 receive_resignation (motion=impeachmentMotion, officer=officer, office=office)
- 대조용 대립 지위 · 지위 자유 · appointingAuthority → state · 작위 receive_resignation (motion=impeachmentMotion, officer=officer, office=office)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) · 도출 후보 RULE-NA-134-2 · 외부 전제 불허
- 공통 원문 사유 같은 송달로 인한 정지 기산과 해당 임명권자에게 발생하는 두 금지의 적용 대상을 구별함
- 해석 선택 [modelingAssumption] 임명권자는 → 소추된 사람의 해당 직위에 관한 임명권자를 별도로 확인하고 국가에 대한 부작위 의무로 표시함 (선출직 등 모든 직위에 임명권자가 존재한다고 가정하거나 개인적 청구권을 도출하지 않음)
- 해석 선택 [modelingAssumption] 사직원을 접수하거나 소추된 사람을 해임할 수 없다 → 송달에 따라 서로 다른 두 금지가 발생한 사실을 표시함 (금지의 종기, 실제 위반, 사직·해임의 효력 또는 당연무효를 이 문언만으로 확정하지 않음)
- 대조 항목 ‘소추의결서가 송달되었을 때’ → `/pre/args/0/args/1/args/0` = `impeachment_resolution_served` · 검토 대기
- 대조 항목 ‘임명권자는’ → `/pre/args/1/args/0` = `appointsImpeachedOfficer` · 검토 대기
- 대조 항목 ‘사직원을 접수하거나’ → `/conclusions/0/args/0/action` = `receive_resignation` · 검토 대기
- 대조 항목 ‘수 없다’ → `/conclusions/0/args/0/polarity` = `refrain` · 검토 대기
- 대조 항목 ‘소추된 사람을 해임’ → `/conclusions/1/args/0/action` = `dismiss_impeached_officer` · 검토 대기
- 대조 항목 ‘수 없다’ → `/conclusions/1/args/0/polarity` = `refrain` · 검토 대기
