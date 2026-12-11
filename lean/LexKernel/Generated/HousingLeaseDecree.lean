import LexKernel.Core

/-!
# LexKernel.Generated.HousingLeaseDecree — AUTO-GENERATED FROM PLANE 1 NORMATIVE IR

Statute: 주택임대차보호법 시행령 (제10조·제11조) (`KR-DECREE-HOUSING-LEASE`, slug: `housing_lease_decree`)
DO NOT EDIT MANUALLY. Regenerate via LexKernel Codegen Projector (`projectToLean4`).
-/

namespace LexKernel.Generated.HousingLeaseDecree

open LexKernel

structure BiTemporalRow where
  sourceRecordId : String
  effectiveFrom  : Date
  effectiveTo    : Option Date
  matchKeys      : List (String × String)
  values         : List (String × Int)
  deriving Repr, DecidableEq

private def rowMatchesKeys (row : BiTemporalRow) (keys : List (String × String)) : Bool :=
  keys.all fun (k, v) =>
    match row.matchKeys.find? (fun p => p.1 == k) with
    | some (_, rv) => rv == v
    | none => false

def lookupTableInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × String)) (col : String) (fallback : Int) : Int :=
  let matched := rows.find? fun r =>
    Date.le r.effectiveFrom asOf &&
    (match r.effectiveTo with | none => true | some endD => Date.lt asOf endD) &&
    rowMatchesKeys r keys
  match matched with
  | none => fallback
  | some r =>
    match r.values.find? (fun p => p.1 == col) with
    | some (_, v) => v
    | none => fallback

private def extractAllSome : List (String × Option String) -> Option (List (String × String))
  | [] => some []
  | (k, some v) :: rest =>
    match extractAllSome rest with
    | some tail => some ((k, v) :: tail)
    | none => none
  | (_, none) :: _ => none

def lookupTableOptInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × Option String)) (col : String) (fallback : Option Int) : Option Int :=
  match extractAllSome keys with
  | none => none
  | some resolvedKeys =>
    let matched := rows.find? fun r =>
      Date.le r.effectiveFrom asOf &&
      (match r.effectiveTo with | none => true | some endD => Date.lt asOf endD) &&
      rowMatchesKeys r resolvedKeys
    match matched with
    | none => fallback
    | some r =>
      match r.values.find? (fun p => p.1 == col) with
      | some (_, v) => some v
      | none => fallback

/-! ## 1. Verbatim Source Spans (SHA-256 Locked) -/

def src_HL_DEC_10_11_2023 : SourceSpan := {
  statuteId     := "KR-DECREE-HOUSING-LEASE"
  articlePath   := "제10조·제11조 (2023.2.21. 시행)"
  effectiveFrom := { year := 2023, month := 2, day := 21 }
  effectiveTo   := none
  verbatimHash  := "9db283893936f05df2965a8ca91ab64bc21368beed0f4ccc4d693b436522e04d"
}

def src_HL_DEC_10_11_2021 : SourceSpan := {
  statuteId     := "KR-DECREE-HOUSING-LEASE"
  articlePath   := "제10조·제11조 (2021.5.11. 시행)"
  effectiveFrom := { year := 2021, month := 5, day := 11 }
  effectiveTo   := some ({ year := 2023, month := 2, day := 21 })
  verbatimHash  := "c877ac6a323d00c1cb882d8b03d8f0f03e39b9bf073135468badbeb7af841092"
}

def allSourceSpans : List SourceSpan := [src_HL_DEC_10_11_2023, src_HL_DEC_10_11_2021]

/-! ## 2. Plane 1 Empty Statutory Slots -/

/-! ## 3. Declarative Bi-Temporal Statutory Tables -/

/-- Bi-Temporal Table: 주택임대차보호법 시행령 제10조·제11조 지역별 소액임차인 보증금 및 최우선변제금 기준표 (anchor: earliestMortgageDate) -/
def table_HL_DEC_SUPER_PRIORITY : List BiTemporalRow := [
  { sourceRecordId := "HL-DEC-10-11-2023", effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none, matchKeys := [("region", "seoul")], values := [("maxDepositWon", (165000000 : Int)), ("maxProtectedWon", (55000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2023", effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none, matchKeys := [("region", "metroOvercrowded")], values := [("maxDepositWon", (145000000 : Int)), ("maxProtectedWon", (48000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2023", effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none, matchKeys := [("region", "metroCityEtc")], values := [("maxDepositWon", (85000000 : Int)), ("maxProtectedWon", (28000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2023", effectiveFrom := { year := 2023, month := 2, day := 21 }, effectiveTo := none, matchKeys := [("region", "other")], values := [("maxDepositWon", (75000000 : Int)), ("maxProtectedWon", (25000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2021", effectiveFrom := { year := 2021, month := 5, day := 11 }, effectiveTo := some ({ year := 2023, month := 2, day := 21 }), matchKeys := [("region", "seoul")], values := [("maxDepositWon", (150000000 : Int)), ("maxProtectedWon", (50000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2021", effectiveFrom := { year := 2021, month := 5, day := 11 }, effectiveTo := some ({ year := 2023, month := 2, day := 21 }), matchKeys := [("region", "metroOvercrowded")], values := [("maxDepositWon", (130000000 : Int)), ("maxProtectedWon", (43000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2021", effectiveFrom := { year := 2021, month := 5, day := 11 }, effectiveTo := some ({ year := 2023, month := 2, day := 21 }), matchKeys := [("region", "metroCityEtc")], values := [("maxDepositWon", (70000000 : Int)), ("maxProtectedWon", (23000000 : Int))] },
  { sourceRecordId := "HL-DEC-10-11-2021", effectiveFrom := { year := 2021, month := 5, day := 11 }, effectiveTo := some ({ year := 2023, month := 2, day := 21 }), matchKeys := [("region", "other")], values := [("maxDepositWon", (60000000 : Int)), ("maxProtectedWon", (20000000 : Int))] }
]

/-! ## 4. Atomic Statutory Rules -/

/-- 제10조·제11조 (2023.2.21. 시행): 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행) -/
def rule_RULE_HL_DEC_10_11_2023 : StatutoryRule String String := {
  id              := "RULE-HL-DEC-10-11-2023"
  title           := "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)"
  rank            := .presidentialDecree
  regime          := .protectiveTeleological
  source          := src_HL_DEC_10_11_2023
  delegatedFrom   := some "RULE-HL-8-1"
  mandatory       := true
  listNature      := some .exhaustive
  mutatisMutandis := none
  overrides       := [("RULE-HL-DEC-10-11-2021", .lexPosterior)]
  slots           := []
  effect          := .claim "tenant" "auctionCourt" "do:super_priority_decree_protected_amount[decreeVersion=2023-02-21]"
  validityEffect  := none
}

/-- 제10조·제11조 (2021.5.11. 시행): 시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준) -/
def rule_RULE_HL_DEC_10_11_2021 : StatutoryRule String String := {
  id              := "RULE-HL-DEC-10-11-2021"
  title           := "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준)"
  rank            := .presidentialDecree
  regime          := .protectiveTeleological
  source          := src_HL_DEC_10_11_2021
  delegatedFrom   := some "RULE-HL-8-1"
  mandatory       := true
  listNature      := some .exhaustive
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .claim "tenant" "auctionCourt" "do:super_priority_decree_protected_amount[decreeVersion=2021-05-11]"
  validityEffect  := none
}

def allRules : List (StatutoryRule String String) := [rule_RULE_HL_DEC_10_11_2023, rule_RULE_HL_DEC_10_11_2021]

/-! ## 5. Declarative Quantitative Formulas (ValueExpr) -/

/-- RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행)): 시행령 제11조 소액임차인 보증금 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2023_maxDepositThresholdWon (anchorDate : Date) (region : String) : Int :=
  (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxDepositWon" (0 : Int))

/-- RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행)): 시행령 제10조 제1항 지역별 최우선변제금 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2023_maxProtectedCapWon (anchorDate : Date) (region : String) : Int :=
  (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxProtectedWon" (0 : Int))

/-- RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행)): 시행령 제10조 제2항 주택가액 2분의 1 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2023_halfHouseValueCapWon (houseValueWon : Int) : Int :=
  (intFloorDiv houseValueWon (2 : Int))

/-- RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행)): 최종 최우선변제 인정액 (min(보증금, 지역 상한, 주택가액 1/2)) [KRW] -/
def calc_RULE_HL_DEC_10_11_2023_protectedAmountWon (anchorDate : Date) (depositWon : Int) (houseValueWon : Int) (region : String) : Int :=
  (intMin (intMin depositWon (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxProtectedWon" (0 : Int))) (intFloorDiv houseValueWon (2 : Int)))

/-- RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행)): 시행령 제11조 소액임차인 보증금 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2021_maxDepositThresholdWon (anchorDate : Date) (region : String) : Int :=
  (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxDepositWon" (0 : Int))

/-- RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행)): 시행령 제10조 제1항 지역별 최우선변제금 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2021_maxProtectedCapWon (anchorDate : Date) (region : String) : Int :=
  (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxProtectedWon" (0 : Int))

/-- RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행)): 시행령 제10조 제2항 주택가액 2분의 1 상한 [KRW] -/
def calc_RULE_HL_DEC_10_11_2021_halfHouseValueCapWon (houseValueWon : Int) : Int :=
  (intFloorDiv houseValueWon (2 : Int))

/-- RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행)): 최종 최우선변제 인정액 (min(보증금, 지역 상한, 주택가액 1/2)) [KRW] -/
def calc_RULE_HL_DEC_10_11_2021_protectedAmountWon (anchorDate : Date) (depositWon : Int) (houseValueWon : Int) (region : String) : Int :=
  (intMin (intMin depositWon (lookupTableInt table_HL_DEC_SUPER_PRIORITY anchorDate [("region", region)] "maxProtectedWon" (0 : Int))) (intFloorDiv houseValueWon (2 : Int)))

/-! ## 5b. Projected K3 Rule Evaluators (End-to-End Rule Semantics) -/

/-- RULE-HL-DEC-10-11-2023 (제10조·제11조 (2023.2.21. 시행)): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_DEC_10_11_2023 where
  anchorDate_earliestMortgageDate : Date := { year := 1970, month := 1, day := 1 }
  depositWon : NullableInt := .missing
  hasOpposingPowerBeforeAuctionReg : EpistemicInput := .omitted
  region : StringFactInput := .omitted
  subsequentToLeaseholdRegOrder : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalEpistemic none), (optLe inp.depositWon.toOptionInt (lookupTableOptInt table_HL_DEC_SUPER_PRIORITY inp.anchorDate_earliestMortgageDate [("region", inp.region.toOptionString)] "maxDepositWon" none))])

def evalExceptionsEpistemic_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalEpistemic none)

def evalEpistemic_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_DEC_10_11_2023 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_DEC_10_11_2023 inp))

def evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalAdjudicative none none "tenant" .preconditions false none), (optLe inp.depositWon.toOptionInt (lookupTableOptInt table_HL_DEC_SUPER_PRIORITY inp.anchorDate_earliestMortgageDate [("region", inp.region.toOptionString)] "maxDepositWon" none))])

def evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalAdjudicative none none "tenant" .exceptions false none)

def evalAdjudicative_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2023 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2023 inp))

def evalBurdenActive_RULE_HL_DEC_10_11_2023 (inp : Input_RULE_HL_DEC_10_11_2023) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2023 inp) (evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2023 inp)

/-- RULE-HL-DEC-10-11-2021 (제10조·제11조 (2021.5.11. 시행)): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_HL_DEC_10_11_2021 where
  anchorDate_earliestMortgageDate : Date := { year := 1970, month := 1, day := 1 }
  depositWon : NullableInt := .missing
  hasOpposingPowerBeforeAuctionReg : EpistemicInput := .omitted
  region : StringFactInput := .omitted
  subsequentToLeaseholdRegOrder : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalEpistemic none), (optLe inp.depositWon.toOptionInt (lookupTableOptInt table_HL_DEC_SUPER_PRIORITY inp.anchorDate_earliestMortgageDate [("region", inp.region.toOptionString)] "maxDepositWon" none))])

def evalExceptionsEpistemic_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalEpistemic none)

def evalEpistemic_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_HL_DEC_10_11_2021 inp) (k3Not (evalExceptionsEpistemic_RULE_HL_DEC_10_11_2021 inp))

def evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  (k3And [(inp.hasOpposingPowerBeforeAuctionReg.evalAdjudicative none none "tenant" .preconditions false none), (optLe inp.depositWon.toOptionInt (lookupTableOptInt table_HL_DEC_SUPER_PRIORITY inp.anchorDate_earliestMortgageDate [("region", inp.region.toOptionString)] "maxDepositWon" none))])

def evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  (inp.subsequentToLeaseholdRegOrder.evalAdjudicative none none "tenant" .exceptions false none)

def evalAdjudicative_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2021 inp) (k3Not (evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2021 inp))

def evalBurdenActive_RULE_HL_DEC_10_11_2021 (inp : Input_RULE_HL_DEC_10_11_2021) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_HL_DEC_10_11_2021 inp) (evalExceptionsAdjudicative_RULE_HL_DEC_10_11_2021 inp)

/-! ## 6. Auto-Generated Kernel Verification Theorems -/

theorem generated_rules_count : allRules.length = 2 := rfl

theorem generated_source_spans_count : allSourceSpans.length = 2 := rfl

theorem all_rules_hohfeld_correlative_involution :
    allRules.all (fun r => r.effect.correlative.correlative == r.effect) = true := by
  decide

theorem all_rules_hohfeld_opposite_involution :
    allRules.all (fun r => r.effect.opposite.opposite == r.effect) = true := by
  decide

end LexKernel.Generated.HousingLeaseDecree
