# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CIVIL-109-1 | 제1편 제5장 제2절 제109조 제1항 (착오로 인한 의사표시) | 제도적 사실 voidable_for_mistake(civilAct)<br>제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1) |
| RULE-CIVIL-109-2 | 제1편 제5장 제2절 제109조 제2항 (착오로 인한 의사표시) | 지위 면책 · thirdParty → canceller · 작위 assert_mistake_cancellation |
| RULE-CIVIL-110-1 | 제1편 제5장 제2절 제110조 제1항 (사기, 강박에 의한 의사표시) | 제도적 사실 voidable_for_fraud_or_duress(civilAct)<br>제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1) |
| RULE-CIVIL-110-2 | 제1편 제5장 제2절 제110조 제2항 (사기, 강박에 의한 의사표시) | 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct) |
| RULE-CIVIL-110-3 | 제1편 제5장 제2절 제110조 제3항 (사기, 강박에 의한 의사표시) | 지위 면책 · thirdParty → canceller · 작위 assert_inducement_cancellation |
| RULE-CIVIL-111-1 | 제1편 제5장 제2절 제111조 제1항 (의사표시의 효력발생시기) | 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) |
| RULE-CIVIL-114-1 | 제1편 제5장 제3절 제114조 제1항 (대리행위의 효력) | 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct) |
| RULE-CIVIL-140 | 제1편 제5장 제4절 제140조 (법률행위의 취소권자) | 지위 권능 · canceller → counterparty · 작위 cancel_civil_act |
| RULE-CIVIL-141 | 제1편 제5장 제4절 제141조 (취소의 효과) | 법률행위 효력 civil_act_between_parties · void<br>제도적 사실 civil_act_void_from_inception(declarant, counterparty, civilAct) |
| RULE-CIVIL-141-RESTITUTION | 제1편 제5장 제4절 제141조 (취소의 효과) | 지위 의무 · declarant → counterparty · 작위 restore_only_retained_benefit |
| RULE-CIVIL-142 | 제1편 제5장 제4절 제142조 (취소의 상대방) | 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) |
| RULE-CIVIL-142-MINOR | 제1편 제5장 제4절 제142조 (취소의 상대방) | 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) |
| RULE-CIVIL-142-MISTAKE | 제1편 제5장 제4절 제142조 (취소의 상대방) | 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, MISTAKE, source, scope, CIVIL-ART-109-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) |
| RULE-CIVIL-142-INDUCEMENT | 제1편 제5장 제4절 제142조 (취소의 상대방) | 제도적 사실 typed/v1(civil_act_cancelled_by_ground, civilAct, action, civilAct, cause, scope, INDUCEMENT, source, scope, CIVIL-ART-110-1, canceller, party, canceller, counterparty, party, counterparty, receipt, time, cancellationReceiptDate) |
| RULE-CIVIL-618 | 제3편 제2장 제7절 제618조 (임대차의 의의) | 지위 청구권 · tenant → landlord · 작위 enable_tenant_use_and_profit_from_leased_property<br>제도적 사실 lease_formed(tenant, landlord) |
| RULE-CIVIL-1001 | 제5편 제1장 제1001조 (대습상속) | 제도적 사실 descendants_take_predecessor_rank(civilSubstitutes, predecessor) |
| RULE-CIVIL-1003-2 | 제5편 제1장 제1003조 제2항 (배우자의 상속순위) | 제도적 사실 predeceased_spouse_substitutes(civilSubstitutes, predecessor) |
| RULE-CIVIL-1009-1 | 제5편 제1장 제1009조 제1항 (법정상속분) | 제도적 사실 equal_statutory_shares(estate) |
| RULE-CIVIL-1009-2 | 제5편 제1장 제1009조 제2항 (법정상속분) | 제도적 사실 statutory_shares_with_spouse(estate) |
| RULE-CIVIL-1010-1 | 제5편 제1장 제1010조 제1항 (대습상속분) | 제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-1-SOLE | 제5편 제1장 제1010조 제1항 (대습상속분) | 제도적 사실 sole_descendant_takes_predecessor_share(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-2 | 제5편 제1장 제1010조 제2항 (대습상속분) | 제도적 사실 relative_shares_within_predecessor_share(civilSubstitutes, predecessor) |
| RULE-CIVIL-ADD-21454-2 | 부칙 <법률 제21454호, 2026. 3. 17.> 제2조 (상속권 상실 선고 등에 관한 적용례) | 제도적 사실 earlier_succession_loss_provisions_apply(estate, predecessor, lossConduct) |
| RULE-CIVIL-1001-LOSS-PRIOR | 제5편 제1장 제1001조 (대습상속) | 제도적 사실 earlier_loss_substitution(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-1-LOSS-PRIOR | 제5편 제1장 제1010조 제1항 (대습상속분) | 제도적 사실 earlier_loss_predecessor_limit(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR | 제5편 제1장 제1010조 제1항 (대습상속분) | 제도적 사실 earlier_loss_sole_share(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-2-LOSS-PRIOR | 제5편 제1장 제1010조 제2항 (대습상속분) | 제도적 사실 earlier_loss_descendant_shares(civilSubstitutes, predecessor) |
| RULE-CIVIL-4-1960 | 제1편 제2장 제1절 제4조(성년기) | 제도적 사실 civil_age_majority(declarant, civilAct) |
| RULE-CIVIL-4-2013 | 제1편 제2장 제1절 제4조(성년) | 제도적 사실 civil_age_majority(declarant, civilAct) |
| RULE-CIVIL-826_2 | 제4편 제3장 제4절 제1관 제826조의2(성년의제) | 제도적 사실 civil_deemed_majority(declarant, civilAct) |
| RULE-CIVIL-6 | 제1편 제2장 제1절 제6조(처분을 허락한 재산) | 제도적 사실 independent_disposition(declarant, civilAct) |
| RULE-CIVIL-5-1 | 제1편 제2장 제1절 제5조 제1항 (미성년자의 능력) | 제도적 사실 representative_consent_required(declarant, civilAct) |
| RULE-CIVIL-5-2 | 제1편 제2장 제1절 제5조 제2항 (미성년자의 능력) | 제도적 사실 voidable_for_minor_consent(civilAct)<br>제도적 사실 typed/v1(rescission_ground, civilAct, action, civilAct, cause, scope, MINOR, source, scope, CIVIL-ART-5-2) |
| RULE-CIVIL-17-1 | 제1편 제2장 제1절 제17조 제1항 (제한능력자의 속임수) | 제도적 사실 capacity_trick_precludes_rescission(declarant, civilAct) |
| RULE-CIVIL-17-2 | 제1편 제2장 제1절 제17조 제2항 (제한능력자의 속임수) | 제도적 사실 consent_trick_precludes_rescission(declarant, civilAct) |
| RULE-CIVIL-ADD-10429-1 | 부칙 <법률 제10429호, 2011. 3. 7.> 제1조 (시행일) | 제도적 사실 civil_10429_commenced() |
| RULE-CIVIL-ADD-10429-2-1 | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제1항 (금치산자 등에 관한 경과조치) | 제도적 사실 civil_10429_former_rules_apply(person) |
| RULE-CIVIL-ADD-10429-2-2-EVENT | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) | 제도적 사실 civil_10429_guardianship_event(person) |
| RULE-CIVIL-ADD-10429-2-2-5Y | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치, 5년 경과 시점) | 제도적 사실 civil_10429_five_years_elapsed() |
| RULE-CIVIL-ADD-10429-2-2 | 부칙 <법률 제10429호, 2011. 3. 7.> 제2조 제2항 (금치산자 등에 관한 경과조치) | 제도적 사실 civil_10429_declaration_lapsed(person) |
| RULE-CIVIL-768 | 제4편 제1장 제768조 (혈족의 정의) | 제도적 사실 blood_relative(self, relative) |
| RULE-CIVIL-770-1 | 제4편 제1장 제770조 제1항 (혈족의 촌수의 계산) | 제도적 사실 lineal_degree_matches(self, relative, bloodDegree) |
| RULE-CIVIL-770-2 | 제4편 제1장 제770조 제2항 (혈족의 촌수의 계산) | 제도적 사실 collateral_degree_matches(self, relative, bloodDegree) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-CIVIL-109-2" → "RULE-CIVIL-142" ("references")
- "RULE-CIVIL-109-2" → "RULE-CIVIL-142-MISTAKE" ("references")
- "RULE-CIVIL-109-2" → "RULE-CIVIL-142" ("supportedBy")
- "RULE-CIVIL-109-2" → "RULE-CIVIL-142-MISTAKE" ("supportedBy")
- "RULE-CIVIL-110-1" → "RULE-CIVIL-110-2" ("references")
- "RULE-CIVIL-110-1" → "RULE-CIVIL-110-2" ("supportedBy")
- "RULE-CIVIL-110-3" → "RULE-CIVIL-142" ("references")
- "RULE-CIVIL-110-3" → "RULE-CIVIL-142-INDUCEMENT" ("references")
- "RULE-CIVIL-110-3" → "RULE-CIVIL-142" ("supportedBy")
- "RULE-CIVIL-110-3" → "RULE-CIVIL-142-INDUCEMENT" ("supportedBy")
- "RULE-CIVIL-114-1" → "RULE-CIVIL-111-1" ("references")
- "RULE-CIVIL-114-1" → "RULE-CIVIL-111-1" ("supportedBy")
- "RULE-CIVIL-140" → "RULE-CIVIL-5-2" ("references")
- "RULE-CIVIL-140" → "RULE-CIVIL-109-1" ("references")
- "RULE-CIVIL-140" → "RULE-CIVIL-110-1" ("references")
- "RULE-CIVIL-140" → "RULE-CIVIL-109-1" ("supportedBy")
- "RULE-CIVIL-140" → "RULE-CIVIL-110-1" ("supportedBy")
- "RULE-CIVIL-140" → "RULE-CIVIL-5-2" ("supportedBy")
- "RULE-CIVIL-141" → "RULE-CIVIL-142" ("references")
- "RULE-CIVIL-141" → "RULE-CIVIL-142" ("supportedBy")
- "RULE-CIVIL-141-RESTITUTION" → "RULE-CIVIL-142" ("references")
- "RULE-CIVIL-141-RESTITUTION" → "RULE-CIVIL-142-MINOR" ("references")
- "RULE-CIVIL-141-RESTITUTION" → "RULE-CIVIL-142" ("supportedBy")
- "RULE-CIVIL-141-RESTITUTION" → "RULE-CIVIL-142-MINOR" ("supportedBy")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-MINOR" ("references")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-MISTAKE" ("references")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-INDUCEMENT" ("references")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-INDUCEMENT" ("supportedBy")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-MINOR" ("supportedBy")
- "RULE-CIVIL-142" → "RULE-CIVIL-142-MISTAKE" ("supportedBy")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-140" ("references")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-5-2" ("references")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-111-1" ("references")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-114-1" ("references")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-111-1" ("supportedBy")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-114-1" ("supportedBy")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-140" ("supportedBy")
- "RULE-CIVIL-142-MINOR" → "RULE-CIVIL-5-2" ("supportedBy")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-140" ("references")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-109-1" ("references")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-111-1" ("references")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-114-1" ("references")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-109-1" ("supportedBy")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-111-1" ("supportedBy")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-114-1" ("supportedBy")
- "RULE-CIVIL-142-MISTAKE" → "RULE-CIVIL-140" ("supportedBy")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-140" ("references")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-110-1" ("references")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-111-1" ("references")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-114-1" ("references")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-110-1" ("supportedBy")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-111-1" ("supportedBy")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-114-1" ("supportedBy")
- "RULE-CIVIL-142-INDUCEMENT" → "RULE-CIVIL-140" ("supportedBy")
- "RULE-CIVIL-1003-2" → "RULE-CIVIL-1001" ("references")
- "RULE-CIVIL-1009-2" → "RULE-CIVIL-1009-1" ("references")
- "RULE-CIVIL-1010-1" → "RULE-CIVIL-1001" ("references")
- "RULE-CIVIL-1010-1" → "RULE-CIVIL-1001" ("readsJudgment")
- "RULE-CIVIL-1010-1-SOLE" → "RULE-CIVIL-1010-1" ("references")
- "RULE-CIVIL-1010-1-SOLE" → "RULE-CIVIL-1010-1" ("supportedBy")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1010-1" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1003-2" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1009-1" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1009-2" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1010-1" ("readsJudgment")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1003-2" ("readsJudgment")
- "RULE-CIVIL-1001-LOSS-PRIOR" → "RULE-CIVIL-ADD-21454-2" ("references")
- "RULE-CIVIL-1001-LOSS-PRIOR" → "RULE-CIVIL-ADD-21454-2" ("supportedBy")
- "RULE-CIVIL-1010-1-LOSS-PRIOR" → "RULE-CIVIL-1001-LOSS-PRIOR" ("references")
- "RULE-CIVIL-1010-1-LOSS-PRIOR" → "RULE-CIVIL-ADD-21454-2" ("references")
- "RULE-CIVIL-1010-1-LOSS-PRIOR" → "RULE-CIVIL-1001-LOSS-PRIOR" ("supportedBy")
- "RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR" → "RULE-CIVIL-1010-1-LOSS-PRIOR" ("references")
- "RULE-CIVIL-1010-1-SOLE-LOSS-PRIOR" → "RULE-CIVIL-1010-1-LOSS-PRIOR" ("supportedBy")
- "RULE-CIVIL-1010-2-LOSS-PRIOR" → "RULE-CIVIL-1010-1-LOSS-PRIOR" ("references")
- "RULE-CIVIL-1010-2-LOSS-PRIOR" → "RULE-CIVIL-1009-1" ("references")
- "RULE-CIVIL-1010-2-LOSS-PRIOR" → "RULE-CIVIL-1010-1-LOSS-PRIOR" ("supportedBy")
- "RULE-CIVIL-6" → "RULE-CIVIL-4-1960" ("readsJudgment")
- "RULE-CIVIL-6" → "RULE-CIVIL-4-2013" ("readsJudgment")
- "RULE-CIVIL-6" → "RULE-CIVIL-826_2" ("readsJudgment")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-6" ("references")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-826_2" ("references")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-4-1960" ("readsJudgment")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-4-2013" ("readsJudgment")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-826_2" ("readsJudgment")
- "RULE-CIVIL-5-1" → "RULE-CIVIL-6" ("readsJudgment")
- "RULE-CIVIL-5-2" → "RULE-CIVIL-5-1" ("references")
- "RULE-CIVIL-5-2" → "RULE-CIVIL-5-1" ("readsJudgment")
- "RULE-CIVIL-17-1" → "RULE-CIVIL-4-1960" ("readsJudgment")
- "RULE-CIVIL-17-1" → "RULE-CIVIL-4-2013" ("readsJudgment")
- "RULE-CIVIL-17-1" → "RULE-CIVIL-826_2" ("readsJudgment")
- "RULE-CIVIL-17-1" → "RULE-CIVIL-5-2" ("exclude")
- "RULE-CIVIL-17-2" → "RULE-CIVIL-4-1960" ("readsJudgment")
- "RULE-CIVIL-17-2" → "RULE-CIVIL-4-2013" ("readsJudgment")
- "RULE-CIVIL-17-2" → "RULE-CIVIL-826_2" ("readsJudgment")
- "RULE-CIVIL-17-2" → "RULE-CIVIL-5-2" ("exclude")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-1" ("references")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-2-2-EVENT" ("references")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-2-2-5Y" ("references")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-1" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-2-2-EVENT" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-1" → "RULE-CIVIL-ADD-10429-2-2-5Y" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-2-EVENT" → "RULE-CIVIL-ADD-10429-1" ("references")
- "RULE-CIVIL-ADD-10429-2-2-EVENT" → "RULE-CIVIL-ADD-10429-1" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-2-5Y" → "RULE-CIVIL-ADD-10429-1" ("references")
- "RULE-CIVIL-ADD-10429-2-2-5Y" → "RULE-CIVIL-ADD-10429-1" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-2-1" ("references")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-1" ("references")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-2-2-EVENT" ("references")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-2-2-5Y" ("references")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-1" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-2-2-EVENT" ("readsJudgment")
- "RULE-CIVIL-ADD-10429-2-2" → "RULE-CIVIL-ADD-10429-2-2-5Y" ("readsJudgment")
- "RULE-CIVIL-770-1" → "RULE-CIVIL-768" ("references")
- "RULE-CIVIL-770-1" → "RULE-CIVIL-768" ("readsJudgment")
- "RULE-CIVIL-770-2" → "RULE-CIVIL-768" ("references")
- "RULE-CIVIL-770-2" → "RULE-CIVIL-768" ("readsJudgment")
