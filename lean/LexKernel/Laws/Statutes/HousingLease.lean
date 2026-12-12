import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.HousingLease.Opposability
import LexKernel.Laws.Statutes.HousingLease.Renewal
import LexKernel.Laws.Statutes.HousingLease.Protection

namespace LexKernel.Laws.Statutes.HousingLease

def statute : StatutePackage where
  inputs := [
    .ratio "HL-IC-RENT-RATIO-CONSISTENCY" "currentRentWon" "requestedRentWon" "requestedIncreaseRatioPct" 50,
    .nonnegative "HL-IC-NON-NEGATIVE-VALUES" ["currentRentWon","requestedRentWon","localOrdinanceCapBps",
      "overdueRentMonths","renewalUsedCount","monthsBeforeExpiry","monthsSinceLastIncrease",
      "contractTermMonths","monthlyConvertedRentWon","actualDamagesWon"],
    .redundant "HL-IC-ART7-DATE-VS-MONTHS" ["lastRentAgreementOrIncreaseDate"] ["monthsSinceLastIncrease"],
    .redundant "HL-IC-ART6_3-DATE-VS-MONTHS" ["leaseExpiryDate","renewalDemandDate"] ["monthsBeforeExpiry"]]
  stipulable := [Concepts.opposingPower.template]
  lawPath := "statutes/housing_lease"
  title := "주택임대차보호법"
  statuteId := "KR-LAW-HOUSING-LEASE"
  rules := [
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
    RULE_HL_6_1,
    RULE_HL_6_2,
    RULE_HL_6_2_1,
    RULE_HL_6_2_NOTICE,
    RULE_HL_6_3_1,
    RULE_HL_6_3_4,
    RULE_HL_6_3_5,
    RULE_HL_6_3_6,
    RULE_HL_7_1,
    RULE_HL_7_1_REDUCE,
    RULE_HL_8_1,
    RULE_HL_10]

end LexKernel.Laws.Statutes.HousingLease
