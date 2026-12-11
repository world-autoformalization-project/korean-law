import LexKernel.Core
import LexKernel.Semantics.Approx

/-!
# LexKernel.Generated.CivilCode — AUTO-GENERATED FROM PLANE 1 NORMATIVE IR

Statute: 민법 (제3편 채권 제2장 제7절 임대차) (`KR-LAW-CIVIL-CODE`, slug: `civil_code`)
DO NOT EDIT MANUALLY. Regenerate via LexKernel Codegen Projector (`projectToLean4`).
-/

namespace LexKernel.Generated.CivilCode

open LexKernel
open LexKernel.Semantics

/-! ## 1. Verbatim Source Spans (SHA-256 Locked) -/

def src_CIVIL_ART_618 : SourceSpan := {
  statuteId     := "KR-LAW-CIVIL-CODE"
  articlePath   := "제3편 제2장 제7절 제618조 (임대차의 의의)"
  effectiveFrom := { year := 1960, month := 1, day := 1 }
  effectiveTo   := none
  verbatimHash  := "d36c1904fe6683d2a9ce487617cb64da31c674b9a1c4f64c8244d036b38604f8"
}

def allSourceSpans : List SourceSpan := [src_CIVIL_ART_618]

/-! ## 2. Plane 1 Empty Statutory Slots -/

/-! ## 4. Atomic Statutory Rules -/

/-- 제3편 제2장 제7절 제618조 (임대차의 의의): 민법 일반 임대차의 의의 및 성립 효력 -/
def rule_RULE_CIVIL_618 : StatutoryRule String String := {
  id              := "RULE-CIVIL-618"
  title           := "민법 일반 임대차의 의의 및 성립 효력"
  rank            := .statute
  regime          := .civilFlexible
  source          := src_CIVIL_ART_618
  delegatedFrom   := none
  mandatory       := false
  listNature      := none
  mutatisMutandis := none
  overrides       := []
  slots           := []
  effect          := .claim "tenant" "landlord" "do:use_and_profit_leased_property"
  validityEffect  := some .valid
}

def allRules : List (StatutoryRule String String) := [rule_RULE_CIVIL_618]

/-! ## 5b. Projected 4-Layer Rule Evaluators (End-to-End Rule Semantics) -/

/-- RULE-CIVIL-618 (제3편 제2장 제7절 제618조 (임대차의 의의)): Projected 4-Layer Rule Input (proponent: tenant) -/
structure Input_RULE_CIVIL_618 where
  agreedRentPayment : EpistemicInput := .omitted
  agreedUseAndProfit : EpistemicInput := .omitted
  deriving Repr, DecidableEq

def evalPreconditionsEpistemic_RULE_CIVIL_618 (inp : Input_RULE_CIVIL_618) : Truth3 :=
  (k3And [(inp.agreedUseAndProfit.evalEpistemic none), (inp.agreedRentPayment.evalEpistemic none)])

def evalExceptionsEpistemic_RULE_CIVIL_618 (_ : Input_RULE_CIVIL_618) : Truth3 :=
  .tFalse

def evalEpistemic_RULE_CIVIL_618 (inp : Input_RULE_CIVIL_618) : Truth3 :=
  k3And2 (evalPreconditionsEpistemic_RULE_CIVIL_618 inp) (k3Not (evalExceptionsEpistemic_RULE_CIVIL_618 inp))

def evalPreconditionsAdjudicative_RULE_CIVIL_618 (inp : Input_RULE_CIVIL_618) : Truth3 :=
  (k3And [(inp.agreedUseAndProfit.evalAdjudicative none none "tenant" .preconditions false none), (inp.agreedRentPayment.evalAdjudicative none none "tenant" .preconditions false none)])

def evalExceptionsAdjudicative_RULE_CIVIL_618 (_ : Input_RULE_CIVIL_618) : Truth3 :=
  .tFalse

def evalAdjudicative_RULE_CIVIL_618 (inp : Input_RULE_CIVIL_618) : Truth3 :=
  k3And2 (evalPreconditionsAdjudicative_RULE_CIVIL_618 inp) (k3Not (evalExceptionsAdjudicative_RULE_CIVIL_618 inp))

def evalBurdenActive_RULE_CIVIL_618 (inp : Input_RULE_CIVIL_618) : Bool :=
  isBurdenActive (evalPreconditionsAdjudicative_RULE_CIVIL_618 inp) (evalExceptionsAdjudicative_RULE_CIVIL_618 inp)

/-! ## 6. Auto-Generated Kernel Verification Theorems -/

theorem generated_rules_count : allRules.length = 1 := rfl

theorem generated_source_spans_count : allSourceSpans.length = 1 := rfl

theorem all_rules_hohfeld_correlative_involution :
    allRules.all (fun r => r.effect.correlative.correlative == r.effect) = true := by
  decide

theorem all_rules_hohfeld_opposite_involution :
    allRules.all (fun r => r.effect.opposite.opposite == r.effect) = true := by
  decide

end LexKernel.Generated.CivilCode
