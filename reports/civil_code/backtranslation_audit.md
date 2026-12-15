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
