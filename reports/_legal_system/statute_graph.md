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
| RULE-HL-DEC-11-2023 | 제10조·제11조 (2023.2.21. 시행) | 제도적 사실 decree_threshold_met(tenant, house) |
| RULE-HL-DEC-11-2021 | 제10조·제11조 (2021.5.11. 시행) | 제도적 사실 decree_threshold_met(tenant, house) |
| RULE-HL-DEC-10-11-2023 | 제10조·제11조 (2023.2.21. 시행) | 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2023-02-21)<br>제도적 사실 super_priority_eligible(tenant, house) |
| RULE-HL-DEC-10-11-2021 | 제10조·제11조 (2021.5.11. 시행) | 지위 청구권 · tenant → auctionCourt · 작위 super_priority_decree_protected_amount (decreeVersion=2021-05-11)<br>제도적 사실 super_priority_eligible(tenant, house) |
| RULE-CA-9 | 제9조(형사미성년자) | 지위 의무 · court → defendant · 부작위 punish_charged_act<br>제도적 사실 under_criminal_age(defendant, chargedAct) |
| RULE-CA-13 | 제13조(고의) | 지위 의무 · court → defendant · 부작위 punish_charged_act |
| RULE-CA-14 | 제14조(과실) | 제도적 사실 negligence_special_basis(defendant, chargedAct) |
| RULE-CA-21-1 | 제21조 제1항 | 지위 의무 · court → defendant · 부작위 punish_charged_act<br>제도적 사실 justified_defense(defendant, chargedAct) |
| RULE-CPA-307-1 | 제307조 제1항 | 제도적 사실 evidence_basis(chargedFacts) |
| RULE-CPA-307-2 | 제307조 제2항 | 제도적 사실 charged_facts_established(defendant, chargedFacts) |
| RULE-CPA-325 | 제325조(무죄의 판결) | 지위 의무 · court → defendant · 작위 pronounce_acquittal_by_judgment |
| RULE-CPA-423 | 제423조 | 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) |
| RULE-CPA-434-1 | 제434조 제1항 | 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)<br>지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial] |
| RULE-CPA-434-2 | 제434조 제2항 | 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial) |
| RULE-CCA-47-1 | 제47조 제1항 | 제도적 사실 invalidity_binds_body(decision, reviewedNorm, body) |
| RULE-CCA-47-2 | 제47조 제2항 | 제도적 사실 invalid_from_decision(decision, reviewedNorm) |
| RULE-CCA-47-3 | 제47조 제3항 | 제도적 사실 penal_invalid_ab_initio(decision, reviewedNorm) |
| RULE-CCA-47-3-LIMIT | 제47조 제3항 | 제도적 사실 penal_invalid_after_prior_decision(decision, reviewedNorm) |
| RULE-CCA-47-4-SCOPE | 제47조 제4항 | 제도적 사실 penal_loss_overlap_possible(decision, reviewedNorm, conviction) |
| RULE-CCA-47-4 | 제47조 제4항 | 제도적 사실 statutory_retrial_available(decision, reviewedNorm, conviction) |
| RULE-CCA-47-5-REQUEST | 제47조 제5항 | 제도적 사실 constitutional_retrial_requested(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5 | 제47조 제5항 | 제도적 사실 criminal_retrial_procedure_applies(conviction, retrial) |
| RULE-CCA-47-5-DISMISS | 제47조 제5항 | 제도적 사실 constitutional_retrial_refers_dismissal(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5-REPEAT | 제47조 제5항 | 제도적 사실 constitutional_retrial_refers_repeat_bar(decision, reviewedNorm, conviction, retrial) |
| RULE-CCA-47-5-FORUM | 제47조 제5항 | 제도적 사실 retrial_original_court(conviction, originalCourt, retrial) |
| RULE-CCA-47-5-DISMISS-APPLIED | 제47조 제5항 | 제도적 사실 retrial_dismissal_for_no_reason_due(conviction, originalCourt, retrial)<br>지위 의무 · originalCourt → retrialApplicant · 작위 dismiss_groundless_retrial_by_order [직위 originalCourt · 대상 변수 retrial] |
| RULE-CCA-47-5-REPEAT-APPLIED | 제47조 제5항 | 제도적 사실 retrial_same_ground_bar(conviction, originalCourt, retrial) |
| RULE-KR-49-QUORUM | 제3장 국회 제49조 | 제도적 사실 assembly_ordinary_quorum(assembly, motion) |
| RULE-KR-49-PASS | 제3장 국회 제49조 | 제도적 사실 assembly_motion_passed(assembly, motion) |
| RULE-KR-49-TIE | 제3장 국회 제49조 | 제도적 사실 assembly_motion_rejected_on_tie(assembly, motion) |
| RULE-KR-53-1 | 제3장 국회 제53조 제1항 | 제도적 사실 passed_bill_received(bill, government)<br>지위 의무 · president → assembly · 작위 promulgate_unless_returned (withinDays=15) [직위 presidency · 대상 변수 bill]<br>지위 권능 · president → assembly · 작위 promulgate_passed_bill [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-1-PUBLISH | 제3장 국회 제53조 제1항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-2-POWER | 제3장 국회 제53조 제2항 | 지위 권능 · president → assembly · 작위 request_reconsideration_of_bill [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-2 | 제3장 국회 제53조 제2항 | 제도적 사실 reconsideration_requested(bill) |
| RULE-KR-53-3 | 제3장 국회 제53조 제3항 | 지위 무권능 · president → assembly · 작위 return_partial_or_amended_bill [직위 presidency · 대상 변수 bill]<br>제도적 사실 partial_or_amended_return(bill) |
| RULE-KR-53-4-DUTY | 제3장 국회 제53조 제4항 | 지위 의무 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill]<br>지위 권능 · assembly → president · 작위 reconsider_bill [직위 plenary · 대상 변수 bill] |
| RULE-KR-53-4-RECONSIDER | 제3장 국회 제53조 제4항 | 제도적 사실 bill_reconsidered(bill) |
| RULE-KR-53-4 | 제3장 국회 제53조 제4항 | 제도적 사실 law_confirmed_on_revote(bill) |
| RULE-KR-53-5 | 제3장 국회 제53조 제5항 | 제도적 사실 law_confirmed_by_inaction(bill)<br>제도적 사실 initial_promulgation_deadline_missed(bill) |
| RULE-KR-53-6 | 제3장 국회 제53조 제6항 | 지위 의무 · president → assembly · 작위 promulgate_without_delay [직위 presidency · 대상 변수 bill]<br>제도적 사실 confirmed_law_requires_promulgation(bill)<br>지위 권능 · president → assembly · 작위 promulgate_confirmed_law [직위 presidency · 대상 변수 bill] |
| RULE-KR-53-6-SPEAKER | 제3장 국회 제53조 제6항 | 지위 권능 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill]<br>지위 의무 · speaker → assembly · 작위 promulgate_law [직위 assemblySpeaker · 대상 변수 bill] |
| RULE-KR-53-6-PUBLISH | 제3장 국회 제53조 제6항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-6-SPEAKER-PUBLISH | 제3장 국회 제53조 제6항 | 제도적 사실 law_promulgated(bill) |
| RULE-KR-53-7 | 제3장 국회 제53조 제7항 | 제도적 사실 promulgated_law_in_force(bill) |
| RULE-KR-65-1 | 제3장 국회 제65조 제1항 | 지위 권능 · assembly → officer · 작위 vote_impeachment [직위 plenary · 대상 변수 impeachmentMotion] |
| RULE-KR-65-2 | 제3장 국회 제65조 제2항 | 제도적 사실 impeachment_resolution(assembly, officer, office, impeachmentMotion) |
| RULE-KR-65-2-EXERCISE | 제3장 국회 제65조 제2항 | 제도적 사실 impeachment_exercise_supported(assembly, officer, office, impeachmentMotion) |
| RULE-KR-65-3 | 제3장 국회 제65조 제3항 | 지위 무권능 · officer → state · 작위 exercise_official_authority [직위 office · 대상 변수 impeachmentMotion]<br>제도적 사실 official_authority_suspended(officer, office, impeachmentMotion) |
| RULE-KR-65-4 | 제3장 국회 제65조 제4항 | 제도적 사실 removed_from_office(officer, office, impeachmentMotion)<br>제도적 사실 no_civil_exemption_from_impeachment(officer, office, impeachmentMotion)<br>제도적 사실 no_criminal_exemption_from_impeachment(officer, office, impeachmentMotion) |
| RULE-KR-111-1-2 | 제6장 헌법재판소 제111조 제1항 | 지위 권능 · constitutionalCourt → officer · 작위 adjudicate_impeachment [직위 fullBench · 대상 변수 impeachmentMotion] |
| RULE-KR-111-2 | 제6장 헌법재판소 제111조 제2항 | 제도적 사실 full_constitutional_court(constitutionalCourt) |
| RULE-KR-111-4 | 제6장 헌법재판소 제111조 제4항 | 지위 권능 · president → candidate · 작위 appoint_constitutional_court_president [직위 presidency · 대상 변수 motion] |
| RULE-KR-113-1 | 제6장 헌법재판소 제113조 제1항 | 제도적 사실 impeachment_concurrence_threshold(officer, office, impeachmentMotion) |
| RULE-KR-71 | 제4장 정부 제1절 대통령 제71조 | 제도적 사실 acting_presidency_started(president, substitute, actingTerm) |
| RULE-KR-75 | 제4장 정부 제75조 | 지위 권능 · president → assembly · 작위 issue_delegated_decree [직위 presidency · 대상 변수 decree] |
| RULE-KR-111-3 | 제6장 헌법재판소 제111조 제3항 | 제도적 사실 justice_selection_supported(candidate, justiceSeat) |
| RULE-KR-111-2-APPOINT | 제6장 헌법재판소 제111조 제2항 | 지위 권능 · president → candidate · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] |
| RULE-KR-111-3-DUTY | 제6장 헌법재판소 제111조 제3항 | 지위 의무 · president → constitutionalCourt · 작위 appoint_constitutional_justice [직위 presidency · 대상 변수 justiceAppointment] |
| RULE-KR-111-2-EXERCISE | 제6장 헌법재판소 제111조 제2항 | 제도적 사실 justice_appointment_supported(candidate, justiceSeat, justiceAppointment) |
| RULE-NA-134-1 | 제11장 탄핵소추 제134조 제1항 | 지위 의무 · speaker → legislationAndJudiciaryChairAsProsecutor · 작위 serve_impeachment_resolution (document=정본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → constitutionalCourt · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → officer · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · speaker → agencyHead · 작위 serve_impeachment_resolution (document=등본, timing=withoutDelay, motion=impeachmentMotion, officer=officer, office=office) |
| RULE-NA-134-2 | 제11장 탄핵소추 제134조 제2항 | 제도적 사실 impeachment_resolution_served(officer, office, impeachmentMotion) |
| RULE-NA-134-2-PROHIBITIONS | 제11장 탄핵소추 제134조 제2항 | 지위 의무 · appointingAuthority → state · 부작위 receive_resignation (motion=impeachmentMotion, officer=officer, office=office)<br>지위 의무 · appointingAuthority → state · 부작위 dismiss_impeached_officer (motion=impeachmentMotion, officer=officer, office=office) |
| RULE-CIVPROC-173-1-START | 제173조 제1항 | 제도적 사실 procedural_cure_obstacle_ended(cureApplicant, missedAct) |
| RULE-CIVPROC-173-1 | 제173조 제1항 | 제도적 사실 procedural_cure_available(cureApplicant, missedAct) |
| RULE-CIVPROC-173-2 | 제173조 제2항 | 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct) |
| RULE-CIVPROC-498-BAR | 제498조 | 제도적 사실 civil_finality_bar(decision, claim) |
| RULE-CIVPROC-498 | 제498조 | 제도적 사실 civil_final_judgment(decision, claim) |
| RULE-CIVPROC-216-1 | 제216조 제1항 | 제도적 사실 civil_operative_scope(decision, claim) |
| RULE-CIVPROC-216-2 | 제216조 제2항 | 제도적 사실 civil_set_off_scope(decision, claim) |
| RULE-CIVPROC-216-2-FULL | 제216조 제2항 | 제도적 사실 civil_set_off_portion_covered(decision, claim) |
| RULE-CIVPROC-218-1 | 제218조 제1항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-2 | 제218조 제2항 | 제도적 사실 civil_succession_presumed_later(decision, claim, affected) |
| RULE-CIVPROC-218-3 | 제218조 제3항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-1 | 제218조 제4항 | 제도적 사실 civil_provisional_timing_for_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-2 | 제218조 제4항 | 제도적 사실 civil_provisional_timing(decision, claim) |
| RULE-CIVPROC-218-4-3 | 제218조 제4항 | 제도적 사실 civil_provisional_beneficiary(decision, claim) |
| RULE-CIVPROC-218-4 | 제218조 제4항 | 제도적 사실 civil_provisional_effect(decision, claim, affected) |
| RULE-CIVPROC-216-BIND | 제216조 제1항 | 제도적 사실 civil_res_judicata(decision, claim, affected) |
| RULE-CIVPROC-218-4-1-APPLIED | 제218조 제4항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-CIVPROC-218-4-2-APPLIED | 제218조 제4항 | 제도적 사실 civil_succession_presumed_later(decision, claim, affected) |
| RULE-CIVPROC-218-4-3-APPLIED | 제218조 제4항 | 제도적 사실 civil_effect_reaches_person(decision, claim, affected) |
| RULE-PROM-13 | 제13조 | 제도적 사실 decree_default_wait_elapsed(decree) |
| RULE-ROAD-61-3 | 제6장 도로의 점용 제61조 제3항 | 지위 권능 · president → assembly · 작위 issue_road_facility_decree [직위 presidency · 대상 변수 decree] |
| RULE-ROAD-61-3-ISSUE | 제6장 도로의 점용 제61조 제3항 | 제도적 사실 road_decree_published(decree) |
| RULE-ROAD-61-3-START | 제6장 도로의 점용 제61조 제3항 | 제도적 사실 road_decree_in_force(decree) |
| RULE-ROAD-61-1 | 제6장 도로의 점용 제61조 제1항 | 지위 권능 · roadAuthority → applicant · 작위 permit_road_occupation [직위 roadAdministrator · 대상 변수 roadApplication] |
| RULE-ROAD-61-1-PERMIT | 제6장 도로의 점용 제61조 제1항 | 제도적 사실 road_occupation_permit_issued(roadAuthority, applicant, facility, roadApplication) |
| RULE-ROAD-DEC-55-1 | 제55조 본문 및 제1호 | 제도적 사실 road_listed_facility(facility, roadApplication) |
| RULE-ADMIN-15-RECORD | 제15조 | 제도적 사실 administrative_disposition_recorded(agency, recipient, disposition) |
| RULE-ADMIN-15-VOID | 제15조 | 제도적 사실 administrative_disposition_void_initially(agency, recipient, disposition)<br>법률행위 효력 disposition · void |
| RULE-ADMIN-15 | 제15조 | 제도적 사실 administrative_disposition_operative(agency, recipient, disposition) |
| RULE-AL-18-1 | 제18조 제1항 | 제도적 사실 annulment_review_optional_under_article_18_1(plaintiff, disposition, annulmentAction) |
| RULE-AL-18-2 | 제18조 제2항 | 제도적 사실 annulment_without_review_decision(plaintiff, disposition, annulmentAction) |
| RULE-AL-18-3 | 제18조 제3항 | 제도적 사실 annulment_without_review_request(plaintiff, disposition, annulmentAction) |
| RULE-AL-18-4 | 제18조 제4항 | 제도적 사실 annulment_review_exception_showing_required(plaintiff, disposition, annulmentAction) |
| RULE-AL-18-2-FILED | 제18조 제2항 | 제도적 사실 annulment_filed_without_review_decision(plaintiff, disposition, annulmentAction) |
| RULE-AL-18-3-FILED | 제18조 제3항 | 제도적 사실 annulment_filed_without_review_request(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-APPEAL | 제20조 제1항 | 제도적 사실 annulment_after_review(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-UNAWARE | 제20조 제1항 | 제도적 사실 annulment_disposition_knowledge_pending(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE | 제20조 제1항 | 제도적 사실 annulment_filed_before_recorded_knowledge(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-PENDING | 제20조 제1항 | 제도적 사실 annulment_service_pending(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2-PENDING | 제20조 제2항 | 제도적 사실 annulment_review_decision_pending(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-ELAPSED | 제20조 제1항 | 제도적 사실 annulment_ninety_days_elapsed(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1-FILED-LATE | 제20조 제1항 | 제도적 사실 annulment_filed_after_ninety_days(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2-ELAPSED | 제20조 제2항 | 제도적 사실 annulment_year_elapsed(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-1 | 제20조 제1항 | 제도적 사실 annulment_in_ninety_days(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2 | 제20조 제2항 | 제도적 사실 annulment_annual_limit_satisfied(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-3 | 제20조 제3항 | 제도적 사실 annulment_ninety_days_peremptory(plaintiff, disposition, annulmentAction) |
| RULE-AL-20-2-FILED | 제20조 제2항 | 제도적 사실 annulment_filed_in_time(plaintiff, disposition, annulmentAction) |
| RULE-AL-29-1-CANCEL-2017 | 제29조 제1항 | 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) |
| RULE-AL-29-1-CANCEL | 제29조 제1항 | 제도적 사실 administrative_court_cancelled_part(disposition, part, judicialAct) |
| RULE-AL-29-1-2017 | 제29조 제1항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-1-DIRECT-2017 | 제29조 제1항 | 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-1-DIRECT | 제29조 제1항 | 제도적 사실 administrative_cancellation_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-1 | 제29조 제1항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-23-2 | 제23조 제2항 | 제도적 사실 administrative_stay_in_force(disposition, part, judicialAct) |
| RULE-AL-24-1 | 제24조 제1항 | 제도적 사실 administrative_stay_lifting_in_force(disposition, part, judicialAct) |
| RULE-AL-29-2-STAY-2017 | 제29조 제2항 | 제도적 사실 administrative_stay_order(disposition, part, judicialAct) |
| RULE-AL-29-2-LIFT-2017 | 제29조 제2항 | 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) |
| RULE-AL-29-2-STAY | 제29조 제2항 | 제도적 사실 administrative_stay_order(disposition, part, judicialAct) |
| RULE-AL-29-2-LIFT | 제29조 제2항 | 제도적 사실 administrative_stay_lifted(disposition, part, judicialAct) |
| RULE-AL-30-1 | 제30조 제1항 | 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency) |
| RULE-AL-23-6 | 제23조 제6항 | 제도적 사실 administrative_stay_invokes_agency_binding(disposition, part, judicialAct) |
| RULE-AL-30-1-AT-ACT | 제30조 제1항 | 제도적 사실 administrative_agency_bound_at_later_act(disposition, part, judicialAct, boundAgency, laterDisposition) |
| RULE-AL-30-1-CONFLICT | 제30조 제1항 | 제도적 사실 administrative_repeat_conflict(disposition, part, judicialAct, boundAgency, laterDisposition) |
| RULE-AL-30-2 | 제30조 제2항 | 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) |
| RULE-AL-30-3 | 제30조 제3항 | 제도적 사실 administrative_procedural_cancellation(disposition, part, judicialAct, agency, priorApplication, applicant) |
| RULE-AL-30-2-DUTY | 제30조 제2항 | 제도적 사실 administrative_reconsideration_duty(disposition, part, judicialAct, agency, priorApplication, applicant)<br>지위 의무 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] |
| RULE-AL-30-2-AUTHORITY | 제30조 제2항 | 지위 권능 · agency → applicant · 작위 decide_prior_application [직위 issuingAgency · 대상 변수 priorApplication] |
| RULE-AL-30-2-PERFORM | 제30조 제2항 | 제도적 사실 administrative_reconsideration_performed(disposition, part, judicialAct, agency, priorApplication, applicant) |
| RULE-AL-5-RETRIAL | 제5조 | 제도적 사실 administrative_third_party_retrial_abroad(disposition, part, judicialAct, thirdParty) |
| RULE-AL-5-PERIOD | 제5조 | 제도적 사실 administrative_retrial_within_sixty_days_abroad(disposition, part, judicialAct, thirdParty) |
| RULE-AL-31-1 | 제31조 제1항 | 제도적 사실 administrative_third_party_retrial_ground(disposition, part, judicialAct, thirdParty) |
| RULE-AL-31-2 | 제31조 제2항 | 제도적 사실 administrative_retrial_in_time(disposition, part, judicialAct, thirdParty) |
| RULE-AL-31-3 | 제31조 제3항 | 제도적 사실 administrative_retrial_periods_peremptory(disposition, part, judicialAct, thirdParty) |
| RULE-AL-31-1-POWER | 제31조 제1항 | 제도적 사실 administrative_retrial_available(disposition, part, judicialAct, thirdParty)<br>지위 권능 · thirdParty → court · 작위 seek_administrative_retrial [직위 retrialApplicant · 대상 변수 judicialAct] |
| RULE-AL-31-2-FILED | 제31조 제2항 | 제도적 사실 administrative_retrial_filed(disposition, part, judicialAct, thirdParty) |
| RULE-AL-31-2-FILED-LATE | 제31조 제2항 | 제도적 사실 administrative_retrial_filed_late(disposition, part, judicialAct, thirdParty) |
| RULE-AL-5-CURE | 제5조 | 제도적 사실 administrative_cure_abroad(cureApplicant, missedAct) |
| RULE-AL-8-2-BASIS | 제8조 제2항 | 제도적 사실 administrative_cure_basis(cureApplicant, missedAct) |
| RULE-AL-8-2-CURE | 제8조 제2항 | 제도적 사실 administrative_cure_period_condition(cureApplicant, missedAct) |
| RULE-AL-8-2-EXCLUSION | 제8조 제2항 | 제도적 사실 administrative_cure_adjustment_referral(cureApplicant, missedAct) |
| RULE-AL-41 | 제41조 | 제도적 사실 administrative_party_action_period_peremptory(plaintiff, partyAction, statutoryPeriod) |
| RULE-AL-29-2-STAY-2017-APPLIED | 제29조 제2항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-2-LIFT-2017-APPLIED | 제29조 제2항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-2-STAY-APPLIED | 제29조 제2항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-29-2-LIFT-APPLIED | 제29조 제2항 | 제도적 사실 administrative_order_reaches_third_party(disposition, part, judicialAct, thirdParty) |
| RULE-AL-23-6-APPLIED | 제23조 제6항 | 제도적 사실 administrative_binding_on_agency(disposition, part, judicialAct, boundAgency) |
| RULE-AL-30-3-APPLIED | 제30조 제3항 | 제도적 사실 administrative_reconsideration_required(disposition, part, judicialAct, agency, priorApplication, applicant) |
| RULE-AL-8-2-CURE-APPLIED | 제8조 제2항 | 제도적 사실 procedural_cure_available(cureApplicant, missedAct) |
| RULE-AL-8-2-EXCLUSION-APPLIED | 제8조 제2항 | 제도적 사실 procedural_cure_excludes_court_adjustment(cureApplicant, missedAct) |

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
- "RULE-HL-DEC-11-2023" → "RULE-HL-8-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2023" ("delegates")
- "RULE-HL-DEC-11-2021" → "RULE-HL-8-1" ("references")
- "RULE-HL-8-1" → "RULE-HL-DEC-11-2021" ("delegates")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-8-1" ("references")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-DEC-11-2023" ("readsJudgment")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-DEC-11-2021" ("readsJudgment")
- "RULE-HL-DEC-10-11-2023" → "RULE-HL-DEC-10-11-2021" ("exclude")
- "RULE-HL-8-1" → "RULE-HL-DEC-10-11-2023" ("delegates")
- "RULE-HL-DEC-10-11-2021" → "RULE-HL-8-1" ("references")
- "RULE-HL-DEC-10-11-2021" → "RULE-HL-2" ("readsJudgment")
- "RULE-HL-DEC-10-11-2021" → "RULE-HL-DEC-11-2023" ("readsJudgment")
- "RULE-HL-DEC-10-11-2021" → "RULE-HL-DEC-11-2021" ("readsJudgment")
- "RULE-HL-8-1" → "RULE-HL-DEC-10-11-2021" ("delegates")
- "RULE-CA-13" → {"key":{"args":["ca_13_unawareness_exception",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CA-14" → "RULE-CA-13" ("references")
- "RULE-CA-14" → {"key":{"args":["ca_13_unawareness_exception",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CA-14" → {"key":{"args":["ca_14_negligence_penalty",["defendant","chargedAct","offenceElement"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CPA-307-2" → "RULE-CPA-307-1" ("references")
- "RULE-CPA-307-2" → "RULE-CPA-307-1" ("readsJudgment")
- "RULE-CPA-325" → "RULE-CPA-307-2" ("references")
- "RULE-CPA-325" → {"key":{"args":["cpa_325_case_not_criminal",["defendant","chargedFacts"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-CPA-325" → "RULE-CPA-307-2" ("readsJudgment")
- "RULE-CPA-434-1" → "RULE-CPA-423" ("references")
- "RULE-CPA-434-1" → "RULE-CPA-423" ("supportedBy")
- "RULE-CPA-434-2" → "RULE-CPA-423" ("references")
- "RULE-CPA-434-2" → "RULE-CPA-434-1" ("references")
- "RULE-CPA-434-2" → "RULE-CPA-423" ("supportedBy")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3" ("references")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3-LIMIT" ("references")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3" ("supportedBy")
- "RULE-CCA-47-4-SCOPE" → "RULE-CCA-47-3-LIMIT" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-4-SCOPE" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3-LIMIT" ("references")
- "RULE-CCA-47-4" → "RULE-CCA-47-3" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-3-LIMIT" ("supportedBy")
- "RULE-CCA-47-4" → "RULE-CCA-47-4-SCOPE" ("supportedBy")
- "RULE-CCA-47-5" → "RULE-CCA-47-5-REQUEST" ("references")
- "RULE-CCA-47-5" → "RULE-CCA-47-4" ("references")
- "RULE-CCA-47-5" → "RULE-CPA-423" ("references")
- "RULE-CCA-47-5" → "RULE-CCA-47-4" ("supportedBy")
- "RULE-CCA-47-5" → "RULE-CCA-47-5-REQUEST" ("supportedBy")
- "RULE-CCA-47-5-DISMISS" → "RULE-CCA-47-5-FORUM" ("references")
- "RULE-CCA-47-5-DISMISS" → "RULE-CPA-434-1" ("references")
- "RULE-CCA-47-5-DISMISS" → "RULE-CCA-47-5-FORUM" ("supportedBy")
- "RULE-CCA-47-5-REPEAT" → "RULE-CCA-47-5-FORUM" ("references")
- "RULE-CCA-47-5-REPEAT" → "RULE-CPA-434-2" ("references")
- "RULE-CCA-47-5-REPEAT" → "RULE-CCA-47-5-FORUM" ("supportedBy")
- "RULE-CCA-47-5-FORUM" → "RULE-CPA-423" ("references")
- "RULE-CCA-47-5-FORUM" → "RULE-CCA-47-5" ("references")
- "RULE-CCA-47-5-FORUM" → "RULE-CCA-47-5" ("supportedBy")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CPA-434-1" ("references")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CCA-47-5-DISMISS" ("references")
- "RULE-CCA-47-5-DISMISS-APPLIED" → "RULE-CCA-47-5-DISMISS" ("supportedBy")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CPA-434-2" ("references")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CCA-47-5-REPEAT" ("references")
- "RULE-CCA-47-5-REPEAT-APPLIED" → "RULE-CCA-47-5-REPEAT" ("supportedBy")
- "RULE-KR-49-PASS" → "RULE-KR-49-QUORUM" ("references")
- "RULE-KR-49-PASS" → "RULE-KR-49-QUORUM" ("readsJudgment")
- "RULE-KR-49-TIE" → "RULE-KR-49-QUORUM" ("references")
- "RULE-KR-49-TIE" → "RULE-KR-49-QUORUM" ("readsJudgment")
- "RULE-KR-53-1" → "RULE-KR-49-PASS" ("references")
- "RULE-KR-53-1" → "RULE-KR-49-PASS" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-71" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-53-1" ("supportedBy")
- "RULE-KR-53-1-PUBLISH" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-1-PUBLISH" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-2-POWER" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-2-POWER" → "RULE-KR-53-1" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-53-2-POWER" ("references")
- "RULE-KR-53-2" → "RULE-KR-53-3" ("references")
- "RULE-KR-53-2" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-2" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-2" → "RULE-KR-71" ("references")
- "RULE-KR-53-2" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-2" → "RULE-KR-53-2-POWER" ("supportedBy")
- "RULE-KR-53-2" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-2" → "RULE-KR-53-3" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-2" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-3" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-3" → "RULE-KR-53-1" ("readsJudgment")
- "RULE-KR-53-4-DUTY" → "RULE-KR-53-2" ("references")
- "RULE-KR-53-4-DUTY" → "RULE-KR-53-2" ("readsJudgment")
- "RULE-KR-53-4-RECONSIDER" → "RULE-KR-53-4-DUTY" ("references")
- "RULE-KR-53-4-RECONSIDER" → "RULE-KR-53-4-DUTY" ("supportedBy")
- "RULE-KR-53-4" → "RULE-KR-53-2" ("references")
- "RULE-KR-53-4" → "RULE-KR-53-4-RECONSIDER" ("references")
- "RULE-KR-53-4" → "RULE-KR-53-4-RECONSIDER" ("supportedBy")
- "RULE-KR-53-4" → "RULE-KR-53-2" ("readsJudgment")
- "RULE-KR-53-5" → "RULE-KR-53-1" ("references")
- "RULE-KR-53-5" → "RULE-KR-53-1" ("supportedBy")
- "RULE-KR-53-6" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-6" ("references")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-6" ("supportedBy")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-6" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-4" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-5" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-2" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-3" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-71" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-NA-134-2" ("references")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-6" ("supportedBy")
- "RULE-KR-53-6-PUBLISH" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-71" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-4" ("readsJudgment")
- "RULE-KR-53-6-PUBLISH" → "RULE-KR-53-5" ("readsJudgment")
- "RULE-KR-53-6-SPEAKER-PUBLISH" → "RULE-KR-53-6-SPEAKER" ("references")
- "RULE-KR-53-6-SPEAKER-PUBLISH" → "RULE-KR-53-6-SPEAKER" ("supportedBy")
- "RULE-KR-53-7" → "RULE-KR-53-1-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-6-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-6-SPEAKER-PUBLISH" ("references")
- "RULE-KR-53-7" → "RULE-KR-53-1-PUBLISH" ("readsJudgment")
- "RULE-KR-53-7" → "RULE-KR-53-6-PUBLISH" ("readsJudgment")
- "RULE-KR-53-7" → "RULE-KR-53-6-SPEAKER-PUBLISH" ("readsJudgment")
- "RULE-KR-65-2" → "RULE-KR-65-1" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-1" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-2" ("references")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-1" ("supportedBy")
- "RULE-KR-65-2-EXERCISE" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-65-3" → "RULE-KR-65-2" ("references")
- "RULE-KR-65-3" → "RULE-NA-134-2" ("references")
- "RULE-KR-65-3" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-65-3" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-65-4" → "RULE-KR-111-1-2" ("references")
- "RULE-KR-65-4" → "RULE-KR-113-1" ("references")
- "RULE-KR-65-4" → "RULE-KR-111-1-2" ("supportedBy")
- "RULE-KR-65-4" → "RULE-KR-113-1" ("readsJudgment")
- "RULE-KR-111-1-2" → "RULE-KR-65-2" ("references")
- "RULE-KR-111-1-2" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-111-4" → "RULE-KR-49-PASS" ("references")
- "RULE-KR-111-4" → "RULE-KR-49-PASS" ("readsJudgment")
- "RULE-KR-113-1" → "RULE-KR-111-2" ("references")
- "RULE-KR-111-2-APPOINT" → "RULE-KR-111-3" ("references")
- "RULE-KR-111-2-APPOINT" → "RULE-KR-111-3" ("readsJudgment")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-2-APPOINT" ("references")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-3" ("references")
- "RULE-KR-111-3-DUTY" → "RULE-KR-111-2-APPOINT" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-111-2-APPOINT" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-71" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-2" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-3" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-NA-134-2" ("references")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-111-2-APPOINT" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-NA-134-2" ("supportedBy")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-KR-111-2-EXERCISE" → "RULE-KR-71" ("readsJudgment")
- "RULE-NA-134-1" → "RULE-KR-65-2" ("references")
- "RULE-NA-134-1" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-NA-134-2" → "RULE-KR-65-2" ("references")
- "RULE-NA-134-2" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-NA-134-2-PROHIBITIONS" → "RULE-NA-134-2" ("references")
- "RULE-NA-134-2-PROHIBITIONS" → "RULE-NA-134-2" ("supportedBy")
- "RULE-CIVPROC-173-1" → "RULE-CIVPROC-173-1-START" ("references")
- "RULE-CIVPROC-173-1" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1" ("references")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1-START" ("references")
- "RULE-CIVPROC-173-2" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-CIVPROC-498" → "RULE-CIVPROC-498-BAR" ("references")
- "RULE-CIVPROC-498" → "RULE-CIVPROC-498-BAR" ("readsJudgment")
- "RULE-CIVPROC-216-1" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-216-1" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-216-2" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-216-2" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-216-2-FULL" → "RULE-CIVPROC-216-2" ("references")
- "RULE-CIVPROC-216-2-FULL" → "RULE-CIVPROC-216-2" ("supportedBy")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-218-2" ("supportedBy")
- "RULE-CIVPROC-218-1" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-2" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-2" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-3" → "RULE-CIVPROC-498" ("references")
- "RULE-CIVPROC-218-3" → "RULE-CIVPROC-498" ("supportedBy")
- "RULE-CIVPROC-218-4-1" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-218-4-1" → "RULE-CIVPROC-218-4-2-APPLIED" ("supportedBy")
- "RULE-CIVPROC-218-4-2" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-4-3" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-1-APPLIED" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-3-APPLIED" ("references")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-1-APPLIED" ("supportedBy")
- "RULE-CIVPROC-218-4" → "RULE-CIVPROC-218-4-3-APPLIED" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-1" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-2-FULL" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-1" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-216-2-FULL" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-1" ("supportedBy")
- "RULE-CIVPROC-216-BIND" → "RULE-CIVPROC-218-3" ("supportedBy")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-1" ("references")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-4-1" ("references")
- "RULE-CIVPROC-218-4-1-APPLIED" → "RULE-CIVPROC-218-4-1" ("supportedBy")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-2" ("references")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-4-2" ("references")
- "RULE-CIVPROC-218-4-2-APPLIED" → "RULE-CIVPROC-218-4-2" ("supportedBy")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-3" ("references")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-4-3" ("references")
- "RULE-CIVPROC-218-4-3-APPLIED" → "RULE-CIVPROC-218-4-3" ("supportedBy")
- "RULE-ROAD-61-3" → "RULE-KR-75" ("references")
- "RULE-ROAD-61-3" → "RULE-KR-75" ("supportedBy")
- "RULE-ROAD-61-3-ISSUE" → "RULE-ROAD-61-3" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-71" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-65-3" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-NA-134-2" ("references")
- "RULE-ROAD-61-3-ISSUE" → "RULE-NA-134-2" ("supportedBy")
- "RULE-ROAD-61-3-ISSUE" → "RULE-ROAD-61-3" ("supportedBy")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-65-2" ("readsJudgment")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-65-3" ("readsJudgment")
- "RULE-ROAD-61-3-ISSUE" → "RULE-KR-71" ("readsJudgment")
- "RULE-ROAD-61-3-START" → "RULE-ROAD-61-3-ISSUE" ("references")
- "RULE-ROAD-61-3-START" → "RULE-PROM-13" ("references")
- "RULE-ROAD-61-3-START" → "RULE-PROM-13" ("supportedBy")
- "RULE-ROAD-61-3-START" → "RULE-ROAD-61-3-ISSUE" ("supportedBy")
- "RULE-ROAD-61-1" → "RULE-ROAD-61-3" ("references")
- "RULE-ROAD-61-1" → "RULE-ROAD-DEC-55-1" ("readsJudgment")
- "RULE-ROAD-61-1-PERMIT" → "RULE-ROAD-61-1" ("references")
- "RULE-ROAD-61-1-PERMIT" → "RULE-ROAD-61-1" ("supportedBy")
- "RULE-ROAD-DEC-55-1" → "RULE-ROAD-61-3" ("references")
- "RULE-ROAD-61-3" → "RULE-ROAD-DEC-55-1" ("delegates")
- "RULE-ADMIN-15-RECORD" → "RULE-ROAD-61-1-PERMIT" ("references")
- "RULE-ADMIN-15-RECORD" → "RULE-ROAD-61-1-PERMIT" ("supportedBy")
- "RULE-ADMIN-15-VOID" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-ADMIN-15-VOID" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-ADMIN-15" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-ADMIN-15" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-ADMIN-15" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-18-1" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-18-1" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-18-1" → {"key":{"args":["annulment_review_required_by_other_act",["plaintiff","disposition","annulmentAction"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-AL-18-2" → "RULE-AL-18-4" ("references")
- "RULE-AL-18-2" → "RULE-AL-18-4" ("supportedBy")
- "RULE-AL-18-3" → "RULE-AL-18-4" ("references")
- "RULE-AL-18-3" → "RULE-AL-18-4" ("supportedBy")
- "RULE-AL-18-4" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-18-4" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-18-4" → {"key":{"args":["annulment_review_required_by_other_act",["plaintiff","disposition","annulmentAction"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-AL-18-2-FILED" → "RULE-AL-18-2" ("references")
- "RULE-AL-18-2-FILED" → "RULE-AL-18-2" ("supportedBy")
- "RULE-AL-18-3-FILED" → "RULE-AL-18-3" ("references")
- "RULE-AL-18-3-FILED" → "RULE-AL-18-3" ("supportedBy")
- "RULE-AL-20-1-APPEAL" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1-APPEAL" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1-APPEAL" → {"key":{"args":["annulment_review_required_by_other_act",["plaintiff","disposition","annulmentAction"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-AL-20-1-UNAWARE" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1-UNAWARE" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-1-UNAWARE" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1-UNAWARE" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE" → "RULE-AL-20-1-UNAWARE" ("references")
- "RULE-AL-20-1-FILED-BEFORE-KNOWLEDGE" → "RULE-AL-20-1-UNAWARE" ("supportedBy")
- "RULE-AL-20-1-PENDING" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1-PENDING" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-1-PENDING" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1-PENDING" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-2-PENDING" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-2-PENDING" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-2-PENDING" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2-PENDING" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-1-ELAPSED" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1-ELAPSED" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-1-ELAPSED" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1-ELAPSED" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-1-FILED-LATE" → "RULE-AL-20-1-ELAPSED" ("references")
- "RULE-AL-20-1-FILED-LATE" → "RULE-AL-20-1-ELAPSED" ("supportedBy")
- "RULE-AL-20-2-ELAPSED" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-2-ELAPSED" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-2-ELAPSED" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2-ELAPSED" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-1" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-1" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-1" → "RULE-AL-20-1-PENDING" ("references")
- "RULE-AL-20-1" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-1" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-1" → "RULE-AL-20-1-PENDING" ("supportedBy")
- "RULE-AL-20-2" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-2" → "RULE-AL-20-1-APPEAL" ("references")
- "RULE-AL-20-2" → "RULE-AL-20-2-PENDING" ("references")
- "RULE-AL-20-2" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2" → "RULE-AL-20-1-APPEAL" ("supportedBy")
- "RULE-AL-20-2" → "RULE-AL-20-2-PENDING" ("supportedBy")
- "RULE-AL-20-3" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-20-3" → "RULE-AL-20-1" ("references")
- "RULE-AL-20-3" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-1" ("references")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-2" ("references")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-1" ("supportedBy")
- "RULE-AL-20-2-FILED" → "RULE-AL-20-2" ("supportedBy")
- "RULE-AL-29-1-CANCEL-2017" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-29-1-CANCEL-2017" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-29-1-CANCEL" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-29-1-CANCEL" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-29-1-2017" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-29-1-2017" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-29-1-2017" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-29-1-2017" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-29-1-DIRECT-2017" → "RULE-AL-29-1-2017" ("references")
- "RULE-AL-29-1-DIRECT-2017" → "RULE-AL-29-1-2017" ("supportedBy")
- "RULE-AL-29-1-DIRECT" → "RULE-AL-29-1" ("references")
- "RULE-AL-29-1-DIRECT" → "RULE-AL-29-1" ("supportedBy")
- "RULE-AL-29-1" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-29-1" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-29-1" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-29-1" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-23-2" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-23-2" → "RULE-AL-24-1" ("references")
- "RULE-AL-23-2" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-23-2" → "RULE-AL-24-1" ("supportedBy")
- "RULE-AL-24-1" → "RULE-ADMIN-15-RECORD" ("references")
- "RULE-AL-24-1" → "RULE-ADMIN-15-RECORD" ("supportedBy")
- "RULE-AL-29-2-STAY-2017" → "RULE-AL-29-1-2017" ("references")
- "RULE-AL-29-2-STAY-2017" → "RULE-AL-23-2" ("references")
- "RULE-AL-29-2-STAY-2017" → "RULE-AL-23-2" ("supportedBy")
- "RULE-AL-29-2-LIFT-2017" → "RULE-AL-29-1-2017" ("references")
- "RULE-AL-29-2-LIFT-2017" → "RULE-AL-24-1" ("references")
- "RULE-AL-29-2-LIFT-2017" → "RULE-AL-24-1" ("supportedBy")
- "RULE-AL-29-2-STAY" → "RULE-AL-29-1" ("references")
- "RULE-AL-29-2-STAY" → "RULE-AL-23-2" ("references")
- "RULE-AL-29-2-STAY" → "RULE-AL-23-2" ("supportedBy")
- "RULE-AL-29-2-LIFT" → "RULE-AL-29-1" ("references")
- "RULE-AL-29-2-LIFT" → "RULE-AL-24-1" ("references")
- "RULE-AL-29-2-LIFT" → "RULE-AL-24-1" ("supportedBy")
- "RULE-AL-30-1" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-1" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-1" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-1" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-23-6" → "RULE-AL-23-2" ("references")
- "RULE-AL-23-6" → "RULE-AL-30-1" ("references")
- "RULE-AL-23-6" → "RULE-AL-23-2" ("supportedBy")
- "RULE-AL-30-1-AT-ACT" → "RULE-AL-30-1" ("references")
- "RULE-AL-30-1-AT-ACT" → "RULE-AL-30-1" ("supportedBy")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-30-1-AT-ACT" ("references")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-30-1-AT-ACT" ("supportedBy")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-1-CONFLICT" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-30-2" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-2" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-2" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-2" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-30-3" → "RULE-AL-30-2" ("references")
- "RULE-AL-30-3" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-3" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-3" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-3" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-30-2-DUTY" → "RULE-AL-30-2" ("references")
- "RULE-AL-30-2-DUTY" → "RULE-AL-30-3-APPLIED" ("references")
- "RULE-AL-30-2-DUTY" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-2-DUTY" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-2-DUTY" → "RULE-AL-30-2" ("supportedBy")
- "RULE-AL-30-2-DUTY" → "RULE-AL-30-3-APPLIED" ("supportedBy")
- "RULE-AL-30-2-DUTY" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-2-DUTY" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-30-2-DUTY" ("references")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-29-1-CANCEL" ("references")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-29-1-CANCEL-2017" ("references")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-30-2-DUTY" ("supportedBy")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-2-AUTHORITY" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-30-2-PERFORM" → "RULE-AL-30-2-AUTHORITY" ("references")
- "RULE-AL-30-2-PERFORM" → "RULE-AL-30-2-AUTHORITY" ("supportedBy")
- "RULE-AL-5-RETRIAL" → "RULE-AL-29-1-DIRECT" ("references")
- "RULE-AL-5-RETRIAL" → "RULE-AL-29-1-DIRECT-2017" ("references")
- "RULE-AL-5-RETRIAL" → "RULE-AL-29-1-DIRECT-2017" ("readsJudgment")
- "RULE-AL-5-RETRIAL" → "RULE-AL-29-1-DIRECT" ("readsJudgment")
- "RULE-AL-5-PERIOD" → "RULE-AL-5-RETRIAL" ("references")
- "RULE-AL-5-PERIOD" → "RULE-AL-5-RETRIAL" ("supportedBy")
- "RULE-AL-31-1" → "RULE-AL-29-1-DIRECT" ("references")
- "RULE-AL-31-1" → "RULE-AL-29-1-DIRECT-2017" ("references")
- "RULE-AL-31-1" → "RULE-AL-29-1-DIRECT-2017" ("readsJudgment")
- "RULE-AL-31-1" → "RULE-AL-29-1-DIRECT" ("readsJudgment")
- "RULE-AL-31-2" → "RULE-AL-29-1-DIRECT" ("references")
- "RULE-AL-31-2" → "RULE-AL-29-1-DIRECT-2017" ("references")
- "RULE-AL-31-2" → "RULE-AL-5-RETRIAL" ("references")
- "RULE-AL-31-2" → "RULE-AL-5-PERIOD" ("references")
- "RULE-AL-31-2" → "RULE-AL-5-PERIOD" ("supportedBy")
- "RULE-AL-31-2" → "RULE-AL-5-RETRIAL" ("supportedBy")
- "RULE-AL-31-2" → "RULE-AL-29-1-DIRECT-2017" ("readsJudgment")
- "RULE-AL-31-2" → "RULE-AL-29-1-DIRECT" ("readsJudgment")
- "RULE-AL-31-3" → "RULE-AL-31-2" ("references")
- "RULE-AL-31-3" → "RULE-AL-29-1-DIRECT" ("references")
- "RULE-AL-31-3" → "RULE-AL-29-1-DIRECT-2017" ("references")
- "RULE-AL-31-3" → "RULE-AL-29-1-DIRECT-2017" ("readsJudgment")
- "RULE-AL-31-3" → "RULE-AL-29-1-DIRECT" ("readsJudgment")
- "RULE-AL-31-1-POWER" → "RULE-AL-31-1" ("references")
- "RULE-AL-31-1-POWER" → "RULE-AL-31-2" ("references")
- "RULE-AL-31-1-POWER" → "RULE-AL-31-1" ("supportedBy")
- "RULE-AL-31-1-POWER" → "RULE-AL-31-2" ("supportedBy")
- "RULE-AL-31-2-FILED" → "RULE-AL-31-1-POWER" ("references")
- "RULE-AL-31-2-FILED" → "RULE-AL-31-1-POWER" ("supportedBy")
- "RULE-AL-31-2-FILED-LATE" → "RULE-AL-31-3" ("references")
- "RULE-AL-31-2-FILED-LATE" → "RULE-AL-31-2" ("references")
- "RULE-AL-31-2-FILED-LATE" → "RULE-AL-31-2" ("supportedBy")
- "RULE-AL-31-2-FILED-LATE" → "RULE-AL-31-3" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-3" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-1-ELAPSED" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-1-FILED-LATE" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-3" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-2" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-2-FILED-LATE" ("references")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-1-ELAPSED" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-1-FILED-LATE" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-20-3" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-2" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-2-FILED-LATE" ("supportedBy")
- "RULE-AL-8-2-BASIS" → "RULE-AL-31-3" ("supportedBy")
- "RULE-AL-8-2-BASIS" → {"norm":"NORM-AL-CURE-SCOPE"} ("supportsNorm")
- "RULE-AL-8-2-CURE" → "RULE-AL-5-CURE" ("references")
- "RULE-AL-8-2-CURE" → "RULE-CIVPROC-173-1-START" ("references")
- "RULE-AL-8-2-CURE" → "RULE-CIVPROC-173-1" ("references")
- "RULE-AL-8-2-CURE" → "RULE-AL-5-CURE" ("supportedBy")
- "RULE-AL-8-2-CURE" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-AL-8-2-CURE" → {"norm":"NORM-AL-CURE-SCOPE"} ("requiresNorm")
- "RULE-AL-8-2-EXCLUSION" → "RULE-CIVPROC-173-2" ("references")
- "RULE-AL-8-2-EXCLUSION" → {"norm":"NORM-AL-CURE-SCOPE"} ("requiresNorm")
- "RULE-AL-41" → {"key":{"args":["administrative_party_action_period_set_by_law",["plaintiff","partyAction","statutoryPeriod"]],"op":"institution"},"use":"readsJudgment"} ("externalPremise")
- "RULE-AL-29-2-STAY-2017-APPLIED" → "RULE-AL-29-1-2017" ("references")
- "RULE-AL-29-2-STAY-2017-APPLIED" → "RULE-AL-29-2-STAY-2017" ("references")
- "RULE-AL-29-2-STAY-2017-APPLIED" → "RULE-AL-29-2-STAY-2017" ("supportedBy")
- "RULE-AL-29-2-LIFT-2017-APPLIED" → "RULE-AL-29-1-2017" ("references")
- "RULE-AL-29-2-LIFT-2017-APPLIED" → "RULE-AL-29-2-LIFT-2017" ("references")
- "RULE-AL-29-2-LIFT-2017-APPLIED" → "RULE-AL-29-2-LIFT-2017" ("supportedBy")
- "RULE-AL-29-2-STAY-APPLIED" → "RULE-AL-29-1" ("references")
- "RULE-AL-29-2-STAY-APPLIED" → "RULE-AL-29-2-STAY" ("references")
- "RULE-AL-29-2-STAY-APPLIED" → "RULE-AL-29-2-STAY" ("supportedBy")
- "RULE-AL-29-2-LIFT-APPLIED" → "RULE-AL-29-1" ("references")
- "RULE-AL-29-2-LIFT-APPLIED" → "RULE-AL-29-2-LIFT" ("references")
- "RULE-AL-29-2-LIFT-APPLIED" → "RULE-AL-29-2-LIFT" ("supportedBy")
- "RULE-AL-23-6-APPLIED" → "RULE-AL-30-1" ("references")
- "RULE-AL-23-6-APPLIED" → "RULE-AL-23-6" ("references")
- "RULE-AL-23-6-APPLIED" → "RULE-AL-23-6" ("supportedBy")
- "RULE-AL-30-3-APPLIED" → "RULE-AL-30-2" ("references")
- "RULE-AL-30-3-APPLIED" → "RULE-AL-30-3" ("references")
- "RULE-AL-30-3-APPLIED" → "RULE-AL-30-3" ("supportedBy")
- "RULE-AL-30-3-APPLIED" → "RULE-AL-29-1-CANCEL-2017" ("readsJudgment")
- "RULE-AL-30-3-APPLIED" → "RULE-AL-29-1-CANCEL" ("readsJudgment")
- "RULE-AL-8-2-CURE-APPLIED" → "RULE-CIVPROC-173-1" ("references")
- "RULE-AL-8-2-CURE-APPLIED" → "RULE-AL-8-2-CURE" ("references")
- "RULE-AL-8-2-CURE-APPLIED" → "RULE-AL-8-2-CURE" ("supportedBy")
- "RULE-AL-8-2-CURE-APPLIED" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-AL-8-2-CURE-APPLIED" → {"norm":"NORM-AL-CURE-AVAILABLE"} ("supportsNorm")
- "RULE-AL-8-2-EXCLUSION-APPLIED" → "RULE-CIVPROC-173-2" ("references")
- "RULE-AL-8-2-EXCLUSION-APPLIED" → "RULE-AL-8-2-EXCLUSION" ("references")
- "RULE-AL-8-2-EXCLUSION-APPLIED" → "RULE-AL-8-2-EXCLUSION" ("supportedBy")
- "RULE-AL-8-2-EXCLUSION-APPLIED" → "RULE-CIVPROC-173-1-START" ("supportedBy")
- "RULE-AL-8-2-EXCLUSION-APPLIED" → {"norm":"NORM-AL-CURE-NO-ADJUSTMENT"} ("supportsNorm")
