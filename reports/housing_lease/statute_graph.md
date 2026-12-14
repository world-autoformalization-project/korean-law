# 규범 관계

| 규칙 | 근거 | 효과 |
|---|---|---|
| RULE-HL-2 | 제2조 | 제도적 사실 housing_lease_act_applies(tenant, landlord, house) |
| RULE-HL-11 | 제11조 | 제도적 사실 housing_lease_temporary_exclusion(tenant, landlord, house) |
| RULE-HL-3-1 | 제3조 제1항 | 지위 면책 · tenant → thirdParty · 작위 opposing_power_against_third_party<br>제도적 사실 opposing_power(tenant, house) |
| RULE-HL-3-4 | 제3조 제4항 | 지위 의무 · transferee → tenant · 작위 assume_landlord_position_and_return_deposit |
| RULE-HL-3_2-2 | 제3조의2 제2항 | 지위 청구권 · tenant → auctionCourt · 작위 priority_deposit_repayment_over_junior_creditors |
| RULE-HL-3_3-1-APPLY | 제3조의3 제1항·제2항 | 지위 권능 · tenant → court · 작위 initiate_leasehold_registration_proceeding |
| RULE-HL-3_3-1-ORDER | 제3조의3 제1항·제2항 | 지위 권능 · court → landlord · 작위 issue_leasehold_registration_order |
| RULE-HL-3_3-5-ACQUIRE | 제3조의3 제5항 | 지위 면책 · tenant → thirdParty · 작위 acquire_opposing_and_priority_via_registration<br>제도적 사실 opposing_power(tenant, house)<br>제도적 사실 priority_repayment_qualification(tenant, house) |
| RULE-HL-3_3-5-PRESERVE | 제3조의3 제5항 | 지위 면책 · tenant → thirdParty · 작위 preserve_opposing_and_priority_after_move_out<br>제도적 사실 opposing_power(tenant, house)<br>제도적 사실 priority_repayment_qualification(tenant, house) |
| RULE-HL-3_3-6 | 제3조의3 제6항 | 지위 무권리 · tenant → auctionCourt · 작위 super_priority_deposit_repayment |
| RULE-HL-4-1 | 제4조 제1항 | 지위 면책 · tenant → landlord · 작위 minimum_two_year_lease_term |
| RULE-HL-4-2 | 제4조 제2항 | 지위 면책 · tenant → landlord · 작위 statutory_lease_continuation_until_deposit_return |
| RULE-HL-ADD-17363-2 | 부칙 <법률 제17363호, 2020. 6. 9.> 제2조 (계약 갱신에 관한 적용례) | 제도적 사실 revised_lease_notice_period(tenant, landlord, house) |
| RULE-HL-ADD-17470-2-1 | 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제1항 | 제도적 사실 prior_lease_covered_by_17470(tenant, landlord, house) |
| RULE-HL-ADD-17470-2-2 | 부칙 <법률 제17470호, 2020. 7. 31.> 제2조 제2항 | 제도적 사실 prior_lease_excluded_by_17470(tenant, landlord, house) |
| RULE-HL-6-1-PRIOR | 제6조 제1항·제3항 (종전 규정) | 제도적 사실 implied_lease_renewal(tenant, landlord, house) |
| RULE-HL-6-1-PRIOR-EXPIRY | 제6조 제1항·제3항 (종전 규정) | 제도적 사실 implied_lease_renewal(tenant, landlord, house) |
| RULE-HL-6-1 | 제6조 제1항·제3항 | 제도적 사실 implied_lease_renewal(tenant, landlord, house) |
| RULE-HL-6-2 | 제6조 제2항 | 지위 면책 · tenant → landlord · 작위 implied_renewal_two_year_term |
| RULE-HL-6_2-1 | 제6조의2 제1항·제2항 | 제도적 사실 renewed_lease_terminated(tenant, landlord, house) |
| RULE-HL-6_2-NOTICE | 제6조의2 제1항·제2항 | 지위 권능 · tenant → landlord · 작위 notify_lease_termination |
| RULE-HL-6_3-1-POWER | 제6조의3 제1항·제2항 | 지위 권능 · tenant → landlord · 작위 demand_lease_renewal (maxUses=1) |
| RULE-HL-6_3-1 | 제6조의3 제1항·제2항 | 지위 의무 · landlord → tenant · 부작위 refuse_lease_renewal<br>제도적 사실 lease_renewal_demand_exercised(tenant, landlord, house) |
| RULE-HL-6_3-2 | 제6조의3 제1항·제2항 | 지위 면책 · tenant → landlord · 작위 demand_renewal_two_year_term |
| RULE-HL-6_3-4 | 제6조의3 제4항 | 지위 권능 · tenant → landlord · 작위 notify_lease_termination |
| RULE-HL-6_3-5 | 제6조의3 제5항·제6항 | 지위 의무 · landlord → tenant · 작위 pay_renewal_refusal_damages<br>제도적 사실 damages_liability(tenant, landlord) |
| RULE-HL-6_3-6 | 제6조의3 제5항·제6항 | 지위 청구권 · tenant → landlord · 작위 pay_statutory_max_three_formula_damages |
| RULE-HL-7-1 | 제7조 제1항·제2항 | 지위 권능 · landlord → tenant · 작위 increase_rent_within_5_percent_cap (maxFractionDenominator=20, waitYears=1) |
| RULE-HL-7-1-REDUCE | 제7조 제1항·제2항 | 지위 권능 · tenant → landlord · 작위 reduce_rent_or_deposit |
| RULE-HL-8-1 | 제8조 제1항·제3항 | 지위 청구권 · tenant → auctionCourt · 작위 super_priority_deposit_repayment<br>제도적 사실 super_priority_eligible(tenant, house) |
| RULE-HL-10 | 제10조 | 지위 무권능 · landlord → tenant · 작위 enforce_tenant_unfavorable_waiver<br>법률행위 효력 tenant_unfavorable_waiver · void |
| RULE-HL-6_3-4-DERIVED | 제6조의3 제4항 | 제도적 사실 renewed_lease_terminated(tenant, landlord, house) |

문헌 참조(references)와 판단의 생산 후보(readsJudgment), 특정 경로(supportedBy), 반박 대상(rebuts), 외부 전제(externalPremise)를 구별합니다. 판본과 분기는 사건별로 선택됩니다.

- "RULE-HL-2" → "RULE-CIVIL-618" ("references")
- "RULE-HL-2" → "RULE-HL-11" ("references")
- "RULE-HL-2" → "RULE-CIVIL-618" ("readsJudgment")
- "RULE-HL-2" → "RULE-HL-11" ("readsJudgment")
- "RULE-HL-3-1" → "RULE-CIVIL-618" ("references")
- "RULE-HL-3-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3-4" → "RULE-HL-3-1" ("references")
- "RULE-HL-3-4" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3-4" → "RULE-HL-3-1" ("readsJudgment")
- "RULE-HL-3-4" → "RULE-HL-3_3-5-ACQUIRE" ("readsJudgment")
- "RULE-HL-3-4" → "RULE-HL-3_3-5-PRESERVE" ("readsJudgment")
- "RULE-HL-3_2-2" → "RULE-HL-3-1" ("references")
- "RULE-HL-3_2-2" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_2-2" → "RULE-HL-3-1" ("readsJudgment")
- "RULE-HL-3_2-2" → "RULE-HL-3_3-5-ACQUIRE" ("readsJudgment")
- "RULE-HL-3_2-2" → "RULE-HL-3_3-5-PRESERVE" ("readsJudgment")
- "RULE-HL-3_3-1-APPLY" → "RULE-HL-3-1" ("references")
- "RULE-HL-3_3-1-APPLY" → "RULE-HL-3_2-2" ("references")
- "RULE-HL-3_3-1-APPLY" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_3-1-APPLY" → "RULE-HL-6_2-1" ("readsJudgment")
- "RULE-HL-3_3-1-APPLY" → "RULE-HL-6_3-4-DERIVED" ("readsJudgment")
- "RULE-HL-3_3-1-ORDER" → "RULE-HL-3_3-1-APPLY" ("references")
- "RULE-HL-3_3-1-ORDER" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_3-1-ORDER" → "RULE-HL-6_2-1" ("readsJudgment")
- "RULE-HL-3_3-1-ORDER" → "RULE-HL-6_3-4-DERIVED" ("readsJudgment")
- "RULE-HL-3_3-5-ACQUIRE" → "RULE-HL-3_3-1-ORDER" ("references")
- "RULE-HL-3_3-5-ACQUIRE" → "RULE-HL-3-1" ("references")
- "RULE-HL-3_3-5-ACQUIRE" → "RULE-HL-3_2-2" ("references")
- "RULE-HL-3_3-5-ACQUIRE" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_3-5-PRESERVE" → "RULE-HL-3_3-1-ORDER" ("references")
- "RULE-HL-3_3-5-PRESERVE" → "RULE-HL-3-1" ("references")
- "RULE-HL-3_3-5-PRESERVE" → "RULE-HL-3_2-2" ("references")
- "RULE-HL-3_3-5-PRESERVE" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_3-6" → "RULE-HL-3_3-5-ACQUIRE" ("references")
- "RULE-HL-3_3-6" → "RULE-HL-3_3-5-PRESERVE" ("references")
- "RULE-HL-3_3-6" → "RULE-HL-8-1" ("references")
- "RULE-HL-3_3-6" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-3_3-6" → "RULE-HL-8-1" ("rebuts")
- "RULE-HL-3_3-6" → "RULE-HL-DEC-10-11-2023" ("rebuts")
- "RULE-HL-3_3-6" → "RULE-HL-DEC-10-11-2021" ("rebuts")
- "RULE-HL-3_3-6" → "RULE-HL-8-1" ("exclude")
- "RULE-HL-4-1" → "RULE-CIVIL-618" ("references")
- "RULE-HL-4-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-4-2" → "RULE-HL-4-1" ("references")
- "RULE-HL-4-2" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-4-2" → "RULE-HL-6_2-1" ("readsJudgment")
- "RULE-HL-4-2" → "RULE-HL-6_3-4-DERIVED" ("readsJudgment")
- "RULE-HL-ADD-17470-2-1" → "RULE-HL-ADD-17470-2-2" ("references")
- "RULE-HL-ADD-17470-2-1" → "RULE-HL-ADD-17470-2-2" ("readsJudgment")
- "RULE-HL-6-1-PRIOR" → "RULE-HL-4-1" ("references")
- "RULE-HL-6-1-PRIOR" → "RULE-HL-ADD-17363-2" ("references")
- "RULE-HL-6-1-PRIOR" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6-1-PRIOR-EXPIRY" → "RULE-HL-4-1" ("references")
- "RULE-HL-6-1-PRIOR-EXPIRY" → "RULE-HL-ADD-17363-2" ("references")
- "RULE-HL-6-1-PRIOR-EXPIRY" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6-1" → "RULE-HL-4-1" ("references")
- "RULE-HL-6-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6-2" → "RULE-HL-6-1" ("references")
- "RULE-HL-6-2" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6-2" → "RULE-HL-6-1-PRIOR" ("readsJudgment")
- "RULE-HL-6-2" → "RULE-HL-6-1-PRIOR-EXPIRY" ("readsJudgment")
- "RULE-HL-6-2" → "RULE-HL-6-1" ("readsJudgment")
- "RULE-HL-6_2-1" → "RULE-HL-6-1" ("references")
- "RULE-HL-6_2-1" → "RULE-HL-6-2" ("references")
- "RULE-HL-6_2-1" → "RULE-HL-6_2-NOTICE" ("references")
- "RULE-HL-6_2-1" → "RULE-HL-6_2-NOTICE" ("supportedBy")
- "RULE-HL-6_2-1" → "RULE-HL-6-2" ("exclude")
- "RULE-HL-6_2-NOTICE" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_2-NOTICE" → "RULE-HL-6-1-PRIOR" ("readsJudgment")
- "RULE-HL-6_2-NOTICE" → "RULE-HL-6-1-PRIOR-EXPIRY" ("readsJudgment")
- "RULE-HL-6_2-NOTICE" → "RULE-HL-6-1" ("readsJudgment")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-6-1" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-6-1-PRIOR" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-6-1-PRIOR-EXPIRY" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-7-1" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-ADD-17470-2-1" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-ADD-17363-2" ("references")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-6_3-1-POWER" → "RULE-HL-ADD-17363-2" ("readsJudgment")
- "RULE-HL-6_3-1" → "RULE-HL-6-1" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-6-1-PRIOR" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-6-1-PRIOR-EXPIRY" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-7-1" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-ADD-17470-2-1" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-ADD-17363-2" ("references")
- "RULE-HL-6_3-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-1" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-6_3-1" → "RULE-HL-ADD-17363-2" ("readsJudgment")
- "RULE-HL-6_3-1" → "RULE-HL-6-1" ("exclude")
- "RULE-HL-6_3-1" → "RULE-HL-6-1-PRIOR" ("exclude")
- "RULE-HL-6_3-1" → "RULE-HL-6-1-PRIOR-EXPIRY" ("exclude")
- "RULE-HL-6_3-2" → "RULE-HL-6_3-1" ("references")
- "RULE-HL-6_3-2" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-2" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-6_3-2" → "RULE-HL-ADD-17363-2" ("readsJudgment")
- "RULE-HL-6_3-2" → "RULE-HL-6_3-1" ("readsJudgment")
- "RULE-HL-6_3-4" → "RULE-HL-6_3-1" ("references")
- "RULE-HL-6_3-4" → "RULE-HL-6_2-1" ("references")
- "RULE-HL-6_3-4" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-4" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-6_3-4" → "RULE-HL-ADD-17363-2" ("readsJudgment")
- "RULE-HL-6_3-4" → "RULE-HL-6_3-1" ("readsJudgment")
- "RULE-HL-6_3-5" → "RULE-HL-6_3-1" ("references")
- "RULE-HL-6_3-5" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-5" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-6_3-5" → "RULE-HL-ADD-17363-2" ("readsJudgment")
- "RULE-HL-6_3-6" → "RULE-HL-6_3-5" ("references")
- "RULE-HL-6_3-6" → "RULE-HL-6_3-5" ("readsJudgment")
- "RULE-HL-7-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-7-1" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-7-1-REDUCE" → "RULE-HL-7-1" ("references")
- "RULE-HL-7-1-REDUCE" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-7-1-REDUCE" → "RULE-HL-ADD-17470-2-1" ("readsJudgment")
- "RULE-HL-8-1" → "RULE-HL-3-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2023" ("readsJudgment")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2021" ("readsJudgment")
- "RULE-HL-10" → "RULE-CIVIL-618" ("references")
- "RULE-HL-10" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-6_3-4-DERIVED" → "RULE-HL-6_2-1" ("references")
- "RULE-HL-6_3-4-DERIVED" → "RULE-HL-6_3-4" ("references")
- "RULE-HL-6_3-4-DERIVED" → "RULE-HL-6_3-4" ("supportedBy")
- "RULE-HL-6_3-4-DERIVED" → "RULE-HL-6_3-2" ("exclude")
