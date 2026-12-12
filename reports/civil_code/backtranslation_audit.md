# 민법 (법률행위의 취소와 임대차) 원문 대조

기계 검사는 원문 해시와 표현식 연결을 확인합니다. 법률적 의미 일치는 검토 대기 중입니다.

## RULE-CIVIL-109-1 · 제1편 제5장 제2절 제109조 제1항 (착오로 인한 의사표시) — 중요부분의 착오와 중과실 제한

> ①의사표시는 법률행위의 내용의 중요부분에 착오가 있는 때에는 취소할 수 있다. 그러나 그 착오가 표의자의 중대한 과실로 인한 때에는 취소하지 못한다.

원문 CIVIL-ART-109-1 · SHA-256 86aaf6daf952372eaf3191e699b6c52b324a65872e607f08775e2ebe237cf5dd

- 적용 기준 civilActDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (미결 판단 법률행위 내용의 중요부분에 관한 착오 (CIVIL-SLOT-MATERIAL-MISTAKE · highProbability · 부담 canceller) 그리고 부정(미결 판단 표의자의 중대한 과실로 인한 착오 (CIVIL-SLOT-GROSS-NEGLIGENCE · highProbability · 부담 counterparty)))
- 예외 없음
- 도출 제도적 사실 voidable_for_mistake(civilAct)
- 해석 선택 [modelingAssumption] 중대한 과실 → 상대방 부담의 부정 요건으로 둠 (명시적인 증명 실패와 미입력을 구별하고 미입력만으로 단서가 해소되지 않게 함)
- 대조 항목 ‘중요부분’ → `/pre/args/0/args/0` = `CIVIL-SLOT-MATERIAL-MISTAKE` · 검토 대기
- 대조 항목 ‘취소하지 못한다’ → `/pre/args/1/op` = `not` · 검토 대기
- 대조 항목 ‘중대한 과실’ → `/pre/args/1/args/0/args/0` = `CIVIL-SLOT-GROSS-NEGLIGENCE` · 검토 대기

## RULE-CIVIL-109-2 · 제1편 제5장 제2절 제109조 제2항 (착오로 인한 의사표시) — 착오 취소에 대한 선의의 제삼자 보호

> ②전항의 의사표시의 취소는 선의의 제삼자에게 대항하지 못한다.

원문 CIVIL-ART-109-2 · SHA-256 284b130e2e7e62201cbfc2a7a5e6c023634fd81c4061cb2cc8659ccc443a3b47

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) 그리고 (제도적 사실 voidable_for_mistake(civilAct) 그리고 (미결 판단 취소에 대한 보호를 구하는 자의 제삼자 해당성 (CIVIL-SLOT-THIRD-PARTY · highProbability · 부담 thirdParty) 그리고 미결 판단 착오에 관한 제삼자의 선의 (CIVIL-SLOT-MISTAKE-GOOD-FAITH · highProbability · 부담 thirdParty))))
- 예외 없음
- 도출 지위 면책 · thirdParty → canceller · 작위 assert_mistake_cancellation
- 해석 선택 [modelingAssumption] 선의의 제삼자 → 보호를 구하는 제삼자가 해당성과 선의를 증명하는 모형 (상대방의 인식과 별개로 해당 취소원인에 대한 선의를 심사하고 대항 제한만 도출)
- 대조 항목 ‘전항’ → `/pre/args/1/args/0/args/0/args/0` = `voidable_for_mistake` · 검토 대기
- 대조 항목 ‘선의’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-MISTAKE-GOOD-FAITH` · 검토 대기
- 대조 항목 ‘대항하지 못한다’ → `/effect/kind` = `immunity` · 검토 대기

## RULE-CIVIL-110-1 · 제1편 제5장 제2절 제110조 제1항 (사기, 강박에 의한 의사표시) — 상대방 있는 의사표시의 사기·강박 취소원인

> ①사기나 강박에 의한 의사표시는 취소할 수 있다.

원문 CIVIL-ART-110-1 · SHA-256 4c5fefcfc6e79e85d3149b1ec4e28beecc3e5c6f3ffe75b4f4a00c43ef471d30

- 적용 기준 civilActDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 ((미결 판단 사기에 의한 의사표시 (CIVIL-SLOT-FRAUD · highProbability · 부담 canceller) 또는 미결 판단 강박에 의한 의사표시 (CIVIL-SLOT-DURESS · highProbability · 부담 canceller)) 그리고 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct))
- 예외 없음
- 도출 제도적 사실 voidable_for_fraud_or_duress(civilAct)
- 해석 선택 [modelingAssumption] 사기나 강박 → 상대방 있는 의사표시 한 건과 원인 제공자 한 명을 심사 (행위자가 제삼자인 경우 제2항의 판단 없이는 취소원인을 확정하지 않음)
- 대조 항목 ‘사기나 강박’ → `/pre/args/0/op` = `or` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/conclusions/0/args/0` = `voidable_for_fraud_or_duress` · 검토 대기

## RULE-CIVIL-110-2 · 제1편 제5장 제2절 제110조 제2항 (사기, 강박에 의한 의사표시) — 제삼자 사기·강박에 관한 취소 제한의 통과 여부

> ②상대방있는 의사표시에 관하여 제삼자가 사기나 강박을 행한 경우에는 상대방이 그 사실을 알았거나 알 수 있었을 경우에 한하여 그 의사표시를 취소할 수 있다.

원문 CIVIL-ART-110-2 · SHA-256 d3476ea238ba097c4d56cf1d94752cd46b2df41d3cacf92a94135d44f072051c

- 적용 기준 civilActDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (부정(제삼자가 해당 사기나 강박을 행함 (thirdPartyInduced · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 또는 (상대방이 해당 사기나 강박을 알았음 (counterpartyKnewInducement · 증명도 highProbability · 부담 canceller · 역할 constitutive) 또는 미결 판단 상대방이 사기나 강박 사실을 알 수 있었음 (CIVIL-SLOT-COULD-KNOW · highProbability · 부담 canceller)))
- 예외 없음
- 도출 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct)
- 해석 선택 [modelingAssumption] 경우에 한하여 → 제삼자가 원인을 제공하지 않았거나 상대방의 인식 또는 인식 가능성이 있으면 통과 (상대방이 알고 있었다면 행위자가 미상이어도 이 제한은 해소됨)
- 대조 항목 ‘제삼자’ → `/pre/args/0/args/0/args/0` = `thirdPartyInduced` · 검토 대기
- 대조 항목 ‘알았거나’ → `/pre/args/1/op` = `or` · 검토 대기
- 대조 항목 ‘알 수 있었을 경우’ → `/pre/args/1/args/1/args/0` = `CIVIL-SLOT-COULD-KNOW` · 검토 대기
- 대조 항목 ‘경우에 한하여’ → `/pre/args/0/op` = `not` · 검토 대기

## RULE-CIVIL-110-3 · 제1편 제5장 제2절 제110조 제3항 (사기, 강박에 의한 의사표시) — 사기·강박 취소에 대한 선의의 제삼자 보호

> ③전2항의 의사표시의 취소는 선의의 제삼자에게 대항하지 못한다.

원문 CIVIL-ART-110-3 · SHA-256 85f95621d42196ab54fffc174372b076b334715096973e858e9c769c2fdbf42d

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) 그리고 (제도적 사실 voidable_for_fraud_or_duress(civilAct) 그리고 (미결 판단 취소에 대한 보호를 구하는 자의 제삼자 해당성 (CIVIL-SLOT-THIRD-PARTY · highProbability · 부담 thirdParty) 그리고 미결 판단 사기·강박에 관한 제삼자의 선의 (CIVIL-SLOT-INDUCEMENT-GOOD-FAITH · highProbability · 부담 thirdParty))))
- 예외 없음
- 도출 지위 면책 · thirdParty → canceller · 작위 assert_inducement_cancellation
- 해석 선택 [modelingAssumption] 선의의 제삼자 → 보호를 구하는 제삼자가 해당성과 선의를 증명하는 모형 (상대방의 인식과 별개로 해당 취소원인에 대한 선의를 심사하고 대항 제한만 도출)
- 대조 항목 ‘전2항’ → `/pre/args/1/args/0/args/0/args/0` = `voidable_for_fraud_or_duress` · 검토 대기
- 대조 항목 ‘선의’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-INDUCEMENT-GOOD-FAITH` · 검토 대기
- 대조 항목 ‘대항하지 못한다’ → `/effect/kind` = `immunity` · 검토 대기

## RULE-CIVIL-111-1 · 제1편 제5장 제2절 제111조 제1항 (의사표시의 효력발생시기) — 취소 의사표시의 도달

> ① 상대방이 있는 의사표시는 상대방에게 도달한 때에 그 효력이 생긴다.

원문 CIVIL-ART-111-1 · SHA-256 9118040600386af15100153189cfd346f4d057a5d4371b49ecd12fad6fa2f48c

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (해당 상대방에 대한 취소 의사표시 (cancellationDirectedToCounterparty · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 cancellationReceiptDate 기준 0~0개월 전 구간에 cancellationReceiptDate 발생(평가일까지))
- 예외 없음
- 시간 효과 cancellationReceiptDate 기준 0~0개월 전 구간에 cancellationReceiptDate 발생(평가일까지)
- 도출 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct)
- 해석 선택 [modelingAssumption] 도달한 때 → 상대방에게 실제 도달한 날짜를 양 끝으로 삼은 0개월 구간을 검사 (발송만으로는 부족하며 도달 당일을 포함하고 미래 도달은 제외)
- 대조 항목 ‘도달한 때’ → `/pre/args/1/args/0/window/event` = `cancellationReceiptDate` · 검토 대기
- 대조 항목 ‘효력이 생긴다’ → `/pre/args/1/args/0/window/endMonths` = `0` · 검토 대기

## RULE-CIVIL-114-1 · 제1편 제5장 제3절 제114조 제1항 (대리행위의 효력) — 대리인의 취소 의사표시가 직접 본인에게 미치는 효과

> ①대리인이 그 권한내에서 본인을 위한 것임을 표시한 의사표시는 직접 본인에게 대하여 효력이 생긴다.

원문 CIVIL-ART-114-1 · SHA-256 53febbeab635a3bb499af4ea0fff33b9a3a80296aad70dc84ba25a2718338cd9

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 ((해당 표의자의 대리인 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 미결 판단 해당 취소가 대리권 범위에 속함 (CIVIL-SLOT-CANCELLATION-AUTHORITY · highProbability · 부담 canceller)) 그리고 (본인을 위한 취소임을 표시함 (cancellationDisclosedPrincipal · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct)))
- 예외 없음
- 도출 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct)
- 해석 선택 [modelingAssumption] 직접 본인에게 → 도달한 대리인의 취소 의사표시를 표의자 본인에게 귀속 (귀속과 본래의 취소원인 및 취소권 존속을 구별하고 현명한 능동대리만 심사)
- 대조 항목 ‘권한내에서’ → `/pre/args/0/args/1/args/0` = `CIVIL-SLOT-CANCELLATION-AUTHORITY` · 검토 대기
- 대조 항목 ‘본인을 위한 것임을 표시’ → `/pre/args/1/args/0/args/0` = `cancellationDisclosedPrincipal` · 검토 대기
- 대조 항목 ‘직접 본인에게’ → `/conclusions/0/args/0` = `cancellation_notice_attributed_to_principal` · 검토 대기

## RULE-CIVIL-140 · 제1편 제5장 제4절 제140조 (법률행위의 취소권자) — 착오·사기·강박을 이유로 한 취소권자

> 취소할 수 있는 법률행위는 제한능력자, 착오로 인하거나 사기ㆍ강박에 의하여 의사표시를 한 자, 그의 대리인 또는 승계인만이 취소할 수 있다.

원문 CIVIL-ART-140 · SHA-256 d0d3585404d4139ddeebca075546db9be6176a6318eb0db63b41c49bc88bbf3f

- 적용 기준 civilActDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 ((제도적 사실 voidable_for_mistake(civilAct) 또는 제도적 사실 voidable_for_fraud_or_duress(civilAct)) 그리고 (((해당 표의자 본인 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 또는 해당 표의자의 승계인 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 또는 (해당 표의자의 대리인 (cancellerIsAgent · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 미결 판단 해당 취소가 대리권 범위에 속함 (CIVIL-SLOT-CANCELLATION-AUTHORITY · highProbability · 부담 canceller))) 그리고 (추인·기간 경과 등으로 인한 취소권 소멸 없음 (cancellationPowerPreserved · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지))))
- 예외 없음
- 시간 효과 civilActDate 기준 0~0개월 전 구간에 civilActDate 발생(평가일까지)
- 도출 지위 권능 · canceller → counterparty · 작위 cancel_civil_act
- 해석 선택 [modelingAssumption] 취소할 수 있는 법률행위 → 기준일까지 행해진 행위에 관하여 행사 직전의 권능을 검사 (제한능력을 독립 원인으로 삼지 않고 추인과 취소권 기간은 별도 확인을 요구)
- 대조 항목 ‘대리인’ → `/pre/args/1/args/0/args/1/args/0/args/0` = `cancellerIsAgent` · 검토 대기
- 대조 항목 ‘승계인’ → `/pre/args/1/args/0/args/0/args/1/args/0` = `cancellerIsSuccessor` · 검토 대기
- 대조 항목 ‘취소할 수 있다’ → `/effect/kind` = `power` · 검토 대기

## RULE-CIVIL-141 · 제1편 제5장 제4절 제141조 (취소의 효과) — 취소된 법률행위의 당사자 사이 소급무효

> 취소된 법률행위는 처음부터 무효인 것으로 본다. 다만, 제한능력자는 그 행위로 인하여 받은 이익이 현존하는 한도에서 상환(償還)할 책임이 있다.

원문 CIVIL-ART-141 · SHA-256 c7305576f0df7fad5a4045745f3c8b64045f1095d2b7de7c60bfeb78c1bc4fe1

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)
- 예외 없음
- 도출 법률행위 효력 civil_act_between_parties · void
- 도출 제도적 사실 civil_act_void_from_inception(declarant, counterparty, civilAct)
- 간주 취소된 행위의 당사자 사이에서 원행위 시점부터 무효로 봄
- 공통 원문 사유 같은 조문에서 소급무효와 제한능력자의 조건부 상환책임을 각각 심사
- 해석 선택 [modelingAssumption] 처음부터 무효 → 원행위의 당사자 사이 효력과 소급의제를 함께 표시 (제삼자에 대한 대항 여부와 제한능력자의 상환 한도는 이 결론에서 도출하지 않음)
- 대조 항목 ‘취소된 법률행위’ → `/pre/args/0/args/0` = `civil_act_cancelled` · 검토 대기
- 대조 항목 ‘무효’ → `/conclusions/0/args/1` = `void` · 검토 대기
- 대조 항목 ‘처음부터’ → `/conclusions/1/args/0` = `civil_act_void_from_inception` · 검토 대기

## RULE-CIVIL-141-RESTITUTION · 제1편 제5장 제4절 제141조 (취소의 효과) — 제한능력자의 현존이익 한도 상환책임

> 취소된 법률행위는 처음부터 무효인 것으로 본다. 다만, 제한능력자는 그 행위로 인하여 받은 이익이 현존하는 한도에서 상환(償還)할 책임이 있다.

원문 CIVIL-ART-141 · SHA-256 c7305576f0df7fad5a4045745f3c8b64045f1095d2b7de7c60bfeb78c1bc4fe1

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) 그리고 (원행위 당시 표의자가 제한능력자였음 (declarantHadLimitedCapacity · 증명도 highProbability · 부담 counterparty · 역할 constitutive) 그리고 (해당 행위로 표의자가 상대방으로부터 이익을 받음 (declarantReceivedBenefit · 증명도 highProbability · 부담 counterparty · 역할 constitutive) 그리고 미결 판단 해당 법률행위로 받은 이익의 전부 또는 일부가 현존함 (CIVIL-SLOT-RETAINED-BENEFIT · highProbability · 부담 counterparty))))
- 예외 없음
- 도출 지위 의무 · declarant → counterparty · 작위 restore_only_retained_benefit
- 공통 원문 사유 같은 조문에서 소급무효와 제한능력자의 조건부 상환책임을 각각 심사
- 해석 선택 [modelingAssumption] 이익이 현존하는 한도 → 상환을 구하는 상대방이 요건을 증명하면 현존이익 한도 내의 상환의무만 도출 (제한능력자인 원행위자와 취소권 행사자를 구별하고 현존이익의 가액은 산정하지 않음)
- 대조 항목 ‘제한능력자’ → `/pre/args/1/args/0/args/0` = `declarantHadLimitedCapacity` · 검토 대기
- 대조 항목 ‘이익이 현존하는 한도’ → `/pre/args/1/args/1/args/1/args/0` = `CIVIL-SLOT-RETAINED-BENEFIT` · 검토 대기
- 대조 항목 ‘상환(償還)할 책임’ → `/effect/action` = `restore_only_retained_benefit` · 검토 대기

## RULE-CIVIL-142 · 제1편 제5장 제4절 제142조 (취소의 상대방) — 확정된 상대방에 대한 취소권 행사

> 취소할 수 있는 법률행위의 상대방이 확정한 경우에는 그 취소는 그 상대방에 대한 의사표시로 하여야 한다.

원문 CIVIL-ART-142 · SHA-256 1e9262a1a576f0a7d33ae88c0e28a276649bcd70e8fc6ef023f1e9debd56249c

- 적용 기준 cancellationReceiptDate · 2026-03-17부터 미정까지(종료일 제외)
- 요건 (RULE-CIVIL-140의 지지 경로로 성립한 판단 (지위 권능 · canceller → counterparty · 작위 cancel_civil_act) 그리고 (법률행위의 상대방이 확정됨 (civilCounterpartyDetermined · 증명도 highProbability · 부담 canceller · 역할 constitutive) 그리고 ((((해당 표의자 본인 (cancellerIsDeclarant · 증명도 highProbability · 부담 canceller · 역할 constitutive) 또는 해당 표의자의 승계인 (cancellerIsSuccessor · 증명도 highProbability · 부담 canceller · 역할 constitutive)) 그리고 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct)) 또는 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct)) 그리고 civilActDate이(가) cancellationReceiptDate 당일 또는 그 이전)))
- 예외 없음
- 시간 효과 civilActDate이(가) cancellationReceiptDate 당일 또는 그 이전
- 도출 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct)
- 해석 선택 [modelingAssumption] 상대방이 확정한 경우 → 확정된 상대방에게 원행위일 이후 도달한 포괄적 취소만 심사 (같은 날의 선후는 일 단위에서 구별하지 않으며 상대방 미확정 경로는 범위 밖)
- 대조 항목 ‘취소할 수 있는’ → `/pre/args/0/args/0` = `RULE-CIVIL-140` · 검토 대기
- 대조 항목 ‘상대방이 확정한’ → `/pre/args/1/args/0/args/0` = `civilCounterpartyDetermined` · 검토 대기
- 대조 항목 ‘상대방에 대한 의사표시’ → `/pre/args/1/args/1/args/0/args/0/args/1/args/0/args/0` = `cancellation_notice_received` · 검토 대기

## RULE-CIVIL-618 · 제3편 제2장 제7절 제618조 (임대차의 의의) — 민법 일반 임대차의 의의 및 성립 효력

> 임대차는 당사자 일방이 상대방에게 목적물을 사용, 수익하게 할 것을 약정하고 상대방이 이에 대하여 차임을 지급할 것을 약정함으로써 그 효력이 생긴다.

원문 CIVIL-ART-618 · SHA-256 d36c1904fe6683d2a9ce487617cb64da31c674b9a1c4f64c8244d036b38604f8

- 적용 기준 asOf · 1960-01-01부터 미정까지(종료일 제외)
- 요건 (목적물 사용·수익 약정 (agreedUseAndProfit · 부담 tenant · 역할 constitutive) 그리고 차임 지급 약정 (agreedRentPayment · 부담 tenant · 역할 constitutive))
- 예외 없음
- 도출 지위 청구권 · tenant → landlord · 작위 use_and_profit_leased_property
- 도출 제도적 사실 lease_formed(tenant, landlord)
- 해석 선택 [modelingAssumption] 약정 → 성립을 주장하는 임차인을 두 약정의 증명책임자로 둠 (임차인 청구 모형에서 요건별 증명책임을 고정)
- 대조 항목 ‘사용, 수익’ → `/effect/action` = `use_and_profit_leased_property` · 검토 대기
