import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Opposability
import LexKernel.Laws.Statutes.HousingLease.Renewal
import LexKernel.Laws.Statutes.HousingLease.Protection

namespace LexKernel.Laws.Statutes.HousingLease

def statute : StatutePackage where
  inputs := [
    .retired "overdueRentMonths" ["rentPeriodsInArrearsAtExpiry","maxRentPeriodsInArrearsByDemand"],
    .retired "fraudulentLease" ["HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS", "HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT"],
    .retired "agreedCompensation" ["HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS", "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT"],
    .retired "unauthorizedSublease" ["HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS", "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT"],
    .retired "grossNegligenceDamage" ["HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS", "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT"],
    .retired "housingDestroyed" ["HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS", "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT"],
    .retired "demolitionOrReconstruction" ["HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS", "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT"],
    .retired "clauseViolatesHousingLeaseAct" ["HL-SLOT-10-CONTRARY"],
    .retired "clauseUnfavorableToTenant" ["HL-SLOT-10-UNFAVORABLE-FACTS", "HL-SLOT-10-UNFAVORABLE-ASSESSMENT"],
    .ratio "HL-IC-RENT-RATIO-CONSISTENCY" "currentRentWon" "requestedRentWon" "requestedIncreaseRatioPct" 50,
    .nonnegative "HL-IC-NON-NEGATIVE-VALUES" ["currentRentWon","requestedRentWon","localOrdinanceCapBps",
      "maxRentPeriodsInArrearsByDemand","rentPeriodsInArrearsAtExpiry","renewalUsedCount","monthsBeforeExpiry","monthsSinceLastIncrease",
      "contractTermMonths","monthlyConvertedRentWon","actualDamagesWon"],
    .assessmentContext residential.id "housingUseDisputed",
    .assessmentContext temporary.id "housingUseDisputed",
    .redundant "HL-IC-ART2-CHECK-LEASE-BASIS" ["agreedUseAndProfit","agreedRentPayment"] ["existingHousingLease"],
    .redundant "HL-IC-ART7-DATE-VS-MONTHS" ["lastRentAgreementOrIncreaseDate"] ["monthsSinceLastIncrease"],
    .redundant "HL-IC-17470-CHECK-CONTINUATION" ["leaseExpiryDate"] ["leaseContinuingAt17470"],
    .redundant "HL-IC-ART6_3-CHECK-REFUSAL-AND-RENEWAL" ["refusedUnderActualResidence"] ["renewedByDemand"],
    .redundant "HL-IC-ART6_3-CHECK-OBSERVATION-DATES" ["tenantDemandedRenewal"] ["renewedByDemand"],
    .redundant "HL-IC-ART6_3-DATE-VS-MONTHS" ["leaseExpiryDate","renewalDemandDate"] ["monthsBeforeExpiry"]]
  stipulable := [Concepts.opposingPower.template]
  lawPath := "statutes/housing_lease"
  title := "주택임대차보호법"
  statuteId := "KR-LAW-HOUSING-LEASE"
  rules := [
    Scope.covered,
    Scope.excluded,
    RULE_HL_3_1,
    RULE_HL_3_4,
    RULE_HL_3_2_2,
    RULE_HL_3_3_1_APPLY,
    RULE_HL_3_3_1_ORDER,
    RULE_HL_3_3_5_ACQUIRE,
    RULE_HL_3_3_5_PRESERVE,
    RULE_HL_3_3_6,
    RULE_HL_4_1,
    RULE_HL_4_2,
    Transition.noticeReform,
    Transition.ongoing,
    Transition.exclusion,
    RULE_HL_6_1_PRIOR,
    RULE_HL_6_1_PRIOR_EXPIRY,
    RULE_HL_6_1,
    RULE_HL_6_2,
    RULE_HL_6_2_1,
    RULE_HL_6_2_NOTICE,
    RULE_HL_6_3_1_POWER,
    RULE_HL_6_3_1,
    RULE_HL_6_3_2,
    RULE_HL_6_3_4,
    RULE_HL_6_3_5,
    RULE_HL_6_3_6,
    RULE_HL_7_1,
    RULE_HL_7_1_REDUCE,
    RULE_HL_8_1,
    RULE_HL_10]

end LexKernel.Laws.Statutes.HousingLease
