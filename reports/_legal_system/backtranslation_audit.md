# 민법 (미성년자의 능력, 후견 경과조치, 법률행위의 취소, 임대차, 혈족, 상속) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CIVIL-CODE · 모듈 statutes/civil_code
- 입력 조건 폐기 입력 dispositionWithinPermission · 대체 입력 dispositionPermissionAtAct, CIVIL-SLOT-DISPOSITION-SCOPE

## RULE-CIVIL-109-1 · 제1편 제5장 제2절 제109조 제1항 (착오로 인한 의사표시) — 중요부분의 착오와 중과실 제한

> ①의사표시는 법률행위의 내용의 중요부분에 착오가 있는 때에는 취소할 수 있다. 그러나 그 착오가 표의자의 중대한 과실로 인한 때에는 취소하지 못한다.

원문 CIVIL-ART-109-1 · SHA-256 86aaf6daf952372eaf3191e699b6c52b324a65872e607f08775e2ebe237cf5dd

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 적용 기준 civilActDate · 2026-03-17부터 (종료일 미정)
- 요건 ((미결 판단 표의자가 법률행위 내용에 관해 실제와 다르게 인식한 사항이 있음 (CIVIL-SLOT-MATERIAL-MISTAKE-FACTS · highProbability · 부담 canceller) 그리고 법률 판단 그 착오가 법률행위 내용의 중요부분에 관한 것인가 (CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT · 근거와 이유 필요)) 그리고 부정((미결 판단 이 착오를 낳은 표의자의 확인 경위와 행동에 관한 주장 사실이 있음 (CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS · highProbability · 부담 counterparty) 그리고 법률 판단 그 착오가 표의자의 중대한 과실로 인한 것인가 (CIVIL-SLOT-GROSS-NEGLIGENCE-ASSESSMENT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 voidable_for_mistake(civilAct)
- 도출 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1)
- 해석 선택 [modelingAssumption] 중대한 과실 → 상대방 부담의 부정 요건으로 둠 (명시적인 증명 실패와 미입력을 구별하고 미입력만으로 단서가 해소되지 않게 함)
- 대조 항목 ‘중요부분’ → `/pre/args/0/args/0/args/0` = `CIVIL-SLOT-MATERIAL-MISTAKE-FACTS` · 검토 대기
- 대조 항목 ‘중요부분’ → `/pre/args/0/args/1/args/0` = `CIVIL-SLOT-MATERIAL-MISTAKE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘취소하지 못한다’ → `/pre/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/pre/args/1/args/0/args/0/args/0` = `CIVIL-SLOT-GROSS-NEGLIGENCE-FACTS` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/pre/args/1/args/0/args/1/args/0` = `CIVIL-SLOT-GROSS-NEGLIGENCE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/1/args/1/6` = `MISTAKE` · 검토 대기

## RULE-CIVIL-109-2 · 제1편 제5장 제2절 제109조 제2항 (착오로 인한 의사표시) — 착오 취소에 대한 선의의 제삼자 보호

> ②전항의 의사표시의 취소는 선의의 제삼자에게 대항하지 못한다.

원문 CIVIL-ART-109-2 · SHA-256 284b130e2e7e62201cbfc2a7a5e6c023634fd81c4061cb2cc8659ccc443a3b47

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 thirdParty
- 참조 RULE-CIVIL-142, RULE-CIVIL-142-MISTAKE
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-142의 지지 경로로 성립한 판단 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)) 그리고 (RULE-CIVIL-142-MISTAKE의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)) 그리고 ((미결 판단 보호를 구하는 자가 주장한 원행위 관련 거래 등 관여 사실이 있었음 (CIVIL-SLOT-THIRD-PARTY-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 이 관여 사실에 비추어 취소에 대한 보호를 구하는 자가 해당 조항의 제삼자에 해당하는가 (CIVIL-SLOT-THIRD-PARTY · 근거와 이유 필요)) 그리고 미결 판단 착오에 관한 제삼자의 선의 (CIVIL-SLOT-MISTAKE-GOOD-FAITH · highProbability · 부담 thirdParty))))
- 예외 없음
- 도출 지위 면책 · thirdParty → canceller · 작위 assert_mistake_cancellation
- 대조용 대립 지위 · 지위 권능 · canceller → thirdParty · 작위 assert_mistake_cancellation
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-142 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-MISTAKE · 외부 전제 불허
- 해석 선택 [modelingAssumption] 선의의 제삼자 → 보호를 구하는 자의 관여 사실과 원인별 선의는 그가 증명하고 제삼자 해당성은 법률상 평가로 확인 (관여 사실만으로 보호 범위를 정하지 않고 상대방의 인식과 구분하여 대항 제한만 도출)
- 대조 항목 ‘전항’ → `/pre/args/1/args/0/args/0` = `RULE-CIVIL-142-MISTAKE` · 검토 대기
- 대조 항목 ‘선의’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-MISTAKE-GOOD-FAITH` · 검토 대기
- 대조 항목 ‘대항하지 못한다’ → `/effect/kind` = `immunity` · 검토 대기

## RULE-CIVIL-110-1 · 제1편 제5장 제2절 제110조 제1항 (사기, 강박에 의한 의사표시) — 상대방 있는 의사표시의 사기·강박 취소원인

> ①사기나 강박에 의한 의사표시는 취소할 수 있다.

원문 CIVIL-ART-110-1 · SHA-256 4c5fefcfc6e79e85d3149b1ec4e28beecc3e5c6f3ffe75b4f4a00c43ef471d30

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-110-2
- 적용 기준 civilActDate · 2026-03-17부터 (종료일 미정)
- 요건 (((미결 판단 주장된 말이나 행동으로 표의자가 잘못 믿고 의사표시를 함 (CIVIL-SLOT-FRAUD-FACTS · highProbability · 부담 canceller) 그리고 법률 판단 그 경위가 사기에 의한 의사표시에 해당하는가 (CIVIL-SLOT-FRAUD-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 주장된 말이나 행동으로 두려움을 느껴 의사표시를 함 (CIVIL-SLOT-DURESS-FACTS · highProbability · 부담 canceller) 그리고 법률 판단 그 경위가 강박에 의한 의사표시에 해당하는가 (CIVIL-SLOT-DURESS-ASSESSMENT · 근거와 이유 필요))) 그리고 RULE-CIVIL-110-2의 지지 경로로 성립한 판단 (제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct)))
- 예외 없음
- 도출 제도적 사실 voidable_for_fraud_or_duress(civilAct)
- 도출 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct) · 도출 후보 RULE-CIVIL-110-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 사기나 강박 → 상대방 있는 의사표시 한 건과 원인 제공자 한 명을 심사 (행위자가 제삼자인 경우 제2항의 판단 없이는 취소원인을 확정하지 않음)
- 대조 항목 ‘사기나 강박’ → `/pre/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/0/args/0` = `voidable_for_fraud_or_duress` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/1/args/1/6` = `INDUCEMENT` · 검토 대기

## RULE-CIVIL-110-2 · 제1편 제5장 제2절 제110조 제2항 (사기, 강박에 의한 의사표시) — 제삼자 사기·강박에 관한 취소 제한의 통과 여부

> ②상대방있는 의사표시에 관하여 제삼자가 사기나 강박을 행한 경우에는 상대방이 그 사실을 알았거나 알 수 있었을 경우에 한하여 그 의사표시를 취소할 수 있다.

원문 CIVIL-ART-110-2 · SHA-256 d3476ea238ba097c4d56cf1d94752cd46b2df41d3cacf92a94135d44f072051c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 적용 기준 civilActDate · 2026-03-17부터 (종료일 미정)
- 요건 (부정(제삼자가 해당 사기나 강박을 행함 (thirdPartyInduced · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 또는 (상대방이 해당 사기나 강박을 알았음 (counterpartyKnewInducement · 증명도 highProbability · 부담 canceller · 역할 constitutive) 또는 (미결 판단 상대방의 인식 가능성을 뒷받침한다고 주장된 당시 사정이 있었음 (CIVIL-SLOT-COULD-KNOW-FACTS · highProbability · 부담 canceller) 그리고 법률 판단 그 사정에서 상대방이 사기나 강박 사실을 알 수 있었다고 평가되는가 (CIVIL-SLOT-COULD-KNOW-ASSESSMENT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct)
- 해석 선택 [modelingAssumption] 경우에 한하여 → 제삼자가 원인을 제공하지 않았거나 상대방의 인식 또는 인식 가능성이 있으면 통과 (상대방이 알고 있었다면 행위자가 미상이어도 이 제한은 해소됨)
- 대조 항목 ‘제삼자’ → `/pre/args/0/args/0/args/0` = `thirdPartyInduced` · 검토 대기
- 대조 항목 ‘알았거나’ → `/pre/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘알 수 있었을 경우’ → `/pre/args/1/args/1/args/0/args/0` = `CIVIL-SLOT-COULD-KNOW-FACTS` · 검토 대기
- 대조 항목 ‘알 수 있었을 경우’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-COULD-KNOW-ASSESSMENT` · 검토 대기
- 대조 항목 ‘경우에 한하여’ → `/pre/args/0/op` = `not` · 검토 대기

## RULE-CIVIL-110-3 · 제1편 제5장 제2절 제110조 제3항 (사기, 강박에 의한 의사표시) — 사기·강박 취소에 대한 선의의 제삼자 보호

> ③전2항의 의사표시의 취소는 선의의 제삼자에게 대항하지 못한다.

원문 CIVIL-ART-110-3 · SHA-256 85f95621d42196ab54fffc174372b076b334715096973e858e9c769c2fdbf42d

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 thirdParty
- 참조 RULE-CIVIL-142, RULE-CIVIL-142-INDUCEMENT
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-142의 지지 경로로 성립한 판단 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)) 그리고 (RULE-CIVIL-142-INDUCEMENT의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)) 그리고 ((미결 판단 보호를 구하는 자가 주장한 원행위 관련 거래 등 관여 사실이 있었음 (CIVIL-SLOT-THIRD-PARTY-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 이 관여 사실에 비추어 취소에 대한 보호를 구하는 자가 해당 조항의 제삼자에 해당하는가 (CIVIL-SLOT-THIRD-PARTY · 근거와 이유 필요)) 그리고 미결 판단 사기·강박에 관한 제삼자의 선의 (CIVIL-SLOT-INDUCEMENT-GOOD-FAITH · highProbability · 부담 thirdParty))))
- 예외 없음
- 도출 지위 면책 · thirdParty → canceller · 작위 assert_inducement_cancellation
- 대조용 대립 지위 · 지위 권능 · canceller → thirdParty · 작위 assert_inducement_cancellation
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-142 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-INDUCEMENT · 외부 전제 불허
- 해석 선택 [modelingAssumption] 선의의 제삼자 → 보호를 구하는 자의 관여 사실과 원인별 선의는 그가 증명하고 제삼자 해당성은 법률상 평가로 확인 (관여 사실만으로 보호 범위를 정하지 않고 상대방의 인식과 구분하여 대항 제한만 도출)
- 대조 항목 ‘전2항’ → `/pre/args/1/args/0/args/0` = `RULE-CIVIL-142-INDUCEMENT` · 검토 대기
- 대조 항목 ‘선의’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-INDUCEMENT-GOOD-FAITH` · 검토 대기
- 대조 항목 ‘대항하지 못한다’ → `/effect/kind` = `immunity` · 검토 대기

## RULE-CIVIL-111-1 · 제1편 제5장 제2절 제111조 제1항 (의사표시의 효력발생시기) — 취소 의사표시의 도달

> ① 상대방이 있는 의사표시는 상대방에게 도달한 때에 그 효력이 생긴다.

원문 CIVIL-ART-111-1 · SHA-256 9118040600386af15100153189cfd346f4d057a5d4371b49ecd12fad6fa2f48c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (해당 상대방에 대한 취소 의사표시 (cancellationDirectedToCounterparty · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 cancellationReceiptDate 기준 0~0개월 전 구간에 cancellationReceiptDate 발생(평가일까지))
- 예외 없음
- 도출 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct)
- 해석 선택 [modelingAssumption] 도달한 때 → 상대방에게 실제 도달한 날짜를 양 끝으로 삼은 0개월 구간을 검사 (발송만으로는 부족하며 도달 당일을 포함하고 미래 도달은 제외)
- 대조 항목 ‘도달한 때’ → `/pre/args/1/args/0/window/event` = `cancellationReceiptDate` · 검토 대기
- 대조 항목 ‘효력이 생긴다’ → `/pre/args/1/args/0/window/endMonths` = `0` · 검토 대기

## RULE-CIVIL-114-1 · 제1편 제5장 제3절 제114조 제1항 (대리행위의 효력) — 대리인의 취소 의사표시가 직접 본인에게 미치는 효과

> ①대리인이 그 권한내에서 본인을 위한 것임을 표시한 의사표시는 직접 본인에게 대하여 효력이 생긴다.

원문 CIVIL-ART-114-1 · SHA-256 53febbeab635a3bb499af4ea0fff33b9a3a80296aad70dc84ba25a2718338cd9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-111-1
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 ((이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 (부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 (부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 (미결 판단 권한 수여 등 이번 대리의 근거로 주장한 사실이 있었음 (CIVIL-SLOT-AGENCY-BASIS · highProbability · 부담 canceller) 그리고 법률 판단 이 근거에서 인정되는 대리권 범위에 해당 취소가 포함되는가 (CIVIL-SLOT-CANCELLATION-AUTHORITY · 근거와 이유 필요))))) 그리고 (본인을 위한 취소임을 표시함 (cancellationDisclosedPrincipal · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 RULE-CIVIL-111-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct))))
- 예외 없음
- 도출 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct)
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) · 도출 후보 RULE-CIVIL-111-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 권한내에서 → 취소권 행사자가 대리의 근거 사실을 증명하고 이 취소가 권한 범위에 드는지는 별도로 평가 (대리인으로 행위한 사실이나 권한 수여 사실만으로 해당 취소의 권한을 확정하지 않음)
- 해석 선택 [modelingAssumption] 직접 본인에게 → 도달한 대리인의 취소 의사표시를 표의자 본인에게 귀속 (귀속과 본래의 취소원인 및 취소권 존속을 구별하고 현명한 능동대리만 심사)
- 대조 항목 ‘권한내에서’ → `/pre/args/0/args/1/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-CANCELLATION-AUTHORITY` · 검토 대기
- 대조 항목 ‘본인을 위한 것임을 표시’ → `/pre/args/1/args/0/args/0` = `cancellationDisclosedPrincipal` · 검토 대기
- 대조 항목 ‘직접 본인에게’ → `/conclusions/0/args/0` = `cancellation_notice_attributed_to_principal` · 검토 대기

## RULE-CIVIL-140 · 제1편 제5장 제4절 제140조 (법률행위의 취소권자) — 미성년자의 동의 흠결 또는 착오·사기·강박을 이유로 한 취소권자

> 취소할 수 있는 법률행위는 제한능력자, 착오로 인하거나 사기ㆍ강박에 의하여 의사표시를 한 자, 그의 대리인 또는 승계인만이 취소할 수 있다.

원문 CIVIL-ART-140 · SHA-256 d0d3585404d4139ddeebca075546db9be6176a6318eb0db63b41c49bc88bbf3f

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-5-2, RULE-CIVIL-109-1, RULE-CIVIL-110-1
- 적용 기준 civilActDate · 2026-03-17부터 (종료일 미정)
- 요건 ((RULE-CIVIL-109-1의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1)) 또는 (RULE-CIVIL-110-1의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1)) 또는 RULE-CIVIL-5-2의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2)))) 그리고 (((부정(이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 ((이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive))) 또는 (이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive))))) 또는 (이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 (부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 (부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 (미결 판단 권한 수여 등 이번 대리의 근거로 주장한 사실이 있었음 (CIVIL-SLOT-AGENCY-BASIS · highProbability · 부담 canceller) 그리고 법률 판단 이 근거에서 인정되는 대리권 범위에 해당 취소가 포함되는가 (CIVIL-SLOT-CANCELLATION-AUTHORITY · 근거와 이유 필요)))))) 그리고 (추인·기간 경과 등으로 인한 취소권 소멸 없음 (cancellationPowerPreserved · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지))))
- 예외 없음
- 도출 지위 권능 · canceller → counterparty · 작위 cancel_civil_act
- 대조용 대립 지위 · 지위 면책 · counterparty → canceller · 작위 cancel_civil_act
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1) · 도출 후보 RULE-CIVIL-109-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1/args/0 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1) · 도출 후보 RULE-CIVIL-110-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1/args/1 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2) · 도출 후보 RULE-CIVIL-5-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 대리인 → 대리의 근거 사실과 해당 취소 권한의 법률상 평가를 제114조 제1항과 공통으로 확인 (본인이나 승계인이 직접 취소하는 경우에는 대리 관련 입력을 요구하지 않음)
- 해석 선택 [modelingAssumption] 취소할 수 있는 법률행위 → 한 표시에서 본인·승계인·대리인 중 한 자격을 명시하고 같은 행위의 취소 원인과 해당 권능을 심사 (미성년자의 동의 흠결도 포함하며 포괄적 취소에 관해 추인과 취소권 기간은 별도 확인을 요구)
- 대조 항목 ‘대리인’ → `/pre/args/1/args/0/args/1/args/0/args/0` = `cancellerIsAgent` · 검토 대기
- 대조 항목 ‘승계인’ → `/pre/args/1/args/0/args/0/args/1/args/1/args/0/args/0` = `cancellerIsSuccessor` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/effect/kind` = `power` · 검토 대기
- 대조 항목 ‘제한능력자’ → `/pre/args/0/args/1/args/1/args/0` = `RULE-CIVIL-5-2` · 검토 대기

## RULE-CIVIL-141 · 제1편 제5장 제4절 제141조 (취소의 효과) — 취소된 법률행위의 당사자 사이 소급무효

> 취소된 법률행위는 처음부터 무효인 것으로 본다. 다만, 제한능력자는 그 행위로 인하여 받은 이익이 현존하는 한도에서 상환(償還)할 책임이 있다.

원문 CIVIL-ART-141 · SHA-256 c7305576f0df7fad5a4045745f3c8b64045f1095d2b7de7c60bfeb78c1bc4fe1

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-142
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 RULE-CIVIL-142의 지지 경로로 성립한 판단 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct))
- 예외 없음
- 주결론의 효력 범위 ["declarant","counterparty"] · 대상 civilAct · 관할 KR · 효력 기산 사건 civilActDate · 발생 사건 cancellationReceiptDate
- 도출 법률행위 효력 civil_act_between_parties · void
- 도출 제도적 사실 civil_act_void_from_inception(declarant, counterparty, civilAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-142 · 외부 전제 불허
- 간주 취소된 행위의 당사자 사이에서 원행위 시점부터 무효로 봄
- 공통 원문 사유 같은 조문에서 소급무효와 제한능력자의 조건부 상환책임을 각각 심사
- 해석 선택 [modelingAssumption] 처음부터 → 취소 도달이 확인된 기록에서 원행위일 이후의 당사자 사이 효력을 조회 (원행위 당시의 당사자와 취소를 행사한 대리인 또는 승계인을 구별하고 과거 기록을 변경하지 않음)
- 해석 선택 [modelingAssumption] 처음부터 무효 → 원행위의 당사자 사이 효력과 소급의제를 함께 표시 (제삼자에 대한 대항 여부와 제한능력자의 상환 한도는 이 결론에서 도출하지 않음)
- 대조 항목 ‘처음부터’ → `/scopedEffect/beginsEvent` = `civilActDate` · 검토 대기
- 대조 항목 ‘취소된 법률행위’ → `/scopedEffect/occursEvent` = `cancellationReceiptDate` · 검토 대기
- 대조 항목 ‘취소된 법률행위’ → `/pre/args/1/args/0` = `civil_act_cancelled` · 검토 대기
- 대조 항목 ‘무효’ → `/conclusions/0/args/1` = `void` · 검토 대기
- 대조 항목 ‘처음부터’ → `/conclusions/1/args/0` = `civil_act_void_from_inception` · 검토 대기

## RULE-CIVIL-141-RESTITUTION · 제1편 제5장 제4절 제141조 (취소의 효과) — 제한능력자의 현존이익 한도 상환책임

> 취소된 법률행위는 처음부터 무효인 것으로 본다. 다만, 제한능력자는 그 행위로 인하여 받은 이익이 현존하는 한도에서 상환(償還)할 책임이 있다.

원문 CIVIL-ART-141 · SHA-256 c7305576f0df7fad5a4045745f3c8b64045f1095d2b7de7c60bfeb78c1bc4fe1

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 참조 RULE-CIVIL-142, RULE-CIVIL-142-MINOR
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-142의 지지 경로로 성립한 판단 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)) 그리고 ((원행위 당시 표의자가 제한능력자였음 (declarantHadLimitedCapacity · 증명도 highProbability · 부담 counterparty · 역할 constitutive) 또는 RULE-CIVIL-142-MINOR의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate))) 그리고 (해당 행위로 표의자가 상대방으로부터 이익을 받음 (declarantReceivedBenefit · 증명도 highProbability · 부담 counterparty · 역할 constitutive) 그리고 (미결 판단 그 행위로 받은 급부의 수령과 그 후의 보유·사용 등에 관해 주장한 사실이 있음 (CIVIL-SLOT-RETAINED-BENEFIT-FACTS · highProbability · 부담 counterparty) 그리고 법률 판단 이 경위에서 해당 행위로 받은 이익이 전부 또는 일부 현존한다고 볼 수 있는가 (CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT · 근거와 이유 필요)))))
- 예외 없음
- 도출 지위 의무 · declarant → counterparty · 작위 restore_only_retained_benefit
- 대조용 표준 지위 · 지위 청구권 · counterparty → declarant · 작위 restore_only_retained_benefit
- 대조용 대립 지위 · 지위 자유 · declarant → counterparty · 부작위 restore_only_retained_benefit
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-142 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-MINOR · 외부 전제 불허
- 공통 원문 사유 같은 조문에서 소급무효와 제한능력자의 조건부 상환책임을 각각 심사
- 해석 선택 [modelingAssumption] 제한능력자 → 독립된 관찰 또는 미성년을 이유로 성립한 취소로 원행위자의 제한능력을 확인 (부정 관찰 하나로 원인별 행사를 소거하지 않으며 충돌 여부는 요건별 기록을 대조)
- 해석 선택 [modelingAssumption] 이익이 현존하는 한도 → 상환을 구하는 상대방이 요건을 증명하면 현존이익 한도 내의 상환의무만 도출 (제한능력자인 원행위자와 취소권 행사자를 구별하고 현존이익의 가액은 산정하지 않음)
- 대조 항목 ‘제한능력자’ → `/pre/args/1/args/0/args/0/args/0` = `declarantHadLimitedCapacity` · 검토 대기
- 대조 항목 ‘제한능력자’ → `/pre/args/1/args/0/args/1/args/0` = `RULE-CIVIL-142-MINOR` · 검토 대기
- 대조 항목 ‘이익이 현존하는 한도’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `CIVIL-SLOT-RETAINED-BENEFIT-FACTS` · 검토 대기
- 대조 항목 ‘이익이 현존하는 한도’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-RETAINED-BENEFIT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘상환(償還)할 책임’ → `/effect/action` = `restore_only_retained_benefit` · 검토 대기

## RULE-CIVIL-142 · 제1편 제5장 제4절 제142조 (취소의 상대방) — 확정된 상대방에 대한 취소권 행사

> 취소할 수 있는 법률행위의 상대방이 확정한 경우에는 그 취소는 그 상대방에 대한 의사표시로 하여야 한다.

원문 CIVIL-ART-142 · SHA-256 1e9262a1a576f0a7d33ae88c0e28a276649bcd70e8fc6ef023f1e9debd56249c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-142-MINOR, RULE-CIVIL-142-MISTAKE, RULE-CIVIL-142-INDUCEMENT
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-142-MISTAKE의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)) 또는 (RULE-CIVIL-142-INDUCEMENT의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)) 또는 RULE-CIVIL-142-MINOR의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate))))
- 예외 없음
- 도출 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-MISTAKE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-INDUCEMENT · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) · 도출 후보 RULE-CIVIL-142-MINOR · 외부 전제 불허
- 공통 원문 사유 제142조의 한 표시를 취소 원인별로 심사하고 성립한 경로를 모아 당사자 사이의 취소를 판단
- 해석 선택 [modelingAssumption] 그 취소 → 포괄적 취소의 원인별 행사 중 하나 이상이 성립하면 취소를 인정 (개별 원인을 구별해 제삼자에 대한 대항 제한을 다른 경로로 확장하지 않음)
- 대조 항목 ‘그 취소’ → `/pre/op` = `or` · 검토 대기
- 대조 항목 ‘그 취소’ → `/conclusions/0/args/0` = `civil_act_cancelled` · 검토 대기

## RULE-CIVIL-142-MINOR · 제1편 제5장 제4절 제142조 (취소의 상대방) — 미성년자의 동의 흠결에 따른 취소권 행사

> 취소할 수 있는 법률행위의 상대방이 확정한 경우에는 그 취소는 그 상대방에 대한 의사표시로 하여야 한다.

원문 CIVIL-ART-142 · SHA-256 1e9262a1a576f0a7d33ae88c0e28a276649bcd70e8fc6ef023f1e9debd56249c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-140, RULE-CIVIL-5-2, RULE-CIVIL-111-1, RULE-CIVIL-114-1
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-140의 지지 경로로 성립한 판단 (지위 권능 · canceller → counterparty · 작위 cancel_civil_act) 그리고 (RULE-CIVIL-5-2의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2)) 그리고 (법률행위의 상대방이 확정됨 (civilCounterpartyDetermined · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 ((((부정(이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 ((이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive))) 또는 (이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive))))) 그리고 RULE-CIVIL-111-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct))) 또는 RULE-CIVIL-114-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct))) 그리고 civilActDate이(가) cancellationReceiptDate 당일 또는 그 이전))))
- 예외 없음
- 행사 당시 권능과 요건 cancellationReceiptDate
- 도출 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · canceller → counterparty · 작위 cancel_civil_act · 도출 후보 RULE-CIVIL-140 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2) · 도출 후보 RULE-CIVIL-5-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) · 도출 후보 RULE-CIVIL-111-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-114-1 · 외부 전제 불허
- 공통 원문 사유 제142조의 한 표시를 취소 원인별로 심사하고 성립한 경로를 모아 당사자 사이의 취소를 판단
- 해석 선택 [modelingAssumption] 상대방이 확정한 경우 → 확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사 (도달 당시 권능과 해당 원인을 확인하며 같은 날의 선후와 상대방 미확정 경로는 범위 밖)
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/0/args/0` = `RULE-CIVIL-140` · 검토 대기
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/1/args/0/args/0` = `RULE-CIVIL-5-2` · 검토 대기
- 대조 항목 ‘상대방이 확정한’ → `/pre/args/1/args/1/args/0/args/0` = `civilCounterpartyDetermined` · 검토 대기
- 대조 항목 ‘상대방에 대한 의사표시’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/1/args/0` = `RULE-CIVIL-111-1` · 검토 대기
- 대조 항목 ‘그 취소’ → `/conclusions/0/args/1/6` = `MINOR` · 검토 대기

## RULE-CIVIL-142-MISTAKE · 제1편 제5장 제4절 제142조 (취소의 상대방) — 착오에 따른 취소권 행사

> 취소할 수 있는 법률행위의 상대방이 확정한 경우에는 그 취소는 그 상대방에 대한 의사표시로 하여야 한다.

원문 CIVIL-ART-142 · SHA-256 1e9262a1a576f0a7d33ae88c0e28a276649bcd70e8fc6ef023f1e9debd56249c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-140, RULE-CIVIL-109-1, RULE-CIVIL-111-1, RULE-CIVIL-114-1
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-140의 지지 경로로 성립한 판단 (지위 권능 · canceller → counterparty · 작위 cancel_civil_act) 그리고 (RULE-CIVIL-109-1의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1)) 그리고 (법률행위의 상대방이 확정됨 (civilCounterpartyDetermined · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 ((((부정(이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 ((이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive))) 또는 (이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive))))) 그리고 RULE-CIVIL-111-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct))) 또는 RULE-CIVIL-114-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct))) 그리고 civilActDate이(가) cancellationReceiptDate 당일 또는 그 이전))))
- 예외 없음
- 행사 당시 권능과 요건 cancellationReceiptDate
- 도출 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · canceller → counterparty · 작위 cancel_civil_act · 도출 후보 RULE-CIVIL-140 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1) · 도출 후보 RULE-CIVIL-109-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) · 도출 후보 RULE-CIVIL-111-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-114-1 · 외부 전제 불허
- 공통 원문 사유 제142조의 한 표시를 취소 원인별로 심사하고 성립한 경로를 모아 당사자 사이의 취소를 판단
- 해석 선택 [modelingAssumption] 상대방이 확정한 경우 → 확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사 (도달 당시 권능과 해당 원인을 확인하며 같은 날의 선후와 상대방 미확정 경로는 범위 밖)
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/0/args/0` = `RULE-CIVIL-140` · 검토 대기
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/1/args/0/args/0` = `RULE-CIVIL-109-1` · 검토 대기
- 대조 항목 ‘상대방이 확정한’ → `/pre/args/1/args/1/args/0/args/0` = `civilCounterpartyDetermined` · 검토 대기
- 대조 항목 ‘상대방에 대한 의사표시’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/1/args/0` = `RULE-CIVIL-111-1` · 검토 대기
- 대조 항목 ‘그 취소’ → `/conclusions/0/args/1/6` = `MISTAKE` · 검토 대기

## RULE-CIVIL-142-INDUCEMENT · 제1편 제5장 제4절 제142조 (취소의 상대방) — 사기·강박에 따른 취소권 행사

> 취소할 수 있는 법률행위의 상대방이 확정한 경우에는 그 취소는 그 상대방에 대한 의사표시로 하여야 한다.

원문 CIVIL-ART-142 · SHA-256 1e9262a1a576f0a7d33ae88c0e28a276649bcd70e8fc6ef023f1e9debd56249c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 canceller
- 참조 RULE-CIVIL-140, RULE-CIVIL-110-1, RULE-CIVIL-111-1, RULE-CIVIL-114-1
- 적용 기준 cancellationReceiptDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-140의 지지 경로로 성립한 판단 (지위 권능 · canceller → counterparty · 작위 cancel_civil_act) 그리고 (RULE-CIVIL-110-1의 지지 경로로 성립한 판단 (제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1)) 그리고 (법률행위의 상대방이 확정됨 (civilCounterpartyDetermined · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 ((((부정(이번 표시에 표의자의 대리인 자격으로 행위 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 ((이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive))) 또는 (이번 표시에 승계인 자격으로 행위 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 부정(이번 표시에 표의자 본인 자격으로 행위 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive))))) 그리고 RULE-CIVIL-111-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct))) 또는 RULE-CIVIL-114-1의 지지 경로로 성립한 판단 (제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct))) 그리고 civilActDate이(가) cancellationReceiptDate 당일 또는 그 이전))))
- 예외 없음
- 행사 당시 권능과 요건 cancellationReceiptDate
- 도출 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · canceller → counterparty · 작위 cancel_civil_act · 도출 후보 RULE-CIVIL-140 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1) · 도출 후보 RULE-CIVIL-110-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) · 도출 후보 RULE-CIVIL-111-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1 (긍정) · 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct) · 도출 후보 RULE-CIVIL-114-1 · 외부 전제 불허
- 공통 원문 사유 제142조의 한 표시를 취소 원인별로 심사하고 성립한 경로를 모아 당사자 사이의 취소를 판단
- 해석 선택 [modelingAssumption] 상대방이 확정한 경우 → 확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사 (도달 당시 권능과 해당 원인을 확인하며 같은 날의 선후와 상대방 미확정 경로는 범위 밖)
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/0/args/0` = `RULE-CIVIL-140` · 검토 대기
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/1/args/0/args/0` = `RULE-CIVIL-110-1` · 검토 대기
- 대조 항목 ‘상대방이 확정한’ → `/pre/args/1/args/1/args/0/args/0` = `civilCounterpartyDetermined` · 검토 대기
- 대조 항목 ‘상대방에 대한 의사표시’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/1/args/0` = `RULE-CIVIL-111-1` · 검토 대기
- 대조 항목 ‘그 취소’ → `/conclusions/0/args/1/6` = `INDUCEMENT` · 검토 대기

## RULE-CIVIL-618 · 제3편 제2장 제7절 제618조 (임대차의 의의) — 민법 일반 임대차의 의의 및 성립 효력

> 임대차는 당사자 일방이 상대방에게 목적물을 사용, 수익하게 할 것을 약정하고 상대방이 이에 대하여 차임을 지급할 것을 약정함으로써 그 효력이 생긴다.

원문 CIVIL-ART-618 · SHA-256 d36c1904fe6683d2a9ce487617cb64da31c674b9a1c4f64c8244d036b38604f8

- 법률(위계 5) · 행위 규범 · 강행성 없음 · 민사 탄력 해석 · 주장자 tenant
- 적용 기준 asOf · 1960-01-01부터 (종료일 미정)
- 요건 (목적물 사용·수익 약정 (agreedUseAndProfit · 부담 tenant · 역할 constitutive) 그리고 차임 지급 약정 (agreedRentPayment · 부담 tenant · 역할 constitutive))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 enable_tenant_use_and_profit_from_leased_property
- 도출 제도적 사실 lease_formed(tenant, landlord)
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 부작위 enable_tenant_use_and_profit_from_leased_property
- 해석 선택 [modelingAssumption] 약정 → 성립을 주장하는 임차인을 두 약정의 증명책임자로 둠 (임차인 청구 모형에서 요건별 증명책임을 고정)
- 해석 선택 [modelingAssumption] 상대방에게 목적물을 사용, 수익하게 할 것 → 임차인이 임대인에게 목적물의 사용과 수익을 가능하게 하도록 청구하는 지위로 표현함 (임차인 본인의 사용 행위와 구별하고 제623조의 구체적인 인도·유지의무나 그 이행 여부는 여기서 판단하지 않음)
- 대조 항목 ‘상대방에게 목적물을 사용, 수익하게 할 것’ → `/effect/action` = `enable_tenant_use_and_profit_from_leased_property` · 검토 대기

## RULE-CIVIL-1001 · 제5편 제1장 제1001조 (대습상속) — 상속할 직계비속 또는 형제자매의 순위를 갈음하는 직계비속

> 전조제1항제1호와 제3호에 의하여 상속인이 될 직계비속 또는 형제자매가 상속개시전에 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 때에는 그 직계비속이 사망하거나 상속인이 되지 못한 사람의 순위에 갈음하여 상속인이 된다.

원문 CIVIL-ART-1001 · SHA-256 97e9444de7372293bafde6a9172c5426ef9e595a26d70dc0654f7ea4b9fc68a0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 ((successionOpeningDate 기준 0~0개월 전 구간에 successionOpeningDate 발생(평가일까지) 그리고 ((피상속인의 직계비속으로서 상속할 사람이었음 (wouldInheritAsDescendant · 증명도 highProbability · 부담 heir · 역할 constitutive) 또는 피상속인의 형제자매로서 상속할 사람이었음 (wouldInheritAsSibling · 증명도 highProbability · 부담 heir · 역할 constitutive)) 그리고 명단이 해당 피대습자 한 사람의 직계비속과 배우자에 한정됨 (substitutesSameBranch · 증명도 highProbability · 부담 heir · 역할 constitutive))) 그리고 (((기준일(successionOpeningDate)이 predecessorDeathDate의 익일 0시 이후(해당 시각 포함) 또는 (predecessorDeathDate이(가) successionOpeningDate 당일 또는 그 이전 그리고 (successionOpeningDate이(가) predecessorDeathDate 당일 또는 그 이전 그리고 같은 날 피대습자가 상속개시보다 먼저 사망했음 (predecessorDiedEarlierSameDay · 증명도 highProbability · 부담 heir · 역할 constitutive)))) 또는 (제1004조에 따른 상속결격 (predecessorDisqualified1004 · 증명도 highProbability · 부담 heir · 역할 constitutive) 또는 제1004조의2에 따라 상속인이 되지 못함 (predecessorLostRight1004_2 · 증명도 highProbability · 부담 heir · 역할 constitutive))) 그리고 명단 civilSubstitutes의 ["descendant"] 소속 인원 ≥ 1(scalar)))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 []
- 도출 제도적 사실 descendants_take_predecessor_rank(civilSubstitutes, predecessor)
- 해석 선택 [modelingAssumption] 상속개시전에 → 사망일이 앞서거나 같은 날 선사망이 확인된 경우에 인정 (같은 날 발생한 두 사건의 선후가 미정이면 일자만으로 판단하지 않음)
- 해석 선택 [modelingAssumption] 상속인이 될 → 순위, 결격과 상속권 상실은 별도 확인한 사실로 받음 (친족 명칭만으로 순위나 자격을 추론하지 않고 포기를 결격과 구분)
- 대조 항목 ‘직계비속 또는 형제자매’ → `/pre/args/0/args/1/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘상속개시전에 사망’ → `/pre/args/1/args/0/args/0/args/0/args/0/nextDay/keys/0` = `predecessorDeathDate` · 검토 대기
- 대조 항목 ‘제1004조’ → `/pre/args/1/args/0/args/1/args/0/args/0` = `predecessorDisqualified1004` · 검토 대기
- 대조 항목 ‘제1004조의2’ → `/pre/args/1/args/0/args/1/args/1/args/0` = `predecessorLostRight1004_2` · 검토 대기
- 대조 항목 ‘그 직계비속’ → `/pre/args/1/args/1/args/1/args/1/0` = `descendant` · 검토 대기

## RULE-CIVIL-1003-2 · 제5편 제1장 제1003조 제2항 (배우자의 상속순위) — 상속개시 전 사망한 피대습자의 배우자 자격

> ②제1001조의 경우에 상속개시전에 사망한 사람의 배우자는 동조의 규정에 의한 상속인과 동순위로 공동상속인이 되고 그 상속인이 없는 때에는 단독상속인이 된다.

원문 CIVIL-ART-1003-2 · SHA-256 5d8399c34a3316a221b33e3a472c585943a40c5903add674187a80a114d6f0ea

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1001
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 ((successionOpeningDate 기준 0~0개월 전 구간에 successionOpeningDate 발생(평가일까지) 그리고 ((피상속인의 직계비속으로서 상속할 사람이었음 (wouldInheritAsDescendant · 증명도 highProbability · 부담 heir · 역할 constitutive) 또는 피상속인의 형제자매로서 상속할 사람이었음 (wouldInheritAsSibling · 증명도 highProbability · 부담 heir · 역할 constitutive)) 그리고 명단이 해당 피대습자 한 사람의 직계비속과 배우자에 한정됨 (substitutesSameBranch · 증명도 highProbability · 부담 heir · 역할 constitutive))) 그리고 ((기준일(successionOpeningDate)이 predecessorDeathDate의 익일 0시 이후(해당 시각 포함) 또는 (predecessorDeathDate이(가) successionOpeningDate 당일 또는 그 이전 그리고 (successionOpeningDate이(가) predecessorDeathDate 당일 또는 그 이전 그리고 같은 날 피대습자가 상속개시보다 먼저 사망했음 (predecessorDiedEarlierSameDay · 증명도 highProbability · 부담 heir · 역할 constitutive)))) 그리고 명단 civilSubstitutes의 ["spouse"] 소속 인원 ≥ 1(scalar)))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 []
- 도출 제도적 사실 predeceased_spouse_substitutes(civilSubstitutes, predecessor)
- 해석 선택 [modelingAssumption] 상속개시전에 사망한 사람의 배우자 → 선사망을 확인한 경우에만 해당 배우자의 대습 자격을 인정 (직계비속 유무와 관계없이 공통되는 자격만 도출하며 결격이나 상속권 상실만으로 인정하지 않음)
- 대조 항목 ‘상속개시전에 사망한’ → `/pre/args/1/args/0/args/0/args/0/nextDay/byEvent` = `successionOpeningDate` · 검토 대기
- 대조 항목 ‘배우자’ → `/roster/unique/0` = `spouse` · 검토 대기

## RULE-CIVIL-1009-1 · 제5편 제1장 제1009조 제1항 (법정상속분) — 배우자 가산이 없는 동순위 공동상속인의 균분

> ①동순위의 상속인이 수인인 때에는 그 상속분은 균분으로 한다.

원문 CIVIL-ART-1009-1 · SHA-256 1c8aa691f48647f434f58fdec90e3df700c2eac9e401e8f026317e5f3ee2e732

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 (successionOpeningDate 기준 0~0개월 전 구간에 successionOpeningDate 발생(평가일까지) 그리고 (명단의 공동상속인이 동순위임 (coheirsSameRank · 증명도 highProbability · 부담 heir · 역할 constitutive) 그리고 (명단 civilCoheirs의 ["peer"] 소속 인원 ≥ 2(scalar) 그리고 명단 civilCoheirs의 ["spouse"] 소속 인원 = 0(scalar))))
- 예외 없음
- 명단 civilCoheirs · 분류 ["peer","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["peer",1],["spouse",1]]
- 도출 제도적 사실 equal_statutory_shares(estate)
- 해석 선택 [modelingAssumption] 균분 → 배우자 없는 명단에서 비배우자 각자의 가중치를 1로 둠 (배우자가 함께 상속하는 경우 제2항에서 비배우자의 균분과 배우자 가산을 함께 산출)
- 대조 항목 ‘동순위’ → `/pre/args/1/args/0/args/0` = `coheirsSameRank` · 검토 대기
- 대조 항목 ‘수인’ → `/pre/args/1/args/1/args/0/args/2/args/0` = `2` · 검토 대기
- 대조 항목 ‘균분’ → `/roster/weights/0` = `["peer",1]` · 검토 대기

## RULE-CIVIL-1009-2 · 제5편 제1장 제1009조 제2항 (법정상속분) — 직계비속 또는 직계존속과 공동상속하는 배우자의 가산

> ②피상속인의 배우자의 상속분은 직계비속과 공동으로 상속하는 때에는 직계비속의 상속분의 5할을 가산하고, 직계존속과 공동으로 상속하는 때에는 직계존속의 상속분의 5할을 가산한다.

원문 CIVIL-ART-1009-2 · SHA-256 62a65c46d7e2566f0d5a38711ae5a6b4c2939d7f2dc836a29786d3b20bcd72e9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1009-1
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 (successionOpeningDate 기준 0~0개월 전 구간에 successionOpeningDate 발생(평가일까지) 그리고 (명단의 공동상속인이 동순위임 (coheirsSameRank · 증명도 highProbability · 부담 heir · 역할 constitutive) 그리고 (((비배우자 전원이 피상속인의 직계비속 (peersAreDescendants · 증명도 highProbability · 부담 heir · 역할 constitutive) 또는 비배우자 전원이 피상속인의 직계존속 (peersAreAscendants · 증명도 highProbability · 부담 heir · 역할 constitutive)) 그리고 부정((비배우자 전원이 피상속인의 직계비속 (peersAreDescendants · 증명도 highProbability · 부담 heir · 역할 constitutive) 그리고 비배우자 전원이 피상속인의 직계존속 (peersAreAscendants · 증명도 highProbability · 부담 heir · 역할 constitutive)))) 그리고 (명단 civilCoheirs의 ["peer"] 소속 인원 ≥ 1(scalar) 그리고 명단 civilCoheirs의 ["spouse"] 소속 인원 ≥ 1(scalar)))))
- 예외 없음
- 명단 civilCoheirs · 분류 ["peer","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["peer",2],["spouse",3]]
- 도출 제도적 사실 statutory_shares_with_spouse(estate)
- 해석 선택 [modelingAssumption] 공동으로 상속 → 비배우자의 직계비속·직계존속 두 분류 중 정확히 하나만 성립해야 함 (같은 명단을 직계비속과 직계존속 양쪽으로 입력한 경우 지분 산출을 막음)
- 해석 선택 [modelingAssumption] 5할을 가산 → 직계혈족 한 사람의 가중치 2에 대해 배우자 한 사람의 가중치 3 (균분의 기준을 유지하면서 분모를 전체 가중치 합으로 두어 절사 없이 지분을 표시)
- 대조 항목 ‘직계비속’ → `/pre/args/1/args/1/args/0/args/0/args/0/args/0` = `peersAreDescendants` · 검토 대기
- 대조 항목 ‘직계존속’ → `/pre/args/1/args/1/args/0/args/0/args/1/args/0` = `peersAreAscendants` · 검토 대기
- 대조 항목 ‘5할을 가산’ → `/roster/weights` = `[["peer",2],["spouse",3]]` · 검토 대기
- 대조 항목 ‘배우자’ → `/roster/unique/0` = `spouse` · 검토 대기

## RULE-CIVIL-1010-1 · 제5편 제1장 제1010조 제1항 (대습상속분) — 피대습자 몫을 기준으로 하는 대습상속분

> ① 제1001조에 의하여 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람에 갈음하여 상속인이 된 사람의 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분에 의한다.

원문 CIVIL-ART-1010-1 · SHA-256 86a5b4b5b4e10cbe9b61d55b897dc6751307c83136f476f9b0c484b83965d76b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1001
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 제도적 사실 descendants_take_predecessor_rank(civilSubstitutes, predecessor)
- 예외 없음
- 도출 제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor)
- 판단 참조 /pre (긍정) · 제도적 사실 descendants_take_predecessor_rank(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1001 · 외부 전제 불허
- 공통 원문 사유 제1항의 공통 배분 기준과 배우자가 없는 단독 직계비속의 구체적 지분을 분리하여 제2항의 공동 배분과 중복되지 않게 함
- 해석 선택 [modelingAssumption] 사람의 상속분에 의한다 → 해당 피대습자의 상속분을 배분 기준으로 지정 (다른 피대습자의 몫과 상속재산 전체를 이 명단의 분모에 포함하지 않음)
- 대조 항목 ‘제1001조’ → `/pre/args/0/args/0` = `descendants_take_predecessor_rank` · 검토 대기
- 대조 항목 ‘사람의 상속분에 의한다’ → `/conclusions/0/args/0` = `limited_to_predecessor_share` · 검토 대기

## RULE-CIVIL-1010-1-SOLE · 제5편 제1장 제1010조 제1항 (대습상속분) — 배우자 없이 단독으로 대습하는 직계비속의 몫

> ① 제1001조에 의하여 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람에 갈음하여 상속인이 된 사람의 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분에 의한다.

원문 CIVIL-ART-1010-1 · SHA-256 86a5b4b5b4e10cbe9b61d55b897dc6751307c83136f476f9b0c484b83965d76b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1010-1
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-1010-1의 지지 경로로 성립한 판단 (제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor)) 그리고 (명단 civilSubstitutes의 ["descendant"] 소속 인원 = 1(scalar) 그리고 명단 civilSubstitutes의 ["spouse"] 소속 인원 = 0(scalar)))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["descendant",1],["spouse",1]]
- 도출 제도적 사실 sole_descendant_takes_predecessor_share(civilSubstitutes, predecessor)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1010-1 · 외부 전제 불허
- 공통 원문 사유 제1항의 공통 배분 기준과 배우자가 없는 단독 직계비속의 구체적 지분을 분리하여 제2항의 공동 배분과 중복되지 않게 함
- 해석 선택 [modelingAssumption] 사람의 상속분에 의한다 → 적격 배우자 없이 직계비속 한 명만 확인되면 피대습자 몫의 전부를 표시 (단독 대습의 분모는 해당 가지이며 상속재산 전체의 지분은 별도 계산)
- 대조 항목 ‘제1001조’ → `/pre/args/0/args/0` = `RULE-CIVIL-1010-1` · 검토 대기
- 대조 항목 ‘사람의 상속분에 의한다’ → `/conclusions/0/args/0` = `sole_descendant_takes_predecessor_share` · 검토 대기

## RULE-CIVIL-1010-2 · 제5편 제1장 제1010조 제2항 (대습상속분) — 피대습자의 몫 안에서 직계비속 또는 배우자의 대습상속분

> ② 전항의 경우에 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람의 직계비속이 수인인 때에는 그 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분의 한도에서 제1009조에 의하여 이를 정한다. 제1003조제2항의 경우에도 또한 같다.

원문 CIVIL-ART-1010-2 · SHA-256 d32d552e7f6da1b382505540efd73b817a68b326bb85c5b4611d14e52a0ad5ee

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1010-1, RULE-CIVIL-1003-2, RULE-CIVIL-1009-1, RULE-CIVIL-1009-2
- 적용 기준 successionOpeningDate · 2026-03-17부터 (종료일 미정)
- 요건 ((제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor) 그리고 (명단 civilSubstitutes의 ["descendant"] 소속 인원 ≥ 2(scalar) 그리고 (명단 civilSubstitutes의 ["spouse"] 소속 인원 = 0(scalar) 또는 (기준일(successionOpeningDate)이 predecessorDeathDate의 익일 0시 이후(해당 시각 포함) 또는 (predecessorDeathDate이(가) successionOpeningDate 당일 또는 그 이전 그리고 (successionOpeningDate이(가) predecessorDeathDate 당일 또는 그 이전 그리고 같은 날 피대습자가 상속개시보다 먼저 사망했음 (predecessorDiedEarlierSameDay · 증명도 highProbability · 부담 heir · 역할 constitutive))))))) 또는 제도적 사실 predeceased_spouse_substitutes(civilSubstitutes, predecessor))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["descendant",2],["spouse",3]]
- 도출 제도적 사실 relative_shares_within_predecessor_share(civilSubstitutes, predecessor)
- 판단 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1010-1 · 외부 전제 불허
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 predeceased_spouse_substitutes(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1003-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제1009조에 의하여 → 직계비속에게 균분하고 공동상속하는 배우자에게 5할 가산 (제1009조와 같은 비율을 피대습자 한 사람의 몫에만 적용하고 전체 재산 지분으로 환산하지 않음)
- 해석 선택 [modelingAssumption] 제1003조제2항의 경우에도 또한 같다 → 배우자 경로는 직계비속의 수와 무관하게 적용 (배우자와 직계비속 한 명의 공동상속 및 배우자 단독상속을 모두 포함)
- 대조 항목 ‘상속분의 한도’ → `/pre/args/0/args/0/args/0/args/0` = `limited_to_predecessor_share` · 검토 대기
- 대조 항목 ‘직계비속이 수인’ → `/pre/args/0/args/1/args/0/args/2/args/0` = `2` · 검토 대기
- 대조 항목 ‘제1009조’ → `/roster/weights` = `[["descendant",2],["spouse",3]]` · 검토 대기
- 대조 항목 ‘제1003조제2항의 경우에도 또한 같다’ → `/pre/args/1/args/0/args/0` = `predeceased_spouse_substitutes` · 검토 대기

## RULE-CIVIL-ADD-21454-2 · 부칙 <법률 제21454호, 2026. 3. 17.> 제2조 (상속권 상실 선고 등에 관한 적용례) — 시행 전 개시된 상속에 대한 상속권 상실 관련 개정규정의 적용

> 제1008조 단서의 개정규정은 2024년 4월 25일 이후 상속이 개시되는 경우에 대해서도 적용하고, 제1004조의2의 개정규정은 2024년 4월 25일 이후 상속이 개시되는 경우로서 이 법 시행 전에 같은 조 제1항 각 호 또는 제3항 각 호에 해당하는 행위가 있었던 경우에 대해서도 적용한다. 제1001조 및 제1010조의 개정규정 중 제1004조의2에 관한 부분도 같다.

원문 CIVIL-ADD-21454-2 · SHA-256 7d0fd026a8446073a092aec7cd76341275b65723ab337a01c7f3deab06a4d321

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (2024-04-25 ≤ successionOpeningDate 그리고 (부정(2026-03-17 ≤ successionOpeningDate) 그리고 (부정(2026-03-17 ≤ civilLossConductDate) 그리고 법률 판단 기록된 행위가 제1004조의2 제1항 각 호 또는 제3항 각 호의 행위에 해당하는가 (CIVIL-SLOT-LOSS-CONDUCT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 earlier_succession_loss_provisions_apply(estate, predecessor, lossConduct)
- 해석 선택 [modelingAssumption] 제1001조 및 제1010조 → 시행 전에 개시된 상속 중 제1004조의2 관련 부분에 한정 (시행 후 개시 사건은 본문 경로가 처리하며 제1008조 단서와 다른 대습 사유를 포함하지 않음)
- 해석 선택 [modelingAssumption] 해당하는 행위 → 해당 피대습자가 실제로 한 행위의 일자와 각 호 해당성에 관한 법률상 평가를 독립적으로 확인 (행위 일자로 법률상 평가를 대체하거나 행위가 각 호에 해당한다는 이유만으로 상속권 상실을 추론하지 않음)
- 대조 항목 ‘2024년 4월 25일 이후’ → `/pre/args/0/args/0/dayLE/earlier/fixed/date` = `2024-04-25` · 검토 대기
- 대조 항목 ‘이 법 시행 전에’ → `/pre/args/1/args/1/args/0/args/0/args/0/dayLE/earlier/fixed/date` = `2026-03-17` · 검토 대기
- 대조 항목 ‘해당하는 행위’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-LOSS-CONDUCT` · 검토 대기

## RULE-CIVIL-1001-LOSS-PRIOR · 제5편 제1장 제1001조 (대습상속) — 부칙에 따라 상속권 상실자의 순위를 갈음하는 직계비속

> 전조제1항제1호와 제3호에 의하여 상속인이 될 직계비속 또는 형제자매가 상속개시전에 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 때에는 그 직계비속이 사망하거나 상속인이 되지 못한 사람의 순위에 갈음하여 상속인이 된다.

원문 CIVIL-ART-1001 · SHA-256 97e9444de7372293bafde6a9172c5426ef9e595a26d70dc0654f7ea4b9fc68a0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-ADD-21454-2
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-ADD-21454-2의 지지 경로로 성립한 판단 (제도적 사실 earlier_succession_loss_provisions_apply(estate, predecessor, lossConduct)) 그리고 ((successionOpeningDate 기준 0~0개월 전 구간에 successionOpeningDate 발생(평가일까지) 그리고 ((피상속인의 직계비속으로서 상속할 사람이었음 (wouldInheritAsDescendant · 증명도 highProbability · 부담 heir · 역할 constitutive) 또는 피상속인의 형제자매로서 상속할 사람이었음 (wouldInheritAsSibling · 증명도 highProbability · 부담 heir · 역할 constitutive)) 그리고 명단이 해당 피대습자 한 사람의 직계비속과 배우자에 한정됨 (substitutesSameBranch · 증명도 highProbability · 부담 heir · 역할 constitutive))) 그리고 (제1004조의2에 따라 상속인이 되지 못함 (predecessorLostRight1004_2 · 증명도 highProbability · 부담 heir · 역할 constitutive) 그리고 명단 civilSubstitutes의 ["descendant"] 소속 인원 ≥ 1(scalar))))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 []
- 도출 제도적 사실 earlier_loss_substitution(civilSubstitutes, predecessor)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 earlier_succession_loss_provisions_apply(estate, predecessor, lossConduct) · 도출 후보 RULE-CIVIL-ADD-21454-2 · 외부 전제 불허
- 공통 원문 사유 본문의 일반 경로와 부칙 제2조가 적용되는 시행 전 상속의 경로를 구분함
- 해석 선택 [modelingAssumption] 제1004조의2 → 적용례와 해당 사람의 상속권 상실을 모두 요구 (선사망과 제1004조 결격은 이 적용례의 요건에 갈음하지 못함)
- 대조 항목 ‘제1004조의2’ → `/pre/args/0/args/0` = `RULE-CIVIL-ADD-21454-2` · 검토 대기
- 대조 항목 ‘상속인이 되지 못한 때’ → `/pre/args/1/args/1/args/0/args/0` = `predecessorLostRight1004_2` · 검토 대기

## RULE-CIVIL-1010-1-LOSS-PRIOR · 제5편 제1장 제1010조 제1항 (대습상속분) — 시행 전 개시된 상속에서 상속권 상실자의 몫에 의한 배분

> ① 제1001조에 의하여 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람에 갈음하여 상속인이 된 사람의 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분에 의한다.

원문 CIVIL-ART-1010-1 · SHA-256 86a5b4b5b4e10cbe9b61d55b897dc6751307c83136f476f9b0c484b83965d76b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1001-LOSS-PRIOR, RULE-CIVIL-ADD-21454-2
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 RULE-CIVIL-1001-LOSS-PRIOR의 지지 경로로 성립한 판단 (제도적 사실 earlier_loss_substitution(civilSubstitutes, predecessor))
- 예외 없음
- 도출 제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 earlier_loss_substitution(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1001-LOSS-PRIOR · 외부 전제 불허
- 공통 원문 사유 본문의 일반 경로와 부칙 제2조가 적용되는 시행 전 상속의 경로를 구분함
- 해석 선택 [modelingAssumption] 사람의 상속분에 의한다 → 해당 피대습자의 상속분을 배분 기준으로 지정 (다른 피대습자의 몫과 상속재산 전체를 이 명단의 분모에 포함하지 않음)
- 대조 항목 ‘제1001조’ → `/pre/args/0` = `RULE-CIVIL-1001-LOSS-PRIOR` · 검토 대기
- 대조 항목 ‘사람의 상속분에 의한다’ → `/conclusions/0/args/0` = `earlier_loss_predecessor_limit` · 검토 대기

## RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR · 제5편 제1장 제1010조 제1항 (대습상속분) — 시행 전 상속에서 단독으로 대습하는 직계비속의 몫

> ① 제1001조에 의하여 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람에 갈음하여 상속인이 된 사람의 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분에 의한다.

원문 CIVIL-ART-1010-1 · SHA-256 86a5b4b5b4e10cbe9b61d55b897dc6751307c83136f476f9b0c484b83965d76b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1010-1-LOSS-PRIOR
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-1010-1-LOSS-PRIOR의 지지 경로로 성립한 판단 (제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor)) 그리고 (명단 civilSubstitutes의 ["descendant"] 소속 인원 = 1(scalar) 그리고 명단 civilSubstitutes의 ["spouse"] 소속 인원 = 0(scalar)))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["descendant",1],["spouse",1]]
- 도출 제도적 사실 earlier_loss_sole_share(civilSubstitutes, predecessor)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1010-1-LOSS-PRIOR · 외부 전제 불허
- 공통 원문 사유 제1항의 공통 배분 기준과 배우자가 없는 단독 직계비속의 구체적 지분을 분리하여 제2항의 공동 배분과 중복되지 않게 함
- 해석 선택 [modelingAssumption] 사람의 상속분에 의한다 → 적격 배우자 없이 직계비속 한 명만 확인되면 피대습자 몫의 전부를 표시 (단독 대습의 분모는 해당 가지이며 상속재산 전체의 지분은 별도 계산)
- 대조 항목 ‘상속분에 의한다’ → `/pre/args/0/args/0` = `RULE-CIVIL-1010-1-LOSS-PRIOR` · 검토 대기
- 대조 항목 ‘상속인이 된 사람’ → `/conclusions/0/args/0` = `earlier_loss_sole_share` · 검토 대기

## RULE-CIVIL-1010-2-LOSS-PRIOR · 제5편 제1장 제1010조 제2항 (대습상속분) — 시행 전 상속에서 상속권 상실자의 직계비속 사이의 배분

> ② 전항의 경우에 사망하거나 제1004조 또는 제1004조의2에 따라 상속인이 되지 못한 사람의 직계비속이 수인인 때에는 그 상속분은 사망하거나 상속인이 되지 못한 사람의 상속분의 한도에서 제1009조에 의하여 이를 정한다. 제1003조제2항의 경우에도 또한 같다.

원문 CIVIL-ART-1010-2 · SHA-256 d32d552e7f6da1b382505540efd73b817a68b326bb85c5b4611d14e52a0ad5ee

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 heir
- 참조 RULE-CIVIL-1010-1-LOSS-PRIOR, RULE-CIVIL-1009-1
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (RULE-CIVIL-1010-1-LOSS-PRIOR의 지지 경로로 성립한 판단 (제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor)) 그리고 (명단 civilSubstitutes의 ["descendant"] 소속 인원 ≥ 2(scalar) 그리고 명단 civilSubstitutes의 ["spouse"] 소속 인원 = 0(scalar)))
- 예외 없음
- 명단 civilSubstitutes · 분류 ["descendant","spouse"] · 단일 구성원 분류 ["spouse"] · 지분 가중치 [["descendant",2],["spouse",3]]
- 도출 제도적 사실 earlier_loss_descendant_shares(civilSubstitutes, predecessor)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor) · 도출 후보 RULE-CIVIL-1010-1-LOSS-PRIOR · 외부 전제 불허
- 공통 원문 사유 본문의 일반 경로와 부칙 제2조가 적용되는 시행 전 상속의 경로를 구분함
- 해석 선택 [modelingAssumption] 직계비속이 수인 → 상실자의 직계비속만 확인된 가지 안에서 균분 (배우자 자격은 이 적용례에서 추론하지 않고 배우자를 포함한 명부의 계산은 유보)
- 대조 항목 ‘직계비속이 수인’ → `/pre/args/1/args/0/args/2/args/0` = `2` · 검토 대기
- 대조 항목 ‘상속분의 한도’ → `/pre/args/0/args/0` = `RULE-CIVIL-1010-1-LOSS-PRIOR` · 검토 대기

## RULE-CIVIL-4-1960 · 제1편 제2장 제1절 제4조(성년기) — 성년기 도달의 종전 기준

> 만20세로 성년이 된다.

원문 CIVIL-ART-4-1960 · SHA-256 7b1385db0588f2c58cc85d04a52da5f7708c63ac8e3d8ed70f23ad4d9611c11e

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 1960-01-01부터 2013-07-01까지 (종료일 제외)
- 요건 (civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 completedCivilAgeAtAct(scalar) ≥ 20(scalar))
- 예외 없음
- 도출 제도적 사실 civil_age_majority(declarant, civilAct)
- 해석 선택 [modelingAssumption] 만20세 → 행위일에 이미 완성한 연수를 입력 (조회일의 연령과 구별하고 생년월일 계산은 별도 확인)
- 대조 항목 ‘20세’ → `/pre/args/1/args/2/args/0` = `20` · 검토 대기
- 대조 항목 ‘성년’ → `/conclusions/0/args/0` = `civil_age_majority` · 검토 대기

## RULE-CIVIL-4-2013 · 제1편 제2장 제1절 제4조(성년) — 성년 도달 기준

> 사람은 19세로 성년에 이르게 된다.

원문 CIVIL-ART-4-2013 · SHA-256 01afc46e3b228ff24dc5062d238cf74a0b7cbe1676a1f039b43aabcdb2ac175b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 (civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 completedCivilAgeAtAct(scalar) ≥ 19(scalar))
- 예외 없음
- 도출 제도적 사실 civil_age_majority(declarant, civilAct)
- 해석 선택 [modelingAssumption] 19세 → 행위일에 이미 완성한 연수를 입력 (개정 시행일 당일부터 새 연령을 적용)
- 대조 항목 ‘19세’ → `/pre/args/1/args/2/args/0` = `19` · 검토 대기
- 대조 항목 ‘성년’ → `/conclusions/0/args/0` = `civil_age_majority` · 검토 대기

## RULE-CIVIL-826_2 · 제4편 제3장 제4절 제1관 제826조의2(성년의제) — 혼인에 따른 성년의제

> 미성년자가 혼인을 한 때에는 성년자로 본다.

원문 CIVIL-ART-826_2 · SHA-256 778919cd238bbcf0975c9adf9fde61b3a6d12c93ceb141495ab9c0b4fa278d8a

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 (civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 행위 당시까지 미성년자로서 유효한 혼인을 함 (validMarriageAsMinorByAct · 부담 counterparty))
- 예외 없음
- 도출 제도적 사실 civil_deemed_majority(declarant, civilAct)
- 간주 미성년자의 혼인에 의한 민사상 성년의제
- 해석 선택 [modelingAssumption] 혼인을 한 때 → 혼인의 성립과 시점은 별도 확인 (혼인의 유효성이나 같은 날의 선후를 날짜만으로 추론하지 않음)
- 대조 항목 ‘혼인’ → `/pre/args/1/args/0` = `validMarriageAsMinorByAct` · 검토 대기
- 대조 항목 ‘성년자로 본다’ → `/conclusions/0/args/0` = `civil_deemed_majority` · 검토 대기

## RULE-CIVIL-6 · 제1편 제2장 제1절 제6조(처분을 허락한 재산) — 처분 허락 범위 안의 독자 처분

> 법정대리인이 범위를 정하여 처분을 허락한 재산은 미성년자가 임의로 처분할 수 있다.

원문 CIVIL-ART-6 · SHA-256 07278fa0ee263decb8672a804e8cf08e2ba9cef75c0ea44fe6b3c692d0fc72fc

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 ((civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 (completedCivilAgeAtAct(scalar) ≥ 0(scalar) 그리고 (부정(제도적 사실 civil_age_majority(declarant, civilAct)) 그리고 부정(제도적 사실 civil_deemed_majority(declarant, civilAct))))) 그리고 (행위 당시 법정대리인이 해당 재산의 처분을 허락한 사실 (dispositionPermissionAtAct · 증명도 highProbability · 부담 counterparty) 그리고 (미결 판단 법정대리인이 허락한 내용과 미성년자가 한 처분에 관해 주장한 사실이 있음 (CIVIL-SLOT-DISPOSITION-SCOPE-FACTS · highProbability · 부담 counterparty) 그리고 법률 판단 그 처분이 허락 범위에 속하는가 (CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 independent_disposition(declarant, civilAct)
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 civil_age_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-4-1960, RULE-CIVIL-4-2013 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 civil_deemed_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-826_2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 범위를 정하여 → 행위 당시 처분 허락의 존재와 해당 행위가 그 허락의 범위에 드는지를 분리함 (재산의 동일성과 허락의 존속은 외부 확인하고 범위 판단은 상대방 부담의 고도 개연성 슬롯에 둠)
- 대조 항목 ‘처분을 허락한 재산’ → `/pre/args/1/args/0/args/0` = `dispositionPermissionAtAct` · 검토 대기
- 대조 항목 ‘범위를 정하여’ → `/pre/args/1/args/1/args/0/args/0` = `CIVIL-SLOT-DISPOSITION-SCOPE-FACTS` · 검토 대기
- 대조 항목 ‘범위를 정하여’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-DISPOSITION-SCOPE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘임의로 처분’ → `/conclusions/0/args/0` = `independent_disposition` · 검토 대기

## RULE-CIVIL-5-1 · 제1편 제2장 제1절 제5조 제1항 (미성년자의 능력) — 미성년자 법률행위의 동의 요건

> ①미성년자가 법률행위를 함에는 법정대리인의 동의를 얻어야 한다. 그러나 권리만을 얻거나 의무만을 면하는 행위는 그러하지 아니하다.

원문 CIVIL-ART-5-1 · SHA-256 6eca6c2334268b166624e12d3a2042070da0008adcbca33f025dbbaf3c72e4be

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 declarant
- 참조 RULE-CIVIL-6, RULE-CIVIL-826_2
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 (civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 (completedCivilAgeAtAct(scalar) ≥ 0(scalar) 그리고 (부정(제도적 사실 civil_age_majority(declarant, civilAct)) 그리고 부정(제도적 사실 civil_deemed_majority(declarant, civilAct)))))
- 예외 (권리만을 얻는 행위 (onlyAcquiresRights · 부담 counterparty) 또는 (의무만을 면하는 행위 (onlyReleasedFromDuty · 부담 counterparty) 또는 제도적 사실 independent_disposition(declarant, civilAct)))
- 도출 제도적 사실 representative_consent_required(declarant, civilAct)
- 판단 참조 /pre/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 civil_age_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-4-1960, RULE-CIVIL-4-2013 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 civil_deemed_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-826_2 · 외부 전제 불허
- 판단 참조 /exc/args/1/args/1 (부정) · 제도적 사실 independent_disposition(declarant, civilAct) · 도출 후보 RULE-CIVIL-6 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 동의를 얻어야 → 제6조의 허락 범위에서는 개별 동의 요구를 제외 (별도 영업 허락 등 다른 특칙이 없는 본인의 행위만 심사)
- 대조 항목 ‘권리만을 얻거나’ → `/exc/args/0/args/0` = `onlyAcquiresRights` · 검토 대기
- 대조 항목 ‘의무만을 면하는’ → `/exc/args/1/args/0/args/0` = `onlyReleasedFromDuty` · 검토 대기
- 대조 항목 ‘동의’ → `/conclusions/0/args/0` = `representative_consent_required` · 검토 대기

## RULE-CIVIL-5-2 · 제1편 제2장 제1절 제5조 제2항 (미성년자의 능력) — 동의를 받지 않은 미성년자 행위의 취소 가능성

> ②전항의 규정에 위반한 행위는 취소할 수 있다.

원문 CIVIL-ART-5-2 · SHA-256 60fef579f159645d6b95dfb255aab712535eee28b4393c3083e040cca52124ac

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 declarant
- 참조 RULE-CIVIL-5-1
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 (제도적 사실 representative_consent_required(declarant, civilAct) 그리고 부정(행위 당시 유효한 법정대리인의 동의 (representativeConsentAtAct · 부담 counterparty)))
- 예외 없음
- 도출 제도적 사실 voidable_for_minor_consent(civilAct)
- 도출 제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 representative_consent_required(declarant, civilAct) · 도출 후보 RULE-CIVIL-5-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 취소할 수 있다 → 행위 당시의 동의 흠결을 출전과 함께 취소 원인으로 표시 (권능과 도달은 제140조와 제142조에서 확인하고 추인 및 기간 경과는 별도 입력)
- 해석 선택 [modelingAssumption] 전항의 규정에 위반 → 동의와 동의 요건을 없애는 사정의 증명 위험을 상대방에 배정 (미성년을 원인으로 취소를 주장하는 본인과 다투는 상황의 모형 가정이며 미입력은 미정으로 유지)
- 대조 항목 ‘전항’ → `/pre/args/0/args/0/args/0` = `representative_consent_required` · 검토 대기
- 대조 항목 ‘위반’ → `/pre/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/0/args/0` = `voidable_for_minor_consent` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/1/args/1/6` = `MINOR` · 검토 대기

## RULE-CIVIL-17-1 · 제1편 제2장 제1절 제17조 제1항 (제한능력자의 속임수) — 미성년자의 행위능력에 관한 속임수

> ① 제한능력자가 속임수로써 자기를 능력자로 믿게 한 경우에는 그 행위를 취소할 수 없다.

원문 CIVIL-ART-17-1 · SHA-256 88344ea0385fc4db5d60b30a430949992dead6a91063837d37bd4003ba700f8a

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 ((civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 (completedCivilAgeAtAct(scalar) ≥ 0(scalar) 그리고 (부정(제도적 사실 civil_age_majority(declarant, civilAct)) 그리고 부정(제도적 사실 civil_deemed_majority(declarant, civilAct))))) 그리고 (미결 판단 제한능력자의 말이나 행동으로 상대방이 행위능력이 있다고 믿었음 (CIVIL-SLOT-CAPACITY-TRICK-FACTS · highProbability · 부담 counterparty) 그리고 법률 판단 그 믿음을 일으킨 수단이 제17조제1항의 속임수인가 (CIVIL-SLOT-CAPACITY-TRICK-ASSESSMENT · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 capacity_trick_precludes_rescission(declarant, civilAct)
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 civil_age_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-4-1960, RULE-CIVIL-4-2013 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 civil_deemed_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-826_2 · 외부 전제 불허
- 적용 배제 RULE-CIVIL-5-2 · lexSpecialis
- 해석 선택 [modelingAssumption] 그 행위를 취소할 수 없다 → 미성년을 이유로 한 취소만 제한 (착오 또는 사기에 의한 별도 취소 경로에 전파하지 않음)
- 대조 항목 ‘능력자로 믿게’ → `/pre/args/1/args/0/args/0` = `CIVIL-SLOT-CAPACITY-TRICK-FACTS` · 검토 대기
- 대조 항목 ‘능력자로 믿게’ → `/pre/args/1/args/1/args/0` = `CIVIL-SLOT-CAPACITY-TRICK-ASSESSMENT` · 검토 대기
- 대조 항목 ‘취소할 수 없다’ → `/overrides/0/target` = `RULE-CIVIL-5-2` · 검토 대기

## RULE-CIVIL-17-2 · 제1편 제2장 제1절 제17조 제2항 (제한능력자의 속임수) — 미성년자의 법정대리인 동의에 관한 속임수

> ② 미성년자나 피한정후견인이 속임수로써 법정대리인의 동의가 있는 것으로 믿게 한 경우에도 제1항과 같다.

원문 CIVIL-ART-17-2 · SHA-256 c9058bfa742c471fa608907a67f0ef44ad978fa1d8afae64374d4cb03a90d8c7

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 counterparty
- 적용 기준 civilActDate · 2013-07-01부터 (종료일 미정)
- 요건 ((civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지) 그리고 (completedCivilAgeAtAct(scalar) ≥ 0(scalar) 그리고 (부정(제도적 사실 civil_age_majority(declarant, civilAct)) 그리고 부정(제도적 사실 civil_deemed_majority(declarant, civilAct))))) 그리고 (미결 판단 미성년자나 피한정후견인의 말이나 행동으로 상대방이 법정대리인의 동의가 있다고 믿었음 (CIVIL-SLOT-CONSENT-TRICK-FACTS · highProbability · 부담 counterparty) 그리고 법률 판단 그 믿음을 일으킨 수단이 제17조제2항의 속임수인가 (CIVIL-SLOT-CONSENT-TRICK-ASSESSMENT · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 consent_trick_precludes_rescission(declarant, civilAct)
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 civil_age_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-4-1960, RULE-CIVIL-4-2013 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 civil_deemed_majority(declarant, civilAct) · 도출 후보 RULE-CIVIL-826_2 · 외부 전제 불허
- 적용 배제 RULE-CIVIL-5-2 · lexSpecialis
- 해석 선택 [modelingAssumption] 제1항과 같다 → 동의가 있다고 믿게 한 경우도 같은 취소 근거만 배제 (미성년자 부분만 이식하고 피한정후견인은 제외)
- 대조 항목 ‘동의가 있는 것으로 믿게’ → `/pre/args/1/args/0/args/0` = `CIVIL-SLOT-CONSENT-TRICK-FACTS` · 검토 대기
- 대조 항목 ‘동의가 있는 것으로 믿게’ → `/pre/args/1/args/1/args/0` = `CIVIL-SLOT-CONSENT-TRICK-ASSESSMENT` · 검토 대기
- 대조 항목 ‘제1항과 같다’ → `/overrides/0/target` = `RULE-CIVIL-5-2` · 검토 대기

## RULE-CIVIL-ADD-10429-1 · 부칙 <법률 제10429호, 2011. 3. 7.> 제1조 (시행일) — 법률 제10429호 시행

> 이 법은 2013년 7월 1일부터 시행한다.

원문 CIVIL-ADD-10429-1 · SHA-256 d8700729aeb0b11d209e2757472c65380c628af49007fb79b6ffaeabdd786c5b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 person
- 적용 기준 asOf · 2013-07-01부터 (종료일 미정)
- 요건 0(scalar) = 0(scalar)
- 예외 없음
- 도출 제도적 사실 civil_10429_commenced()
- 해석 선택 [modelingAssumption] 2013년 7월 1일부터 → 시행일 당일부터 날짜별 적용 규칙에 포함함 (시행일은 법률에서 정한 고정일이므로 사건 입력으로 변경하지 않음)
- 대조 항목 ‘2013년 7월 1일부터’ → `/commitments/0/choice` = `시행일 당일부터 날짜별 적용 규칙에 포함함` · 검토 대기
- 대조 항목 ‘시행한다’ → `/conclusions/0/args/0` = `civil_10429_commenced` · 검토 대기

## RULE-CIVIL-ADD-10429-2-1 · 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제1항 (금치산자 등에 관한 경과조치) — 종전 금치산·한정치산 규정의 적용

> ① 이 법 시행 당시 이미 금치산 또는 한정치산의 선고를 받은 사람에 대하여는 종전의 규정을 적용한다.

원문 CIVIL-ADD-10429-2-1 · SHA-256 21a361599095b9d771cd19ecbbbe59f40e2d4e428a7295aeffdadb4dec60dd93

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 person
- 참조 RULE-CIVIL-ADD-10429-1, RULE-CIVIL-ADD-10429-2-2-EVENT, RULE-CIVIL-ADD-10429-2-2-5Y
- 적용 기준 asOf · 2013-07-01부터 (종료일 미정)
- 요건 ((제도적 사실 civil_10429_commenced() 그리고 (시행 당시 종전 금치산 선고의 효력이 있었음 (interdictedAt10429Commencement) 또는 시행 당시 종전 한정치산 선고의 효력이 있었음 (quasiInterdictedAt10429Commencement))) 그리고 부정((제도적 사실 civil_10429_guardianship_event(person) 또는 제도적 사실 civil_10429_five_years_elapsed())))
- 예외 없음
- 도출 제도적 사실 civil_10429_former_rules_apply(person)
- 판단 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 civil_10429_commenced() · 도출 후보 RULE-CIVIL-ADD-10429-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/0 (부정) · 제도적 사실 civil_10429_guardianship_event(person) · 도출 후보 RULE-CIVIL-ADD-10429-2-2-EVENT · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1 (부정) · 제도적 사실 civil_10429_five_years_elapsed() · 도출 후보 RULE-CIVIL-ADD-10429-2-2-5Y · 외부 전제 불허
- 해석 선택 [modelingAssumption] 이미 금치산 또는 한정치산의 선고를 받은 사람 → 시행 당시 효력이 있는 종전 선고를 확인함 (선고 청구와 이미 효력을 잃은 선고를 제외함)
- 해석 선택 [modelingAssumption] 종전의 규정을 적용한다 → 제2항의 실효 사유가 없을 때에만 계속 적용을 확인함 (후견 개시나 선임이 미정일 때 절차 종결만으로 부존재를 인정하지 않음)
- 대조 항목 ‘금치산’ → `/pre/args/0/args/1/args/0/args/0` = `interdictedAt10429Commencement` · 검토 대기
- 대조 항목 ‘한정치산’ → `/pre/args/0/args/1/args/1/args/0` = `quasiInterdictedAt10429Commencement` · 검토 대기
- 대조 항목 ‘종전의 규정을 적용한다’ → `/conclusions/0/args/0` = `civil_10429_former_rules_apply` · 검토 대기

## RULE-CIVIL-ADD-10429-2-2-EVENT · 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) — 시행 후 최초 후견 개시 또는 임의후견감독인 선임

> ② 제1항의 금치산자 또는 한정치산자에 대하여 이 법에 따라 성년후견, 한정후견, 특정후견이 개시되거나 임의후견감독인이 선임된 경우 또는 이 법 시행일부터 5년이 경과한 때에는 그 금치산 또는 한정치산의 선고는 장래를 향하여 그 효력을 잃는다.

원문 CIVIL-ADD-10429-2-2 · SHA-256 2c751af279ff5204642fb46f6e04523350eadfef359a442a5624f2c462bc8e68

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 person
- 참조 RULE-CIVIL-ADD-10429-1
- 적용 기준 civil10429FirstEventDate · 2013-07-01부터 (종료일 미정)
- 요건 (제도적 사실 civil_10429_commenced() 그리고 ((성년후견 개시 (civil10429AdultGuardianship) 또는 (한정후견 개시 (civil10429LimitedGuardianship) 또는 (특정후견 개시 (civil10429SpecificGuardianship) 또는 임의후견감독인 선임 (civil10429SupervisorAppointed)))) 그리고 civil10429FirstEventDate 기준 0~0개월 전 구간에 civil10429FirstEventDate 발생(평가일까지)))
- 예외 없음
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 제도적 사실 civil_10429_guardianship_event(person)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 civil_10429_commenced() · 도출 후보 RULE-CIVIL-ADD-10429-1 · 외부 전제 불허
- 공통 원문 사유 제2항에서 후견 개시·감독인 선임과 시행 후 5년 경과를 각각의 기준일에 검사하고 장래 실효 판단에서 결합함
- 해석 선택 [modelingAssumption] 이 법에 따라 → 시행일 이후 같은 사람에게 처음 발생한 해당 사건의 종류와 일자를 확인함 (시행 전 사건은 이 법에 따른 사유가 될 수 없으며 개시·선임일 당일부터 반영함)
- 대조 항목 ‘성년후견’ → `/pre/args/1/args/0/args/0/args/0` = `civil10429AdultGuardianship` · 검토 대기
- 대조 항목 ‘한정후견’ → `/pre/args/1/args/0/args/1/args/0/args/0` = `civil10429LimitedGuardianship` · 검토 대기
- 대조 항목 ‘특정후견’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0` = `civil10429SpecificGuardianship` · 검토 대기
- 대조 항목 ‘임의후견감독인’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0` = `civil10429SupervisorAppointed` · 검토 대기
- 대조 항목 ‘개시되거나’ → `/pre/args/1/args/1/args/0/window/event` = `civil10429FirstEventDate` · 검토 대기

## RULE-CIVIL-ADD-10429-2-2-5Y · 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치, 5년 경과 시점) — 시행일부터 5년 경과

> ② 제1항의 금치산자 또는 한정치산자에 대하여 이 법에 따라 성년후견, 한정후견, 특정후견이 개시되거나 임의후견감독인이 선임된 경우 또는 이 법 시행일부터 5년이 경과한 때에는 그 금치산 또는 한정치산의 선고는 장래를 향하여 그 효력을 잃는다.

원문 CIVIL-ADD-10429-2-2-5Y · SHA-256 2c751af279ff5204642fb46f6e04523350eadfef359a442a5624f2c462bc8e68

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 person
- 참조 RULE-CIVIL-ADD-10429-1
- 적용 기준 asOf · 2018-07-01부터 (종료일 미정)
- 요건 제도적 사실 civil_10429_commenced()
- 예외 없음
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 제도적 사실 civil_10429_five_years_elapsed()
- 판단 참조 /pre (긍정) · 제도적 사실 civil_10429_commenced() · 도출 후보 RULE-CIVIL-ADD-10429-1 · 외부 전제 불허
- 공통 원문 사유 제2항에서 후견 개시·감독인 선임과 시행 후 5년 경과를 각각의 기준일에 검사하고 장래 실효 판단에서 결합함
- 해석 선택 [modelingAssumption] 이 법 시행일부터 5년이 경과한 때 → 2013년 7월 1일 0시부터 5년이 지난 2018년 7월 1일 0시를 이 경로의 시작으로 둠 (시행 첫날을 포함하며 행위 기한의 휴일 연장 없이 효력이 바뀌는 고정일로 처리함)
- 대조 항목 ‘이 법 시행일부터 5년이 경과한 때’ → `/commitments/0/choice` = `2013년 7월 1일 0시부터 5년이 지난 2018년 7월 1일 0시를 이 경로의 시작으로 둠` · 검토 대기
- 대조 항목 ‘이 법 시행일부터’ → `/pre/args/0/args/0` = `civil_10429_commenced` · 검토 대기

## RULE-CIVIL-ADD-10429-2-2 · 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) — 종전 금치산·한정치산 선고의 장래 실효

> ② 제1항의 금치산자 또는 한정치산자에 대하여 이 법에 따라 성년후견, 한정후견, 특정후견이 개시되거나 임의후견감독인이 선임된 경우 또는 이 법 시행일부터 5년이 경과한 때에는 그 금치산 또는 한정치산의 선고는 장래를 향하여 그 효력을 잃는다.

원문 CIVIL-ADD-10429-2-2 · SHA-256 2c751af279ff5204642fb46f6e04523350eadfef359a442a5624f2c462bc8e68

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 person
- 참조 RULE-CIVIL-ADD-10429-2-1, RULE-CIVIL-ADD-10429-1, RULE-CIVIL-ADD-10429-2-2-EVENT, RULE-CIVIL-ADD-10429-2-2-5Y
- 적용 기준 asOf · 2013-07-01부터 (종료일 미정)
- 요건 ((제도적 사실 civil_10429_commenced() 그리고 (시행 당시 종전 금치산 선고의 효력이 있었음 (interdictedAt10429Commencement) 또는 시행 당시 종전 한정치산 선고의 효력이 있었음 (quasiInterdictedAt10429Commencement))) 그리고 (제도적 사실 civil_10429_guardianship_event(person) 또는 제도적 사실 civil_10429_five_years_elapsed()))
- 예외 없음
- 도출 제도적 사실 civil_10429_declaration_lapsed(person)
- 판단 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 civil_10429_commenced() · 도출 후보 RULE-CIVIL-ADD-10429-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 civil_10429_guardianship_event(person) · 도출 후보 RULE-CIVIL-ADD-10429-2-2-EVENT · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 civil_10429_five_years_elapsed() · 도출 후보 RULE-CIVIL-ADD-10429-2-2-5Y · 외부 전제 불허
- 공통 원문 사유 제2항에서 후견 개시·감독인 선임과 시행 후 5년 경과를 각각의 기준일에 검사하고 장래 실효 판단에서 결합함
- 해석 선택 [modelingAssumption] 장래를 향하여 → 기준일에 실효 사유가 이미 발생했는지만 확인함 (종전 규정의 부적용만으로 선고의 실효나 과거 행위의 효력 변동을 추론하지 않음)
- 대조 항목 ‘제1항의 금치산자 또는 한정치산자’ → `/pre/args/0/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘또는 이 법 시행일부터’ → `/pre/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘5년이 경과한 때’ → `/pre/args/1/args/1/args/0/args/0` = `civil_10429_five_years_elapsed` · 검토 대기
- 대조 항목 ‘장래를 향하여 그 효력을 잃는다’ → `/conclusions/0/args/0` = `civil_10429_declaration_lapsed` · 검토 대기

## RULE-CIVIL-768 · 제4편 제1장 제768조 (혈족의 정의) — 직계 또는 방계 혈족의 성립

> 자기의 직계존속과 직계비속을 직계혈족이라 하고 자기의 형제자매와 형제자매의 직계비속, 직계존속의 형제자매 및 그 형제자매의 직계비속을 방계혈족이라 한다.

원문 CIVIL-ART-768 · SHA-256 f962ad4fad1ecc93aa18a7b602b422ed72718746ee197f580ab1b122662d0954

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 self
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (상대방이 자기의 직계존속 (pathQuery/civilParent/forward) 또는 (상대방이 자기의 직계비속 (pathQuery/civilParent/reverse) 또는 자기와 상대방에게 공통의 직계존속이 있음 (pathQuery/civilParent/common)))
- 예외 없음
- 도출 제도적 사실 blood_relative(self, relative)
- 해석 선택 [modelingAssumption] 직계존속과 직계비속 → 기준일에 인정된 자녀에서 부모로의 관계를 한 세대 이상 따라감 (관계의 성립 자체를 별도로 확인하고 자기 자신을 제외함)
- 해석 선택 [modelingAssumption] 형제자매 → 부모 한 명 이상을 공유하면 형제자매이고 비직계 두 사람이 직계존속을 공유하면 방계로 봄 (공통 직계존속에서 두 갈래로 이어지는 경로로 형제자매와 양쪽의 직계비속을 포괄함)
- 대조 항목 ‘직계존속’ → `/pre/args/0/args/0` = `pathQuery/civilParent/forward` · 검토 대기
- 대조 항목 ‘직계비속’ → `/pre/args/1/args/0/args/0` = `pathQuery/civilParent/reverse` · 검토 대기
- 대조 항목 ‘형제자매’ → `/pre/args/1/args/1/args/0` = `pathQuery/civilParent/common` · 검토 대기

## RULE-CIVIL-770-1 · 제4편 제1장 제770조 제1항 (혈족의 촌수의 계산) — 직계혈족의 촌수 확인

> ①직계혈족은 자기로부터 직계존속에 이르고 자기로부터 직계비속에 이르러 그 세수를 정한다.

원문 CIVIL-ART-770-1 · SHA-256 3d9b2a3b693bccf717710349770db84cb815e98a031709d4d78830368b816e3f

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 self
- 참조 RULE-CIVIL-768
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (제도적 사실 blood_relative(self, relative) 그리고 ((상대방이 자기의 직계존속 (pathQuery/civilParent/forward) 그리고 bloodDegree(scalar) = pathQuery/civilParent/forwardDistance(scalar)) 또는 (상대방이 자기의 직계비속 (pathQuery/civilParent/reverse) 그리고 bloodDegree(scalar) = pathQuery/civilParent/reverseDistance(scalar))))
- 예외 없음
- 도출 제도적 사실 lineal_degree_matches(self, relative, bloodDegree)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 blood_relative(self, relative) · 도출 후보 RULE-CIVIL-768 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 그 세수를 정한다 → 직계 경로에서 부모와 자녀 사이를 1로 세고 최단 세수와 제시된 촌수를 비교함 (경로가 여럿이면 가장 가까운 관계 한 건만 확인함)
- 대조 항목 ‘직계혈족’ → `/pre/args/0/args/0/args/0` = `blood_relative` · 검토 대기
- 대조 항목 ‘직계존속’ → `/pre/args/1/args/0/args/1/args/2/args/0` = `pathQuery/civilParent/forwardDistance` · 검토 대기
- 대조 항목 ‘직계비속’ → `/pre/args/1/args/1/args/1/args/2/args/0` = `pathQuery/civilParent/reverseDistance` · 검토 대기

## RULE-CIVIL-770-2 · 제4편 제1장 제770조 제2항 (혈족의 촌수의 계산) — 방계혈족의 촌수 확인

> ②방계혈족은 자기로부터 동원의 직계존속에 이르는 세수와 그 동원의 직계존속으로부터 그 직계비속에 이르는 세수를 통산하여 그 촌수를 정한다.

원문 CIVIL-ART-770-2 · SHA-256 eef81ac371997e2371c2935aa71782f6edcfacd811d395e7483f7f9975fd6b7d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 민사 탄력 해석 · 주장자 self
- 참조 RULE-CIVIL-768
- 적용 기준 asOf · 2026-03-17부터 (종료일 미정)
- 요건 (제도적 사실 blood_relative(self, relative) 그리고 (부정((상대방이 자기의 직계존속 (pathQuery/civilParent/forward) 또는 상대방이 자기의 직계비속 (pathQuery/civilParent/reverse))) 그리고 (자기와 상대방에게 공통의 직계존속이 있음 (pathQuery/civilParent/common) 그리고 bloodDegree(scalar) = (pathQuery/civilParent/firstLeg(scalar) + pathQuery/civilParent/secondLeg(scalar)))))
- 예외 없음
- 도출 제도적 사실 collateral_degree_matches(self, relative, bloodDegree)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 blood_relative(self, relative) · 도출 후보 RULE-CIVIL-768 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 방계혈족 → 두 사람 사이에 직계 경로가 없을 때에만 공통 직계존속을 거친 경로를 사용함 (직계 관계에서 그보다 윗세대도 공유하는 경우의 중복을 막음)
- 해석 선택 [modelingAssumption] 통산하여 → 하나의 공통 직계존속까지 양쪽 세수를 더하고 가장 작은 합과 제시된 촌수를 비교함 (공통 직계존속별 합을 구분하고 여러 경로의 세수를 중복하여 합산하지 않음)
- 대조 항목 ‘방계혈족’ → `/pre/args/1/args/0/op` = `not` · 검토 대기
- 대조 항목 ‘동원의 직계존속’ → `/pre/args/1/args/1/args/0/args/0` = `pathQuery/civilParent/common` · 검토 대기
- 대조 항목 ‘통산하여’ → `/pre/args/1/args/1/args/1/args/2/op` = `add` · 검토 대기

# 주택임대차보호법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-HOUSING-LEASE · 모듈 statutes/housing_lease
- 입력 조건 폐기 입력 overdueRentMonths · 대체 입력 rentPeriodsInArrearsAtExpiry, maxRentPeriodsInArrearsByDemand
- 입력 조건 폐기 입력 fraudulentLease · 대체 입력 HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS, HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT
- 입력 조건 폐기 입력 agreedCompensation · 대체 입력 HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS, HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT
- 입력 조건 폐기 입력 unauthorizedSublease · 대체 입력 HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS, HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT
- 입력 조건 폐기 입력 grossNegligenceDamage · 대체 입력 HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS, HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT
- 입력 조건 폐기 입력 housingDestroyed · 대체 입력 HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS, HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT
- 입력 조건 폐기 입력 demolitionOrReconstruction · 대체 입력 HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS, HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT
- 입력 조건 폐기 입력 clauseViolatesHousingLeaseAct · 대체 입력 HL-SLOT-10-CONTRARY
- 입력 조건 폐기 입력 clauseUnfavorableToTenant · 대체 입력 HL-SLOT-10-UNFAVORABLE-FACTS, HL-SLOT-10-UNFAVORABLE-ASSESSMENT
- 입력 조건 HL-IC-RENT-RATIO-CONSISTENCY · currentRentWon에서 requestedRentWon까지 증감률 requestedIncreaseRatioPct의 오차 허용 범위 50bp
- 입력 조건 HL-IC-NON-NEGATIVE-VALUES · 음수 금지 currentRentWon, requestedRentWon, localOrdinanceCapBps, maxRentPeriodsInArrearsByDemand, rentPeriodsInArrearsAtExpiry, renewalUsedCount, monthsBeforeExpiry, monthsSinceLastIncrease, contractTermMonths, monthlyConvertedRentWon, actualDamagesWon
- 입력 조건 법률 판단 HL-SLOT-2-RESIDENTIAL의 전제 사실 housingUseDisputed
- 입력 조건 법률 판단 HL-SLOT-11-TEMPORARY의 전제 사실 housingUseDisputed
- 입력 조건 HL-IC-ART2-CHECK-LEASE-BASIS · 상세 입력 [agreedUseAndProfit, agreedRentPayment]과 요약 입력 [existingHousingLease]의 중복 경고
- 입력 조건 HL-IC-ART7-DATE-VS-MONTHS · 상세 입력 [lastRentAgreementOrIncreaseDate]과 요약 입력 [monthsSinceLastIncrease]의 중복 경고
- 입력 조건 HL-IC-17470-CHECK-CONTINUATION · 상세 입력 [leaseExpiryDate]과 요약 입력 [leaseContinuingAt17470]의 중복 경고
- 입력 조건 HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL · 상세 입력 [refusedUnderActualResidence]과 요약 입력 [renewedByDemand]의 중복 경고
- 입력 조건 HL-IC-ART6_3-CHECK-OBSERVATION-DATES · 상세 입력 [tenantDemandedRenewal]과 요약 입력 [renewedByDemand]의 중복 경고
- 입력 조건 HL-IC-ART6_3-DATE-VS-MONTHS · 상세 입력 [leaseExpiryDate, renewalDemandDate]과 요약 입력 [monthsBeforeExpiry]의 중복 경고
- 외부 전제로 허용하는 판단 제도적 사실 opposing_power(tenant, house)

## RULE-HL-2 · 제2조 — 주거용 건물의 임대차에 대한 보호법 적용

> 이 법은 주거용 건물(이하 “주택”이라 한다)의 전부 또는 일부의 임대차에 관하여 적용한다. 그 임차주택(賃借住宅)의 일부가 주거 외의 목적으로 사용되는 경우에도 또한 같다.

원문 HL-ART-2 · SHA-256 4b513e222e813d7b714acffe09c2bcca2c17f03c2b9136f8a95361a3aa611d8a

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-CIVIL-618, RULE-HL-11
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(existingHousingLease) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [(동일 당사자와 주택에 관해 이미 성립한 임대차가 별도 근거로 확인됨 (existingHousingLease) 또는 주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 lease_formed(tenant, landlord)], 그 밖에는 [부정(1(scalar) = 1(scalar))])], 그 밖에는 [주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment) 중 하나라도 기록에 있음 또는 판단(제도적 사실 lease_formed(tenant, landlord)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 lease_formed(tenant, landlord)], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(housingUseDisputed) 중 하나라도 기록에 있음]에 해당하면 [(부정(이번 임대차의 주거용 또는 일시사용 해당 여부가 쟁점임 (housingUseDisputed)) 또는 법률 판단 건물의 전부 또는 일부가 주거용이고 임차주택의 일부를 다른 용도로 사용하는 경우도 포함함 (HL-SLOT-2-RESIDENTIAL · 근거와 이유 필요))], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [동일 당사자와 주택에 관해 이미 성립한 임대차가 별도 근거로 확인됨 (existingHousingLease)]
- 예외 주 분기 선택 조건 [관찰(housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(이번 임대차의 주거용 또는 일시사용 해당 여부가 쟁점임 (housingUseDisputed) 그리고 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house))], 그 밖에는 [부정(1(scalar) = 1(scalar))]
- 도출 제도적 사실 housing_lease_act_applies(tenant, landlord, house)
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 lease_formed(tenant, landlord) · 도출 후보 RULE-CIVIL-618 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/2/args/1 (긍정) · 제도적 사실 lease_formed(tenant, landlord) · 도출 후보 RULE-CIVIL-618 · 외부 전제 불허
- 판단 참조 /exc/args/1/args/1 (부정) · 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house) · 도출 후보 RULE-HL-11 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임대차 → 종전 요약 입력은 주택임대차 사건을 전제함. 약정 자료가 주어지면 민법 제618조의 성립 또는 해당 주택의 독립된 기존 임대차 근거가 필요함 (이번 약정의 성립 여부와 승계 등의 이유로 이미 확인된 임대차를 구별하고 반대 자료가 있으면 추정하지 않음)
- 해석 선택 [openForPlane2] 주거용 건물 → 용도 심사를 명시적으로 요청하면 주거용 해당 여부와 일시사용 제외 사유를 독립적으로 심사함 (주거 외 겸용이나 기간만으로 적용 여부를 추단하지 않음)
- 대조 항목 ‘주거용 건물’ → `/conclusions/0/args/0` = `housing_lease_act_applies` · 검토 대기

## RULE-HL-11 · 제11조 — 명백한 일시사용 목적의 임대차 제외

> 이 법은 일시사용하기 위한 임대차임이 명백한 경우에는 적용하지 아니한다.

원문 HL-ART-11 · SHA-256 4c90d6d0651d7d866f6b1f8e827c41a0f3b9246e97d6870af6078794bf50e469

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 법률 판단 일시사용하기 위한 임대차임이 명백함 (HL-SLOT-11-TEMPORARY · 근거와 이유 필요)
- 예외 없음
- 도출 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house)
- 해석 선택 [openForPlane2] 일시사용하기 위한 임대차임이 명백한 경우 → 계약 목적을 토대로 명백한 일시사용에 해당하는지 별도의 법률 평가를 받음 (명백성을 증명도와 동일시하거나 단기라는 사실만으로 제외하지 않음)
- 대조 항목 ‘일시사용’ → `/conclusions/0/args/0` = `housing_lease_temporary_exclusion` · 검토 대기

## RULE-HL-3-1 · 제3조 제1항 — 대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)

> 임대차는 그 등기가 없는 경우에도 임차인이 주택의 인도와 주민등록을 마친 때에는 그 다음 날부터 제삼자에 대하여 효력이 생긴다. 이 경우 전입신고를 한 때에 주민등록이 된 것으로 본다.

원문 HL-ART-3-1 · SHA-256 92f0d69730fc45acc5b5e3f69b17bada54adf3223e5694331ddfeabd683f1495

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주택 인도 완료 (housingDelivered) 그리고 (전입신고 완료 (주민등록 간주) (residentRegistrationFiled) 그리고 기준일(평가일)이 housingDeliveryDate, residentRegistrationDate 중 가장 늦은 날의 익일 0시 이후(해당 시각 포함))))
- 예외 없음
- 도출 지위 면책 · tenant → thirdParty · 작위 opposing_power_against_third_party
- 도출 제도적 사실 opposing_power(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 opposing_power_against_third_party
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전입신고를 한 때에 주민등록이 된 것으로 본다
- 해석 선택 [modelingAssumption] 그 다음 날부터 제삼자에 대하여 효력이 생긴다 → 주택 인도일과 전입신고일 중 늦은 날의 익일 0시 효력 발생(민법 제161조 공휴일 연장 미적용) (대항력 발생 시점을 일자 경계(익일 0시)로 확정하여 당일 설정 담보물권과의 시간 경합을 모델링하기 위한 기저 형식화 선택)
- 대조 항목 ‘그 다음 날부터’ → `/pre/args/1/args/1/args/1/args/0/nextDay/keys/1` = `residentRegistrationDate` · 검토 대기
- 대조 항목 ‘제삼자에 대하여 효력이 생긴다’ → `/conclusions/1/args/0` = `opposing_power` · 검토 대기

## RULE-HL-3-4 · 제3조 제4항 — 양수인의 임대인 지위 당연 승계 (간주)

> 임차주택의 양수인(그 밖에 임대할 권리를 승계한 자를 포함한다)은 임대인의 지위를 승계한 것으로 본다.

원문 HL-ART-3-4 · SHA-256 d01353ed5f2dceaafb5adfacd4be622745dcee25d62f6f412693b0c3755afaf8

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(housingDelivered, residentRegistrationFiled, housingDeliveryDate, residentRegistrationDate, leaseholdRegistrationCompleted, registrationNamesTenant) 중 하나라도 기록에 있음 또는 판단(제도적 사실 opposing_power(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 심사 대상 임차인의 해당 주택에 대한 대항력 구비 (hasOpposingPower))] 그리고 임차주택 양도 (ownershipTransferred)))
- 예외 없음
- 도출 지위 의무 · transferee → tenant · 작위 assume_landlord_position_and_return_deposit
- 대조용 표준 지위 · 지위 청구권 · tenant → transferee · 작위 assume_landlord_position_and_return_deposit
- 대조용 대립 지위 · 지위 자유 · transferee → tenant · 부작위 assume_landlord_position_and_return_deposit
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 판단 참조 /pre/args/1/args/0/args/2/args/0 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 간주 임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다
- 대조 항목 ‘임대인의 지위를 승계’ → `/effect/action` = `assume_landlord_position_and_return_deposit` · 검토 대기

## RULE-HL-3_2-2 · 제3조의2 제2항 — 확정일자부 우선변제권

> 대항요건과 임대차계약증서상의 확정일자를 갖춘 임차인은 민사집행법에 따른 경매 또는 국세징수법에 따른 공매를 할 때에 임차주택(대지를 포함한다)의 환가대금에서 후순위권리자나 그 밖의 채권자보다 우선하여 보증금을 변제받을 권리가 있다.

원문 HL-ART-3_2-2 · SHA-256 019df6f673a08a05989ebaead9e821602c9c5b1d9736197fc91624dd4dc2b67f

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(housingDelivered, residentRegistrationFiled, housingDeliveryDate, residentRegistrationDate, leaseholdRegistrationCompleted, registrationNamesTenant) 중 하나라도 기록에 있음 또는 판단(제도적 사실 opposing_power(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 opposing_power(tenant, house)], 그 밖에는 [(제도적 사실 opposing_power(tenant, house) 또는 심사 대상 임차인의 해당 주택에 대한 대항력 구비 (hasOpposingPower))] 그리고 (임대차계약증서 확정일자 구비 (hasFixedDate) 그리고 경매 또는 공매 개시 (auctionOrPublicSale))))
- 예외 없음
- 도출 지위 청구권 · tenant → auctionCourt · 작위 priority_deposit_repayment_over_junior_creditors
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 priority_deposit_repayment_over_junior_creditors
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 판단 참조 /pre/args/1/args/0/args/2/args/0 (긍정) · 제도적 사실 opposing_power(tenant, house) · 도출 후보 RULE-HL-3-1, RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE · 외부 전제 허용
- 대조 항목 ‘확정일자’ → `/effect/action` = `priority_deposit_repayment_over_junior_creditors` · 검토 대기

## RULE-HL-3_3-1-APPLY · 제3조의3 제1항·제2항 — 임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 임차권등기명령 신청 이유 및 원인 사실 소명 (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive))))
- 예외 없음
- 도출 지위 권능 · tenant → court · 작위 initiate_leasehold_registration_proceeding
- 대조용 대립 지위 · 지위 면책 · court → tenant · 작위 initiate_leasehold_registration_proceeding
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 공통 원문 사유 제3조의3 제1항(임차인의 신청권)과 제2항(신청 이유·원인사실 소명 요건)은 단일 절차적 신청 권능의 불가분 요건
- 대조 항목 ‘신청’ → `/effect/action` = `initiate_leasehold_registration_proceeding` · 검토 대기

## RULE-HL-3_3-1-ORDER · 제3조의3 제1항·제2항 — 관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)

> ① 임대차가 끝난 후 보증금이 반환되지 아니한 경우 임차인은 임차주택의 소재지를 관할하는 지방법원ㆍ지방법원지원 또는 시ㆍ군 법원에 임차권등기명령을 신청할 수 있다. ② 임차권등기명령의 신청서에는 다음 각 호의 사항을 적어야 하며, 신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다. 1. 신청의 취지 및 이유 2. 임대차의 목적인 주택(임대차의 목적이 주택의 일부분인 경우에는 해당 부분의 도면을 첨부한다) 3. 임차권등기의 원인이 된 사실(임차인이 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력을 취득하였거나 제3조의2제2항에 따른 우선변제권을 취득한 경우에는 그 사실) 4. 그 밖에 대법원규칙으로 정하는 사항

원문 HL-ART-3_3-1-2 · SHA-256 afdf06f23dce7337665505404ef868a86b1ea28595f2a40ba1211c9fe2058bc1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-APPLY
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(leaseEnded, depositUnreturned, terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 (보증금 미반환 (depositUnreturned) 그리고 임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)))], 그 밖에는 [임차인의 임차권등기명령 신청 접수 (leaseholdRegApplicationFiled)] 그리고 임차권등기명령 신청 이유 및 원인 사실 소명 (causePrimaFacieShown · 증명도 primaFacie · 부담 tenant · 역할 constitutive)))
- 예외 없음
- 도출 지위 권능 · court → landlord · 작위 issue_leasehold_registration_order
- 대조용 대립 지위 · 지위 면책 · landlord → court · 작위 issue_leasehold_registration_order
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 공통 원문 사유 제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링
- 해석 선택 [modelingAssumption] 소명하여야 한다 → 종료·미반환·해지 통지 도달일 자료가 모두 생략된 경우 접수 및 소명 판단 사용 (명시된 요건 사실과 요약 입력의 충돌 방지)
- 대조 항목 ‘소명’ → `/effect/action` = `issue_leasehold_registration_order` · 검토 대기

## RULE-HL-3_3-5-ACQUIRE · 제3조의3 제5항 — 임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-ORDER, RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 (그 등기가 심사 대상 임차인과 해당 임대차에 관한 것임 (registrationNamesTenant) 그리고 부정(등기 이전 해당 임차인의 대항력·우선변제권 기취득 여부 (isPriorRegisteredTenant)))))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 면책 · tenant → thirdParty · 작위 acquire_opposing_and_priority_via_registration
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 acquire_opposing_and_priority_via_registration
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임차권등기를 마치면 → 해당 임대차의 등기 명의인을 확인하고 같은 등기에 대한 후속 임차인은 제외 (전 임차인에 관한 등기가 후속 임차인에게 대항력이나 우선변제권을 부여하지 않도록 구분)
- 해석 선택 [modelingAssumption] 이미 대항력이나 우선변제권을 취득한 경우 → 양쪽 모두 기취득하거나 어느 쪽도 취득하지 않은 경우만 함께 심사 (하나만 취득한 경우는 묶음 판단을 입력하지 않고 각 권리의 취득 시점을 별도 검토)
- 대조 항목 ‘임차권등기를 마치면’ → `/effect/action` = `acquire_opposing_and_priority_via_registration` · 검토 대기
- 대조 항목 ‘임차권등기를 마치면’ → `/pre/args/1/args/1/args/0/args/0` = `registrationNamesTenant` · 검토 대기
- 대조 항목 ‘대항력과’ → `/conclusions/1/args/0` = `opposing_power` · 검토 대기

## RULE-HL-3_3-5-PRESERVE · 제3조의3 제5항 — 임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)

> 임차인은 임차권등기명령의 집행에 따른 임차권등기를 마치면 제3조제1항ㆍ제2항 또는 제3항에 따른 대항력과 제3조의2제2항에 따른 우선변제권을 취득한다. 다만, 임차인이 임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 경우에는 그 대항력이나 우선변제권은 그대로 유지되며, 임차권등기 이후에는 제3조제1항ㆍ제2항 또는 제3항의 대항요건을 상실하더라도 이미 취득한 대항력이나 우선변제권을 상실하지 아니한다.

원문 HL-ART-3_3-5 · SHA-256 e2cb841ca46687d363ba9aebccd3c9a6bc565d8399ab1afe1d634cd96e2fbe10

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3_3-1-ORDER, RULE-HL-3-1, RULE-HL-3_2-2
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 (그 등기가 심사 대상 임차인과 해당 임대차에 관한 것임 (registrationNamesTenant) 그리고 등기 이전 해당 임차인의 대항력·우선변제권 기취득 여부 (isPriorRegisteredTenant))))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 면책 · tenant → thirdParty · 작위 preserve_opposing_and_priority_after_move_out
- 도출 제도적 사실 opposing_power(tenant, house)
- 도출 제도적 사실 priority_repayment_qualification(tenant, house)
- 대조용 대립 지위 · 지위 권능 · thirdParty → tenant · 작위 preserve_opposing_and_priority_after_move_out
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 임차권등기를 마치면 → 해당 임대차의 등기 명의인을 확인하고 같은 등기에 대한 후속 임차인은 제외 (전 임차인에 관한 등기가 후속 임차인에게 대항력이나 우선변제권을 부여하지 않도록 구분)
- 해석 선택 [modelingAssumption] 이미 대항력이나 우선변제권을 취득한 경우 → 양쪽 모두 기취득하거나 어느 쪽도 취득하지 않은 경우만 함께 심사 (하나만 취득한 경우는 묶음 판단을 입력하지 않고 각 권리의 취득 시점을 별도 검토)
- 대조 항목 ‘대항력’ → `/effect/action` = `preserve_opposing_and_priority_after_move_out` · 검토 대기
- 대조 항목 ‘임차권등기를 마치면’ → `/pre/args/1/args/1/args/0/args/0` = `registrationNamesTenant` · 검토 대기

## RULE-HL-3_3-6 · 제3조의3 제6항 — 임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)

> 임차권등기명령의 집행에 따른 임차권등기가 끝난 주택을 그 이후에 임차한 임차인은 제8조에 따른 우선변제를 받을 권리가 없다.

원문 HL-ART-3_3-6 · SHA-256 18205f176028a73aeab858879f6f88e86a3dc4f01b90eb3699a8b634421fa89c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 auctionCourt
- 참조 RULE-HL-3_3-5-ACQUIRE, RULE-HL-3_3-5-PRESERVE, RULE-HL-8-1
- 적용 기준 asOf · 2013-08-13부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (심사 대상 주택 또는 해당 부분에 임차권등기명령에 따른 등기 완료 (leaseholdRegistrationCompleted) 그리고 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)))
- 예외 없음
- 도출 지위 무권리 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 대조용 표준 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_deposit_repayment
- 대조용 대립 지위 · 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 충돌 후보 RULE-HL-8-1
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 반박 대상 /rebuts/0 (부정) · 제도적 사실 super_priority_eligible(tenant, house) · 도출 후보 RULE-HL-8-1, RULE-HL-DEC-10-11-2023, RULE-HL-DEC-10-11-2021 · 외부 전제 불허
- 반박 제도적 사실 super_priority_eligible(tenant, house)
- 적용 배제 RULE-HL-8-1 · lexSpecialis
- 대조 항목 ‘권리가 없다’ → `/effect/kind` = `noRight` · 검토 대기
- 대조 항목 ‘그 이후에’ → `/pre/args/1/args/1/args/0` = `subsequentToLeaseholdRegOrder` · 검토 대기

## RULE-HL-4-1 · 제4조 제1항 — 최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)

> 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다. 다만, 임차인은 2년 미만으로 정한 기간이 유효함을 주장할 수 있다.

원문 HL-ART-4-1 · SHA-256 03393d7c2aa22bfc915630099e4dd3ec04392e5166f1345c65fe7615b04710a7

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 보호 대상 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (contractTermMonths 부재 확인 또는 contractTermMonths(months) < 24(months)))
- 예외 (부정(contractTermMonths 부재 확인) 그리고 임차인이 2년 미만 기간의 유효함을 주장 (tenantClaimsShorterTermValid))
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 minimum_two_year_lease_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 minimum_two_year_lease_term
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다
- 해석 선택 [modelingAssumption] 기간을 정하지 아니하거나 → 명시적 null (미입력과 기간 미정을 구별)
- 대조 항목 ‘기간을 정하지 아니하거나’ → `/pre/args/1/args/0/op` = `absent` · 검토 대기

## RULE-HL-4-2 · 제4조 제2항 — 임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)

> 임대차기간이 끝난 경우에도 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다.

원문 HL-ART-4-2 · SHA-256 5a6891f404e12c7440e80b636bc4d013c82b06db805f9ce9cf13a63588b96443

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(terminationNoticeReceiptDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 renewed_lease_terminated(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(임대차기간 만료·종료 (leaseEnded) 또는 제도적 사실 renewed_lease_terminated(tenant, landlord, house))], 그 밖에는 [임대차기간 만료·종료 (leaseEnded)] 그리고 보증금 미반환 (depositUnreturned)))
- 예외 없음
- 도출 지위 면책 · tenant → landlord · 작위 statutory_lease_continuation_until_deposit_return
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 statutory_lease_continuation_until_deposit_return
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 renewed_lease_terminated(tenant, landlord, house) · 도출 후보 RULE-HL-6_2-1, RULE-HL-6_3-4-DERIVED · 외부 전제 불허
- 간주 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다
- 대조 항목 ‘보증금을 반환받을 때까지’ → `/effect/action` = `statutory_lease_continuation_until_deposit_return` · 검토 대기

## RULE-HL-ADD-17363-2 · 부칙 <법률 제17363호, 2020. 6. 9.> 제2조 (계약 갱신에 관한 적용례) — 계약 체결·갱신 시점에 따른 두 달 전 통지기한 적용

> 제6조제1항의 개정규정은 이 법 시행 후 최초로 체결되거나 갱신된 임대차부터 적용한다.

원문 HL-ADD-17363-2 · SHA-256 56e8c0e14f98974684b06b4caf61bce6c815aae491320b530866c7585f03ca70

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 적용 기준 asOf · 2020-12-10부터 (종료일 미정)
- 요건 (2020-12-10 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일)
- 예외 없음
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 제도적 사실 revised_lease_notice_period(tenant, landlord, house)
- 해석 선택 [modelingAssumption] 최초로 체결되거나 갱신된 임대차 → 만료를 앞둔 이번 계약의 체결일 또는 직전 갱신일을 적용례의 기준일로 확인함 (통지일이나 조회일만으로 시행 전 계약의 기간을 바꾸지 않음)
- 대조 항목 ‘최초로 체결되거나 갱신된 임대차’ → `/conclusions/0/args/0` = `revised_lease_notice_period` · 검토 대기

## RULE-HL-ADD-17470-2-1 · 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제1항 — 시행 당시 존속하던 임대차에 대한 갱신요구 및 차임 규정의 적용

> ① 제6조의3 및 제7조의 개정규정은 이 법 시행 당시 존속 중인 임대차에 대하여도 적용한다.

원문 HL-ADD-17470-2-1 · SHA-256 8dafb52624048d2b2b2120f7d64bc0175eebb0740a73f3c013f9f228f6830da8

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-ADD-17470-2-2
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (부정(2020-07-31 ≤ leaseAgreementOrRenewalDate) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ leaseExpiryDate 그리고 주 분기 선택 조건 [관찰(leaseContinuingAt17470) 중 하나라도 기록에 있음]에 해당하면 [시행 당시 이 임대차가 존속 중이었음 (leaseContinuingAt17470)], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [시행 당시 이 임대차가 존속 중이었음 (leaseContinuingAt17470)] 그리고 부정(제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house))))
- 예외 없음
- 도출 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)
- 판단 참조 /pre/args/1/args/1/args/0 (부정) · 제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 존속 중인 임대차 → 실제 존속 자료가 없을 때만 예정 만료일까지 존속을 가정하며 종전 계약에는 제2항도 확인함 (시행일에 계약이 존속하더라도 시행 전 요구를 신설 권능의 행사로 소급하지 않음)
- 대조 항목 ‘존속 중인 임대차’ → `/conclusions/0/args/0` = `prior_lease_covered_by_17470` · 검토 대기

## RULE-HL-ADD-17470-2-2 · 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제2항 — 시행 전 갱신거절과 제3자 계약의 적용 제외

> ② 제1항에도 불구하고 이 법 시행 전에 임대인이 갱신을 거절하고 제3자와 임대차계약을 체결한 경우에는 이를 적용하지 아니한다.

원문 HL-ADD-17470-2-2 · SHA-256 a7d881317b3bb9e9e2a6a572bf0b2f777e28009c60de8f7c792ff5a84e82e3ac

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (시행 전에 임대인이 해당 임대차의 갱신을 거절함 (landlordRefusedBefore17470) 그리고 시행 전에 같은 임대인이 해당 주택에 관하여 제3자와 임대차계약을 체결함 (thirdPartyLeaseBefore17470))
- 예외 없음
- 도출 제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house)
- 해석 선택 [modelingAssumption] 시행 전에 → 두 사건이 각각 2020년 7월 31일 전에 있었는지 확인함 (거절 또는 제3자와의 계약 중 하나만으로는 적용을 배제하지 않음)
- 대조 항목 ‘제3자와 임대차계약을 체결한 경우’ → `/conclusions/0/args/0` = `prior_lease_excluded_by_17470` · 검토 대기

## RULE-HL-6-1-PRIOR · 제6조 제1항·제3항 (종전 규정) — 종전 계약의 한 달 전 기한에 따른 묵시적 갱신

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 1개월 전까지의 기간에 임차인에게 갱신거절(更新拒絶)의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 1개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기(期)의 차임액(借賃額)에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3-PRIOR · SHA-256 ff308887a7fa7cc0b69441576ba44c715e616dbf8e5d1c3dd555b4e9b30d4bad

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1, RULE-HL-ADD-17363-2
- 적용 기준 leaseAgreementOrRenewalDate · 2018-10-16부터 2020-12-10까지 (종료일 제외)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month)))])
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 1개월 전까지 → 시행 전 체결·갱신된 계약은 시행 후에도 종전 통지 기간을 적용함 (두 달 전 기준의 통지 유무로 한 달 전 기준의 통지 유무를 대체하지 않음)
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기

## RULE-HL-6-1-PRIOR-EXPIRY · 제6조 제1항·제3항 (종전 규정) — 체결·갱신일 미상인 시행 전 만료 계약의 묵시적 갱신

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 1개월 전까지의 기간에 임차인에게 갱신거절(更新拒絶)의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 1개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기(期)의 차임액(借賃額)에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3-PRIOR · SHA-256 ff308887a7fa7cc0b69441576ba44c715e616dbf8e5d1c3dd555b4e9b30d4bad

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1, RULE-HL-ADD-17363-2
- 적용 기준 leaseExpiryDate · 2018-10-16부터 2020-12-10까지 (종료일 제외)
- 요건 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [1(scalar) = 0(scalar)], 그 밖에는 [(2020-12-10 ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~1개월 전 거절·변경 통지 (landlordNotifiedIn6To1Months)]) 그리고 부정(임차인 만료 1개월 전 통지 (tenantNotifiedBefore1Month)))]))]
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/2/args/1/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 1개월 전까지 → 체결·갱신일이 없고 시행 전 만료가 확인되면 나중에 조회해도 종전 통지 기한으로 심사함 (만료된 임대차가 만료 후에 처음 체결되거나 갱신되었다고 볼 수 없음)
- 대조 항목 ‘1개월 전까지’ → `/anchor` = `leaseExpiryDate` · 검토 대기
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기

## RULE-HL-6-1 · 제6조 제1항·제3항 — 묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)

> ① 임대인이 임대차기간이 끝나기 6개월 전부터 2개월 전까지의 기간에 임차인에게 갱신거절의 통지를 하지 아니하거나 계약조건을 변경하지 아니하면 갱신하지 아니한다는 뜻의 통지를 하지 아니한 경우에는 그 기간이 끝난 때에 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다. 임차인이 임대차기간이 끝나기 2개월 전까지 통지하지 아니한 경우에도 또한 같다. ③ 2기의 차임액에 달하도록 연체하거나 그 밖에 임차인으로서의 의무를 현저히 위반한 임차인에 대하여는 제1항을 적용하지 아니한다.

원문 HL-ART-6-1-3 · SHA-256 1af50e519863c9ddcb3edaa16065aa49bfdf8560ab20a0bd43f45b35bf612dbf

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-4-1
- 적용 기준 leaseAgreementOrRenewalDate · 2020-12-10부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(기준일(평가일)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함) 그리고 (2020-12-10 ≤ leaseExpiryDate 그리고 (부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months)))))], 그 밖에는 [(부정(주 분기 선택 조건 [관찰(landlordNoticeDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 landlordNoticeDate 발생(평가일까지)], 그 밖에는 [임대인 만료 6~2개월 전 거절·변경 통지 (landlordNotifiedIn6To2Months)]) 그리고 부정(임차인 만료 2개월 전 통지 (tenantNotifiedBefore2Months)))])
- 예외 (rentPeriodsInArrearsAtExpiry(scalar) ≥ 2(scalar) 또는 (미결 판단 임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음 (HL-SLOT-6-3-MATERIAL-BREACH-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가 (HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT · 근거와 이유 필요)))
- 도출 제도적 사실 implied_lease_renewal(tenant, landlord, house)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 간주 전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다
- 공통 원문 사유 제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외
- 해석 선택 [modelingAssumption] 2기의 차임액에 달하도록 연체 → 만료 당시 미납액이 약정상 두 지급기의 차임액에 도달했는지 비교 (달력상의 연체 기간 및 이미 해소된 연체 이력과 구별)
- 해석 선택 [modelingAssumption] 그 기간이 끝난 때 → 만료일이 있으면 다음 날부터, 없으면 통지기간 경과를 전제로 한 요약 입력 사용 (만료 전 의제와 시행 전에 이미 만료된 임대차에 대한 두 달 기한의 적용을 방지)
- 대조 항목 ‘다시 임대차한 것으로 본다’ → `/conclusions/0/args/0` = `implied_lease_renewal` · 검토 대기
- 대조 항목 ‘그 기간이 끝난 때’ → `/pre/args/1/args/1/args/0/args/0/nextDay/keys/0` = `leaseExpiryDate` · 검토 대기
- 대조 항목 ‘2기의 차임액에 달하도록 연체’ → `/exc/args/0/args/1/args/0` = `rentPeriodsInArrearsAtExpiry` · 검토 대기

## RULE-HL-6-2 · 제6조 제2항 — 묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)

> 제1항의 경우 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6-2 · SHA-256 415aae597a1feef45cd367ebdf94d3f9b3f85da934a0ef37b1ce6c9682364df0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6-1
- 적용 기준 asOf · 2018-10-16부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, landlordNotifiedIn6To1Months, tenantNotifiedBefore1Month, HL-SLOT-6-3-MATERIAL-BREACH-FACTS, landlordNoticeDate, landlordNotifiedIn6To2Months, tenantNotifiedBefore2Months, rentPeriodsInArrearsAtExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 implied_lease_renewal(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))])
- 예외 없음
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 implied_renewal_two_year_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 implied_renewal_two_year_term
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/2/args/0 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 간주 제1항의 경우 임대차의 존속기간은 2년으로 본다
- 대조 항목 ‘존속기간은 2년’ → `/temporal/duration/months` = `24` · 검토 대기

## RULE-HL-6_2-1 · 제6조의2 제1항·제2항 — 묵시적 갱신 후 해지 효력 발생

> ① 제6조제1항에 따라 계약이 갱신된 경우 같은 조 제2항에도 불구하고 임차인은 언제든지 임대인에게 계약해지를 통지할 수 있다. ② 제1항에 따른 해지는 임대인이 그 통지를 받은 날부터 3개월이 지나면 그 효력이 발생한다.

원문 HL-ART-6_2-1-2 · SHA-256 8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6-1, RULE-HL-6-2, RULE-HL-6_2-NOTICE
- 적용 기준 terminationNoticeReceiptDate · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [(RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 기준일(terminationNoticeReceiptDate)이 leaseExpiryDate의 익일 0시 이후(해당 시각 포함))], 그 밖에는 [RULE-HL-6_2-NOTICE의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] [renewal] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 상태 전이 RULE-HL-6_2-NOTICE의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
- 지지 경로 참조 /pre/args/0/args/1/args/1/args/0 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_2-NOTICE · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/1/args/2 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_2-NOTICE · 외부 전제 불허
- 공통 원문 사유 제6조의2 제1항(묵시적 갱신 임차인의 계약해지 통지권)과 제2항(도달 후 3개월 경과 효력 발생)은 단일 해지 형성권의 행사와 시간적 효력 발생 시점
- 적용 배제 RULE-HL-6-2 · notwithstandingClause
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 → 해지 효력 규칙은 도달일에 시행 중인 조문을 적용 (도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음)
- 해석 선택 [modelingAssumption] 해지 → 당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용 (같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존)
- 해석 선택 [modelingAssumption] 계약이 갱신된 경우 → 묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함 (통지 권능과 행사 결과의 시점 구별)
- 해석 선택 [modelingAssumption] 통지를 받은 날부터 3개월이 지나면 → 민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용 (90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택)
- 대조 항목 ‘통지를 받은 날부터 3개월이 지나면’ → `/transition/afterMonths` = `3` · 검토 대기
- 대조 항목 ‘계약이 갱신된 경우’ → `/pre/args/0/args/1/args/1/args/1/args/0/nextDay/byEvent` = `terminationNoticeReceiptDate` · 검토 대기
- 대조 항목 ‘3개월’ → `/pre/args/1/args/1/args/0/elapsed/months` = `3` · 검토 대기
- 대조 항목 ‘그 효력이 발생한다’ → `/conclusions/0/args/0` = `renewed_lease_terminated` · 검토 대기

## RULE-HL-6_2-NOTICE · 제6조의2 제1항·제2항 — 묵시적 갱신 임차인의 계약해지 통지 권능

> ① 제6조제1항에 따라 계약이 갱신된 경우 같은 조 제2항에도 불구하고 임차인은 언제든지 임대인에게 계약해지를 통지할 수 있다. ② 제1항에 따른 해지는 임대인이 그 통지를 받은 날부터 3개월이 지나면 그 효력이 발생한다.

원문 HL-ART-6_2-1-2 · SHA-256 8396a752d4d5d159db97c08f27de0d70e434c1c94020b1e012979974ceef14f1

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, landlordNotifiedIn6To1Months, tenantNotifiedBefore1Month, HL-SLOT-6-3-MATERIAL-BREACH-FACTS, landlordNoticeDate, landlordNotifiedIn6To2Months, tenantNotifiedBefore2Months, rentPeriodsInArrearsAtExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 implied_lease_renewal(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 implied_lease_renewal(tenant, landlord, house)], 그 밖에는 [(제도적 사실 implied_lease_renewal(tenant, landlord, house) 또는 제6조 제1항에 따른 묵시적 갱신 성립 (renewedByImpliedRenewal))])
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 notify_lease_termination
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/2/args/0 (긍정) · 제도적 사실 implied_lease_renewal(tenant, landlord, house) · 도출 후보 RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-6-1 · 외부 전제 불허
- 공통 원문 사유 공통 원문 중 제1항 통지 권능. 효력 발생은 별도 요건
- 대조 항목 ‘언제든지’ → `/effect/action` = `notify_lease_termination` · 검토 대기

## RULE-HL-6_3-1-POWER · 제6조의3 제1항·제2항 — 해당 시점에 행사 가능한 1회 계약갱신요구권

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-6-1, RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-7-1, RULE-HL-ADD-17470-2-1, RULE-HL-ADD-17363-2
- 적용 기준 renewalDemandDate · 2020-07-31부터 (종료일 미정)
- 요건 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))) 그리고 (renewalUsedCount(scalar) < 1(scalar) 그리고 1(scalar) = 1(scalar)))
- 예외 (maxRentPeriodsInArrearsByDemand(scalar) ≥ 2(scalar) 또는 ((미결 판단 임차인이 해당 진술이나 행동을 통해 실제로 이 주택을 임차함 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 방법이 거짓이나 그 밖의 부정한 방법에 해당하는가 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 서로 합의하여 임대인이 임차인에게 실제 보상을 제공함 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 보상이 상당한가 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인이 제삼자에게 주택의 전부 또는 일부를 사용하게 한 경위와 동의에 관한 주장 사실이 있음 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사용관계가 임대인의 동의 없는 전대에 해당하는가 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인의 행동이나 부작위로 주택의 전부 또는 일부가 파손됨 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 파손이 임차인의 고의 또는 중대한 과실로 인한 것인가 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 주택의 전부 또는 일부가 멸실됨 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 멸실로 임대차의 목적을 달성할 수 없는가 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 철거·재건축의 대상 범위와 사유를 뒷받침한다고 주장한 구체적 사정이 있음 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 제7호 각 목 중 하나에 해당하여 전부 또는 대부분의 철거·재건축을 위한 점유 회복이 필요한가 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우 (HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE · highProbability · 부담 landlord) 또는 (미결 판단 임차인의 행동이나 임대차 계속에 관해 주장된 사정이 있었음 (HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유에 해당하는가 (HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT · 근거와 이유 필요))))))))))
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 지위 권능 · tenant → landlord · 작위 demand_lease_renewal (maxUses=1)
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 demand_lease_renewal (maxUses=1)
- 판단 참조 /pre/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제1항의 시기와 거절 사유 및 제2항의 행사 횟수에 따른 갱신요구권. 행사 사실과 구별
- 해석 선택 [modelingAssumption] 제6조제1항 전단의 기간 → 요구 도달일에 시행 중인 규정과 대상 계약의 체결·갱신일을 기준으로 한 달 또는 두 달 전까지로 판단함 (신설 전 요구는 제외함. 개월 수만 주어지면 조회일 기준의 요약 자료로 봄)
- 해석 선택 [modelingAssumption] 차임을 연체한 사실이 있는 경우 → 갱신요구일까지 연체액이 약정상 두 지급기의 차임액에 도달한 적이 있는지 비교 (각 시점의 차임액을 기준으로 하며 완납 후에도 과거 도달 사실은 별도 확인)
- 해석 선택 [openForPlane2] 다음 각 호의 어느 하나 → 제2호부터 제9호까지 호별 요건 전체의 평가를 임대인 측 슬롯으로 구분 (단순 합의나 파손·멸실·철거 계획만으로 각 호 요건을 충족시키지 않음)
- 대조 항목 ‘1회’ → `/effect/qualifiers/0/1` = `1` · 검토 대기

## RULE-HL-6_3-1 · 제6조의3 제1항·제2항 — 적법한 계약갱신요구의 도달과 임대인의 거절 금지

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-6-1, RULE-HL-6-1-PRIOR, RULE-HL-6-1-PRIOR-EXPIRY, RULE-HL-7-1, RULE-HL-ADD-17470-2-1, RULE-HL-ADD-17363-2
- 적용 기준 renewalDemandDate · 2020-07-31부터 (종료일 미정)
- 요건 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))) 그리고 (renewalUsedCount(scalar) < 1(scalar) 그리고 임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)))
- 예외 (maxRentPeriodsInArrearsByDemand(scalar) ≥ 2(scalar) 또는 ((미결 판단 임차인이 해당 진술이나 행동을 통해 실제로 이 주택을 임차함 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 방법이 거짓이나 그 밖의 부정한 방법에 해당하는가 (HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 서로 합의하여 임대인이 임차인에게 실제 보상을 제공함 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 보상이 상당한가 (HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인이 제삼자에게 주택의 전부 또는 일부를 사용하게 한 경위와 동의에 관한 주장 사실이 있음 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사용관계가 임대인의 동의 없는 전대에 해당하는가 (HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 임차인의 행동이나 부작위로 주택의 전부 또는 일부가 파손됨 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 파손이 임차인의 고의 또는 중대한 과실로 인한 것인가 (HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 주택의 전부 또는 일부가 멸실됨 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 멸실로 임대차의 목적을 달성할 수 없는가 (HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 철거·재건축의 대상 범위와 사유를 뒷받침한다고 주장한 구체적 사정이 있음 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 제7호 각 목 중 하나에 해당하여 전부 또는 대부분의 철거·재건축을 위한 점유 회복이 필요한가 (HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우 (HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE · highProbability · 부담 landlord) 또는 (미결 판단 임차인의 행동이나 임대차 계속에 관해 주장된 사정이 있었음 (HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유에 해당하는가 (HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT · 근거와 이유 필요))))))))))
- 판본의 적용 기간 밖에서는 이 규칙에 따른 도출 경로가 없다고 명시함
- 도출 지위 의무 · landlord → tenant · 부작위 refuse_lease_renewal
- 도출 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)
- 대조용 표준 지위 · 지위 청구권 · tenant → landlord · 부작위 refuse_lease_renewal
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 작위 refuse_lease_renewal
- 판단 참조 /pre/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제6조의3 제1항(계약갱신요구권·9개 한정열거 거절사유)과 제2항(1회 행사 한도)의 공통 원문. 행사 전 권능과 갱신 후 존속기간은 별도 규칙
- 적용 배제 RULE-HL-6-1 · notwithstandingClause
- 적용 배제 RULE-HL-6-1-PRIOR · notwithstandingClause
- 적용 배제 RULE-HL-6-1-PRIOR-EXPIRY · notwithstandingClause
- 해석 선택 [modelingAssumption] 제6조제1항 전단의 기간 → 요구 도달일에 시행 중인 규정과 대상 계약의 체결·갱신일을 기준으로 한 달 또는 두 달 전까지로 판단함 (신설 전 요구는 제외함. 개월 수만 주어지면 조회일 기준의 요약 자료로 봄)
- 해석 선택 [modelingAssumption] 차임을 연체한 사실이 있는 경우 → 갱신요구일까지 연체액이 약정상 두 지급기의 차임액에 도달한 적이 있는지 비교 (각 시점의 차임액을 기준으로 하며 완납 후에도 과거 도달 사실은 별도 확인)
- 해석 선택 [openForPlane2] 다음 각 호의 어느 하나 → 제2호부터 제9호까지 호별 요건 전체의 평가를 임대인 측 슬롯으로 구분 (단순 합의나 파손·멸실·철거 계획만으로 각 호 요건을 충족시키지 않음)
- 대조 항목 ‘차임을 연체한 사실’ → `/exc/args/0/args/1/args/0` = `maxRentPeriodsInArrearsByDemand` · 검토 대기
- 대조 항목 ‘부정한 방법’ → `/exc/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS` · 검토 대기
- 대조 항목 ‘부정한 방법’ → `/exc/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘상당한 보상’ → `/exc/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS` · 검토 대기
- 대조 항목 ‘상당한 보상’ → `/exc/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT` · 검토 대기
- 대조 항목 ‘동의 없이’ → `/exc/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS` · 검토 대기
- 대조 항목 ‘동의 없이’ → `/exc/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/exc/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/exc/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘목적을 달성하지 못할’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS` · 검토 대기
- 대조 항목 ‘목적을 달성하지 못할’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT` · 검토 대기
- 대조 항목 ‘점유를 회복할 필요’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS` · 검토 대기
- 대조 항목 ‘점유를 회복할 필요’ → `/exc/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT` · 검토 대기

## RULE-HL-6_3-2 · 제6조의3 제1항·제2항 — 갱신요구에 따라 갱신된 임대차의 2년 존속기간

> ① 제6조에도 불구하고 임대인은 임차인이 제6조제1항 전단의 기간 이내에 계약갱신을 요구할 경우 정당한 사유 없이 거절하지 못한다. 다만, 다음 각 호의 어느 하나에 해당하는 경우에는 그러하지 아니하다. 1. 임차인이 2기의 차임액에 해당하는 금액에 이르도록 차임을 연체한 사실이 있는 경우 2. 임차인이 거짓이나 그 밖의 부정한 방법으로 임차한 경우 3. 서로 합의하여 임대인이 임차인에게 상당한 보상을 제공한 경우 4. 임차인이 임대인의 동의 없이 목적 주택의 전부 또는 일부를 전대한 경우 5. 임차인이 임차한 주택의 전부 또는 일부를 고의나 중대한 과실로 파손한 경우 6. 임차한 주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못할 경우 7. 임대인이 다음 각 목의 어느 하나에 해당하는 사유로 목적 주택의 전부 또는 대부분을 철거하거나 재건축하기 위하여 목적 주택의 점유를 회복할 필요가 있는 경우 가. 임대차계약 체결 당시 공사시기 및 소요기간 등을 포함한 철거 또는 재건축 계획을 임차인에게 구체적으로 고지하고 그 계획에 따르는 경우 나. 건물이 노후ㆍ훼손 또는 일부 멸실되는 등 안전사고의 우려가 있는 경우 다. 다른 법령에 따라 철거 또는 재건축이 이루어지는 경우 8. 임대인(임대인의 직계존속ㆍ직계비속을 포함한다)이 목적 주택에 실제 거주하려는 경우 9. 그 밖에 임차인이 임차인으로서의 의무를 현저히 위반하거나 임대차를 계속하기 어려운 중대한 사유가 있는 경우 ② 임차인은 제1항에 따른 계약갱신요구권을 1회에 한하여 행사할 수 있다. 이 경우 갱신되는 임대차의 존속기간은 2년으로 본다.

원문 HL-ART-6_3-1-2 · SHA-256 de44698a71fe3b03dd5f4d6f987431384434bd99880a77249d1e69c7cb9348e0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(renewedByDemand) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house), 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house), 제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(제6조의3 제1항에 따른 갱신 성립을 별도로 확인함 (renewedByDemand) 그리고 (((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))], 그 밖에는 [제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)]
- 예외 없음
- 시간 효과 존속기간 24개월
- 도출 지위 면책 · tenant → landlord · 작위 demand_renewal_two_year_term
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 demand_renewal_two_year_term
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/2 (긍정) · 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house) · 도출 후보 RULE-HL-6_3-1 · 외부 전제 불허
- 공통 원문 사유 공통 원문 중 제2항 후문의 갱신 후 존속기간만 규율
- 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 대조 항목 ‘2년’ → `/temporal/duration/months` = `24` · 검토 대기

## RULE-HL-6_3-4 · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1, RULE-HL-6_2-1
- 준용 대상 RULE-HL-6_2-1 · 대체할 요건 renewal · 전개 규칙 RULE-HL-6_3-4-DERIVED
- 준용 후 우선 적용의 상대 규칙 RULE-HL-6_3-2
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 주 분기 선택 조건 [관찰(renewedByDemand) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house), 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house), 제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(제6조의3 제1항에 따른 갱신 성립을 별도로 확인함 (renewedByDemand) 그리고 (((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))], 그 밖에는 [제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house)]
- 예외 없음
- 준용 권능 취득 사건 renewalDemandDate
- 도출 지위 권능 · tenant → landlord · 작위 notify_lease_termination
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 notify_lease_termination
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/2 (긍정) · 제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house) · 도출 후보 RULE-HL-6_3-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 해석 선택 [modelingAssumption] 제1항에 따라 갱신되는 임대차 → 갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존 (일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음)
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0/action` = `notify_lease_termination` · 검토 대기
- 대조 항목 ‘제1항에 따라 갱신되는 임대차’ → `/adaptedGrantEvent` = `renewalDemandDate` · 검토 대기

## RULE-HL-6_3-5 · 제6조의3 제5항·제6항 — 제3자 임대에 따른 손해배상 책임

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (제6조의3 제1항 제8호 실거주 사유로 거절 (refusedUnderActualResidence) 그리고 ((((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) renewalDemandDate 당일 또는 그 이전], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [leaseAgreementOrRenewalDate이(가) leaseExpiryDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 (주 분기 선택 조건 [관찰(tenantDemandedRenewal) 중 하나라도 기록에 있음]에 해당하면 [임차인의 갱신요구가 임대인에게 도달함 (tenantDemandedRenewal)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalUsedCount) 중 하나라도 기록에 있음]에 해당하면 [renewalUsedCount(scalar) < 1(scalar)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(2020-07-31 ≤ renewalDemandDate 그리고 renewalDemandDate ≤ 평가일)], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-07-31 ≤ leaseExpiryDate], 그 밖에는 [1(scalar) = 1(scalar)]] 그리고 주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [(주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~2개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))] 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 주 분기 선택 조건 [관찰(leaseExpiryDate, renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [leaseExpiryDate 기준 6~1개월 전 구간에 renewalDemandDate 발생(평가일까지)], 그 밖에는 [(monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))]))], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]]], 그 밖에는 [주 분기 선택 조건 [관찰(monthsBeforeExpiry) 중 하나라도 기록에 있음 또는 판단(제도적 사실 revised_lease_notice_period(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((monthsBeforeExpiry(months) ≥ 2(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months)) 또는 ((부정(주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ renewalDemandDate], 그 밖에는 [주 분기 선택 조건 [관찰(leaseExpiryDate) 중 하나라도 기록에 있음]에 해당하면 [2020-12-10 ≤ leaseExpiryDate], 그 밖에는 [2020-12-10 ≤ 평가일]]) 또는 (부정(2020-12-10 ≤ leaseAgreementOrRenewalDate) 그리고 부정(제도적 사실 revised_lease_notice_period(tenant, landlord, house)))) 그리고 (monthsBeforeExpiry(months) ≥ 1(months) 그리고 monthsBeforeExpiry(months) ≤ 6(months))))], 그 밖에는 [1(scalar) = 1(scalar)]])))) 그리고 갱신되었을 2년 기간 만료 전 제3자 임대 (leasedToThirdPartyBefore2Years)))
- 예외 (미결 판단 실거주 거절 후 제삼자 임대의 원인으로 주장된 사정이 있었음 (HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 사정이 제삼자 임대의 정당한 사유에 해당하는가 (HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-ASSESSMENT · 근거와 이유 필요))
- 도출 지위 의무 · landlord → tenant · 작위 pay_renewal_refusal_damages
- 도출 제도적 사실 damages_liability(tenant, landlord)
- 대조용 표준 지위 · 지위 청구권 · tenant → landlord · 작위 pay_renewal_refusal_damages
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 부작위 pay_renewal_refusal_damages
- 판단 참조 /pre/args/1/args/0/args/0/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/0/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/0/args/1/args/1/args/0 (부정) · 제도적 사실 revised_lease_notice_period(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17363-2 · 외부 전제 불허
- 공통 원문 사유 제5항 책임과 제6항 산정의 공통 원문 레코드. 산정은 별도 규칙으로 분리
- 대조 항목 ‘손해를 배상’ → `/effect/action` = `pay_renewal_refusal_damages` · 검토 대기

## RULE-HL-6_3-6 · 제6조의3 제5항·제6항 — 손해배상액 예정 합의 부재 시 법정 산정

> ⑤ 임대인이 제1항제8호의 사유로 갱신을 거절하였음에도 불구하고 갱신요구가 거절되지 아니하였더라면 갱신되었을 기간이 만료되기 전에 정당한 사유 없이 제3자에게 목적 주택을 임대한 경우 임대인은 갱신거절로 인하여 임차인이 입은 손해를 배상하여야 한다. ⑥ 제5항에 따른 손해배상액은 거절 당시 당사자 간에 손해배상액의 예정에 관한 합의가 이루어지지 않는 한 다음 각 호의 금액 중 큰 금액으로 한다. 1. 갱신거절 당시 월차임(차임 외에 보증금이 있는 경우에는 그 보증금을 제7조의2 각 호 중 낮은 비율에 따라 월 단위의 차임으로 전환한 금액을 포함한다. 이하 환산월차임이라 한다)의 3개월분에 해당하는 금액 2. 임대인이 제3자에게 임대하여 얻은 환산월차임과 갱신거절 당시 환산월차임 간 차액의 2년분에 해당하는 금액 3. 제1항제8호의 사유로 인한 갱신거절로 인하여 임차인이 입은 손해액

원문 HL-ART-6_3-5-6 · SHA-256 cee6108bb9b2fe4e782b7775cf79e72b6bd79dbb15fd7ca285805347daf2f424

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_3-5
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (제도적 사실 damages_liability(tenant, landlord) 그리고 부정(거절 당시 손해배상액의 예정에 관한 합의 (damagesAgreedAtRefusal)))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 pay_statutory_max_three_formula_damages
- 대조용 대립 지위 · 지위 자유 · landlord → tenant · 부작위 pay_statutory_max_three_formula_damages
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 damages_liability(tenant, landlord) · 도출 후보 RULE-HL-6_3-5 · 외부 전제 불허
- 산식 statutoryDamagesWon = 최댓값(monthlyConvertedRentWon(won) × 3, 최댓값(최댓값(0(won), thirdPartyMonthlyRentDiffWon(won)) × 24, 최댓값(0(won), actualDamagesWon(won))))
- 공통 원문 사유 공통 원문 중 제6항의 금액 결정만 담당
- 해석 선택 [modelingAssumption] 합의가 이루어지지 않는 한 → 합의 부재 확인 시 법정 산식 적용 (책임 성립과 액수 산정 분리)
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/args/0/args/0` = `damagesAgreedAtRefusal` · 검토 대기
- 대조 항목 ‘큰 금액’ → `/outputs/statutoryDamagesWon/op` = `max` · 검토 대기
- 대조 항목 ‘합의가 이루어지지 않는 한’ → `/pre/args/1/op` = `not` · 검토 대기

## RULE-HL-7-1 · 제7조 제1항·제2항 — 차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 landlord
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (((미결 판단 증액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음 (HL-SLOT-7-1-INCREASE-FACTS · highProbability · 부담 landlord) 그리고 법률 판단 그 변동으로 약정 차임 또는 보증금이 증액을 청구할 만큼 적절하지 아니하게 되었는가 (HL-SLOT-7-1-INCREASE-ASSESSMENT · 근거와 이유 필요)) 그리고 주 분기 선택 조건 [관찰(lastRentAgreementOrIncreaseDate) 중 하나라도 기록에 있음]에 해당하면 [lastRentAgreementOrIncreaseDate부터 12개월 경과 (초일 불산입)], 그 밖에는 [monthsSinceLastIncrease(months) ≥ 12(months)]) 그리고 (주 분기 선택 조건 [관찰(currentRentWon, requestedRentWon) 중 하나라도 기록에 있음]에 해당하면 [(requestedRentWon(won) ≥ currentRentWon(won) 그리고 requestedRentWon(won) ≤ (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간))], 그 밖에는 [(requestedIncreaseRatioPct(scalar) ≥ 0(scalar) 그리고 requestedIncreaseRatioPct(scalar) × 100bp ≤ localOrdinanceCapBps 부재 확인 시 500(bps), 존재 시 최솟값(500(bps), localOrdinanceCapBps(bps)), 미입력 시 두 값의 구간)] 그리고 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)])))
- 예외 없음
- 도출 지위 권능 · landlord → tenant · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1)
- 대조용 대립 지위 · 지위 면책 · tenant → landlord · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1)
- 판단 참조 /pre/args/1/args/1/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 산식 maxRentAfterIncreaseWon = (currentRentWon(won) + localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간)
- 산식 maxRentIncreaseWon = localOrdinanceCapBps 부재 확인 시 ⌊currentRentWon(won) / 20⌋, 존재 시 최솟값(⌊currentRentWon(won) / 20⌋, ⌊currentRentWon(won) × localOrdinanceCapBps(bps) / 10000⌋), 미입력 시 두 값의 구간
- 공통 원문 사유 제7조 제1항(증액청구권·1년 제한)과 제2항(20분의 1 법정 상한 및 시·도 조례 하향 상한)은 단일 증액 형성권의 요건과 정량 한도
- 해석 선택 [openForPlane2] 적절하지 아니하게 된 때 → 증액 방향의 부적정성은 임대인의 별도 평가 슬롯으로 심사 (감액 근거의 확정을 증액의 근거로 사용하지 않음)
- 해석 선택 [modelingAssumption] 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다 → 원 단위 미만 버림(divFloor)을 상한으로 채택하고, 시·도 조례 상한(bps)이 있으면 법정 5% 범위 내에서 하향 캡 적용 (상한 '초과 금지' 문언과 제2항 단서('본문의 범위에서 조례로 달리 정할 수 있다')를 정수 연산으로 정확히 반영)
- 대조 항목 ‘20분의 1’ → `/outputs/maxRentIncreaseWon/args/1/args/1` = `20` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/0/args/0/args/0/args/0` = `HL-SLOT-7-1-INCREASE-FACTS` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/0/args/0/args/1/args/0` = `HL-SLOT-7-1-INCREASE-ASSESSMENT` · 검토 대기

## RULE-HL-7-1-REDUCE · 제7조 제1항·제2항 — 차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)

> ① 당사자는 약정한 차임이나 보증금이 임차주택에 관한 조세, 공과금, 그 밖의 부담의 증감이나 경제사정의 변동으로 인하여 적절하지 아니하게 된 때에는 장래에 대하여 그 증감을 청구할 수 있다. 이 경우 증액청구는 임대차계약 또는 약정한 차임이나 보증금의 증액이 있은 후 1년 이내에는 하지 못한다. ② 제1항에 따른 증액청구는 약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다. 다만, 특별시ㆍ광역시ㆍ특별자치시ㆍ도 및 특별자치도는 관할 구역 내의 지역별 임대차 시장 여건 등을 고려하여 본문의 범위에서 증액청구의 상한을 조례로 달리 정할 수 있다.

원문 HL-ART-7-1-2 · SHA-256 20b17332af7eb65d7ffb97fa0f15e412f6402a86c0649751d6a8810f39745ee9

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-7-1
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 ((주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(leaseAgreementOrRenewalDate, landlordRefusedBefore17470, thirdPartyLeaseBefore17470, leaseContinuingAt17470) 중 하나라도 기록에 있음 또는 판단(제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [((2020-07-31 ≤ leaseAgreementOrRenewalDate 그리고 leaseAgreementOrRenewalDate ≤ 평가일) 또는 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house))], 그 밖에는 [1(scalar) = 1(scalar)]) 그리고 ((미결 판단 감액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음 (HL-SLOT-7-1-REDUCTION-FACTS · highProbability · 부담 tenant) 그리고 법률 판단 그 변동으로 약정 차임 또는 보증금이 감액을 청구할 만큼 적절하지 아니하게 되었는가 (HL-SLOT-7-1-REDUCTION-ASSESSMENT · 근거와 이유 필요)) 그리고 장래 차임·보증금 감액 청구 의사표시 (requestingRentReduction)))
- 예외 없음
- 도출 지위 권능 · tenant → landlord · 작위 reduce_rent_or_deposit
- 대조용 대립 지위 · 지위 면책 · landlord → tenant · 작위 reduce_rent_or_deposit
- 판단 참조 /pre/args/0/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/0/args/1/args/1/args/1 (긍정) · 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) · 도출 후보 RULE-HL-ADD-17470-2-1 · 외부 전제 불허
- 공통 원문 사유 제7조 제1항 전단의 양당사자 증감청구권 중 제1항 후단(1년 제한)과 제2항(5% 상한)이 적용되지 않는 감액청구권을 증액청구권과 분리 모델링
- 해석 선택 [openForPlane2] 적절하지 아니하게 된 때 → 감액 방향의 부적정성은 임차인의 별도 평가 슬롯으로 심사 (증액의 근거나 청구 의사만으로 감액 필요성을 확정하지 않음)
- 대조 항목 ‘증감’ → `/effect/action` = `reduce_rent_or_deposit` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/1/args/0/args/0/args/0` = `HL-SLOT-7-1-REDUCTION-FACTS` · 검토 대기
- 대조 항목 ‘적절하지 아니하게 된 때’ → `/pre/args/1/args/0/args/1/args/0` = `HL-SLOT-7-1-REDUCTION-ASSESSMENT` · 검토 대기

## RULE-HL-8-1 · 제8조 제1항·제3항 — 소액임차인 최우선변제권 (대통령령 위임 근거 조항)

> ① 임차인은 보증금 중 일정액을 다른 담보물권자보다 우선하여 변제받을 권리가 있다. 이 경우 임차인은 주택에 대한 경매신청의 등기 전에 제3조제1항의 요건을 갖추어야 한다. ③ 제1항에 따라 우선변제를 받을 임차인 및 보증금 중 일정액의 범위와 기준은 제8조의2에 따른 주택임대차위원회의 심의를 거쳐 대통령령으로 정한다. 다만, 보증금 중 일정액의 범위와 기준은 주택가액(대지의 가액을 포함한다)의 2분의 1을 넘지 못한다.

원문 HL-ART-8-1-3 · SHA-256 61611c4b159c0ed174c7bbe5e98ac60dd46cefa0e7f611c9ae404d8e646abb6e

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-3-1
- 위임 사항 smallTenantDeposit
- 적용 기준 asOf · 2015-01-06부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 주 분기 선택 조건 [관찰(depositWon, region, earliestMortgageDate) 중 하나라도 기록에 있음 또는 판단(제도적 사실 decree_threshold_met(tenant, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 decree_threshold_met(tenant, house)], 그 밖에는 [정량 입력 부재 시에만 제공된 기준 판단 사용 (withinDecreeSmallTenantThreshold)]))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_deposit_repayment
- 충돌 후보 RULE-HL-3_3-6
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 공통 원문 사유 제8조 제1항(소액임차인 최우선변제권)과 제3항(범위·기준 대통령령 위임 근거)은 단일 모법 수권 규범
- 대조 항목 ‘우선하여 변제’ → `/effect/action` = `super_priority_deposit_repayment` · 검토 대기

## RULE-HL-10 · 제10조 — 편면적 강행규정 (임차인 불리 위법 약정 부분 무효)

> 이 법에 위반된 약정으로서 임차인에게 불리한 것은 그 효력이 없다.

원문 HL-ART-10 · SHA-256 31024732e84d0b5e335a91aee7511125f6c14095487ce8a93c046ce11e4cf6e4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 보호 대상 tenant
- 참조 RULE-CIVIL-618
- 적용 기준 asOf · 2008-03-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (법률 판단 이 약정에 적용되는 주택임대차보호법의 규정과 약정 내용이 충돌하는가 (HL-SLOT-10-CONTRARY · 근거와 이유 필요) 그리고 (미결 판단 해당 약정의 내용과 그에 따른 임차인의 부담이나 이익에 관한 주장 사실이 있음 (HL-SLOT-10-UNFAVORABLE-FACTS · highProbability · 부담 tenant) 그리고 법률 판단 그 약정은 임차인에게 불리한가 (HL-SLOT-10-UNFAVORABLE-ASSESSMENT · 근거와 이유 필요))))
- 예외 없음
- 도출 지위 무권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver
- 도출 법률행위 효력 tenant_unfavorable_waiver · void
- 대조용 표준 지위 · 지위 면책 · tenant → landlord · 작위 enforce_tenant_unfavorable_waiver
- 대조용 대립 지위 · 지위 권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 해석 선택 [openForPlane2] 임차인에게 불리한 것 → 적용 조항 위반은 근거와 이유가 있는 법률 판단으로, 임차인에게 불리한 결과는 별도의 사실 평가로 심사 (한 판단으로 다른 판단을 대신하지 않음)
- 대조 항목 ‘효력이 없다’ → `/validity` = `LexKernel.LegalValidity.void` · 검토 대기
- 대조 항목 ‘이 법에 위반된 약정’ → `/pre/args/1/args/0/args/0` = `HL-SLOT-10-CONTRARY` · 검토 대기
- 대조 항목 ‘임차인에게 불리한 것’ → `/pre/args/1/args/1/args/0/args/0` = `HL-SLOT-10-UNFAVORABLE-FACTS` · 검토 대기
- 대조 항목 ‘임차인에게 불리한 것’ → `/pre/args/1/args/1/args/1/args/0` = `HL-SLOT-10-UNFAVORABLE-ASSESSMENT` · 검토 대기

## RULE-HL-6_3-4-DERIVED · 제6조의3 제4항 — 계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항) (준용 전개)

> 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다.

원문 HL-ART-6_3-4 · SHA-256 c7de572979dc5a10d497e045b258372547e99f7b634dc503a06e8c718ac8c404

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-6_2-1, RULE-HL-6_3-4
- 적용 기준 asOf · 2020-07-31부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(renewalDemandDate) 중 하나라도 기록에 있음]에 해당하면 [(RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination) 그리고 renewalDemandDate이(가) terminationNoticeReceiptDate 당일 또는 그 이전)], 그 밖에는 [RULE-HL-6_3-4의 지지 경로로 성립한 판단 (지위 권능 · tenant → landlord · 작위 notify_lease_termination)] 그리고 (임차인의 계약해지 통지 임대인 도달 (tenantSentTerminationNotice) 그리고 terminationNoticeReceiptDate부터 3개월 경과 (초일 불산입)))
- 예외 없음
- 상태 전이 RULE-HL-6_3-4의 권능으로 tenant → landlord · 대상 house · 관할 KR · 행위 notify_lease_termination (tenantSentTerminationNotice) · terminationNoticeReceiptDate부터 3개월 · 관찰 leaseEnded · 적법성 미지정
- 도출 제도적 사실 renewed_lease_terminated(tenant, landlord, house)
- 지지 경로 참조 /pre/args/0/args/1/args/0 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_3-4 · 외부 전제 불허
- 지지 경로 참조 /pre/args/0/args/2 (긍정) · 지위 권능 · tenant → landlord · 작위 notify_lease_termination · 도출 후보 RULE-HL-6_3-4 · 외부 전제 불허
- 원규칙 RULE-HL-6_2-1
- 적용 배제 RULE-HL-6_3-2 · notwithstandingClause
- 준용을 정한 규칙 RULE-HL-6_3-4 · 원문 HL-ART-6_3-4 · 판본 기준 asOf · 보호 목적 해석 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 갱신되는 임대차 → 갱신 성립의 독립 관찰이 있으면 그 기록과 도달·횟수·기간 자료의 양립 여부를 확인함. 없으면 거절 사유 없는 적법한 요구의 도달로 갱신을 인정함 (행사 전 권능과 행사 결과를 분리하고 갱신의 명시적 부인을 추론으로 덮지 않음)
- 준용 조문의 해석 선택 [modelingAssumption] 제1항에 따라 갱신되는 임대차 → 갱신요구일이 명시되면 그날부터 도달한 해지 통지만 허용하고, 없으면 갱신 관찰에 의존 (일 단위 입력에서 후발 요구를 앞선 통지의 근거로 삼지 않음)
- 준용한 원규칙 RULE-HL-6_2-1 · 원문 HL-ART-6_2-1-2 · 판본 기준 terminationNoticeReceiptDate · 보호 목적 해석 · 열거 방식 미분류
- 원형 요건 renewal은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 통지를 받은 날부터 → 해지 효력 규칙은 도달일에 시행 중인 조문을 적용 (도달 후 시행된 권능을 앞선 통지에 소급 적용하지 않음)
- 원형 해석 참고 [modelingAssumption] 해지 → 당사자와 목적 주택이 같은 임대차의 종료 근거로만 사용 (같은 사건의 종료 요건을 연결하고 별도 원인으로 끝난 경우도 보존)
- 원형 해석 참고 [modelingAssumption] 계약이 갱신된 경우 → 묵시적 갱신의 만료일이 주어지면 도달일에 갱신이 이미 성립해야 함 (통지 권능과 행사 결과의 시점 구별)
- 원형 해석 참고 [modelingAssumption] 통지를 받은 날부터 3개월이 지나면 → 민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용 (90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택)
- 대조 항목 ‘준용한다’ → `/transition/power` = `RULE-HL-6_3-4` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-HL-6_2-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0/elapsed/months` = `3` · 검토 대기
- 대조 항목 ‘임대차의 해지에 관하여는’ → `/conclusions/0/args/0` = `renewed_lease_terminated` · 검토 대기

# 주택임대차보호법 시행령 (제10조·제11조) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-DECREE-HOUSING-LEASE · 모듈 decrees/housing_lease_decree
- 입력 조건 표 HL-DEC-SUPER-PRIORITY의 선택 키 region
- 입력 조건 HL-DEC-IC-AMOUNTS · 음수 금지 depositWon, houseValueWon
- 공동 배분 범위 house · 금액 protectedAmountWon · 한도 halfHouseValueCapWon
- protectedAmountWon의 배분 권리 근거 RULE-HL-8-1

## RULE-HL-DEC-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 대통령령(위계 4) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2023-02-21부터 (종료일 미정)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-11-2021 · 제10조·제11조 (2021.5.11. 시행) — 시행령 제11조 지역별 보증금 기준 충족

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원

원문 HL-DEC-10-11-2021 · SHA-256 07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32

- 대통령령(위계 4) · 구성 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지 (종료일 제외)
- 요건 depositWon(won) ≤ 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 예외 없음
- 도출 제도적 사실 decree_threshold_met(tenant, house)
- 공통 원문 사유 제10조와 제11조가 함께 수록된 버전별 원문에서 제11조의 보증금 기준만 판단함
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘보증금이 다음 각 호의 구분에 의한 금액 이하’ → `/pre/args/2/args/1` = `maxDepositWon` · 검토 대기

## RULE-HL-DEC-10-11-2023 · 제10조·제11조 (2023.2.21. 시행) — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천800만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천800만원 4. 그 밖의 지역: 2천500만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억6천500만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억4천500만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 8천500만원 4. 그 밖의 지역: 7천500만원

원문 HL-DEC-10-11-2023 · SHA-256 6189b6b24858a76d8942d052f8fdd9329cec06235a0ff6f222bf7fedd98d10b9

- 대통령령(위계 4) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2023-02-21부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house)))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 공통 원문 사유 제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함
- 적용 배제 RULE-HL-DEC-10-11-2021 · lexPosterior
- 해석 선택 [modelingAssumption] 가정공동생활을 하는 경우 → 같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용 (공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리)
- 해석 선택 [modelingAssumption] 주택가액의 2분의 1 → 원 미만 버림 (정수 원 단위 상한을 넘지 않도록 함)
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘주택가액의 2분의 1’ → `/outputs/halfHouseValueCapWon/args/1` = `2` · 검토 대기
- 대조 항목 ‘가정공동생활을 하는 경우’ → `/grouping/groupRole` = `household` · 검토 대기
- 대조 항목 ‘각 보증금을 합산한다’ → `/grouping/sumKey` = `depositWon` · 검토 대기

## RULE-HL-DEC-10-11-2021 · 제10조·제11조 (2021.5.11. 시행) — 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준)

> 제10조 ① 법 제8조에 따라 우선변제를 받을 보증금 중 일정액의 범위는 다음 각 호의 구분에 의한 금액 이하로 한다. 1. 서울특별시: 5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 4천300만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 2천300만원 4. 그 밖의 지역: 2천만원 ② 임차인의 보증금 중 일정액이 주택가액의 2분의 1을 초과하는 경우에는 주택가액의 2분의 1에 해당하는 금액까지만 우선변제권이 있다. ③ 하나의 주택에 임차인이 2명 이상이고, 그 각 보증금 중 일정액을 모두 합한 금액이 주택가액의 2분의 1을 초과하는 경우에는 그 각 보증금 중 일정액을 모두 합한 금액에 대한 각 임차인의 보증금 중 일정액의 비율로 그 주택가액의 2분의 1에 해당하는 금액을 분할한 금액을 각 임차인의 보증금 중 일정액으로 본다. ④ 하나의 주택에 임차인이 2명 이상이고 이들이 그 주택에서 가정공동생활을 하는 경우에는 이들을 1명의 임차인으로 보아 이들의 각 보증금을 합산한다. 제11조 법 제8조에 따라 우선변제를 받을 임차인은 보증금이 다음 각 호의 구분에 의한 금액 이하인 임차인으로 한다. 1. 서울특별시: 1억5천만원 2. 수도권정비계획법에 따른 과밀억제권역(서울특별시는 제외한다), 세종특별자치시, 용인시, 화성시 및 김포시: 1억3천만원 3. 광역시(수도권정비계획법에 따른 과밀억제권역에 포함된 지역과 군지역은 제외한다), 안산시, 광주시, 파주시, 이천시 및 평택시: 7천만원 4. 그 밖의 지역: 6천만원

원문 HL-DEC-10-11-2021 · SHA-256 07d6d79656730ff5b1f7b017349ea0d255983ae7c7325ba7a50698983f486a32

- 대통령령(위계 4) · 행위 규범 · 강행성 있음 · 보호 목적 해석 · 주장자 tenant
- 열거 방식 한정열거
- 참조 RULE-HL-8-1
- 위임 근거 RULE-HL-8-1 · 사항 smallTenantDeposit · 범위 임차인 및 보증금 중 일정액의 범위와 기준
- 적용 기준 earliestMortgageDate · 2021-05-11부터 2023-02-21까지 (종료일 제외)
- 요건 (주 분기 선택 조건 [관찰(agreedUseAndProfit, agreedRentPayment, existingHousingLease, housingUseDisputed) 중 하나라도 기록에 있음 또는 판단(제도적 사실 housing_lease_act_applies(tenant, landlord, house)) 중 하나라도 값에 합의함]에 해당하면 [제도적 사실 housing_lease_act_applies(tenant, landlord, house)], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (경매신청 등기 전 대항요건 구비 (hasOpposingPowerBeforeAuctionReg) 그리고 제도적 사실 decree_threshold_met(tenant, house)))
- 예외 그 등기 완료 후 해당 주택 또는 해당 부분을 임차한 후속 임차인 (subsequentToLeaseholdRegOrder)
- 배분 단위 동일 tenant 또는 동일 household · 합산 depositWon · 공통 사실 ["region","houseValueWon"] · 공통 사건 ["earliestMortgageDate"]
- 도출 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)
- 도출 제도적 사실 super_priority_eligible(tenant, house)
- 대조용 대립 지위 · 지위 자유 · auctionCourt → tenant · 부작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 housing_lease_act_applies(tenant, landlord, house) · 도출 후보 RULE-HL-2 · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 decree_threshold_met(tenant, house) · 도출 후보 RULE-HL-DEC-11-2023, RULE-HL-DEC-11-2021 · 외부 전제 불허
- 산식 halfHouseValueCapWon = ⌊houseValueWon(won) / 2⌋
- 산식 maxDepositThresholdWon = 표 HL-DEC-SUPER-PRIORITY의 maxDepositWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 maxProtectedCapWon = 표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate)
- 산식 protectedAmountWon = 최솟값(depositWon(won), 최솟값(표 HL-DEC-SUPER-PRIORITY의 maxProtectedWon (선택 키 region, 기준일 earliestMortgageDate), ⌊houseValueWon(won) / 2⌋))
- 공통 원문 사유 제10조 제4항의 배분 단위를 먼저 정하고 제1항·제2항의 금액과 제3항의 공동 상한을 같은 단위에 적용하므로 합산 계획과 금액 산식을 연결함. 제11조 금액 기준은 독립 판단으로 참조함
- 해석 선택 [modelingAssumption] 가정공동생활을 하는 경우 → 같은 주택의 동일 임차인 또는 동일 공동생활 식별자별로 보증금을 합산한 뒤 제11조 기준을 적용 (공동생활 여부는 입력으로 받으며 명시적 미정은 가능한 합산 범위로 보존함. 역할 생략은 관계별 독립 식별자로 처리)
- 해석 선택 [modelingAssumption] 주택가액의 2분의 1 → 원 미만 버림 (정수 원 단위 상한을 넘지 않도록 함)
- 해석 선택 [modelingAssumption] 시행 → 최선순위 담보물권 설정일 기준 (하나의 담보 기준일에 대한 배분 모형)
- 대조 항목 ‘주택가액의 2분의 1’ → `/outputs/halfHouseValueCapWon/args/1` = `2` · 검토 대기
- 대조 항목 ‘가정공동생활을 하는 경우’ → `/grouping/groupRole` = `household` · 검토 대기
- 대조 항목 ‘각 보증금을 합산한다’ → `/grouping/sumKey` = `depositWon` · 검토 대기

## 기준표 HL-DEC-SUPER-PRIORITY

- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=seoul · maxDepositWon=165000000원, maxProtectedWon=55000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=metroOvercrowded · maxDepositWon=145000000원, maxProtectedWon=48000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=metroCityEtc · maxDepositWon=85000000원, maxProtectedWon=28000000원
- 원문 HL-DEC-10-11-2023 · 2023-02-21부터 (종료일 미정) · 선택 조건 region=other · maxDepositWon=75000000원, maxProtectedWon=25000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=seoul · maxDepositWon=150000000원, maxProtectedWon=50000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=metroOvercrowded · maxDepositWon=130000000원, maxProtectedWon=43000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=metroCityEtc · maxDepositWon=70000000원, maxProtectedWon=23000000원
- 원문 HL-DEC-10-11-2021 · 2021-05-11부터 2023-02-21까지 (종료일 제외) · 선택 조건 region=other · maxDepositWon=60000000원, maxProtectedWon=20000000원

# 형법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CRIMINAL-ACT · 모듈 statutes/criminal_act
- 입력 조건 폐기 입력 criminalSpecialProvisionApplies · 대체 입력 ca_13_unawareness_exception, ca_14_negligence_penalty
- 입력 조건 CA-IC-NONNEGATIVE-AGE · 음수 금지 completedAgeAtActYears
- 외부 전제로 허용하는 판단 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement)
- 외부 전제로 허용하는 판단 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement)

## RULE-CA-9 · 제9조(형사미성년자) — 형사미성년자의 행위에 대한 불처벌

> 14세되지 아니한 자의 행위는 벌하지 아니한다.

원문 CA-ART-9 · SHA-256 c4b23e823abe705038ad1839052176638f460f3f410ebe855987e3935b55d548

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 completedAgeAtActYears(scalar) < 14(scalar))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 under_criminal_age(defendant, chargedAct)
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 해석 선택 [modelingAssumption] 14세되지 아니한 → 기준일까지 발생한 해당 행위 당시 피고인의 만 나이를 정수로 입력 (심리 시점의 나이와 구별하며 생년월일 계산은 외부에서 수행)
- 대조 항목 ‘14세되지 아니한’ → `/pre/args/1/args/0` = `lt` · 검토 대기
- 대조 항목 ‘14세’ → `/pre/args/1/args/2/args/0` = `14` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기

## RULE-CA-13 · 제13조(고의) — 성립요소인 사실을 인식하지 못한 행위의 불처벌

> 죄의 성립요소인 사실을 인식하지 못한 행위는 벌하지 아니한다. 다만, 법률에 특별한 규정이 있는 경우에는 예외로 한다.

원문 CA-ART-13 · SHA-256 452d65b83bef678ed16a73b4fc30b3df61e611cc0d096d22124711adc955409f

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (해당 피고인이 이 행위에서 해당 성립요소인 사실을 인식하지 못했음이 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 부정(제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 판단 참조 /pre/args/1/args/1/args/0 (부정) · 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [modelingAssumption] 인식하지 못한 → 인식 결여가 확인된 경우만 입력 (인식의 증명이 부족하다는 이유로 인식 결여를 확정하지 않음)
- 해석 선택 [modelingAssumption] 다만, 법률에 특별한 규정이 있는 경우 → 해당 성립요소에 대한 불인식에도 적용하는 예외가 없다는 외부 법률평가를 요구 (민사 절차의 단서 종결로 법률 검토의 누락을 보충하지 않음)
- 대조 항목 ‘인식하지 못한’ → `/pre/args/1/args/0/args/0` = `criminalElementUnawarenessFound` · 검토 대기
- 대조 항목 ‘예외로 한다’ → `/pre/args/1/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기
- 대조 항목 ‘법률에 특별한 규정이 있는 경우’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `ca_13_unawareness_exception` · 검토 대기

## RULE-CA-14 · 제14조(과실) — 과실에 의한 불인식과 특별규정 요건의 충족

> 정상적으로 기울여야 할 주의(注意)를 게을리하여 죄의 성립요소인 사실을 인식하지 못한 행위는 법률에 특별한 규정이 있는 경우에만 처벌한다.

원문 CA-ART-14 · SHA-256 03da1758faa4e33d3bdfe9d098cb865190f7a154350ef324bc4e035c2abb66b1

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 참조 RULE-CA-13
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (해당 피고인이 이 행위에서 해당 성립요소인 사실을 인식하지 못했음이 확인됨 (criminalElementUnawarenessFound · 부담 $proponent) 그리고 ((미결 판단 피고인이 해당 성립요소인 사실을 인식하지 못한 경위에 관하여 주장된 사실이 있음 (CA-SLOT-14-NEGLECT-FACTS · beyondReasonableDoubt · 부담 prosecutor) 그리고 법률 판단 그 불인식이 정상적인 주의를 게을리함으로 인한 것인가 (CA-SLOT-14-NEGLECT-ASSESSMENT · 근거와 이유 필요)) 그리고 (제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) 그리고 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement)))))
- 예외 없음
- 도출 제도적 사실 negligence_special_basis(defendant, chargedAct)
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 ca_13_unawareness_exception(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 판단 참조 /pre/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 ca_14_negligence_penalty(defendant, chargedAct, offenceElement) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 주의(注意)를 게을리하여 → 주의 해태와 불인식의 인과관계를 검사 부담의 단일 슬롯으로 둠 (공소사실의 일부로 심리하는 경우를 상정하고 구체적 주의 기준은 열어 둠)
- 해석 선택 [modelingAssumption] 경우에만 → 불인식 예외와 이 과실행위를 처벌하는 특별규정의 적용을 각각 확인 (일반적 예외 판단만으로 과실처벌 규정을 추론하지 않으며 다른 구성요건과 위법성 및 책임도 별도 검토함)
- 대조 항목 ‘주의(注意)를 게을리하여’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `CA-SLOT-14-NEGLECT-FACTS` · 검토 대기
- 대조 항목 ‘주의(注意)를 게을리하여’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `CA-SLOT-14-NEGLECT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘법률에 특별한 규정이 있는 경우에만’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `ca_14_negligence_penalty` · 검토 대기

## RULE-CA-21-1 · 제21조 제1항 — 자기 또는 타인의 법익을 위한 정당방위

> 현재의 부당한 침해로부터 자기 또는 타인의 법익(法益)을 방위하기 위하여 한 행위는 상당한 이유가 있는 경우에는 벌하지 아니한다.

원문 CA-ART-21-1 · SHA-256 c1c3ebff85a8f099cdebc1de52f801ddf70280b1d5772a9b8bf471ffdf105734

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 적용 기준 criminalActDate · 2021-12-09부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 ((미결 판단 해당 침해와 방위행위의 시간적 관계에 관해 주장된 사실이 있음 (CA-SLOT-21-1-PRESENT-FACTS · primaFacie · 부담 court) 그리고 법률 판단 방위행위 당시 해당 침해의 현재성이 인정되는가 (CA-SLOT-21-1-PRESENT-ASSESSMENT · 근거와 이유 필요)) 그리고 (법률 판단 해당 방위행위의 대상인 동일 침해의 부당성 (CA-SLOT-21-1-UNLAWFUL · 근거와 이유 필요) 그리고 ((해당 피고인이 자신의 법익을 방위하려고 한 행위 (defendedOwnInterest · 부담 court) 또는 해당 피고인이 타인의 법익을 방위하려고 한 행위 (defendedAnotherInterest · 부담 court)) 그리고 법률 판단 해당 침해에 대한 이 방위행위의 상당한 이유 (CA-SLOT-21-1-REASONABLE · 근거와 이유 필요)))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 부작위 punish_charged_act
- 도출 제도적 사실 justified_defense(defendant, chargedAct)
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 부작위 punish_charged_act
- 대조용 대립 지위 · 지위 자유 · court → defendant · 작위 punish_charged_act
- 해석 선택 [openForPlane2] 현재의 부당한 침해 → 방위행위 당시 침해의 현재성은 시점에 관한 증거로 확인하고 같은 침해의 부당성은 근거와 이유가 있는 법률 판단으로 받음 (시점 확인만으로 부당성을 정하지 않으며 현재성의 최저 입력 등급은 법정 증명도나 피고인의 증명책임을 정하지 않음)
- 해석 선택 [openForPlane2] 상당한 이유 → 해당 침해에 대한 이 방위행위의 상당한 이유를 별도의 근거와 이유가 있는 법률 판단으로 받음 (침해의 부당성이나 자료의 증명도만으로 방위행위의 상당성을 정하지 않음)
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/op` = `and` · 검토 대기
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/args/0/args/0` = `CA-SLOT-21-1-PRESENT-FACTS` · 검토 대기
- 대조 항목 ‘현재의’ → `/pre/args/1/args/0/args/1/args/0` = `CA-SLOT-21-1-PRESENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘부당한 침해’ → `/pre/args/1/args/1/args/0/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘부당한 침해’ → `/pre/args/1/args/1/args/0/args/0` = `CA-SLOT-21-1-UNLAWFUL` · 검토 대기
- 대조 항목 ‘자기 또는 타인’ → `/pre/args/1/args/1/args/1/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘상당한 이유’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘상당한 이유’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CA-SLOT-21-1-REASONABLE` · 검토 대기
- 대조 항목 ‘벌하지 아니한다’ → `/effect/polarity` = `refrain` · 검토 대기

# 형사소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CRIMINAL-PROCEDURE-ACT · 모듈 statutes/criminal_procedure_act
- 입력 조건 폐기 입력 chargedCaseNotCrime · 대체 입력 cpa_325_case_not_criminal
- 외부 전제로 허용하는 판단 제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts)

## RULE-CPA-307-1 · 제307조 제1항 — 범죄사실 인정의 증거 기초

> 사실의 인정은 증거에 의하여야 한다.

원문 CPA-ART-307-1 · SHA-256 9f52f347997b63bd94c03f399154911a9b2c8f9bf97a65e5d2d9e4facae49f9c

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 해당 피고인의 이 공소사실에 관하여 인정의 기초로 쓸 증거가 있음 (chargedFactsBasedOnEvidence · 부담 prosecutor))
- 예외 없음
- 도출 제도적 사실 evidence_basis(chargedFacts)
- 해석 선택 [modelingAssumption] 증거에 의하여야 → 기준일까지의 공소사실에 관해 사용할 수 있는 증거의 유무를 확인함 (개별 증거의 증거능력과 종합적인 증명도를 분리함)
- 대조 항목 ‘증거에 의하여야’ → `/pre/args/1/args/0` = `chargedFactsBasedOnEvidence` · 검토 대기

## RULE-CPA-307-2 · 제307조 제2항 — 합리적인 의심이 없는 정도의 범죄사실 증명

> 범죄사실의 인정은 합리적인 의심이 없는 정도의 증명에 이르러야 한다.

원문 CPA-ART-307-2 · SHA-256 171284013df01792386c9d6d210bf191956c91de176a49070f0d2669965b23e2

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 prosecutor
- 참조 RULE-CPA-307-1
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (제도적 사실 evidence_basis(chargedFacts) 그리고 미결 판단 심리 대상 범죄사실 전체의 증명 (CPA-SLOT-307-2-CHARGED-FACTS · beyondReasonableDoubt · 부담 prosecutor)))
- 예외 없음
- 도출 제도적 사실 charged_facts_established(defendant, chargedFacts)
- 판단 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 evidence_basis(chargedFacts) · 도출 후보 RULE-CPA-307-1 · 외부 전제 불허
- 해석 선택 [openForPlane2] 합리적인 의심이 없는 정도 → 검사 부담의 범죄사실 전체에 단일 증명도를 요구 (증거 종합은 외부 평가에 맡기고 입력자가 증명책임을 바꿀 수 없게 함)
- 대조 항목 ‘범죄사실의 인정’ → `/pre/args/1/args/0/args/0/args/0` = `evidence_basis` · 검토 대기
- 대조 항목 ‘합리적인 의심이 없는 정도’ → `/pre/args/1/args/1/args/3` = `beyondReasonableDoubt` · 검토 대기

## RULE-CPA-325 · 제325조(무죄의 판결) — 범죄 불성립 또는 범죄사실 증명 부족에 따른 무죄 선고 의무

> 피고사건이 범죄로 되지 아니하거나 범죄사실의 증명이 없는 때에는 판결로써 무죄를 선고하여야 한다.

원문 CPA-ART-325 · SHA-256 13a28eac9cb4eaff36616e83b3201ff194cadff63844baa8618a2f38b55b0450

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-307-2
- 적용 기준 asOf · 2008-01-01부터 (종료일 미정)
- 요건 (criminalActDate ≤ 평가일 그리고 (기준일에 이 피고사건의 본안판결 단계에 도달함 (criminalMeritsDecisionDue · 부담 court) 그리고 (제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts) 또는 부정(제도적 사실 charged_facts_established(defendant, chargedFacts)))))
- 예외 없음
- 도출 지위 의무 · court → defendant · 작위 pronounce_acquittal_by_judgment
- 대조용 표준 지위 · 지위 청구권 · defendant → court · 작위 pronounce_acquittal_by_judgment
- 대조용 대립 지위 · 지위 자유 · court → defendant · 부작위 pronounce_acquittal_by_judgment
- 판단 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 cpa_325_case_not_criminal(defendant, chargedFacts) · 도출 후보 없음 · 외부 전제 허용
- 판단 참조 /pre/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 charged_facts_established(defendant, chargedFacts) · 도출 후보 RULE-CPA-307-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 판결로써 → 본안판결 단계가 확인된 한 피고사건만 처리 (공소사실상 행위일은 특정하되 실제 행위를 추정하지 않으며 판결 선고 자체는 외부에서 확인)
- 해석 선택 [modelingAssumption] 범죄로 되지 아니하거나 → 이 피고사건의 법률상 범죄 불성립을 증명도와 구별한 외부 법률평가로 받음 (범죄사실이 증명되어도 별도로 무죄 사유가 성립할 수 있음)
- 해석 선택 [modelingAssumption] 증명이 없는 → 제307조의 범죄사실 증명 판단을 층별로 부정 (증명 실패의 재판상 효과를 사실의 반대 증명이나 기록 미입력과 구별함)
- 대조 항목 ‘범죄로 되지 아니하거나’ → `/pre/args/1/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘증명이 없는’ → `/pre/args/1/args/1/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘범죄사실의 증명’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `charged_facts_established` · 검토 대기
- 대조 항목 ‘판결로써 무죄를 선고하여야’ → `/effect/action` = `pronounce_acquittal_by_judgment` · 검토 대기
- 대조 항목 ‘피고사건이 범죄로 되지 아니하거나’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `cpa_325_case_not_criminal` · 검토 대기

## RULE-CPA-423 · 제423조 — 재심 청구의 관할

> 재심의 청구는 원판결의 법원이 관할한다.

원문 CPA-ART-423 · SHA-256 8e68e3f5c010939129db5cf511e60565f7a7c41b52c2076f8d36c896aa85e3bc

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 적용 기준 retrialRequestDate · 2004-10-16부터 (종료일 미정)
- 요건 (해당 판결에 관해 형사소송법에 따른 재심을 실제 청구함 (ordinaryCriminalRetrial) [retrialBasis] 그리고 (해당 재심 대상 원판결을 한 법원임 (isOriginalJudgmentCourt) 그리고 retrialRequestDate ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 retrial_original_court(conviction, originalCourt, retrial)
- 해석 선택 [modelingAssumption] 원판결의 법원 → 해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함 (청구의 당부 및 재심개시와 관할을 분리함)
- 대조 항목 ‘재심의 청구’ → `/anchor` = `retrialRequestDate` · 검토 대기
- 대조 항목 ‘원판결의 법원’ → `/pre/args/1/args/0/args/0` = `isOriginalJudgmentCourt` · 검토 대기

## RULE-CPA-434-1 · 제434조 제1항 — 재심청구 전체가 이유 없다고 인정한 법원의 기각결정 의무

> ①재심의 청구가 이유없다고 인정한 때에는 결정으로 기각하여야 한다.

원문 CPA-ART-434-1 · SHA-256 c127c021ef94c42f62090f782b4b3c0b444c81f41e26ad076d86c5e41c65bffd

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-423
- 적용 기준 asOf · 2004-10-16부터 (종료일 미정)
- 요건 (RULE-CPA-423의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial)) [forum] 그리고 (이 법원이 해당 재심청구의 이유에 관하여 결정할 단계에 있음 (retrialMeritsDecisionDue) 그리고 이 법원이 이 재심청구 전체에 이유가 없다고 인정함 (retrialCourtFoundNoReason)))
- 예외 없음
- 도출 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)
- 도출 지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 표준 지위 · 지위 청구권 · retrialApplicant → originalCourt · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 대립 지위 · 지위 자유 · originalCourt → retrialApplicant · 부작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CPA-423 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 이유없다고 인정한 때 → 해당 청구 전체에 대한 법원의 판단을 별도 기록으로 확인함 (특정 재심사유의 부정·자료 누락·방식 위반으로 이유 없음을 추론하지 않음)
- 해석 선택 [modelingAssumption] 결정으로 기각 → 청구인에 대한 법원의 기각결정 의무를 표시함 (의무의 발생만으로 실제 결정을 도출하지 않음)
- 대조 항목 ‘이유없다고 인정한 때’ → `/pre/args/1/args/1/args/0` = `retrialCourtFoundNoReason` · 검토 대기
- 대조 항목 ‘결정으로 기각’ → `/conclusions/1/args/0/action` = `dismiss_groundless_retrial_by_order` · 검토 대기

## RULE-CPA-434-2 · 제434조 제2항 — 이유 없다는 기각결정 뒤 동일한 이유의 재심청구 제한

> ②전항의 결정이 있는 때에는 누구든지 동일한 이유로써 다시 재심을 청구하지 못한다.

원문 CPA-ART-434-2 · SHA-256 6d02d3a41e7d4e34661acd76ca99a320fa9979911198b7ccc7ad35944b7741b6

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 court
- 참조 RULE-CPA-423, RULE-CPA-434-1
- 적용 기준 retrialDismissalDate · 2004-10-16부터 (종료일 미정)
- 요건 (RULE-CPA-423의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial)) [forum] 그리고 (retrialRequestDate이(가) retrialDismissalDate 당일 또는 그 이전 그리고 (retrialDismissalDate ≤ 평가일 그리고 (이 청구에 대해 제434조 제1항의 기각결정이 실제 있었고 효력이 유지됨 (effectiveReasonDismissal) 그리고 법률 판단 이 판결에 대해 다시 주장하려는 이유가 기각결정에서 판단한 이유와 동일함 (CPA-SLOT-434-2-SAME · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CPA-423 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 전항의 결정 → 이유 없다는 실제 기각결정의 존재·효력을 확인함 (재심청구 취하나 다른 사유의 기각은 이 경로에 포함하지 않음)
- 해석 선택 [openForPlane2] 누구든지 동일한 이유 → 청구인의 동일성을 요구하지 않고 같은 판결에 대한 두 이유의 동일성을 근거와 이유가 있는 별도 법률 판단으로 받음 (기각결정의 존재만으로 새로운 이유나 사정 변경에까지 제한을 전파하지 않음)
- 대조 항목 ‘전항의 결정’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `effectiveReasonDismissal` · 검토 대기
- 대조 항목 ‘동일한 이유’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘동일한 이유’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CPA-SLOT-434-2-SAME` · 검토 대기
- 대조 항목 ‘다시 재심을 청구하지 못한다’ → `/conclusions/0/args/0` = `retrial_same_ground_bar` · 검토 대기

# 헌법재판소법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-CONSTITUTIONAL-COURT-ACT · 모듈 statutes/constitutional_court_act

## RULE-CCA-47-1 · 제47조 제1항 — 위헌결정의 기관 기속

> 법률의 위헌결정은 법원과 그 밖의 국가기관 및 지방자치단체를 기속(羈束)한다.

원문 CCA-ART-47-1 · SHA-256 5c57550cd6511aa41fc28ea00badd2f97793f0d4a53d93ccbc2437e536885a9f

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (이 기관은 법원임 (reviewBodyIsCourt) 또는 (이 기관은 그 밖의 국가기관임 (reviewBodyIsStateOrgan) 또는 이 기관은 지방자치단체임 (reviewBodyIsLocalGovernment))))
- 예외 없음
- 도출 제도적 사실 invalidity_binds_body(decision, reviewedNorm, body)
- 해석 선택 [modelingAssumption] 기속 → 위헌결정의 존재와 대상 및 수범기관을 연결함 (판단 이유의 타당성이나 개별인의 유무죄를 도출하지 않음)
- 해석 선택 [modelingAssumption] 위헌결정 → 결정일로 기속 및 효력 상실 조항의 판본을 선택함 (수록 전 결정은 판본 공백으로 두고 결정이 없었다고 보지 않음)
- 대조 항목 ‘위헌결정’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘기속’ → `/conclusions/0/args/0` = `invalidity_binds_body` · 검토 대기

## RULE-CCA-47-2 · 제47조 제2항 — 위헌결정일로부터의 효력 상실

> 위헌으로 결정된 법률 또는 법률의 조항은 그 결정이 있는 날부터 효력을 상실한다.

원문 CCA-ART-47-2 · SHA-256 26c59574532bb36697f938d52f40bcd6d2c334f44f823fe2cb9025875c4de3ef

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 부정(법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 invalid_from_decision(decision, reviewedNorm)
- 해석 선택 [modelingAssumption] 결정이 있는 날부터 → 제3항이 적용되지 않는 대상은 결정일을 포함함 (형벌 관련성 미확정은 비형벌 규정으로 간주하지 않음)
- 대조 항목 ‘그 결정이 있는 날’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘결정이 있는 날부터’ → `/conclusions/0/args/0` = `invalid_from_decision` · 검토 대기

## RULE-CCA-47-3 · 제47조 제3항 — 형벌 조항의 효력 상실과 전부 소급

> 제2항에도 불구하고 형벌에 관한 법률 또는 법률의 조항은 소급하여 그 효력을 상실한다. 다만, 해당 법률 또는 법률의 조항에 대하여 종전에 합헌으로 결정한 사건이 있는 경우에는 그 결정이 있는 날의 다음 날로 소급하여 효력을 상실한다.

원문 CCA-ART-47-3 · SHA-256 ed82367abcf4787450c891074093068d895623235c3c9815d71d40b802f9d466

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요) 그리고 (부정(같은 대상에 대한 선행 합헌결정이 있음 (priorConstitutionality)) 그리고 주 분기 선택 조건 [관찰(priorConstitutionalityDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [0(scalar) = 0(scalar)])))
- 예외 없음
- 도출 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)
- 공통 원문 사유 전부 소급과 종전 합헌결정 다음 날까지의 소급은 효력 상실의 기산점이 다름
- 해석 선택 [modelingAssumption] 소급하여 → 종전 합헌결정의 부재가 확인되어야 전부 소급함 (자료 공백으로 소급 범위를 넓히지 않음)
- 대조 항목 ‘소급하여’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘소급하여’ → `/conclusions/0/args/0` = `penal_invalid_ab_initio` · 검토 대기

## RULE-CCA-47-3-LIMIT · 제47조 제3항 — 종전 합헌결정 다음 날부터의 효력 상실

> 제2항에도 불구하고 형벌에 관한 법률 또는 법률의 조항은 소급하여 그 효력을 상실한다. 다만, 해당 법률 또는 법률의 조항에 대하여 종전에 합헌으로 결정한 사건이 있는 경우에는 그 결정이 있는 날의 다음 날로 소급하여 효력을 상실한다.

원문 CCA-ART-47-3 · SHA-256 ed82367abcf4787450c891074093068d895623235c3c9815d71d40b802f9d466

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 unconstitutionalityDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (법률 판단 위헌으로 결정된 대상이 형벌에 관한 법률 또는 조항인지 (CCA-SLOT-47-PENAL · 근거와 이유 필요) 그리고 (같은 대상에 대한 선행 합헌결정이 있음 (priorConstitutionality) 그리고 priorConstitutionalityDate + 1일 ≤ unconstitutionalityDate)))
- 예외 없음
- 도출 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)
- 공통 원문 사유 전부 소급과 종전 합헌결정 다음 날까지의 소급은 효력 상실의 기산점이 다름
- 해석 선택 [modelingAssumption] 그 결정이 있는 날의 다음 날 → 해당 대상에 관하여 적용할 종전 합헌결정의 날짜를 확인함 (같은 날이나 장래의 결정을 선행 결정으로 쓰지 않으며 복수 결정 간 선택은 입력에서 밝힘)
- 대조 항목 ‘제2항에도 불구하고’ → `/anchor` = `unconstitutionalityDate` · 검토 대기
- 대조 항목 ‘다음 날’ → `/conclusions/0/args/0` = `penal_invalid_after_prior_decision` · 검토 대기

## RULE-CCA-47-4-SCOPE · 제47조 제4항 — 형벌 조항의 소급 실효와 유죄판결의 시간상 중복 가능성

> 제3항의 경우에 위헌으로 결정된 법률 또는 법률의 조항에 근거한 유죄의 확정판결에 대하여는 재심을 청구할 수 있다.

원문 CCA-ART-47-4 · SHA-256 75c04f676ce52db4da42f32ba25d82042b895da9cabfec273e2814ed38c162fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 참조 RULE-CCA-47-3, RULE-CCA-47-3-LIMIT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (이 조항에 근거한 해당 유죄판결이 확정됨 (finalConvictionBasedOnReviewedNorm) 그리고 (convictionFinalDate ≤ 평가일 그리고 (주 분기 선택 조건 [관찰(convictionJudgmentDate) 중 하나라도 기록에 있음]에 해당하면 [convictionJudgmentDate이(가) convictionFinalDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (RULE-CCA-47-3의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)) 또는 (RULE-CCA-47-3-LIMIT의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)) 그리고 priorConstitutionalityDate + 1일 ≤ convictionFinalDate)))))
- 예외 없음
- 도출 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction)
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3-LIMIT · 외부 전제 불허
- 공통 원문 사유 소급 기간과 겹칠 가능성이 있는 유죄 확정판결과 해당 판결에 대한 실제 청구사유를 구별함
- 해석 선택 [modelingAssumption] 제3항의 경우 → 전부 소급 또는 제한 소급의 성립을 해당 근거에서 확인함 (해당 조항을 적용한 판결이 소급 기간이 시작되기 전에 이미 확정되었으면 시간상 겹칠 수 없음)
- 해석 선택 [openForPlane2] 근거한 → 이미 확정된 뒤 시작하는 소급 구간은 제외하고, 제한 소급이 미치는지는 별도 심사함 (범행일·선고일·확정일 중 어느 하나만으로 구체적 포섭을 긍정하지 않음)
- 대조 항목 ‘근거한 유죄의 확정판결’ → `/pre/args/0/args/0` = `finalConvictionBasedOnReviewedNorm` · 검토 대기
- 대조 항목 ‘제3항의 경우’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `RULE-CCA-47-3-LIMIT` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/dayLE/later/event/key` = `convictionFinalDate` · 검토 대기
- 대조 항목 ‘제3항의 경우’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/dayLE/days` = `1` · 검토 대기

## RULE-CCA-47-4 · 제47조 제4항 — 유죄 확정판결에 대한 재심 청구 가능성

> 제3항의 경우에 위헌으로 결정된 법률 또는 법률의 조항에 근거한 유죄의 확정판결에 대하여는 재심을 청구할 수 있다.

원문 CCA-ART-47-4 · SHA-256 75c04f676ce52db4da42f32ba25d82042b895da9cabfec273e2814ed38c162fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 형사 엄격해석 · 주장자 applicant
- 참조 RULE-CCA-47-4-SCOPE, RULE-CCA-47-3, RULE-CCA-47-3-LIMIT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-4-SCOPE의 지지 경로로 성립한 판단 (제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction)) 그리고 (RULE-CCA-47-3의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm)) 또는 (RULE-CCA-47-3-LIMIT의 지지 경로로 성립한 판단 (제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm)) 그리고 법률 판단 종전 합헌결정 다음 날부터의 효력 상실이 이 유죄판결의 해당 조항 적용에 미침 (CCA-SLOT-47-4-SCOPE · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction) · 도출 후보 RULE-CCA-47-4-SCOPE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) · 도출 후보 RULE-CCA-47-3-LIMIT · 외부 전제 불허
- 공통 원문 사유 소급 기간과 겹칠 가능성이 있는 유죄 확정판결과 해당 판결에 대한 실제 청구사유를 구별함
- 해석 선택 [openForPlane2] 유죄의 확정판결 → 제한 소급인 경우 시간상 중복 가능성에 더해 해당 판결에 대한 구체적 적용을 별도 확인함 (청구사유가 인정되어도 재심 개시나 본안 결론을 도출하지 않음)
- 대조 항목 ‘제3항의 경우’ → `/pre/args/0/args/0` = `RULE-CCA-47-4-SCOPE` · 검토 대기
- 대조 항목 ‘근거한 유죄의 확정판결’ → `/pre/args/1/args/1/args/1/args/0` = `CCA-SLOT-47-4-SCOPE` · 검토 대기
- 대조 항목 ‘재심을 청구’ → `/conclusions/0/args/0` = `statutory_retrial_available` · 검토 대기

## RULE-CCA-47-5-REQUEST · 제47조 제5항 — 위헌결정과 해당 유죄판결을 특정한 실제 재심청구

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 ((대상 법률 또는 조항에 대한 위헌결정이 있음 (normDeclaredUnconstitutional) 그리고 unconstitutionalityDate ≤ 평가일) 그리고 (해당 유죄판결에 대하여 이 위헌결정을 들어 제4항의 재심을 실제 청구함 (constitutionalRetrialRequested) 그리고 (unconstitutionalityDate이(가) retrialRequestDate 당일 또는 그 이전 그리고 (convictionFinalDate이(가) retrialRequestDate 당일 또는 그 이전 그리고 retrialRequestDate ≤ 평가일))))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial)
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 제4항의 재심 → 위헌결정과 확정 후 제4항을 원용한 특정 청구의 기록을 확인함 (청구 사실은 위헌결정이 이 유죄판결에 실제로 미치는지에 대한 판단과 구별함)
- 대조 항목 ‘제4항의 재심’ → `/anchor` = `retrialRequestDate` · 검토 대기
- 대조 항목 ‘제4항의 재심’ → `/pre/args/1/args/0/args/0` = `constitutionalRetrialRequested` · 검토 대기

## RULE-CCA-47-5 · 제47조 제5항 — 위헌결정으로 인한 재심 청구의 형사절차 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-CCA-47-5-REQUEST, RULE-CCA-47-4, RULE-CPA-423
- 준용 대상 RULE-CPA-423 · 대체할 요건 retrialBasis · 전개 규칙 RULE-CCA-47-5-FORUM
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-REQUEST의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial)) 그리고 (RULE-CCA-47-4의 지지 경로로 성립한 판단 (제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction)) 또는 법률 판단 제4항의 청구사유 인정과 별도로 이 청구가 제5항의 절차상 심사 대상임 (CCA-SLOT-47-5-PROCEDURE · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-REQUEST · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction) · 도출 후보 RULE-CCA-47-4 · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [openForPlane2] 준용한다 → 제4항의 사유가 성립하거나 해당 청구의 절차상 포섭을 별도로 확인한 때에 관할 규정을 준용함 (청구사유 부정만으로 관할을 부정하지 않으며 청구 사실만으로 특별 절차의 적용을 단정하지 않음)
- 대조 항목 ‘제4항의 재심’ → `/pre/args/1/args/1/args/0` = `CCA-SLOT-47-5-PROCEDURE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/conclusions/0/args/0` = `criminal_retrial_procedure_applies` · 검토 대기

## RULE-CCA-47-5-DISMISS · 제47조 제5항 — 이유 없는 청구의 기각결정 의무에 관한 규정 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CCA-47-5-FORUM, RULE-CPA-434-1
- 준용 대상 RULE-CPA-434-1 · 대체할 요건 forum · 전개 규칙 RULE-CCA-47-5-DISMISS-APPLIED
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 RULE-CCA-47-5-FORUM의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CCA-47-5-FORUM · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 대조 항목 ‘준용한다’ → `/pre/args/0` = `RULE-CCA-47-5-FORUM` · 검토 대기
- 대조 항목 ‘형사소송법’ → `/mutatis/targetRuleId` = `RULE-CPA-434-1` · 검토 대기

## RULE-CCA-47-5-REPEAT · 제47조 제5항 — 동일한 이유의 재청구 제한에 관한 규정 준용

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CCA-47-5-FORUM, RULE-CPA-434-2
- 준용 대상 RULE-CPA-434-2 · 대체할 요건 forum · 전개 규칙 RULE-CCA-47-5-REPEAT-APPLIED
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 RULE-CCA-47-5-FORUM의 지지 경로로 성립한 판단 (제도적 사실 retrial_original_court(conviction, originalCourt, retrial))
- 예외 없음
- 도출 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) · 도출 후보 RULE-CCA-47-5-FORUM · 외부 전제 불허
- 공통 원문 사유 위헌결정을 원용한 청구 기록과 그 청구에 준용하는 절차를 구별함
- 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 대조 항목 ‘준용한다’ → `/pre/args/0` = `RULE-CCA-47-5-FORUM` · 검토 대기
- 대조 항목 ‘형사소송법’ → `/mutatis/targetRuleId` = `RULE-CPA-434-2` · 검토 대기

## RULE-CCA-47-5-FORUM · 제47조 제5항 — 위헌결정으로 인한 재심 청구의 형사절차 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-CPA-423, RULE-CCA-47-5
- 적용 기준 retrialRequestDate · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5의 지지 경로로 성립한 판단 (제도적 사실 criminal_retrial_procedure_applies(conviction, retrial)) 그리고 (해당 재심 대상 원판결을 한 법원임 (isOriginalJudgmentCourt) 그리고 retrialRequestDate ≤ 평가일))
- 예외 없음
- 도출 제도적 사실 retrial_original_court(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial) · 도출 후보 RULE-CCA-47-5 · 외부 전제 불허
- 원규칙 RULE-CPA-423
- 준용을 정한 규칙 RULE-CCA-47-5 · 원문 CCA-ART-47-5 · 판본 기준 retrialRequestDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [openForPlane2] 준용한다 → 제4항의 사유가 성립하거나 해당 청구의 절차상 포섭을 별도로 확인한 때에 관할 규정을 준용함 (청구사유 부정만으로 관할을 부정하지 않으며 청구 사실만으로 특별 절차의 적용을 단정하지 않음)
- 준용한 원규칙 RULE-CPA-423 · 원문 CPA-ART-423 · 판본 기준 retrialRequestDate · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 retrialBasis은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 원판결의 법원 → 해당 청구일을 기준으로 대상 판결과 심사할 법원의 일치 여부를 확인함 (청구의 당부 및 재심개시와 관할을 분리함)
- 대조 항목 ‘준용한다’ → `/conclusions/0/args/0` = `retrial_original_court` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CPA-423` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5` · 검토 대기

## RULE-CCA-47-5-DISMISS-APPLIED · 제47조 제5항 — 이유 없는 청구의 기각결정 의무에 관한 규정 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 행위 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CPA-434-1, RULE-CCA-47-5-DISMISS
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-DISMISS의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial)) 그리고 (이 법원이 해당 재심청구의 이유에 관하여 결정할 단계에 있음 (retrialMeritsDecisionDue) 그리고 이 법원이 이 재심청구 전체에 이유가 없다고 인정함 (retrialCourtFoundNoReason)))
- 예외 없음
- 도출 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)
- 도출 지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 표준 지위 · 지위 청구권 · retrialApplicant → originalCourt · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 대조용 대립 지위 · 지위 자유 · originalCourt → retrialApplicant · 부작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial]
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-DISMISS · 외부 전제 불허
- 원규칙 RULE-CPA-434-1
- 준용을 정한 규칙 RULE-CCA-47-5-DISMISS · 원문 CCA-ART-47-5 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 준용한 원규칙 RULE-CPA-434-1 · 원문 CPA-ART-434-1 · 판본 기준 asOf · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 forum은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 이유없다고 인정한 때 → 해당 청구 전체에 대한 법원의 판단을 별도 기록으로 확인함 (특정 재심사유의 부정·자료 누락·방식 위반으로 이유 없음을 추론하지 않음)
- 원형 해석 참고 [modelingAssumption] 결정으로 기각 → 청구인에 대한 법원의 기각결정 의무를 표시함 (의무의 발생만으로 실제 결정을 도출하지 않음)
- 대조 항목 ‘형사소송법’ → `/derivedFrom` = `RULE-CPA-434-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `retrialCourtFoundNoReason` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5-DISMISS` · 검토 대기

## RULE-CCA-47-5-REPEAT-APPLIED · 제47조 제5항 — 동일한 이유의 재청구 제한에 관한 규정 준용 (준용 전개)

> 제4항의 재심에 대하여는 「형사소송법」을 준용한다.

원문 CCA-ART-47-5 · SHA-256 c861ddfa72c637dd38e5e88e0e2c704c82ba31d82168355655b6e07c63f8cac0

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 court
- 참조 RULE-CPA-434-2, RULE-CCA-47-5-REPEAT
- 적용 기준 asOf · 2014-05-20부터 (종료일 미정)
- 요건 (RULE-CCA-47-5-REPEAT의 지지 경로로 성립한 판단 (제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial)) 그리고 (retrialRequestDate이(가) retrialDismissalDate 당일 또는 그 이전 그리고 (retrialDismissalDate ≤ 평가일 그리고 (이 청구에 대해 제434조 제1항의 기각결정이 실제 있었고 효력이 유지됨 (effectiveReasonDismissal) 그리고 법률 판단 이 판결에 대해 다시 주장하려는 이유가 기각결정에서 판단한 이유와 동일함 (CPA-SLOT-434-2-SAME · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial) · 도출 후보 RULE-CCA-47-5-REPEAT · 외부 전제 불허
- 원규칙 RULE-CPA-434-2
- 준용을 정한 규칙 RULE-CCA-47-5-REPEAT · 원문 CCA-ART-47-5 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 이 청구에 적용된 형사소송법 제423조의 관할 경로만 교체함 (제434조의 이유 판단과 실제 기각결정 및 이유의 동일성은 각각 별도 확인함)
- 준용한 원규칙 RULE-CPA-434-2 · 원문 CPA-ART-434-2 · 판본 기준 retrialDismissalDate · 형사 엄격해석 · 열거 방식 미분류
- 원형 요건 forum은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 전항의 결정 → 이유 없다는 실제 기각결정의 존재·효력을 확인함 (재심청구 취하나 다른 사유의 기각은 이 경로에 포함하지 않음)
- 원형 해석 참고 [openForPlane2] 누구든지 동일한 이유 → 청구인의 동일성을 요구하지 않고 같은 판결에 대한 두 이유의 동일성을 근거와 이유가 있는 별도 법률 판단으로 받음 (기각결정의 존재만으로 새로운 이유나 사정 변경에까지 제한을 전파하지 않음)
- 대조 항목 ‘형사소송법’ → `/derivedFrom` = `RULE-CPA-434-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `CPA-SLOT-434-2-SAME` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-CCA-47-5-REPEAT` · 검토 대기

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

# 법령 등 공포에 관한 법률 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-PROMULGATION · 모듈 statutes/promulgation_act

## RULE-PROM-13 · 제13조 — 특별한 규정이 없는 대통령령의 시행 대기기간 경과

> 대통령령, 총리령 및 부령은 특별한 규정이 없으면 공포한 날부터 20일이 경과함으로써 효력을 발생한다.

원문 PROM-ART-13 · SHA-256 8fc8094171f2f1295032f89ac88a8a478b904488c44b0f5b0810fb4bbacf7fc4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 president
- 적용 기준 asOf · 2018-10-16부터 (종료일 미정)
- 요건 (이 대통령령의 시행일에 특별한 규정이 없음 (decreeNoSpecialCommencement) 그리고 decreePublicationDate + 21일 ≤ 평가일)
- 예외 없음
- 도출 제도적 사실 decree_default_wait_elapsed(decree)
- 해석 선택 [modelingAssumption] 공포한 날부터 20일이 경과함으로써 → 대통령령에 한해 공포일을 제외한 20일이 지난 다음 날부터 기간 경과를 인정함 (발령 권능, 공포 행위와 시행유예기간 준수는 독립된 문제여서 이 기간 판단으로 인정하지 않음)
- 대조 항목 ‘특별한 규정이 없으면’ → `/pre/args/0/args/0` = `decreeNoSpecialCommencement` · 검토 대기
- 대조 항목 ‘공포한 날부터 20일이 경과’ → `/pre/args/1/args/0/dayLE/days` = `21` · 검토 대기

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

# 도로법 시행령 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-DECREE-ROAD · 모듈 decrees/road_act_decree

## RULE-ROAD-DEC-55-1 · 제55조 본문 및 제1호 — 도로점용허가 대상 시설 중 제1호 해당 여부

> 법 제61조제3항에 따라 도로점용허가(법 제107조에 따라 국가 또는 지방자치단체가 시행하는 사업에 관계되는 점용인 경우에는 협의 또는 승인을 말한다)를 받아 도로를 점용할 수 있는 공작물ㆍ물건, 그 밖의 시설의 종류는 다음 각 호와 같다.
1. 전봇대ㆍ전선, 공중선, 가로등, 변압탑, 지중배전용기기함, 무선전화기지국, 종합유선방송용단자함, 발신전용휴대전화기지국, 교통량검지기, 주차측정기, 전기자동차 충전시설, 태양광발전시설, 태양열발전시설, 풍력발전시설, 우체통, 소화전, 모래함, 제설용구함, 공중전화, 송전탑, 그 밖에 이와 유사한 것

원문 ROAD-DEC-55-1 · SHA-256 897ba1cec9b45b1db132c21e36d5639ade7e21e5d50b43e153e3233fe0b362a4

- 대통령령(위계 4) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-ROAD-61-3
- 위임 근거 RULE-ROAD-61-3 · 사항 roadFacilityKinds · 범위 도로점용허가 대상 공작물·물건 및 시설의 종류
- 적용 기준 asOf · 2026-09-18부터 (종료일 미정)
- 요건 (신청 시설이 가로등임 (roadFacilityIsLamp) 또는 (가로등 외에 제1호에 명시적으로 열거된 종류임 (roadFacilityOtherNamedKind) 또는 법률 판단 이 시설이 도로법 시행령 제55조 제1호에 열거된 시설과 유사한 것에 해당하는가 (ROAD-SLOT-55-SIMILAR · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 road_listed_facility(facility, roadApplication)
- 해석 선택 [modelingAssumption] 그 밖에 이와 유사한 것 → 가로등·나머지 명시 열거·유사성을 독립 경로로 두고 유사성은 열거된 시설과의 비교 근거를 갖춘 법률 평가로 둠 (제1호 불해당만으로 다른 호의 대상까지 부정하지 않음)
- 대조 항목 ‘법 제61조제3항’ → `/delegation/parentId` = `RULE-ROAD-61-3` · 검토 대기
- 대조 항목 ‘가로등’ → `/pre/args/0/args/0` = `roadFacilityIsLamp` · 검토 대기
- 대조 항목 ‘그 밖에 이와 유사한 것’ → `/pre/args/1/args/1/args/0` = `ROAD-SLOT-55-SIMILAR` · 검토 대기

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

# 행정소송법 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

법령 KR-LAW-ADMIN-LITIGATION · 모듈 statutes/administrative_litigation_act
- 외부 전제로 허용하는 판단 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)
- 외부 전제로 허용하는 판단 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod)

## RULE-AL-18-1 · 제18조 제1항 — 다른 법률의 재결 전치 규정이 없는 경우의 직접 제소

> ①취소소송은 법령의 규정에 의하여 당해 처분에 대한 행정심판을 제기할 수 있는 경우에도 이를 거치지 아니하고 제기할 수 있다. 다만, 다른 법률에 당해 처분에 대한 행정심판의 재결을 거치지 아니하면 취소소송을 제기할 수 없다는 규정이 있는 때에는 그러하지 아니하다.

원문 AL-ART-18-1 · SHA-256 47abc617235ffacf0de45e188e05b56d3fc14bc9265593fe89d6b25a93c8461d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 부정(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 도출 제도적 사실 annulment_review_optional_under_article_18_1(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1/args/0 (부정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 다른 법률 → 이 사건의 재결 전치 규정은 외부 법률판단으로 확인함 (다른 법률의 미검토를 규정 부재로 보지 않음. 이 항의 적용 여부로 기간 준수나 소송 적법성을 정하지 않음)
- 대조 항목 ‘다른 법률’ → `/pre/args/1/args/0/args/0/args/0` = `annulment_review_required_by_other_act` · 검토 대기
- 대조 항목 ‘거치지 아니하고’ → `/conclusions/0/args/0` = `annulment_review_optional_under_article_18_1` · 검토 대기

## RULE-AL-18-2 · 제18조 제2항 — 심판청구 후 재결을 기다리지 않아도 되는 경우

> ②제1항 단서의 경우에도 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판의 재결을 거치지 아니하고 취소소송을 제기할 수 있다. 1. 행정심판청구가 있은 날로부터 60일이 지나도 재결이 없는 때 2. 처분의 집행 또는 절차의 속행으로 생길 중대한 손해를 예방하여야 할 긴급한 필요가 있는 때 3. 법령의 규정에 의한 행정심판기관이 의결 또는 재결을 하지 못할 사유가 있는 때 4. 그 밖의 정당한 사유가 있는 때

원문 AL-ART-18-2 · SHA-256 6e66e8bd895083588160ad9c06b72a2e038b99ac81e1bd62a4281dafc1ec46dd

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-4
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-18-4의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)) 그리고 ((이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled) 그리고 (dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate ≤ 평가일)) 그리고 ((주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]) 그리고 ((administrativeAppealDate + 61일 ≤ 평가일 그리고 청구일과 재결 부재에 관한 소명 자료가 있음 (reviewDelayShown · 증명도 primaFacie · 부담 plaintiff)) 또는 ((미결 판단 집행 또는 절차 속행으로 예상되는 손해의 발생 경위·규모·시기에 관한 기초 사실이 있음 (AL-SLOT-18-2-URGENT-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 중대한 손해를 예방할 긴급한 필요가 인정되는가 (AL-SLOT-18-2-URGENT-ASSESSMENT · 근거와 이유 필요)) 또는 ((미결 판단 심판기관의 의결 또는 재결을 방해하는 것으로 주장된 사정이 있음 (AL-SLOT-18-2-UNABLE-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 사정이 법령상 의결 또는 재결을 하지 못할 사유인가 (AL-SLOT-18-2-UNABLE-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 재결을 거치지 않은 이유로 주장된 사정이 있었음 (AL-SLOT-18-2-OTHER-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 사정이 재결을 거치지 않을 그 밖의 정당한 사유인가 (AL-SLOT-18-2-OTHER-ASSESSMENT · 근거와 이유 필요))))))))
- 예외 없음
- 도출 제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-4 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 재결을 거치지 아니하고 → 처분일 이후의 실제 심판청구부터 재결일 전까지를 확인함 (이미 정본을 송달받았다면 미재결로 보지 않음. 미송달만으로 재결 부재를 추론하지 않음)
- 해석 선택 [modelingAssumption] 60일이 지나도 → 청구일을 제외한 60일이 지난 뒤 재결이 없는지를 확인함 (기간의 경과와 미재결 자료를 모두 요구함. 나머지 세 사유에는 60일을 적용하지 않음)
- 해석 선택 [openForPlane2] 그 밖의 정당한 사유 → 원고의 소명이 필요한 별도 판단으로 둠 (제소기간에 관한 정당한 사유와 공유하지 않음)
- 대조 항목 ‘제1항 단서’ → `/pre/args/0/args/0` = `RULE-AL-18-4` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/0/args/0/args/0/0` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/0/args/1/args/0/0` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘60일이 지나도’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `61` · 검토 대기
- 대조 항목 ‘재결이 없는 때’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/2` = `primaFacie` · 검토 대기
- 대조 항목 ‘긴급한 필요’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-18-2-URGENT-FACTS` · 검토 대기
- 대조 항목 ‘긴급한 필요’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-18-2-URGENT-ASSESSMENT` · 검토 대기
- 대조 항목 ‘의결 또는 재결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-18-2-UNABLE-FACTS` · 검토 대기
- 대조 항목 ‘의결 또는 재결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-18-2-UNABLE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘그 밖의 정당한 사유’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-18-2-OTHER-FACTS` · 검토 대기
- 대조 항목 ‘그 밖의 정당한 사유’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-18-2-OTHER-ASSESSMENT` · 검토 대기

## RULE-AL-18-3 · 제18조 제3항 — 심판청구 자체를 생략할 수 있는 경우

> ③제1항 단서의 경우에 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판을 제기함이 없이 취소소송을 제기할 수 있다. 1. 동종사건에 관하여 이미 행정심판의 기각재결이 있은 때 2. 서로 내용상 관련되는 처분 또는 같은 목적을 위하여 단계적으로 진행되는 처분중 어느 하나가 이미 행정심판의 재결을 거친 때 3. 행정청이 사실심의 변론종결후 소송의 대상인 처분을 변경하여 당해 변경된 처분에 관하여 소를 제기하는 때 4. 처분을 행한 행정청이 행정심판을 거칠 필요가 없다고 잘못 알린 때

원문 AL-ART-18-3 · SHA-256 6f7befe1c196725a5e1b332cc57ee39c67cb881cef970665c8eb986bd64b05fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 열거 방식 한정열거
- 참조 RULE-AL-18-4
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-18-4의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)) 그리고 ((주 분기 선택 조건 [관찰(administrativeAppealDate) 중 하나라도 기록에 있음]에 해당하면 [부정(administrativeAppealDate ≤ 평가일)], 그 밖에는 [부정(이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled))] 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate, reviewNotDecided) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)]], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate, reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]], 그 밖에는 [1(scalar) = 1(scalar)])) 그리고 ((adminSimilarDecisionDate ≤ 평가일 그리고 (미결 판단 다른 사건에 관하여 행정심판 기각재결이 있었음 (AL-SLOT-18-3-SIMILAR-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 그 기각재결이 동종사건에 관한 것인가 (AL-SLOT-18-3-SIMILAR-ASSESSMENT · 근거와 이유 필요))) 또는 ((adminLinkedDecisionDate ≤ 평가일 그리고 ((미결 판단 해당 재결의 대상 처분과 이 처분의 내용상 연결 근거로 든 구체적 사실이 있음 (AL-SLOT-18-3-LINKED-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 이들 처분이 내용상 서로 관련된 처분인가 (AL-SLOT-18-3-LINKED-ASSESSMENT · 근거와 이유 필요)) 또는 (미결 판단 해당 재결의 대상 처분과 이 처분의 순서·추진 경위에 관한 주장 사실이 있음 (AL-SLOT-18-3-STAGED-FACTS · primaFacie · 부담 plaintiff) 그리고 법률 판단 이들 처분이 같은 목적을 위하여 단계적으로 진행되는 처분인가 (AL-SLOT-18-3-STAGED-ASSESSMENT · 근거와 이유 필요)))) 또는 (((adminHearingClosedDate + 1일 ≤ dispositionDate 또는 (adminHearingClosedDate이(가) dispositionDate 당일 또는 그 이전 그리고 (dispositionDate이(가) adminHearingClosedDate 당일 또는 그 이전 그리고 같은 날 사실심의 변론종결 후에 처분을 변경함 (adminChangedLaterSameDay · 증명도 primaFacie · 부담 plaintiff)))) 그리고 행정청이 종전 소송 대상 처분을 변경하여 그 변경 처분에 관해 제소함 (adminChangedSuit · 증명도 primaFacie · 부담 plaintiff)) 또는 처분청이 행정심판을 거칠 필요가 없다고 잘못 알림 (adminIncorrectBypassNotice · 증명도 primaFacie · 부담 plaintiff))))))
- 예외 없음
- 도출 제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-4 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 제기함이 없이 → 이 처분에 심판청구를 하지 않은 경우만 다룸 (이 심판의 재결이나 정본 송달이 이미 확인되면 청구 생략을 인정하지 않음. 동종사건이나 관련 처분의 재결은 구별함)
- 해석 선택 [modelingAssumption] 변론종결후 → 처분일은 변경된 처분의 날짜이며 같은 날은 별도 선후 자료를 요구함 (시간 순서만으로 변경된 처분에 대한 소송인지 추론하지 않음)
- 해석 선택 [modelingAssumption] 거칠 필요가 없다고 → 처분청의 전치 불필요 오고지를 별도로 확인함 (심판청구가 가능하다는 오고지와 구별함)
- 대조 항목 ‘제기함이 없이’ → `/pre/args/1/args/0/args/0/args/0/0` = `administrativeAppealDate` · 검토 대기
- 대조 항목 ‘동종사건’ → `/pre/args/1/args/1/args/0/args/1/args/0/args/0` = `AL-SLOT-18-3-SIMILAR-FACTS` · 검토 대기
- 대조 항목 ‘동종사건’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/0` = `AL-SLOT-18-3-SIMILAR-ASSESSMENT` · 검토 대기
- 대조 항목 ‘내용상 관련되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0/args/0` = `AL-SLOT-18-3-LINKED-FACTS` · 검토 대기
- 대조 항목 ‘내용상 관련되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/1/args/0` = `AL-SLOT-18-3-LINKED-ASSESSMENT` · 검토 대기
- 대조 항목 ‘단계적으로 진행되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0/args/0` = `AL-SLOT-18-3-STAGED-FACTS` · 검토 대기
- 대조 항목 ‘단계적으로 진행되는 처분’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0` = `AL-SLOT-18-3-STAGED-ASSESSMENT` · 검토 대기
- 대조 항목 ‘변론종결후’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/1/args/0` = `adminChangedSuit` · 검토 대기
- 대조 항목 ‘거칠 필요가 없다고’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0` = `adminIncorrectBypassNotice` · 검토 대기
- 대조 항목 ‘잘못 알린 때’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/2` = `primaFacie` · 검토 대기

## RULE-AL-18-4 · 제18조 제4항 — 필요적 전치의 예외사유에 관한 소명 기준

> ④제2항 및 제3항의 규정에 의한 사유는 이를 소명하여야 한다.

원문 AL-ART-18-4 · SHA-256 e58d3fc09ec7682af6e3df5381f4bccef6ef3a1199a9749654450d950d0bfafe

- 법률(위계 5) · 증거 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction))
- 예외 없음
- 도출 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [modelingAssumption] 소명하여야 한다 → 전치 예외를 주장하는 원고에게 각 사유별 소명 기준을 적용함 (소명의 필요성과 개별 사유가 실제로 소명되었는지를 구별함)
- 대조 항목 ‘소명하여야 한다’ → `/conclusions/0/args/0` = `annulment_review_exception_showing_required` · 검토 대기

## RULE-AL-18-2-FILED · 제18조 제2항 — 제소 당시의 전치 예외 · 제18조 제2항

> ②제1항 단서의 경우에도 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판의 재결을 거치지 아니하고 취소소송을 제기할 수 있다. 1. 행정심판청구가 있은 날로부터 60일이 지나도 재결이 없는 때 2. 처분의 집행 또는 절차의 속행으로 생길 중대한 손해를 예방하여야 할 긴급한 필요가 있는 때 3. 법령의 규정에 의한 행정심판기관이 의결 또는 재결을 하지 못할 사유가 있는 때 4. 그 밖의 정당한 사유가 있는 때

원문 AL-ART-18-2 · SHA-256 6e66e8bd895083588160ad9c06b72a2e038b99ac81e1bd62a4281dafc1ec46dd

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-18-2의 지지 경로로 성립한 판단 (제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_without_review_decision(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-2 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 취소소송을 제기할 수 있다 → 실제 제소일의 전치 예외 유무만 확인함 (사후의 요건 보완이나 다른 소송요건을 이 결론으로 판단하지 않음)
- 대조 항목 ‘취소소송을 제기’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘재결을 거치지 아니하고’ → `/pre/args/1/args/0` = `RULE-AL-18-2` · 검토 대기

## RULE-AL-18-3-FILED · 제18조 제3항 — 제소 당시의 전치 예외 · 제18조 제3항

> ③제1항 단서의 경우에 다음 각호의 1에 해당하는 사유가 있는 때에는 행정심판을 제기함이 없이 취소소송을 제기할 수 있다. 1. 동종사건에 관하여 이미 행정심판의 기각재결이 있은 때 2. 서로 내용상 관련되는 처분 또는 같은 목적을 위하여 단계적으로 진행되는 처분중 어느 하나가 이미 행정심판의 재결을 거친 때 3. 행정청이 사실심의 변론종결후 소송의 대상인 처분을 변경하여 당해 변경된 처분에 관하여 소를 제기하는 때 4. 처분을 행한 행정청이 행정심판을 거칠 필요가 없다고 잘못 알린 때

원문 AL-ART-18-3 · SHA-256 6f7befe1c196725a5e1b332cc57ee39c67cb881cef970665c8eb986bd64b05fc

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-18-3
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-18-3의 지지 경로로 성립한 판단 (제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_without_review_request(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-18-3 · 외부 전제 불허
- 공통 원문 사유 기준일의 전치 예외와 실제 제소 당시의 예외를 구분함
- 해석 선택 [modelingAssumption] 취소소송을 제기할 수 있다 → 실제 제소일의 전치 예외 유무만 확인함 (사후의 요건 보완이나 다른 소송요건을 이 결론으로 판단하지 않음)
- 대조 항목 ‘취소소송을 제기’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘행정심판을 제기함이 없이’ → `/pre/args/1/args/0` = `RULE-AL-18-3` · 검토 대기

## RULE-AL-20-1-APPEAL · 제20조 제1항 — 행정심판에 따른 취소소송 제소기간 기산 특례

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((이 처분에 관한 행정심판청구가 있었음 (administrativeAppealFiled) 그리고 (dispositionDate이(가) administrativeAppealDate 당일 또는 그 이전 그리고 administrativeAppealDate ≤ 평가일)) 그리고 ((주 분기 선택 조건 [판단(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction)) 중 하나라도 값에 합의함]에 해당하면 [(제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) 또는 제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음 (administrativeAppealAvailable))], 그 밖에는 [제18조제1항 단서 또는 그 밖의 행정심판청구 가능 사유가 있음 (administrativeAppealAvailable)] 또는 행정청이 행정심판청구가 가능하다고 잘못 알림 (incorrectAppealNotice)) 그리고 법률 판단 심판청구기간 등 적용 요건을 검토할 때 이 청구에 제20조 제1항 단서의 기산 특례가 미치는가 (AL-SLOT-20-1-REVIEW · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1/args/0/args/0/args/1/args/0 (긍정) · 제도적 사실 annulment_review_required_by_other_act(plaintiff, disposition, annulmentAction) · 도출 후보 없음 · 외부 전제 허용
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 제18조제1항 단서에 규정한 경우 → 같은 사건에 전치 규정이 적용되면 심판청구 가능 사유 중 하나로 인정함 (별도 전치 판단이 없으면 단서까지 포함한 청구 가능 자료를 사용함. 임의 전치만으로 청구 가능성을 부정하지 않음)
- 해석 선택 [openForPlane2] 행정심판청구가 있은 때 → 처분일부터 기준일까지의 실제 심판청구와 청구 가능성 또는 오고지를 확인함. 청구기간 등을 고려한 기산 특례의 적용 여부는 별도 법률 판단으로 받음 (심판청구 사실과 그 법적 효과를 구별함. 미결인 적용 여부를 원고의 증명 실패로 처리해 일반 기산점에 따른 도과를 인정하지 않음)
- 대조 항목 ‘취소소송은’ → `/pre/args/0/args/1/args/0` = `annulmentSuit` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/0/args/0/args/0` = `RULE-ADMIN-15-RECORD` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/1/args/0/args/0/onOrBefore/earlier` = `dispositionDate` · 검토 대기
- 대조 항목 ‘제18조제1항 단서에 규정한 경우’ → `/pre/args/1/args/1/args/0/args/0/args/1/args/0/args/0/args/0` = `annulment_review_required_by_other_act` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/0/args/0` = `administrativeAppealFiled` · 검토 대기
- 대조 항목 ‘잘못 알린 경우’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `incorrectAppealNotice` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/0/args/1/args/1/args/0/dayLE/earlier/event/key` = `administrativeAppealDate` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘행정심판청구가 있은 때’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-20-1-REVIEW` · 검토 대기

## RULE-AL-20-1-UNAWARE · 제20조 제1항 — 일반 기산점인 처분 인지일 전

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 주 분기 선택 조건 [관찰(dispositionKnownDate) 중 하나라도 기록에 있음]에 해당하면 [(dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 부정(dispositionKnownDate ≤ 평가일))], 그 밖에는 [기준일까지 해당 원고가 처분등이 있음을 알지 못함 (dispositionNotKnown)]))
- 예외 없음
- 도출 제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘처분등이 있음을 안 날’ → `/pre/args/1/args/1/args/0/0` = `dispositionKnownDate` · 검토 대기
- 대조 항목 ‘안 날부터’ → `/conclusions/0/args/0` = `annulment_disposition_knowledge_pending` · 검토 대기

## RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE · 제20조 제1항 — 일반 기산점인 처분 인지일보다 앞선 제소 기록

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1-UNAWARE
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-20-1-UNAWARE의 지지 경로로 성립한 판단 (제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_before_recorded_knowledge(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-UNAWARE · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 처분등이 있음을 안 날부터 → 제소 당시 기록상 인지 전인지 따로 대조함 (순서의 재확인에만 사용함. 제소 사실로 인지일을 보충하거나 기간 도과를 추론하지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘안 날부터’ → `/pre/args/1/args/0` = `RULE-AL-20-1-UNAWARE` · 검토 대기

## RULE-AL-20-1-PENDING · 제20조 제1항 — 심판 특례상 90일 기산 전

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]])))
- 예외 없음
- 도출 제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘재결서의 정본을 송달받은 날’ → `/pre/args/1/args/1/args/1/args/0/0` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘기산한다’ → `/conclusions/0/args/0` = `annulment_service_pending` · 검토 대기

## RULE-AL-20-2-PENDING · 제20조 제2항 — 심판 특례상 1년 기산 전

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]])))
- 예외 없음
- 도출 제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/0/args/0/0` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/conclusions/0/args/0` = `annulment_review_decision_pending` · 검토 대기

## RULE-AL-20-1-ELAPSED · 제20조 제1항 — 조정 말일을 반영한 90일 도과

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (부정(주 분기 선택 조건 [관찰(dispositionKnownDate) 중 하나라도 기록에 있음]에 해당하면 [(dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 부정(dispositionKnownDate ≤ 평가일))], 그 밖에는 [기준일까지 해당 원고가 처분등이 있음을 알지 못함 (dispositionNotKnown)]) 그리고 (dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 (dispositionKnownDate ≤ 평가일 그리고 부정((dispositionKnownDate ≤ 평가일 그리고 (부정(dispositionKnownDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd)))))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 ((administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전) 그리고 (reviewServiceDate ≤ 평가일 그리고 부정((reviewServiceDate ≤ 평가일 그리고 (부정(reviewServiceDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))))))))
- 예외 없음
- 도출 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘90일 이내’ → `/conclusions/0/args/0` = `annulment_ninety_days_elapsed` · 검토 대기

## RULE-AL-20-1-FILED-LATE · 제20조 제1항 — 취소소송 실제 제소일의 90일 도과

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1-ELAPSED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 RULE-AL-20-1-ELAPSED의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-ELAPSED · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 90일 이내 → 실제 제소일에 제1항의 90일이 이미 지났는지를 확인함 (제2항의 1년 도과나 그 정당한 사유의 부재로 이 기간의 도과를 추론하지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘90일 이내’ → `/pre/args/1/args/0` = `RULE-AL-20-1-ELAPSED` · 검토 대기

## RULE-AL-20-2-ELAPSED · 제20조 제2항 — 정당한 사유와 독립된 1년 도과

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate ≤ 평가일 그리고 부정((부정(dispositionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd))))) 또는 (RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 (administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 (reviewDecisionDate ≤ 평가일 그리고 부정((부정(reviewDecisionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)))))))))
- 예외 없음
- 도출 제도적 사실 annulment_year_elapsed(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 대조 항목 ‘1년’ → `/conclusions/0/args/0` = `annulment_year_elapsed` · 검토 대기

## RULE-AL-20-1 · 제20조 제1항 — 안 날 또는 재결서 정본 송달일부터 90일 요건

> ①취소소송은 처분등이 있음을 안 날부터 90일 이내에 제기하여야 한다. 다만, 제18조제1항 단서에 규정한 경우와 그 밖에 행정심판청구를 할 수 있는 경우 또는 행정청이 행정심판청구를 할 수 있다고 잘못 알린 경우에 행정심판청구가 있은 때의 기간은 재결서의 정본을 송달받은 날부터 기산한다.

원문 AL-ART-20-1 · SHA-256 018036b91ec7eb0e8814885ec4e93f4f714ba38845b5173a057ca87359f4cca9

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL, RULE-AL-20-1-PENDING
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate이(가) dispositionKnownDate 당일 또는 그 이전 그리고 (dispositionKnownDate ≤ 평가일 그리고 (부정(dispositionKnownDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd))))) 또는 ((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 ((administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전) 그리고 (reviewServiceDate ≤ 평가일 그리고 (부정(reviewServiceDate + 91일 ≤ 평가일) 또는 (90일 말일의 토요일·공휴일 연장 및 조정 말일 확인 (shortPeriodExtended) 그리고 평가일 ≤ annulmentShortAdjustedEnd)))))) 또는 (RULE-AL-20-1-PENDING의 지지 경로로 성립한 판단 (제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction)) 그리고 법률 판단 재결서 정본 송달 전의 이 제소에도 제1항 단서의 기산 유예가 미침 (AL-SLOT-20-1-EARLY · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-PENDING · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 90일 이내 → 초일을 빼고 90일째까지 인정하며 토요일·공휴일 연장은 검토한 말일을 별도 입력함 (연장 여부가 없으면 통상 기간 경과 후 미정으로 남김)
- 해석 선택 [openForPlane2] 송달받은 날부터 → 송달 전 제소에 기산 유예가 미치는지는 독립된 법률 판단으로 둠 (기산 전에는 기간 도과나 전치 요건 충족을 추론하지 않음)
- 대조 항목 ‘안 날부터’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `dispositionKnownDate` · 검토 대기
- 대조 항목 ‘90일 이내’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `91` · 검토 대기
- 대조 항목 ‘재결서의 정본을 송달받은 날’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewServiceDate` · 검토 대기
- 대조 항목 ‘송달받은 날부터’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-1-EARLY` · 검토 대기

## RULE-AL-20-2 · 제20조 제2항 — 처분 또는 재결일부터 1년 요건과 정당한 사유

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1-APPEAL, RULE-AL-20-2-PENDING
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 ((RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit)) 그리고 ((부정(RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction))) 그리고 (dispositionDate ≤ 평가일 그리고 ((부정(dispositionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)) 또는 (미결 판단 제소에 이르기까지 1년을 넘긴 원인으로 주장된 사정이 있었음 (AL-SLOT-20-2-CAUSE-FACTS · highProbability · 부담 plaintiff) 그리고 법률 판단 그 사정이 제20조제2항의 정당한 사유인가 (AL-SLOT-20-2-CAUSE-ASSESSMENT · 근거와 이유 필요))))) 또는 ((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (부정((RULE-AL-20-1-APPEAL의 지지 경로로 성립한 판단 (제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction)) 그리고 (주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 그리고 주 분기 선택 조건 [관찰(reviewServiceDate) 중 하나라도 기록에 있음]에 해당하면 [(부정(reviewServiceDate ≤ 평가일) 그리고 주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [reviewDecisionDate이(가) reviewServiceDate 당일 또는 그 이전], 그 밖에는 [1(scalar) = 1(scalar)])], 그 밖에는 [주 분기 선택 조건 [관찰(reviewNotServed) 중 하나라도 기록에 있음]에 해당하면 [기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed)], 그 밖에는 [(주 분기 선택 조건 [관찰(reviewDecisionDate) 중 하나라도 기록에 있음]에 해당하면 [부정(reviewDecisionDate ≤ 평가일)], 그 밖에는 [기준일까지 이 심판에 재결이 없음 (reviewNotDecided)] 또는 기준일까지 이 심판의 재결서 정본이 송달되지 않음 (reviewNotServed))]]))) 그리고 (administrativeAppealDate이(가) reviewDecisionDate 당일 또는 그 이전 그리고 (reviewDecisionDate ≤ 평가일 그리고 ((부정(reviewDecisionDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장 및 조정 말일 확인 (longPeriodExtended) 그리고 평가일 ≤ annulmentLongAdjustedEnd)) 또는 (미결 판단 제소에 이르기까지 1년을 넘긴 원인으로 주장된 사정이 있었음 (AL-SLOT-20-2-CAUSE-FACTS · highProbability · 부담 plaintiff) 그리고 법률 판단 그 사정이 제20조제2항의 정당한 사유인가 (AL-SLOT-20-2-CAUSE-ASSESSMENT · 근거와 이유 필요))))))) 또는 (RULE-AL-20-2-PENDING의 지지 경로로 성립한 판단 (제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction)) 그리고 법률 판단 재결 전의 이 제소에도 제2항의 재결일 기산에 따른 기간 보호가 미침 (AL-SLOT-20-2-EARLY · 근거와 이유 필요)))))
- 예외 없음
- 도출 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0/args/0/args/0 (부정) · 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-APPEAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-2-PENDING · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 1년 → 초일을 빼고 12개월이 경과하기 전까지 인정하며 토요일·공휴일 연장은 검토한 말일로 받음 (90일 기간의 인지일·송달일과 이 항의 처분일·재결일을 구별함)
- 해석 선택 [openForPlane2] 裁決이 있은 날부터 → 재결 전 제소의 보호 여부는 독립된 법률 판단으로 둠 (재결일이 오지 않은 상태와 이미 1년이 지난 상태를 구별함)
- 해석 선택 [modelingAssumption] 정당한 사유 → 원고 부담의 고도 개연성 슬롯으로 두고 이 항의 1년 요건에만 적용함 (그 사유만으로 제1항의 90일 요건을 면제하지 않음)
- 대조 항목 ‘1년’ → `/pre/args/1/args/0/args/1/args/1/args/0/args/0/args/0/args/0/elapsed/months` = `12` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0/dayLE/earlier/event/key` = `reviewDecisionDate` · 검토 대기
- 대조 항목 ‘裁決이 있은 날’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-2-EARLY` · 검토 대기
- 대조 항목 ‘정당한 사유’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-20-2-CAUSE-FACTS` · 검토 대기
- 대조 항목 ‘정당한 사유’ → `/pre/args/1/args/0/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-20-2-CAUSE-ASSESSMENT` · 검토 대기

## RULE-AL-20-3 · 제20조 제3항 — 취소소송의 90일 기간은 불변기간임

> ③제1항의 규정에 의한 기간은 불변기간으로 한다.

원문 AL-ART-20-3 · SHA-256 778d336c9f3fb4f860a9dd0c06f775d4874ac013b3161b98d737cf10fc6180e4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-20-1
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 이 처분을 대상으로 하는 취소소송 (annulmentSuit))
- 예외 없음
- 도출 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제1항의 규정에 의한 기간 → 불변기간의 성질을 제1항의 90일에만 연결함 (기간 경과 여부나 실제 소송행위 추후보완의 인정 여부를 이 성질로 단정하지 않음)
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `annulment_ninety_days_peremptory` · 검토 대기

## RULE-AL-20-2-FILED · 제20조 제2항 — 취소소송 제기 당시 두 기간 요건의 충족

> ②취소소송은 처분등이 있은 날부터 1년(第1項 但書의 경우는 裁決이 있은 날부터 1年)을 경과하면 이를 제기하지 못한다. 다만, 정당한 사유가 있는 때에는 그러하지 아니하다.

원문 AL-ART-20-2 · SHA-256 5ce1111b8c87151f4e10a01d0920d3486c8047b6fee5b33894220550839ab568

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-AL-20-1, RULE-AL-20-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 처분을 대상으로 하는 취소소송 (annulmentSuit) 그리고 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (RULE-AL-20-1의 지지 경로로 성립한 판단 (제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction)) 그리고 RULE-AL-20-2의 지지 경로로 성립한 판단 (제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction)))))
- 예외 없음
- 지위 개시 당시 요건 annulmentFilingDate
- 도출 제도적 사실 annulment_filed_in_time(plaintiff, disposition, annulmentAction)
- 지지 경로 참조 /pre/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1 (긍정) · 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-2 · 외부 전제 불허
- 공통 원문 사유 행정심판에 따른 기산점, 각 기간 요건 및 제소일의 결합 결과를 구별함
- 해석 선택 [modelingAssumption] 취소소송은 → 같은 처분에 관한 두 기간의 적용 결과를 실제 제소일의 기록에서 함께 확인함 (그 뒤에 기간이 지났다는 사실로 과거 제소의 기간 준수 여부를 바꾸지 않음. 다른 소송요건은 별도임)
- 대조 항목 ‘제기하지 못한다’ → `/establishedAt` = `annulmentFilingDate` · 검토 대기
- 대조 항목 ‘취소소송은’ → `/pre/args/1/args/1/args/1/args/0` = `RULE-AL-20-2` · 검토 대기

## RULE-AL-29-1-CANCEL-2017 · 제29조 제1항 — 취소 확정판결이 미치는 처분 부분

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminFinalDate · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminJudgmentDate 당일 또는 그 이전 그리고 (adminJudgmentDate이(가) adminFinalDate 당일 또는 그 이전 그리고 (adminFinalDate ≤ 평가일 그리고 (이 처분을 취소하는 종국판결임 (adminAnnuls) 그리고 (그 판결의 확정과 효력 유지를 확인함 (adminFinal) 그리고 평가하는 처분의 이 부분이 취소 주문에 포함됨 (adminPartCovered)))))))
- 예외 없음
- 도출 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 해석 선택 [modelingAssumption] 취소하는 확정판결 → 확정일과 그 날의 취소 범위에 대해 독립적으로 확인한 재판 기록을 요구함 (확정일로 판본을 선택함. 제소·기간 준수나 본안의 타당성으로 확정 여부를 추론하지 않음)
- 해석 선택 [modelingAssumption] 처분등 → 한 번에 처분 하나의 분리된 부분 하나를 평가함 (취소 범위 밖으로 효력을 전파하지 않으며 취소의 소급 범위는 판단하지 않음)
- 대조 항목 ‘확정판결’ → `/anchor` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `adminPartCovered` · 검토 대기

## RULE-AL-29-1-CANCEL · 제29조 제1항 — 취소 확정판결이 미치는 처분 부분

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminFinalDate · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminJudgmentDate 당일 또는 그 이전 그리고 (adminJudgmentDate이(가) adminFinalDate 당일 또는 그 이전 그리고 (adminFinalDate ≤ 평가일 그리고 (이 처분을 취소하는 종국판결임 (adminAnnuls) 그리고 (그 판결의 확정과 효력 유지를 확인함 (adminFinal) 그리고 평가하는 처분의 이 부분이 취소 주문에 포함됨 (adminPartCovered)))))))
- 예외 없음
- 도출 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 해석 선택 [modelingAssumption] 취소하는 확정판결 → 확정일과 그 날의 취소 범위에 대해 독립적으로 확인한 재판 기록을 요구함 (확정일로 판본을 선택함. 제소·기간 준수나 본안의 타당성으로 확정 여부를 추론하지 않음)
- 해석 선택 [modelingAssumption] 처분등 → 한 번에 처분 하나의 분리된 부분 하나를 평가함 (취소 범위 밖으로 효력을 전파하지 않으며 취소의 소급 범위는 판단하지 않음)
- 대조 항목 ‘확정판결’ → `/anchor` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘취소하는’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `adminAnnuls` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `adminFinal` · 검토 대기
- 대조 항목 ‘처분등’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `adminPartCovered` · 검토 대기

## RULE-AL-29-1-2017 · 제29조 제1항 — 취소 확정판결의 제3자에 대한 효력

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기
- 대조 항목 ‘제3자’ → `/pre/args/1/args/0` = `adminThirdParty` · 검토 대기

## RULE-AL-29-1-DIRECT-2017 · 제29조 제1항 — 취소 확정판결 자체의 제3자 효력 확인

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1-2017 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-29-1-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-2017 · 외부 전제 불허
- 공통 원문 사유 제2항에 따른 결정의 효력을 제외하고 해당 판본의 제1항 직접 적용만 식별함
- 해석 선택 [modelingAssumption] 확정판결 → 제1항의 해당 판본에서 취소 확정판결로 인한 직접 효력을 확인함 (준용에 의한 결정의 제3자 효력을 취소판결에 대한 재심의 근거로 삼지 않음)
- 대조 항목 ‘확정판결’ → `/pre/args/0` = `RULE-AL-29-1-2017` · 검토 대기

## RULE-AL-29-1-DIRECT · 제29조 제1항 — 취소 확정판결 자체의 제3자 효력 확인

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-29-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1 · 외부 전제 불허
- 공통 원문 사유 제2항에 따른 결정의 효력을 제외하고 해당 판본의 제1항 직접 적용만 식별함
- 해석 선택 [modelingAssumption] 확정판결 → 제1항의 해당 판본에서 취소 확정판결로 인한 직접 효력을 확인함 (준용에 의한 결정의 제3자 효력을 취소판결에 대한 재심의 근거로 삼지 않음)
- 대조 항목 ‘확정판결’ → `/pre/args/0` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-29-1 · 제29조 제1항 — 취소 확정판결의 제3자에 대한 효력

> ①처분등을 취소하는 확정판결은 제3자에 대하여도 효력이 있다.

원문 AL-ART-29-1 · SHA-256 6a75f7fe7582282fe33f6468ce9b26a14df2a5f3109b3e3936f99332f0ccb44b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 취소된 부분의 식별과 제3자에 대한 효력을 나누어 확인함
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기
- 대조 항목 ‘제3자’ → `/pre/args/1/args/0` = `adminThirdParty` · 검토 대기

## RULE-AL-23-2 · 제23조 제2항 — 해당 처분 부분에 관한 집행정지결정의 효력 확인

> ②취소소송이 제기된 경우에 처분등이나 그 집행 또는 절차의 속행으로 인하여 생길 회복하기 어려운 손해를 예방하기 위하여 긴급한 필요가 있다고 인정할 때에는 본안이 계속되고 있는 법원은 당사자의 신청 또는 직권에 의하여 처분등의 효력이나 그 집행 또는 절차의 속행의 전부 또는 일부의 정지(이하 “執行停止”라 한다)를 결정할 수 있다. 다만, 처분의 효력정지는 처분등의 집행 또는 절차의 속행을 정지함으로써 목적을 달성할 수 있는 경우에는 허용되지 아니한다.

원문 AL-ART-23-2 · SHA-256 e56cf9ea77f7fa95358b2418282501438e93e6ad740be1cd60a1b3a8fffd3479

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 참조 RULE-ADMIN-15-RECORD, RULE-AL-24-1
- 적용 기준 adminStayDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminStayDate 당일 또는 그 이전 그리고 (adminStayDate ≤ 평가일 그리고 (제23조 집행정지결정이 해당 처분 부분에 관하여 효력을 가짐 (adminStay) 그리고 주 분기 선택 조건 [관찰(adminLiftDate, adminLift) 중 하나라도 기록에 있음]에 해당하면 [부정(RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct)))], 그 밖에는 [1(scalar) = 1(scalar)]))))
- 예외 없음
- 도출 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/0 (부정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 전부 또는 일부의 정지 → 처분의 효력·집행·절차 속행 중 지정된 대상과 범위에 관해 실제 효력이 있는 결정만 확인함 (주문과 효력은 독립 자료임. 발령 요건 충족이나 다른 부분의 정지, 원처분의 취소를 추론하지 않음)
- 해석 선택 [modelingAssumption] 정지 → 같은 부분의 정지 취소 기록이 있으면 효력과 선후를 추가 확인함 (정지와 취소가 같은 날인 경우 별도의 순서 자료를 요구함)
- 대조 항목 ‘정지’ → `/anchor` = `adminStayDate` · 검토 대기
- 대조 항목 ‘전부 또는 일부의 정지’ → `/pre/args/1/args/1/args/1/args/0/args/0` = `adminStay` · 검토 대기
- 대조 항목 ‘정지’ → `/pre/args/1/args/1/args/1/args/1/args/0/1` = `adminLift` · 검토 대기

## RULE-AL-24-1 · 제24조 제1항 — 해당 처분 부분에 관한 집행정지 취소결정의 효력 확인

> ①집행정지의 결정이 확정된 후 집행정지가 공공복리에 중대한 영향을 미치거나 그 정지사유가 없어진 때에는 당사자의 신청 또는 직권에 의하여 결정으로써 집행정지의 결정을 취소할 수 있다.

원문 AL-ART-24-1 · SHA-256 1c2690daee6895a4bc5ef10caef4386e24a34bb5598a5d0ff17c8ecf9f2373b2

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-ADMIN-15-RECORD
- 적용 기준 adminLiftDate · 2017-07-26부터 (종료일 미정)
- 요건 (주 분기 선택 조건 [관찰(adminStayDate) 중 하나라도 기록에 있음]에 해당하면 [(adminStayDate + 1일 ≤ adminLiftDate 또는 (adminStayDate이(가) adminLiftDate 당일 또는 그 이전 그리고 (adminLiftDate이(가) adminStayDate 당일 또는 그 이전 그리고 같은 날 이 집행정지결정 뒤에 정지 취소결정이 있었음 (adminLiftLaterSameDay))))], 그 밖에는 [1(scalar) = 1(scalar)] 그리고 (RULE-ADMIN-15-RECORD의 지지 경로로 성립한 판단 (제도적 사실 administrative_disposition_recorded(agency, recipient, disposition)) 그리고 (dispositionDate이(가) adminLiftDate 당일 또는 그 이전 그리고 (adminLiftDate ≤ 평가일 그리고 제24조 집행정지 취소결정이 해당 처분 부분에 관하여 효력을 가짐 (adminLift)))))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) · 도출 후보 RULE-ADMIN-15-RECORD · 외부 전제 불허
- 해석 선택 [modelingAssumption] 집행정지의 결정을 취소 → 해당 정지결정을 취소하는 실제 결정의 효력을 확인함 (공공복리나 사유 소멸만으로 취소결정을 추정하지 않음. 정지결정의 확정과 취소 요건 심사는 범위 밖임)
- 대조 항목 ‘집행정지의 결정을 취소’ → `/anchor` = `adminLiftDate` · 검토 대기
- 대조 항목 ‘결정으로써’ → `/pre/args/1/args/1/args/1/args/1/args/0` = `adminLift` · 검토 대기

## RULE-AL-29-2-STAY-2017 · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-23-2
- 준용 대상 RULE-AL-29-1-2017 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-STAY-2017-APPLIED
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_order(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1-2017` · 검토 대기

## RULE-AL-29-2-LIFT-2017 · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-24-1
- 준용 대상 RULE-AL-29-1-2017 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-LIFT-2017-APPLIED
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘취소결정’ → `/pre/args/0` = `RULE-AL-24-1` · 검토 대기

## RULE-AL-29-2-STAY · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-23-2
- 준용 대상 RULE-AL-29-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-STAY-APPLIED
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_order(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-29-2-LIFT · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-24-1
- 준용 대상 RULE-AL-29-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-29-2-LIFT-APPLIED
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 RULE-AL-24-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-24-1 · 외부 전제 불허
- 공통 원문 사유 집행정지결정과 그 취소결정의 대상을 별도로 추적함
- 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 대조 항목 ‘취소결정’ → `/pre/args/0` = `RULE-AL-24-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-29-1` · 검토 대기

## RULE-AL-30-1 · 제30조 제1항 — 해당 취소 사건에 관하여 기속되는 행정청

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) [instrument] 그리고 (평가하는 행정청이 이 취소소송의 당사자임 (adminAgencyIsParty) 또는 법률 판단 이 사건에 관하여 기속되는 다른 관계행정청임 (AL-SLOT-30-RELATED · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)
- 판단 참조 /pre/args/0/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [openForPlane2] 그 밖의 관계행정청 → 이 사건과 행정청의 관계를 별도 심사함 (제3자에게 미치는 처분 취소의 효과만으로 그 사람에게 행정청의 의무를 지우지 않음)
- 대조 항목 ‘당사자인 행정청’ → `/pre/args/1/args/0/args/0` = `adminAgencyIsParty` · 검토 대기
- 대조 항목 ‘관계행정청’ → `/pre/args/1/args/1/args/0` = `AL-SLOT-30-RELATED` · 검토 대기
- 대조 항목 ‘확정판결’ → `/pre/args/0/args/1/args/0/args/0` = `administrative_court_cancelled_part` · 검토 대기

## RULE-AL-23-6 · 제23조 제6항 — 집행정지결정에 대한 행정청 기속 규정의 준용

> ⑥제30조제1항의 규정은 제2항의 규정에 의한 집행정지의 결정에 이를 준용한다.

원문 AL-ART-23-6 · SHA-256 1f0a1918dd6332100c87c7d84043d6a04849b48c7fe8284577c55c058429f1df

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-23-2, RULE-AL-30-1
- 준용 대상 RULE-AL-30-1 · 대체할 요건 instrument · 전개 규칙 RULE-AL-23-6-APPLIED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 RULE-AL-23-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_in_force(disposition, part, judicialAct))
- 예외 없음
- 도출 제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct)
- 지지 경로 참조 /pre (긍정) · 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-2 · 외부 전제 불허
- 해석 선택 [modelingAssumption] 제30조제1항 → 취소 확정판결 요건만 집행정지결정으로 교체하고 기속 대상은 그대로 확인함 (제3자 효력이나 확정판결을 요구하지 않음. 재처분의무와 취소판결에만 관한 저촉 판단은 준용하지 않음)
- 대조 항목 ‘제2항’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기
- 대조 항목 ‘제30조제1항’ → `/mutatis/targetRuleId` = `RULE-AL-30-1` · 검토 대기
- 대조 항목 ‘집행정지의 결정’ → `/pre/args/0` = `RULE-AL-23-2` · 검토 대기

## RULE-AL-30-1-AT-ACT · 제30조 제1항 — 후속 처분 당시 취소판결로 기속되는 행정청

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)) 그리고 (adminFinalDate이(가) adminLaterActDate 당일 또는 그 이전 그리고 평가하는 행정청이 확정 후 이 사건에 관한 후속 처분을 함 (adminLaterAct)))
- 예외 없음
- 지위 개시 당시 요건 adminLaterActDate
- 도출 제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency) · 도출 후보 RULE-AL-30-1 · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [modelingAssumption] 그 사건에 관하여 → 저촉 여부를 판단할 때 후속 처분 당시의 기속 대상을 확인함 (확정일과 같으면 확정 후에 한 처분이라는 별도 확인이 필요함. 후일 생긴 관계는 소급하지 않음)
- 대조 항목 ‘그 사건에 관하여’ → `/establishedAt` = `adminLaterActDate` · 검토 대기
- 대조 항목 ‘기속한다’ → `/pre/args/0/args/0` = `RULE-AL-30-1` · 검토 대기

## RULE-AL-30-1-CONFLICT · 제30조 제1항 — 후속 처분의 해당 사유와 취소판결의 기속력 저촉

> ①처분등을 취소하는 확정판결은 그 사건에 관하여 당사자인 행정청과 그 밖의 관계행정청을 기속한다.

원문 AL-ART-30-1 · SHA-256 e04d8ca4135d7c0bb0ee895fcf3dfc7c6118d1ccc5c446063ac2fc4d13d60b8d

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1-AT-ACT, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (RULE-AL-30-1-AT-ACT의 지지 경로로 성립한 판단 (제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition)) 그리고 ((미결 판단 취소된 부분과 후속 처분의 해당 부분에서 공통으로 문제 된 행위·기간 등의 사실이 있음 (AL-SLOT-30-OVERLAP-FACTS · highProbability · 부담 applicant) 그리고 법률 판단 이 부분의 처분 사유와 기간은 앞서 취소된 부분의 기초 사실과 중복되는가 (AL-SLOT-30-OVERLAP-ASSESSMENT · 근거와 이유 필요)) 그리고 법률 판단 이 부분의 후속 처분이 주문과 그 전제가 된 위법사유에 관한 판단에 저촉됨 (AL-SLOT-30-CONFLICT · 근거와 이유 필요))))
- 예외 없음
- 도출 제도적 사실 administrative_repeat_conflict(disposition, part, judicialAct, boundAgency, laterDisposition)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition) · 도출 후보 RULE-AL-30-1-AT-ACT · 외부 전제 불허
- 공통 원문 사유 대상 행정청과 후속 처분의 일부 사유에 대한 저촉 판단을 분리함
- 해석 선택 [openForPlane2] 그 사건에 관하여 → 후속 처분의 사유와 기간을 분리하고 사실관계 중복과 판결 취지 저촉을 함께 심사함 (같은 대상에 대한 새 처분이라는 이유만으로 모든 사유를 배제하거나 새 소송의 허부를 단정하지 않음)
- 대조 항목 ‘그 사건에 관하여’ → `/pre/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-30-OVERLAP-FACTS` · 검토 대기
- 대조 항목 ‘그 사건에 관하여’ → `/pre/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-30-OVERLAP-ASSESSMENT` · 검토 대기
- 대조 항목 ‘기속한다’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-30-CONFLICT` · 검토 대기

## RULE-AL-30-2 · 제30조 제2항 — 신청에 대한 거부처분 취소의 재처분 근거

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 이전 신청에 대한 거부처분임 (adminRefusal) [cause]))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [modelingAssumption] 판결에 의하여 취소되는 처분 → 확정일에 해당 부분의 신청과 취소 사유를 함께 확인함 (확정일 뒤에 비로소 충족한 사정을 이전의 의무 발생 근거로 사용하지 않음)
- 대조 항목 ‘판결에 의하여 취소되는 처분’ → `/establishedAt` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘신청을 거부’ → `/pre/args/1/args/1/args/1/args/0` = `adminRefusal` · 검토 대기
- 대조 항목 ‘이전의 신청’ → `/pre/args/1/args/0/args/0` = `adminPriorApplication` · 검토 대기

## RULE-AL-30-3 · 제30조 제3항 — 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용

> ③제2항의 규정은 신청에 따른 처분이 절차의 위법을 이유로 취소되는 경우에 준용한다.

원문 AL-ART-30-3 · SHA-256 a7a71ceb64308e7d1a0e307a542e181804545f1314ce91530448b8218615be67

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 준용 대상 RULE-AL-30-2 · 대체할 요건 cause · 전개 규칙 RULE-AL-30-3-APPLIED
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 이 부분의 취소 이유가 절차의 위법임 (adminProceduralGround)))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 해석 선택 [modelingAssumption] 신청에 따른 처분 → 신청과 취소의 연결을 유지하고 거부처분 요건을 절차 위법 사유로 바꿈 (직권 처분의 취소까지 신청에 대한 재처분의무를 확장하지 않음)
- 대조 항목 ‘절차의 위법’ → `/pre/args/1/args/1/args/0` = `adminProceduralGround` · 검토 대기
- 대조 항목 ‘준용한다’ → `/mutatis/targetRuleId` = `RULE-AL-30-2` · 검토 대기

## RULE-AL-30-2-DUTY · 제30조 제2항 — 처분청의 이전 신청에 대한 재처분의무

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-30-3-APPLIED, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (RULE-AL-30-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)) 또는 RULE-AL-30-3-APPLIED의 지지 경로로 성립한 판단 (제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant))))
- 예외 없음
- 추적 의무 지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 대상 priorApplication · 관할 KR
- 발생 기준 adminFinalDate + 0일 · 판본 종료 후 존속 여부 미정 (unresolved) · 위반 확인 경과일 미지정
- 이행 경로 RULE-AL-30-2-PERFORM · 제도적 사실 administrative_reconsideration_performed(disposition, part, judicialAct, agency, priorApplication, applicant)
- 도출 제도적 사실 administrative_reconsideration_duty(disposition, part, judicialAct, agency, priorApplication, applicant)
- 도출 지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 표준 지위 · 지위 청구권 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 대립 지위 · 지위 자유 · agency → applicant · 부작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-3-APPLIED · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [modelingAssumption] 다시 이전의 신청에 대한 처분 → 해당 신청과 처분청에 관해 확정일에 발생하는 단일 의무로 기록함 (거부와 절차 위법이 겹쳐도 같은 재처분을 두 번 요구하지 않음. 인용 여부와 이행 기한은 확정하지 않음)
- 대조 항목 ‘거부’ → `/pre/args/1/args/0/args/0` = `RULE-AL-30-2` · 검토 대기
- 대조 항목 ‘다시 이전의 신청’ → `/conclusions/0/args/0` = `administrative_reconsideration_duty` · 검토 대기

## RULE-AL-30-2-AUTHORITY · 제30조 제2항 — 재처분 사안에서 해당 처분청의 권한 확인

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-AL-30-2-DUTY, RULE-AL-29-1-CANCEL, RULE-AL-29-1-CANCEL-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-2-DUTY의 지지 경로로 성립한 판단 (지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]) 그리고 (법률 판단 이전 신청을 다시 처리할 권한이 해당 처분청에 있음 (AL-SLOT-30-COMPETENCE · 근거와 이유 필요) 그리고 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct)))
- 예외 없음
- 도출 지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 대조용 대립 지위 · 지위 면책 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 청구권 · applicant → agency · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 도출 후보 RULE-AL-30-2-DUTY · 외부 전제 불허
- 판단 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [openForPlane2] 그 처분을 행한 행정청 → 확정일에 발생한 해당 의무와 심사 시점의 권한을 각각 확인함 (당시 발생하지 않은 의무는 이행 근거가 될 수 없음. 재처분 시점의 권한은 별도임)
- 대조 항목 ‘처분을 하여야 한다’ → `/pre/args/0/args/0` = `RULE-AL-30-2-DUTY` · 검토 대기
- 대조 항목 ‘그 처분을 행한 행정청’ → `/pre/args/1/args/0/args/0` = `AL-SLOT-30-COMPETENCE` · 검토 대기
- 대조 항목 ‘처분을 하여야 한다’ → `/conclusions/0/args/0/action` = `decide_prior_application` · 검토 대기

## RULE-AL-30-2-PERFORM · 제30조 제2항 — 판결 취지에 따른 이전 신청의 실제 재처분

> ②판결에 의하여 취소되는 처분이 당사자의 신청을 거부하는 것을 내용으로 하는 경우에는 그 처분을 행한 행정청은 판결의 취지에 따라 다시 이전의 신청에 대한 처분을 하여야 한다.

원문 AL-ART-30-2 · SHA-256 47dd3b31bfaf72b43dc6997bcb85ac5090ab58bb1d20fd08832a0ffe0d1edd4b

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 agency
- 참조 RULE-AL-30-2-AUTHORITY
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-30-2-AUTHORITY의 지지 경로로 성립한 판단 (지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication]) 그리고 (adminFinalDate이(가) adminReconsideredDate 당일 또는 그 이전 그리고 (해당 처분청이 확정 후 동일한 신청에 대해 재처분함 (adminSameApplication) 그리고 법률 판단 이 재처분이 판결 취지에 부합함 (AL-SLOT-30-COMPLIANCE · 근거와 이유 필요))))
- 예외 주 분기 선택 조건 [관찰(adminReconsideredDate) 중 하나라도 기록에 있음]에 해당하면 [0(scalar) = 1(scalar)], 그 밖에는 [기준일까지 이 신청에 대한 재처분이 없음 (adminNoReconsideration)]
- 행사 당시 권능과 요건 adminReconsideredDate
- 도출 제도적 사실 administrative_reconsideration_performed(disposition, part, judicialAct, agency, priorApplication, applicant)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] · 도출 후보 RULE-AL-30-2-AUTHORITY · 외부 전제 불허
- 공통 원문 사유 재처분의 발생 근거, 하나의 의무, 권한 및 실제 이행을 구분함
- 해석 선택 [openForPlane2] 판결의 취지에 따라 → 동일 신청의 재처분인지와 그 내용이 판결 취지에 맞는지 별도로 심사함 (다른 신청의 처리나 취소된 처분의 단순 반복으로 이 의무를 이행한 것으로 보지 않음)
- 대조 항목 ‘판결의 취지에 따라’ → `/pre/args/1/args/1/args/1/args/0` = `AL-SLOT-30-COMPLIANCE` · 검토 대기
- 대조 항목 ‘이전의 신청’ → `/pre/args/1/args/1/args/0/args/0` = `adminSameApplication` · 검토 대기

## RULE-AL-5-RETRIAL · 제5조 — 국외에서의 제3자 재심청구에 대한 특례 적용

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요))
- 예외 없음
- 도출 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [openForPlane2] 국외에서의 → 청구 주체와 해당 재심청구에 관한 별도 판단을 요구함 (단순 체류·주소·국적이나 다른 당사자의 사정으로 추론하지 않음)
- 대조 항목 ‘국외에서의’ → `/pre/args/1/args/0` = `AL-SLOT-5-RETRIAL` · 검토 대기
- 대조 항목 ‘제3자에 의한 재심청구’ → `/conclusions/0/args/0` = `administrative_third_party_retrial_abroad` · 검토 대기

## RULE-AL-5-PERIOD · 제5조 — 국외 제3자 재심청구의 인지 후 60일

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-5-RETRIAL
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-5-RETRIAL의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd)))))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-RETRIAL · 외부 전제 불허
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [modelingAssumption] 30일에서 60일로 → 제31조의 확정판결 인지일을 제외하고 60일째까지로 변경함 (확정 후 1년은 유지함. 제20조의 90일과 제18조의 재결 대기 기간은 60일의 제소기간에 해당하지 않음)
- 대조 항목 ‘제3자에 의한 재심청구’ → `/pre/args/0/args/0` = `RULE-AL-5-RETRIAL` · 검토 대기
- 대조 항목 ‘30일에서 60일로’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/dayLE/days` = `61` · 검토 대기

## RULE-AL-31-1 · 제31조 제1항 — 소송에 참가하지 못한 제3자의 재심사유

> ①처분등을 취소하는 판결에 의하여 권리 또는 이익의 침해를 받은 제3자는 자기에게 책임없는 사유로 소송에 참가하지 못함으로써 판결의 결과에 영향을 미칠 공격 또는 방어방법을 제출하지 못한 때에는 이를 이유로 확정된 종국판결에 대하여 재심의 청구를 할 수 있다.

원문 AL-ART-31-1 · SHA-256 7b3c0fabaccb426e8410a0bddecc9e383a03e9f31ff852be30b7ee9d6dddf71a

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 ((미결 판단 취소판결의 해당 부분으로 제삼자의 지위나 이익에 주장된 변화가 발생함 (AL-SLOT-31-INJURY-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 변화가 이 제삼자의 권리 또는 이익의 침해에 해당하는가 (AL-SLOT-31-INJURY-ASSESSMENT · 근거와 이유 필요)) 그리고 (이 소송에 참가할 수 없었음 (adminCouldNotParticipate) 그리고 ((미결 판단 이 제삼자가 참가하지 못한 원인으로 주장된 사정이 있었음 (AL-SLOT-31-EXCUSE-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 사정은 이 제삼자에게 책임 없는 사유인가 (AL-SLOT-31-EXCUSE-ASSESSMENT · 근거와 이유 필요)) 그리고 (참가하지 못해 해당 공격 또는 방어방법을 제출하지 못함 (adminMissedSubmission) 그리고 (미결 판단 이 제삼자가 제시하려는 구체적인 공격 또는 방어방법의 내용에 관한 사실이 있음 (AL-SLOT-31-MATERIAL-FACTS · highProbability · 부담 thirdParty) 그리고 법률 판단 그 방법이 판결 결과에 영향을 미칠 수 있는가 (AL-SLOT-31-MATERIAL-ASSESSMENT · 근거와 이유 필요)))))))
- 예외 없음
- 도출 제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 공통 원문 사유 취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함
- 해석 선택 [openForPlane2] 판결의 결과에 영향을 미칠 → 권리·이익 침해, 참가 불능의 귀책, 누락된 방법의 영향 가능성을 각각 확인함 (제3자라는 사정이나 집행정지결정의 효력만으로 재심사유를 인정하지 않음)
- 대조 항목 ‘처분등을 취소하는 판결’ → `/pre/args/0/args/0/args/0` = `administrative_cancellation_reaches_third_party` · 검토 대기
- 대조 항목 ‘권리 또는 이익의 침해’ → `/pre/args/1/args/0/args/0/args/0` = `AL-SLOT-31-INJURY-FACTS` · 검토 대기
- 대조 항목 ‘권리 또는 이익의 침해’ → `/pre/args/1/args/0/args/1/args/0` = `AL-SLOT-31-INJURY-ASSESSMENT` · 검토 대기
- 대조 항목 ‘책임없는 사유’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `AL-SLOT-31-EXCUSE-FACTS` · 검토 대기
- 대조 항목 ‘책임없는 사유’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0` = `AL-SLOT-31-EXCUSE-ASSESSMENT` · 검토 대기
- 대조 항목 ‘참가하지 못함’ → `/pre/args/1/args/1/args/0/args/0` = `adminCouldNotParticipate` · 검토 대기
- 대조 항목 ‘영향을 미칠’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/0/args/0` = `AL-SLOT-31-MATERIAL-FACTS` · 검토 대기
- 대조 항목 ‘영향을 미칠’ → `/pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0` = `AL-SLOT-31-MATERIAL-ASSESSMENT` · 검토 대기
- 대조 항목 ‘제출하지 못한’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0` = `adminMissedSubmission` · 검토 대기

## RULE-AL-31-2 · 제31조 제2항 — 제3자 재심의 인지 후 30일 또는 국외 60일과 확정 후 1년

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017, RULE-AL-5-RETRIAL, RULE-AL-5-PERIOD
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 ((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(RULE-AL-5-RETRIAL의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty))) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 RULE-AL-5-PERIOD의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty)))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd))))))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0/args/0/args/0 (부정) · 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-RETRIAL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-5-PERIOD · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 안 날로부터 30일 이내 → 확정판결을 안 날을 제외하여 30일째까지 인정함 (국외 특례의 60일 안에도 통상 기간을 충족하면 공통으로 인정함. 각 말일의 연장 자료는 분리함)
- 해석 선택 [modelingAssumption] 확정된 날로부터 1년 이내 → 확정일의 초일을 제외하고 12개월 경과 전까지로 한정함 (해당 단기 기간과 함께 충족해야 하며 말일 연장 여부가 미상인 채 기간이 지나면 미정으로 남김)
- 대조 항목 ‘안 날’ → `/pre/args/1/args/0/args/0/onOrBefore/later` = `adminFinalKnownDate` · 검토 대기
- 대조 항목 ‘30일’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0/args/0/dayLE/days` = `31` · 검토 대기
- 대조 항목 ‘확정된 날’ → `/pre/args/1/args/0/args/0/onOrBefore/earlier` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘1년’ → `/pre/args/1/args/1/args/1/args/1/args/0/args/0/args/0/elapsed/months` = `12` · 검토 대기

## RULE-AL-31-3 · 제31조 제3항 — 제3자 재심 두 기간의 불변기간 성질

> ③제2항의 규정에 의한 기간은 불변기간으로 한다.

원문 AL-ART-31-3 · SHA-256 9be2d3031612ccfd4dabc87b2b975a40df30577963956ad5a062c8cc2c998495

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-2, RULE-AL-29-1-DIRECT, RULE-AL-29-1-DIRECT-2017
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 예외 없음
- 도출 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)
- 판단 참조 /pre (긍정) · 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-29-1-DIRECT-2017, RULE-AL-29-1-DIRECT · 외부 전제 불허
- 해석 선택 [modelingAssumption] 불변기간 → 두 기간 모두의 성질을 표시함 (기간 준수나 소송행위 추후보완의 성립과 구별함)
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `administrative_retrial_periods_peremptory` · 검토 대기

## RULE-AL-31-1-POWER · 제31조 제1항 — 해당 확정판결에 대한 제3자의 기간 내 재심청구 가능

> ①처분등을 취소하는 판결에 의하여 권리 또는 이익의 침해를 받은 제3자는 자기에게 책임없는 사유로 소송에 참가하지 못함으로써 판결의 결과에 영향을 미칠 공격 또는 방어방법을 제출하지 못한 때에는 이를 이유로 확정된 종국판결에 대하여 재심의 청구를 할 수 있다.

원문 AL-ART-31-1 · SHA-256 7b3c0fabaccb426e8410a0bddecc9e383a03e9f31ff852be30b7ee9d6dddf71a

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-1, RULE-AL-31-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-31-1의 지지 경로로 성립한 판단 (제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty)) 그리고 RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty)))
- 예외 없음
- 도출 제도적 사실 administrative_retrial_available(disposition, part, judicialAct, thirdParty)
- 도출 지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]
- 대조용 대립 지위 · 지위 면책 · court → thirdParty · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-1 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 공통 원문 사유 취소판결로 침해받은 제3자의 재심사유와 기간 내 청구 가능성을 구별함
- 해석 선택 [modelingAssumption] 재심의 청구를 할 수 있다 → 이 조의 사유와 두 기간을 충족한 때의 청구 가능성을 표시함 (다른 소송요건이나 재심의 인용 여부를 판단하지 않음)
- 대조 항목 ‘재심의 청구’ → `/pre/args/0/args/0` = `RULE-AL-31-1` · 검토 대기
- 대조 항목 ‘청구를 할 수 있다’ → `/conclusions/0/args/0` = `administrative_retrial_available` · 검토 대기

## RULE-AL-31-2-FILED · 제31조 제2항 — 제3자의 재심청구 당시 재심사유와 두 기간 확인

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 권한 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-1-POWER
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-31-1-POWER의 지지 경로로 성립한 판단 (지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct]) 그리고 이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled))
- 예외 없음
- 행사 당시 권능과 요건 adminRetrialDate
- 도출 제도적 사실 administrative_retrial_filed(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct] · 도출 후보 RULE-AL-31-1-POWER · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 제기하여야 한다 → 실제 청구일에 두 기간과 사유를 함께 확인함 (청구일에 적용되는 제29조제1항의 직접 효력을 사용함. 청구 자체로 취소판결의 효력을 제거하거나 처분을 되살리지 않음)
- 대조 항목 ‘제기하여야 한다’ → `/pre/args/1/args/0` = `adminRetrialFiled` · 검토 대기
- 대조 항목 ‘제1항의 규정에 의한 청구’ → `/pre/args/0/args/0` = `RULE-AL-31-1-POWER` · 검토 대기

## RULE-AL-31-2-FILED-LATE · 제31조 제2항 — 제3자 재심의 실제 청구일에 이미 지난 불변기간

> ②제1항의 규정에 의한 청구는 확정판결이 있음을 안 날로부터 30일 이내, 판결이 확정된 날로부터 1년 이내에 제기하여야 한다.

원문 AL-ART-31-2 · SHA-256 47da4240db450f24f87666dfb38318159e2f2662bdde93eb89b1dddbe3d85626

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-31-3, RULE-AL-31-2
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (RULE-AL-31-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty))) 그리고 부정(((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요)) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 (법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요) 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd))))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd)))))))))
- 예외 없음
- 지위 개시 당시 요건 adminRetrialDate
- 도출 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 공통 원문 사유 제소기간의 현재 충족 여부와 청구 당시의 충족 여부를 구별함
- 해석 선택 [modelingAssumption] 제기하여야 한다 → 확정과 인지의 순서를 확인한 뒤 실제 재심청구일에 제2항 중 한 기간이라도 지났는지 확인함 (기간 준수의 증명 실패만으로 도과를 인정하지 않으며 날짜와 연장 사유를 도과의 관점에서 다시 확인함)
- 대조 항목 ‘제기하여야 한다’ → `/establishedAt` = `adminRetrialDate` · 검토 대기
- 대조 항목 ‘제1항의 규정에 의한 청구’ → `/pre/args/0/args/0` = `adminRetrialFiled` · 검토 대기

## RULE-AL-5-CURE · 제5조 — 국외에서의 소송행위추완에 대한 30일 적용

> 이 법에 의한 기간의 계산에 있어서 국외에서의 소송행위추완에 있어서는 그 기간을 14일에서 30일로, 제3자에 의한 재심청구에 있어서는 그 기간을 30일에서 60일로, 소의 제기에 있어서는 그 기간을 60일에서 90일로 한다.

원문 AL-ART-5 · SHA-256 4f0b474eec555c2d5c192a9ee8bc8aa5e7f0cc2823db5b92360bf6ad0e60eea4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 또는 (추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)]))) 그리고 법률 판단 이 당사자의 이 행위에 대한 보완이 국외에서의 소송행위추완에 해당하는가 (AL-SLOT-5-CURE · 근거와 이유 필요))
- 예외 없음
- 도출 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)
- 공통 원문 사유 국외 재심청구의 해당 여부와 60일 충족, 별도 소송행위추완의 30일 적용을 구분함
- 해석 선택 [openForPlane2] 국외에서의 소송행위추완 → 해당 당사자와 보완 행위의 장소 등 자료를 검토한 국외 추완 해당성을 법률 판단으로 받음 (원래의 제3자 재심청구에 관한 판단과 장애 소멸 당시의 국외 체류 사실을 구별함)
- 대조 항목 ‘국외에서의 소송행위추완’ → `/pre/args/1/args/0` = `AL-SLOT-5-CURE` · 검토 대기

## RULE-AL-8-2-BASIS · 제8조 제2항 — 행정소송 불변기간 도과와 추후보완 규정의 준용 범위

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-AL-20-3, RULE-AL-20-1-ELAPSED, RULE-AL-20-1-FILED-LATE, RULE-AL-31-3, RULE-AL-31-2, RULE-AL-31-2-FILED-LATE
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (법률 판단 이 행위의 추후보완에 행정소송법상 특별규정이 없는 범위에서 민사소송법 제173조를 준용할 수 있는가 (AL-SLOT-8-CURE · 근거와 이유 필요) 그리고 (해당 당사자가 이 소송행위의 원래 불변기간을 실제로 놓침 (adminCureActMissed) 그리고 (((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 (RULE-AL-20-3의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction)) 그리고 (RULE-AL-20-1-ELAPSED의 지지 경로로 성립한 판단 (제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction)) 그리고 주 분기 선택 조건 [관찰(annulmentFilingDate) 중 하나라도 기록에 있음]에 해당하면 [((이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (annulmentFilingDate ≤ 평가일 그리고 RULE-AL-20-1-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)))) 또는 (부정(이 원고가 실제 취소소송을 제기함 (annulmentFiled)) 그리고 부정(annulmentFilingDate ≤ 평가일)))], 그 밖에는 [주 분기 선택 조건 [관찰(annulmentFiled) 중 하나라도 기록에 있음]에 해당하면 [(부정(이 원고가 실제 취소소송을 제기함 (annulmentFiled)) 또는 (이 원고가 실제 취소소송을 제기함 (annulmentFiled) 그리고 (annulmentFilingDate ≤ 평가일 그리고 RULE-AL-20-1-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction)))))], 그 밖에는 [1(scalar) = 1(scalar)]]))) 또는 ((추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)])) 그리고 ((RULE-AL-31-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty)) 그리고 (adminFinalDate이(가) adminFinalKnownDate 당일 또는 그 이전 그리고 (adminFinalKnownDate ≤ 평가일 그리고 (부정(RULE-AL-31-2의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty))) 그리고 부정(((부정(adminFinalKnownDate + 31일 ≤ 평가일) 또는 (((부정(법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요)) 또는 부정(adminFinalKnownDate + 61일 ≤ 평가일)) 그리고 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialShortExtended) 그리고 평가일 ≤ adminRetrialShortEnd)) 또는 (법률 판단 이 제3자의 해당 재심청구가 국외에서의 청구에 해당함 (AL-SLOT-5-RETRIAL · 근거와 이유 필요) 그리고 (부정(adminFinalKnownDate + 61일 ≤ 평가일) 또는 (60일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialForeignExtended) 그리고 평가일 ≤ adminRetrialForeignEnd))))) 그리고 (부정(adminFinalDate부터 12개월 경과 (초일 불산입)) 또는 (1년 말일의 토요일·공휴일 연장과 조정일이 확인됨 (adminRetrialLongExtended) 그리고 평가일 ≤ adminRetrialLongEnd)))))))) 그리고 주 분기 선택 조건 [관찰(adminRetrialDate) 중 하나라도 기록에 있음]에 해당하면 [((이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (adminRetrialDate ≤ 평가일 그리고 RULE-AL-31-2-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)))) 또는 (부정(이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled)) 그리고 부정(adminRetrialDate ≤ 평가일)))], 그 밖에는 [주 분기 선택 조건 [관찰(adminRetrialFiled) 중 하나라도 기록에 있음]에 해당하면 [(부정(이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled)) 또는 (이 제3자가 해당 확정판결에 대한 재심을 청구함 (adminRetrialFiled) 그리고 (adminRetrialDate ≤ 평가일 그리고 RULE-AL-31-2-FILED-LATE의 지지 경로로 성립한 판단 (제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty)))))], 그 밖에는 [1(scalar) = 1(scalar)]])))))
- 예외 없음
- 지지 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/0 (긍정) · 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/0 (긍정) · 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-ELAPSED · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/1/args/1/args/1/args/2/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction) · 도출 후보 RULE-AL-20-1-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-3 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/0/args/1/args/1/args/1/args/0/args/0 (부정) · 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2 · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/1/args/0/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2-FILED-LATE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/1/args/1/args/2/args/1/args/1/args/1/args/1 (긍정) · 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty) · 도출 후보 RULE-AL-31-2-FILED-LATE · 외부 전제 불허
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [openForPlane2] 특별한 규정이 없는 사항 → 해당 불변기간의 추후보완에 관한 특별규정의 유무와 준용 범위를 독립된 법률 판단으로 받음 (소송행위를 놓친 사실이나 기간의 도과만으로 준용 범위를 정할 수 없음)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/norms/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/pre/args/0/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/pre/args/0/args/0` = `AL-SLOT-8-CURE` · 검토 대기
- 대조 항목 ‘행정소송’ → `/pre/args/1/args/0/args/0` = `adminCureActMissed` · 검토 대기

## RULE-AL-8-2-CURE · 제8조 제2항 — 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-AL-5-CURE, RULE-CIVPROC-173-1-START, RULE-CIVPROC-173-1
- 준용 대상 RULE-CIVPROC-173-1 · 대체할 요건 period · 전개 규칙 RULE-AL-8-2-CURE-APPLIED
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 (부정(cureObstacleEndedDate + 15일 ≤ 평가일) 또는 (((부정((RULE-AL-5-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)) 또는 (사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval) 그리고 법률 판단 이 보완에 민사소송법 제173조 제1항 단서의 외국 소재 기준도 준용하는가 (AL-SLOT-8-FOREIGN · 근거와 이유 필요)))) 또는 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd))) 그리고 (2주 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureTwoWeeksExtended) 그리고 평가일 ≤ cureTwoWeeksAdjustedEnd)) 또는 ((RULE-AL-5-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_abroad(cureApplicant, missedAct)) 또는 (사유가 없어진 당시 이 당사자가 외국에 있었음 (curePartyAbroadAtRemoval) 그리고 법률 판단 이 보완에 민사소송법 제173조 제1항 단서의 외국 소재 기준도 준용하는가 (AL-SLOT-8-FOREIGN · 근거와 이유 필요))) 그리고 (부정(cureObstacleEndedDate + 31일 ≤ 평가일) 또는 (30일 말일의 토요일·공휴일 연장과 조정일이 확인됨 (cureThirtyExtended) 그리고 평가일 ≤ cureThirtyAdjustedEnd))))))
- 예외 없음
- 추가 요건으로 지지를 요구하는 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 준용 전개 경로가 지지하는 규범 NORM-AL-CURE-AVAILABLE · 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/0/args/0/args/0/args/0/args/0 (부정) · 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct) · 도출 후보 RULE-AL-5-CURE · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1/args/1/args/0/args/0 (긍정) · 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct) · 도출 후보 RULE-AL-5-CURE · 외부 전제 불허
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [openForPlane2] 민사소송법 → 국외 추완과 별개로 민사소송법 제173조 제1항 단서의 준용 여부를 법률 판단으로 받음 (사유 소멸 당시 당사자가 외국에 있었다는 사실과 그 사실에 30일을 적용할 근거를 구분함)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/normPremises/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/adaptedNorms/0/id` = `NORM-AL-CURE-AVAILABLE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/0` = `RULE-CIVPROC-173-1-START` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/0/args/0` = `RULE-AL-5-CURE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/0/args/0` = `curePartyAbroadAtRemoval` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/op` = `legalAssessment` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/1/args/0/args/1/args/1/args/0` = `AL-SLOT-8-FOREIGN` · 검토 대기

## RULE-AL-8-2-EXCLUSION · 제8조 제2항 — 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-2
- 준용 대상 RULE-CIVPROC-173-2 · 대체할 요건 missed · 전개 규칙 RULE-AL-8-2-EXCLUSION-APPLIED
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 ((추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment) 그리고 (주 분기 선택 조건 [관찰(adminCureForRetrial) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)])) 또는 (추완 당사자와 놓친 행위가 이 제3자의 재심청구와 일치함 (adminCureForRetrial) 그리고 (주 분기 선택 조건 [관찰(civilPeremptoryMissed) 중 하나라도 기록에 있음]에 해당하면 [부정(이 당사자가 해당 민사소송행위의 불변기간을 놓침 (civilPeremptoryMissed))], 그 밖에는 [0(scalar) = 0(scalar)] 그리고 주 분기 선택 조건 [관찰(adminCureForAnnulment) 중 하나라도 기록에 있음]에 해당하면 [부정(추완 당사자와 놓친 행위가 이 원고의 취소소송 제기와 일치함 (adminCureForAnnulment))], 그 밖에는 [0(scalar) = 0(scalar)])))
- 예외 없음
- 추가 요건으로 지지를 요구하는 규범 NORM-AL-CURE-SCOPE · 제도적 사실 administrative_cure_basis(cureApplicant, missedAct)
- 준용 전개 경로가 지지하는 규범 NORM-AL-CURE-NO-ADJUSTMENT · 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 도출 제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct)
- 공통 원문 사유 특별규정의 유무와 추후보완 기간 및 신축 배제의 준용 경로를 각각 확인함
- 해석 선택 [modelingAssumption] 준용한다 → 대상이 된 행정소송의 추후보완 기간에 신축과 부가기간 배제를 적용함 (원래 소송행위의 기간에 적용할 규정은 별도임)
- 대조 항목 ‘특별한 규정이 없는 사항’ → `/normPremises/0/id` = `NORM-AL-CURE-SCOPE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/adaptedNorms/0/id` = `NORM-AL-CURE-NO-ADJUSTMENT` · 검토 대기

## RULE-AL-41 · 제41조 — 당사자소송에 관하여 법령으로 정해진 제소기간의 불변기간 성질

> 당사자소송에 관하여 법령에 제소기간이 정하여져 있는 때에는 그 기간은 불변기간으로 한다.

원문 AL-ART-41 · SHA-256 1fbeb10d4bd669c268294ccd945f453fc728ccd7b83ece19384fdfa916a314b4

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 plaintiff
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (이 원고의 해당 소송이 행정상 당사자소송임 (adminPartyAction) 그리고 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod))
- 예외 없음
- 도출 제도적 사실 administrative_party_action_period_peremptory(plaintiff, partyAction, statutoryPeriod)
- 판단 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_party_action_period_set_by_law(plaintiff, partyAction, statutoryPeriod) · 도출 후보 없음 · 외부 전제 허용
- 해석 선택 [openForPlane2] 법령에 제소기간이 정하여져 있는 때 → 이 당사자소송에 적용되는 해당 법정 제소기간을 외부 법률판단으로 확인함 (해당 법령의 미검토를 기간 부재로 취급하지 않음. 취소소송과 제3자 재심의 일수나 기산점을 적용하지 않음)
- 대조 항목 ‘당사자소송’ → `/pre/args/0/args/0` = `adminPartyAction` · 검토 대기
- 대조 항목 ‘법령에 제소기간이 정하여져 있는 때’ → `/pre/args/1/args/0/args/0` = `administrative_party_action_period_set_by_law` · 검토 대기
- 대조 항목 ‘불변기간’ → `/conclusions/0/args/0` = `administrative_party_action_period_peremptory` · 검토 대기

## RULE-AL-29-2-STAY-2017-APPLIED · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-29-2-STAY-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-AL-29-2-STAY-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_order(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_order(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-STAY-2017 · 외부 전제 불허
- 원규칙 RULE-AL-29-1-2017
- 준용을 정한 규칙 RULE-AL-29-2-STAY-2017 · 원문 AL-ART-29-2-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1-2017 · 원문 AL-ART-29-1-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1-2017` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-STAY-2017` · 검토 대기

## RULE-AL-29-2-LIFT-2017-APPLIED · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2-2017 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1-2017, RULE-AL-29-2-LIFT-2017
- 적용 기준 asOf · 2017-07-26부터 2026-05-12까지 (종료일 제외)
- 요건 (RULE-AL-29-2-LIFT-2017의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-LIFT-2017 · 외부 전제 불허
- 원규칙 RULE-AL-29-1-2017
- 준용을 정한 규칙 RULE-AL-29-2-LIFT-2017 · 원문 AL-ART-29-2-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1-2017 · 원문 AL-ART-29-1-2017 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1-2017` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-LIFT-2017` · 검토 대기

## RULE-AL-29-2-STAY-APPLIED · 제29조 제2항 — 제23조 집행정지결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-29-2-STAY
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-AL-29-2-STAY의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_order(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_order(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-STAY · 외부 전제 불허
- 원규칙 RULE-AL-29-1
- 준용을 정한 규칙 RULE-AL-29-2-STAY · 원문 AL-ART-29-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1 · 원문 AL-ART-29-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-STAY` · 검토 대기

## RULE-AL-29-2-LIFT-APPLIED · 제29조 제2항 — 제24조 집행정지 취소결정의 제3자 효력 준용 (준용 전개)

> ②제1항의 규정은 제23조의 규정에 의한 집행정지의 결정 또는 제24조의 규정에 의한 그 집행정지결정의 취소결정에 준용한다.

원문 AL-ART-29-2 · SHA-256 5b9df39a4ad750b221bff8fefba380148fdcad4064aaeed1756a5b0f7bb5492c

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 thirdParty
- 참조 RULE-AL-29-1, RULE-AL-29-2-LIFT
- 적용 기준 asOf · 2026-05-12부터 (종료일 미정)
- 요건 (RULE-AL-29-2-LIFT의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_lifted(disposition, part, judicialAct)) 그리고 소송 당사자가 아닌 제3자임 (adminThirdParty))
- 예외 없음
- 도출 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-2-LIFT · 외부 전제 불허
- 원규칙 RULE-AL-29-1
- 준용을 정한 규칙 RULE-AL-29-2-LIFT · 원문 AL-ART-29-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 각 결정의 효력과 대상 일치를 확인한 뒤 제3자 효력만 준용함 (결정의 발령 요건과 범위는 입력이며 처분 자체의 취소로 보지 않음)
- 준용한 원규칙 RULE-AL-29-1 · 원문 AL-ART-29-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 대조 항목 ‘제1항’ → `/derivedFrom` = `RULE-AL-29-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-29-2-LIFT` · 검토 대기

## RULE-AL-23-6-APPLIED · 제23조 제6항 — 집행정지결정에 대한 행정청 기속 규정의 준용 (준용 전개)

> ⑥제30조제1항의 규정은 제2항의 규정에 의한 집행정지의 결정에 이를 준용한다.

원문 AL-ART-23-6 · SHA-256 1f0a1918dd6332100c87c7d84043d6a04849b48c7fe8284577c55c058429f1df

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-1, RULE-AL-23-6
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-AL-23-6의 지지 경로로 성립한 판단 (제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct)) 그리고 (평가하는 행정청이 이 취소소송의 당사자임 (adminAgencyIsParty) 또는 법률 판단 이 사건에 관하여 기속되는 다른 관계행정청임 (AL-SLOT-30-RELATED · 근거와 이유 필요)))
- 예외 없음
- 도출 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct) · 도출 후보 RULE-AL-23-6 · 외부 전제 불허
- 원규칙 RULE-AL-30-1
- 준용을 정한 규칙 RULE-AL-23-6 · 원문 AL-ART-23-6 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 제30조제1항 → 취소 확정판결 요건만 집행정지결정으로 교체하고 기속 대상은 그대로 확인함 (제3자 효력이나 확정판결을 요구하지 않음. 재처분의무와 취소판결에만 관한 저촉 판단은 준용하지 않음)
- 준용한 원규칙 RULE-AL-30-1 · 원문 AL-ART-30-1 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 instrument은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [openForPlane2] 그 밖의 관계행정청 → 이 사건과 행정청의 관계를 별도 심사함 (제3자에게 미치는 처분 취소의 효과만으로 그 사람에게 행정청의 의무를 지우지 않음)
- 대조 항목 ‘제30조제1항’ → `/derivedFrom` = `RULE-AL-30-1` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/0/args/0` = `adminAgencyIsParty` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `AL-SLOT-30-RELATED` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/0/args/0` = `RULE-AL-23-6` · 검토 대기

## RULE-AL-30-3-APPLIED · 제30조 제3항 — 신청에 따른 처분이 절차 위법으로 취소된 경우의 준용 (준용 전개)

> ③제2항의 규정은 신청에 따른 처분이 절차의 위법을 이유로 취소되는 경우에 준용한다.

원문 AL-ART-30-3 · SHA-256 a7a71ceb64308e7d1a0e307a542e181804545f1314ce91530448b8218615be67

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 applicant
- 참조 RULE-AL-30-2, RULE-AL-30-3
- 적용 기준 asOf · 2017-07-26부터 (종료일 미정)
- 요건 (제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) 그리고 (이 처분청이 해당 신청인의 이전 신청에 대해 한 처분임 (adminPriorApplication) 그리고 RULE-AL-30-3의 지지 경로로 성립한 판단 (제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant))))
- 예외 없음
- 지위 개시 당시 요건 adminFinalDate
- 도출 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant)
- 판단 참조 /pre/args/0 (긍정) · 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) · 도출 후보 RULE-AL-29-1-CANCEL-2017, RULE-AL-29-1-CANCEL · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant) · 도출 후보 RULE-AL-30-3 · 외부 전제 불허
- 원규칙 RULE-AL-30-2
- 준용을 정한 규칙 RULE-AL-30-3 · 원문 AL-ART-30-3 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 신청에 따른 처분 → 신청과 취소의 연결을 유지하고 거부처분 요건을 절차 위법 사유로 바꿈 (직권 처분의 취소까지 신청에 대한 재처분의무를 확장하지 않음)
- 준용한 원규칙 RULE-AL-30-2 · 원문 AL-ART-30-2 · 판본 기준 asOf · 문언 한정 · 열거 방식 미분류
- 원형 요건 cause은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 판결에 의하여 취소되는 처분 → 확정일에 해당 부분의 신청과 취소 사유를 함께 확인함 (확정일 뒤에 비로소 충족한 사정을 이전의 의무 발생 근거로 사용하지 않음)
- 대조 항목 ‘취소되는 경우’ → `/establishedAt` = `adminFinalDate` · 검토 대기
- 대조 항목 ‘신청에 따른 처분’ → `/pre/args/1/args/0/args/0` = `adminPriorApplication` · 검토 대기
- 대조 항목 ‘제2항’ → `/derivedFrom` = `RULE-AL-30-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `RULE-AL-30-3` · 검토 대기

## RULE-AL-8-2-CURE-APPLIED · 제8조 제2항 — 행정소송 추후보완 기간을 대입한 민사소송법 제173조 제1항의 준용 (준용 전개)

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-1, RULE-AL-8-2-CURE
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 ((미결 판단 해당 장애 때문에 당사자가 기간 안에 이 소송행위를 할 수 없었음 (CIVPROC-173-OBSTACLE · highProbability · 부담 cureApplicant) 그리고 법률 판단 이 장애가 당사자에게 책임을 돌릴 수 없는 사유에 해당하는가 (CIVPROC-173-UNAVOIDABLE · 근거와 이유 필요)) 그리고 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 RULE-AL-8-2-CURE의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct))))
- 예외 없음
- 지지 규범 NORM-AL-CURE-AVAILABLE · 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 도출 제도적 사실 procedural_cure_available(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/1/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1/args/1 (긍정) · 제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct) · 도출 후보 RULE-AL-8-2-CURE · 외부 전제 불허
- 원규칙 RULE-CIVPROC-173-1
- 준용을 정한 규칙 RULE-AL-8-2-CURE · 원문 AL-ART-8-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [openForPlane2] 민사소송법 → 국외 추완과 별개로 민사소송법 제173조 제1항 단서의 준용 여부를 법률 판단으로 받음 (사유 소멸 당시 당사자가 외국에 있었다는 사실과 그 사실에 30일을 적용할 근거를 구분함)
- 준용한 원규칙 RULE-CIVPROC-173-1 · 원문 CIVPROC-ART-173-1 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 원형 요건 period은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [openForPlane2] 책임질 수 없는 사유 → 해당 장애로 기간을 지킬 수 없었던 사실과 그 사유의 귀책에 관한 법률 판단을 구분함 (장애의 증명만으로 무귀책을 인정하지 않으며 귀책 판단에 증명책임을 적용하지 않음)
- 원형 해석 참고 [modelingAssumption] 그 사유가 없어진 날부터 → 사유 소멸일을 제외한 14일 또는 30일과 확인된 휴일 연장을 적용함 (불변기간의 원래 말일과 추후보완 기간의 기산 원인을 구별함. 실제 보완이나 상소의 적법성은 별도임)
- 원형 해석 참고 [modelingAssumption] 외국에 있던 당사자 → 사유 소멸 당시 해당 당사자의 소재를 확인함 (주소·거소, 신청 시점의 체류와 구분함)
- 대조 항목 ‘준용한다’ → `/norms/0/id` = `NORM-AL-CURE-AVAILABLE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CIVPROC-173-1` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/1/args/0` = `CIVPROC-173-UNAVOIDABLE` · 검토 대기
- 대조 항목 ‘민사소송법’ → `/pre/args/0/args/0/args/0` = `CIVPROC-173-OBSTACLE` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/1/args/0` = `RULE-AL-8-2-CURE` · 검토 대기

## RULE-AL-8-2-EXCLUSION-APPLIED · 제8조 제2항 — 행정소송 추후보완 기간에 대한 민사소송법 제173조 제2항의 준용 (준용 전개)

> ②행정소송에 관하여 이 법에 특별한 규정이 없는 사항에 대하여는 법원조직법과 민사소송법 및 민사집행법의 규정을 준용한다.

원문 AL-ART-8-2 · SHA-256 e3540615f4e2f31868d35b750c215d0f6ed24cb1655478557f5b6214c7f9d002

- 법률(위계 5) · 구성 규범 · 강행성 있음 · 문언 한정 · 주장자 cureApplicant
- 참조 RULE-CIVPROC-173-2, RULE-AL-8-2-EXCLUSION
- 적용 기준 cureObstacleEndedDate · 2017-07-26부터 (종료일 미정)
- 요건 (RULE-CIVPROC-173-1-START의 지지 경로로 성립한 판단 (제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct)) 그리고 RULE-AL-8-2-EXCLUSION의 지지 경로로 성립한 판단 (제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct)))
- 예외 없음
- 지지 규범 NORM-AL-CURE-NO-ADJUSTMENT · 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 도출 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct)
- 지지 경로 참조 /pre/args/0 (긍정) · 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) · 도출 후보 RULE-CIVPROC-173-1-START · 외부 전제 불허
- 지지 경로 참조 /pre/args/1 (긍정) · 제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct) · 도출 후보 RULE-AL-8-2-EXCLUSION · 외부 전제 불허
- 원규칙 RULE-CIVPROC-173-2
- 준용을 정한 규칙 RULE-AL-8-2-EXCLUSION · 원문 AL-ART-8-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 준용 조문의 해석 선택 [modelingAssumption] 준용한다 → 대상이 된 행정소송의 추후보완 기간에 신축과 부가기간 배제를 적용함 (원래 소송행위의 기간에 적용할 규정은 별도임)
- 준용한 원규칙 RULE-CIVPROC-173-2 · 원문 CIVPROC-ART-173-2 · 판본 기준 cureObstacleEndedDate · 문언 한정 · 열거 방식 미분류
- 원형 요건 missed은 교체되었습니다. 원형의 해석은 남은 요건과 대조할 때 참고합니다.
- 원형 해석 참고 [modelingAssumption] 제1항의 기간 → 추후보완 기간에 한해 신축 및 부가기간 규정의 적용 배제를 표시함 (원래의 불변기간이나 휴일에 따른 말일 계산에 전이하지 않음)
- 대조 항목 ‘준용한다’ → `/norms/0/id` = `NORM-AL-CURE-NO-ADJUSTMENT` · 검토 대기
- 대조 항목 ‘준용한다’ → `/derivedFrom` = `RULE-CIVPROC-173-2` · 검토 대기
- 대조 항목 ‘준용한다’ → `/pre/args/1/args/0` = `RULE-AL-8-2-EXCLUSION` · 검토 대기
