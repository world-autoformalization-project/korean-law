# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-CIVIL-109-1 | 제1편 제5장 제2절 제109조 제1항 (착오로 인한 의사표시) | 제도적 사실 voidable_for_mistake(civilAct) |
| RULE-CIVIL-109-2 | 제1편 제5장 제2절 제109조 제2항 (착오로 인한 의사표시) | 지위 면책 · thirdParty → canceller · 작위 assert_mistake_cancellation |
| RULE-CIVIL-110-1 | 제1편 제5장 제2절 제110조 제1항 (사기, 강박에 의한 의사표시) | 제도적 사실 voidable_for_fraud_or_duress(civilAct) |
| RULE-CIVIL-110-2 | 제1편 제5장 제2절 제110조 제2항 (사기, 강박에 의한 의사표시) | 제도적 사실 third_party_inducement_restriction_cleared(counterparty, civilAct) |
| RULE-CIVIL-110-3 | 제1편 제5장 제2절 제110조 제3항 (사기, 강박에 의한 의사표시) | 지위 면책 · thirdParty → canceller · 작위 assert_inducement_cancellation |
| RULE-CIVIL-111-1 | 제1편 제5장 제2절 제111조 제1항 (의사표시의 효력발생시기) | 제도적 사실 cancellation_notice_received(canceller, counterparty, civilAct) |
| RULE-CIVIL-114-1 | 제1편 제5장 제3절 제114조 제1항 (대리행위의 효력) | 제도적 사실 cancellation_notice_attributed_to_principal(declarant, counterparty, civilAct) |
| RULE-CIVIL-140 | 제1편 제5장 제4절 제140조 (법률행위의 취소권자) | 지위 권능 · canceller → counterparty · 작위 cancel_civil_act |
| RULE-CIVIL-141 | 제1편 제5장 제4절 제141조 (취소의 효과) | 법률행위 효력 civil_act_between_parties · void<br>제도적 사실 civil_act_void_from_inception(declarant, counterparty, civilAct) |
| RULE-CIVIL-141-RESTITUTION | 제1편 제5장 제4절 제141조 (취소의 효과) | 지위 의무 · declarant → counterparty · 작위 restore_only_retained_benefit |
| RULE-CIVIL-142 | 제1편 제5장 제4절 제142조 (취소의 상대방) | 제도적 사실 civil_act_cancelled(declarant, counterparty, civilAct) |
| RULE-CIVIL-618 | 제3편 제2장 제7절 제618조 (임대차의 의의) | 지위 청구권 · tenant → landlord · 작위 use_and_profit_leased_property<br>제도적 사실 lease_formed(tenant, landlord) |
| RULE-CIVIL-1001 | 제5편 제1장 제1001조 (대습상속) | 제도적 사실 descendants_take_predecessor_rank(civilSubstitutes, predecessor) |
| RULE-CIVIL-1003-2 | 제5편 제1장 제1003조 제2항 (배우자의 상속순위) | 제도적 사실 predeceased_spouse_substitutes(civilSubstitutes, predecessor) |
| RULE-CIVIL-1009-1 | 제5편 제1장 제1009조 제1항 (법정상속분) | 제도적 사실 equal_statutory_shares(estate) |
| RULE-CIVIL-1009-2 | 제5편 제1장 제1009조 제2항 (법정상속분) | 제도적 사실 statutory_shares_with_spouse(estate) |
| RULE-CIVIL-1010-1 | 제5편 제1장 제1010조 제1항 (대습상속분) | 제도적 사실 limited_to_predecessor_share(civilSubstitutes, predecessor) |
| RULE-CIVIL-1010-2 | 제5편 제1장 제1010조 제2항 (대습상속분) | 제도적 사실 relative_shares_within_predecessor_share(civilSubstitutes, predecessor) |

- "RULE-CIVIL-142" → "RULE-CIVIL-140" ("supportedBy")
- "RULE-CIVIL-1003-2" → "RULE-CIVIL-1001" ("references")
- "RULE-CIVIL-1009-2" → "RULE-CIVIL-1009-1" ("references")
- "RULE-CIVIL-1010-1" → "RULE-CIVIL-1001" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1010-1" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1003-2" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1009-1" ("references")
- "RULE-CIVIL-1010-2" → "RULE-CIVIL-1009-2" ("references")
