import LexKernel.Theorems

namespace LexKernel
open Semantics Laws.Statutes.HousingLease

private theorem and_parts {a b : ApproxResult ApproxBool}
    (h : approxBoolToTruth3 (abAnd a b) = .tTrue) :
    approxBoolToTruth3 a = .tTrue ∧ approxBoolToTruth3 b = .tTrue := by
  rcases a with ⟨_|⟨_ | _ | _⟩,ea⟩ <;> rcases b with ⟨_|⟨_ | _ | _⟩,eb⟩ <;>
    cases ea <;> cases eb <;> revert h <;> decide

/-- For every layer and every pair of WFS bounds, authoritative currency amounts
    force both caps even if an inconsistent percentage is also supplied. -/
theorem rent_precondition_safe (p : Program) (c : Case) (layer : EvalLayer)
    (pos neg : List Bool) (rent req bps : Int)
    (a : c.fact "currentRentWon" = some (.number rent))
    (b : c.fact "localOrdinanceCapBps" = some (.number bps))
    (d : c.fact "requestedRentWon" = some (.number req))
    (active : approxBoolToTruth3 (evalCondPolarity (p.compile c layer) (p.environment c)
        layer RULE_HL_7_1.proponent false pos neg
        (p.lower c layer RULE_HL_7_1.proponent false RULE_HL_7_1.pre)) = .tTrue) :
    rent ≤ req ∧ req ≤ rent + intFloorDiv rent 20 ∧ req ≤ rent + intFloorDiv (rent*bps) 10000 := by
  have present : ["currentRentWon","requestedRentWon"].any c.present = true := by
    simp [Case.present,a]
  simp only [RULE_HL_7_1, rentLimit, Program.lower, Program.guardSelected, present, ↓reduceIte, eval_cAnd, eval_observation, evalCondPolarity, abAnd_true, neg_twice, Bool.not_not] at active
  obtain ⟨ge,le⟩ := and_parts (and_parts (and_parts active).2).1
  simp only [compareAmounts, maximumRent, effectiveIncrease, statutoryIncrease, ValueExpr.eval,
    Case.absent, a,b,d, amount, aiMul_exact, aiFdiv_exact_pos _ (↑(20 : Nat)) (by decide),
    aiFdiv_exact_pos _ 10000 (by decide), aiIf, aiMin_exact, aiAdd_exact] at ge le
  have minL := intMin_le_left (intFloorDiv rent 20) (intFloorDiv (rent * bps) 10000)
  have minR := intMin_le_right (intFloorDiv rent 20) (intFloorDiv (rent * bps) 10000)
  have h : req ≤ rent + intMin (intFloorDiv rent 20) (intFloorDiv (rent * bps) 10000) :=
    approxBoolToTruth3_aiLe_exact le
  exact ⟨approxBoolToTruth3_aiGe_exact ge,by omega,by omega⟩

theorem rent_cannot_bypass (p : Program) (c : Case) (layer : EvalLayer)
    (pos neg : List Bool) (rent req bps : Int)
    (a : c.fact "currentRentWon" = some (.number rent))
    (b : c.fact "localOrdinanceCapBps" = some (.number bps))
    (d : c.fact "requestedRentWon" = some (.number req))
    (tooHigh : req > rent + intFloorDiv rent 20 ∨ req > rent + intFloorDiv (rent*bps) 10000) :
    approxBoolToTruth3 (evalCondPolarity (p.compile c layer) (p.environment c)
      layer RULE_HL_7_1.proponent false pos neg
      (p.lower c layer RULE_HL_7_1.proponent false RULE_HL_7_1.pre)) ≠ .tTrue := by
  intro h
  obtain ⟨_,h₁,h₂⟩ := rent_precondition_safe p c layer pos neg rent req bps a b d h
  omega

end LexKernel
