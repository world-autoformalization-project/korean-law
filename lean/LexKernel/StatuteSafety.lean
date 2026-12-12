import LexKernel.Theorems

namespace LexKernel
open Semantics Laws.Statutes.HousingLease Laws.Decrees.HousingLeaseDecree

/-- Body of an actual compiled row, before other rules can defeat it.
    The two state vectors may be any pair of WFS bounds. -/
def Program.compiledBody (p : Program) (c : Case) (i : Nat) (l : EvalLayer)
    (upper : Bool) (pos neg : List Bool) : Bool :=
  let prog := p.compile c l
  (prog.rules[i]?.map fun r =>
    ruleBodyActive prog (p.environment c) l upper r pos neg).getD false

private theorem possible_and {a b : ApproxResult ApproxBool}
    (h : canBeTrue (abAnd a b) = true) :
    canBeTrue a = true ∧ canBeTrue b = true := by
  rcases a with ⟨_|⟨_ | _ | _⟩,ea⟩ <;> rcases b with ⟨_|⟨_ | _ | _⟩,eb⟩ <;>
    cases ea <;> cases eb <;> revert h <;> decide

private theorem possible_or_false {a b : ApproxResult ApproxBool}
    (h : canBeFalse (abOr a b) = true) :
    canBeFalse a = true ∧ canBeFalse b = true := by
  rcases a with ⟨_|⟨_ | _ | _⟩,ea⟩ <;> rcases b with ⟨_|⟨_ | _ | _⟩,eb⟩ <;>
    cases ea <;> cases eb <;> revert h <;> decide

variable {p : Program} {c : Case} {i : Nat} {l : EvalLayer} {pos neg : List Bool}

theorem renewal_window_cannot_be_bypassed
    (row : p.rules[i]? = some RULE_HL_6_3_1)
    (dates : ["leaseExpiryDate","renewalDemandDate"].any c.present = true)
    (outside : (TemporalEffect.window "leaseExpiryDate" "renewalDemandDate" 6 2).holds
      c.timeline = some false) :
    p.compiledBody c i l true pos neg = false := by
  apply Bool.eq_false_iff.mpr
  intro h
  simp only [Program.compiledBody, Program.compile, List.getElem?_map, row, Option.map,
    Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true] at h
  have pre := h.1
  simp only [RULE_HL_6_3_1, Program.lower, Program.guardSelected, dates, Bool.or_true, ↓reduceIte,
    eval_cAnd, eval_cOr, evalCondPolarity, abAnd_true, neg_twice,
    Bool.not_not, deMorgan_exact, outside] at pre
  have bad := (possible_and pre).1
  contradiction

/-- With a supplied expiry, the coarse notice branch cannot establish an
    implied renewal until the first day after that expiry. -/
theorem implied_renewal_after_expiry (d : Date)
    (row : p.rules[i]? = some RULE_HL_6_1)
    (expiry : c.timeline.event "leaseExpiryDate" = some d)
    (active : p.compiledBody c i l true pos neg = true) :
    d.lt c.timeline.asOf = true := by
  have present : ["leaseExpiryDate"].any c.present = true := by simp [Case.present, expiry]
  simp only [Program.compiledBody, Program.compile, List.getElem?_map, row, Option.map,
    Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true] at active
  have pre := active.1
  simp only [RULE_HL_6_1, Program.lower, Program.guardSelected, present, Bool.or_true, ↓reduceIte,
    eval_cAnd, eval_cOr, evalCondPolarity, abAnd_true, neg_twice,
    Bool.not_not, deMorgan_exact] at pre
  have h := (possible_and pre).1
  simp [TemporalEffect.holds, expiry] at h
  cases a : d.lt c.timeline.asOf <;> simp [a] at h ⊢
  contradiction

/-- The occurrence-level constitutive burden in both application and order
    survives any caller-provided bearer and any proof standard. -/
theorem unproven_cause_blocks_registration (who : String) (std : ProofStandard)
    (row : p.rules[i]? = some RULE_HL_3_3_1_ORDER ∨ p.rules[i]? = some RULE_HL_3_3_1_APPLY)
    (cause : c.fact "causePrimaFacieShown" = some (.evidence (.unproven who std)))
    (layer : l = .adjudicative ∨ l = .pleadingClosure) :
    p.compiledBody c i l true pos neg = false := by
  apply Bool.eq_false_iff.mpr
  intro h
  rcases row with r|r <;>
    simp only [Program.compiledBody, Program.compile, List.getElem?_map, r, Option.map,
      Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true] at h
  · have pre := h.1
    simp only [RULE_HL_3_3_1_ORDER, Program.lower, eval_cAnd, eval_cOr,
      evalCondPolarity, abAnd_true, neg_twice, Bool.not_not, deMorgan_exact, evidence, cause] at pre
    have bad := (possible_and pre).2
    rcases layer with rfl|rfl <;> contradiction
  · have pre := h.1
    simp only [RULE_HL_3_3_1_APPLY, Program.lower, eval_cAnd, eval_cOr,
      evalCondPolarity, abAnd_true, neg_twice, Bool.not_not, deMorgan_exact, evidence, cause] at pre
    have bad := (possible_and (possible_and pre).2).2
    rcases layer with rfl|rfl <;> contradiction

theorem later_tenant_blocked_by_both_decrees
    (row : p.rules[i]? = some RULE_HL_DEC_10_11_2021 ∨ p.rules[i]? = some RULE_HL_DEC_10_11_2023)
    (later : c.fact "subsequentToLeaseholdRegOrder" = some (.flag true)) :
    p.compiledBody c i l true pos neg = false := by
  apply Bool.eq_false_iff.mpr
  intro h
  have old : RULE_HL_DEC_10_11_2021.exc = some (사실 "subsequentToLeaseholdRegOrder"
      "제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제") := rfl
  have new : RULE_HL_DEC_10_11_2023.exc = RULE_HL_DEC_10_11_2021.exc := rfl
  rcases row with r|r <;> cases l <;>
    simp only [Program.compiledBody, Program.compile, List.getElem?_map, r, Option.map,
      Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true, new, old,
      Program.lower, eval_cAnd, eval_cOr,
      evalCondPolarity, abAnd_true, neg_twice, Bool.not_not, deMorgan_exact, evidence, later] at h <;>
    have bad := h.2 <;> contradiction

theorem renewal_limit_and_arrears (u m : Int)
    (row : p.rules[i]? = some RULE_HL_6_3_1)
    (used : c.fact "renewalUsedCount" = some (.number u))
    (owed : c.fact "overdueRentMonths" = some (.number m))
    (active : p.compiledBody c i l true pos neg = true) :
    u < 1 ∧ m < 2 := by
  simp only [Program.compiledBody, Program.compile, List.getElem?_map, row, Option.map,
    Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true] at active
  constructor
  · have pre := active.1
    simp only [RULE_HL_6_3_1, Program.lower, eval_cAnd, eval_cOr,
      evalCondPolarity, abAnd_true, neg_twice, Bool.not_not, deMorgan_exact] at pre
    have count := (possible_and (possible_and pre).2).1
    by_cases h : 1 ≤ u
    · simp [compareAmounts, ValueExpr.eval, used, amount, aiLt, aiLe, ApproxResult.ok,
        ApproxInt.exact, h] at count
      contradiction
    · omega
  · have exc := active.2
    cases l <;>
      simp only [RULE_HL_6_3_1, Option.map, Program.lower, eval_cAnd, eval_cOr,
      evalCondPolarity, abAnd_true, neg_twice, Bool.not_not, deMorgan_exact] at exc
    all_goals
      have months := (possible_or_false exc).1
      by_cases h : 2 ≤ m
      · simp [compareAmounts, ValueExpr.eval, owed, amount, aiGe, aiLe, ApproxResult.ok,
          ApproxInt.exact, h] at months
        contradiction
      · omega

private theorem explicit_unproven {s : Slot} {who : String} {std : ProofStandard}
    (member : ConditionExpr.slot s ∈ p.rules.flatMap StatutoryRule.leaves)
    (input : c.slot s.id = some (.unproven who std)) :
    (p.environment c).slotVal s.id = .ok .tUnknown ∧
    (p.environment c).slotExplicitUnproven s.id = true := by
  let slots := (p.rules.flatMap StatutoryRule.leaves).filterMap (fun | .slot a => some a | _ => none)
  have lookup : (slots.find? (·.id == s.id)).isSome := by
    apply List.find?_isSome.mpr
    exact ⟨s, List.mem_filterMap.mpr ⟨.slot s,member,rfl⟩, by simp⟩
  cases found : slots.find? (·.id == s.id) with
  | none => rw [found] at lookup; contradiction
  | some a =>
    let value := fun (x : Option Slot) => do
      let d ← x
      return (← c.slot s.id).resolvesTo3Opt (some d.standard)
    change ApproxResult.ok ((value (slots.find? (·.id == s.id))).getD .tUnknown) = _ ∧
      (value (slots.find? (·.id == s.id)) == some .tUnknown) = true
    rw [found]
    simp only [value, input]
    exact ⟨rfl,rfl⟩

/-- Explicit failure of proof on the two statutory slots leaves the evidence
    unresolved. The tenant prevails on the body in both procedural layers.
    An independent rule may still defeat the claim. -/
theorem renewal_unproven_defenses
    (row : p.rules[i]? = some RULE_HL_6_3_1)
    (dates : ["leaseExpiryDate","renewalDemandDate"].any c.present = true)
    (window : (TemporalEffect.window "leaseExpiryDate" "renewalDemandDate" 6 2).holds
      c.timeline = some true)
    (u m : Int) (hu : u < 1) (hm : m < 2)
    (used : c.fact "renewalUsedCount" = some (.number u))
    (owed : c.fact "overdueRentMonths" = some (.number m))
    (demand : c.fact "tenantDemandedRenewal" = some (.flag true))
    (fraud : c.fact "fraudulentLease" = some (.flag false))
    (comp : c.fact "agreedCompensation" = some (.flag false))
    (sub : c.fact "unauthorizedSublease" = some (.flag false))
    (damage : c.fact "grossNegligenceDamage" = some (.flag false))
    (lost : c.fact "housingDestroyed" = some (.flag false))
    (demolition : c.fact "demolitionOrReconstruction" = some (.flag false))
    (b1 b2 : String) (s1 s2 : ProofStandard)
    (residence : c.slot HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE.id = some (.unproven b1 s1))
    (serious : c.slot HL_SLOT_6_3_1_9_SERIOUS_REASON.id = some (.unproven b2 s2)) :
    p.compiledBody c i .epistemic false pos neg = false ∧
    p.compiledBody c i .epistemic true pos neg = true ∧
    p.compiledBody c i .adjudicative false pos neg = true ∧
    p.compiledBody c i .pleadingClosure false pos neg = true := by
  have inProgram := List.getElem?_mem row
  obtain ⟨v1,e1⟩ := explicit_unproven (p := p)
    (List.mem_flatMap.mpr ⟨_, inProgram, by simp [StatutoryRule.leaves, RULE_HL_6_3_1, ConditionExpr.leaves]⟩) residence
  obtain ⟨v2,e2⟩ := explicit_unproven (p := p)
    (List.mem_flatMap.mpr ⟨_, inProgram, by simp [StatutoryRule.leaves, RULE_HL_6_3_1, ConditionExpr.leaves]⟩) serious
  have count : aiLt (amount u) (amount 1) = .ok .tTrue := by
    simp [aiLt, aiLe, amount, ApproxResult.ok, ApproxInt.exact, hu, show ¬ 1 ≤ u by omega]
    rfl
  have months : aiGe (amount m) (amount 2) = .ok .tFalse := by
    simp [aiGe, aiLe, amount, ApproxResult.ok, ApproxInt.exact, hm, show ¬ 2 ≤ m by omega]
  simp only [Program.compiledBody, Program.compile, List.getElem?_map, row, Option.map,
    Option.getD_some, ruleBodyActive, RULE_HL_6_3_1, Program.lower, Program.guardSelected, dates, Bool.or_true, ↓reduceIte,
    eval_cAnd, eval_cOr, evalCondPolarity, abAnd_true, neg_twice,
    Bool.not_not, deMorgan_exact, evalAtomPolarity, window, compareAmounts, ValueExpr.eval, used, owed,
    count, months, evidence, demand, fraud, comp, sub, damage, lost, demolition, v1, e1, v2, e2]
  exact ⟨rfl,rfl,rfl,rfl⟩

private theorem certain_and {a b : ApproxResult ApproxBool}
    (h : isDefTrue (abAnd a b) = true) :
    isDefTrue a = true ∧ isDefTrue b = true := by
  rcases a with ⟨_|⟨_ | _ | _⟩,ea⟩ <;> rcases b with ⟨_|⟨_ | _ | _⟩,eb⟩ <;>
    cases ea <;> cases eb <;> revert h <;> decide

private theorem certain_or_false {a b : ApproxResult ApproxBool}
    (h : isDefFalse (abOr a b) = true) :
    isDefFalse a = true ∧ isDefFalse b = true := by
  rcases a with ⟨_|⟨_ | _ | _⟩,ea⟩ <;> rcases b with ⟨_|⟨_ | _ | _⟩,eb⟩ <;>
    cases ea <;> cases eb <;> revert h <;> decide

/-- Mere possibility allows missing facts. Epistemic certainty requires a
    demand and actual numeric inputs for both prior use and arrears. -/
theorem renewal_requires_demand_and_counts
    (row : p.rules[i]? = some RULE_HL_6_3_1)
    (active : p.compiledBody c i .epistemic false pos neg = true) :
    (∃ e, evidence c "tenantDemandedRenewal" = some e ∧ e.resolvesTo3Opt none = .tTrue) ∧
    (∃ u, c.fact "renewalUsedCount" = some (.number u) ∧ u < 1) ∧
    (∃ m, c.fact "overdueRentMonths" = some (.number m) ∧ m < 2) := by
  simp only [Program.compiledBody, Program.compile, List.getElem?_map, row, Option.map,
    Option.getD_some, ruleBodyActive, ↓reduceIte, Bool.and_eq_true, RULE_HL_6_3_1,
    Program.lower, eval_cAnd, eval_cOr, evalCondPolarity, abAnd_true, neg_twice,
    Bool.not_not, deMorgan_exact] at active
  obtain ⟨count,demand⟩ := certain_and (certain_and active.1).2
  have months := (certain_or_false active.2).1
  refine ⟨?_,?_,?_⟩
  · cases he : evidence c "tenantDemandedRenewal" with
    | none => rw [he] at demand; contradiction
    | some e =>
      refine ⟨e,rfl,?_⟩
      rw [he] at demand
      change isDefTrue (.ok (e.resolvesTo3Opt none)) = true at demand
      cases hv : e.resolvesTo3Opt none <;> rw [hv] at demand <;> first | rfl | contradiction
  · cases h : c.fact "renewalUsedCount" with
    | none => simp only [ValueExpr.eval, h] at count; contradiction
    | some v =>
      cases v <;> simp only [ValueExpr.eval, h] at count <;> try contradiction
      rename_i u
      refine ⟨u,rfl,?_⟩
      by_cases hu : 1 ≤ u
      · simp [compareAmounts, amount, aiLt, aiLe, ApproxResult.ok, ApproxInt.exact, hu] at count
        contradiction
      · omega
  · cases h : c.fact "overdueRentMonths" with
    | none => simp only [ValueExpr.eval, h] at months; contradiction
    | some v =>
      cases v <;> simp only [ValueExpr.eval, h] at months <;> try contradiction
      rename_i m
      refine ⟨m,rfl,?_⟩
      by_cases hm : 2 ≤ m
      · simp [compareAmounts, amount, aiGe, aiLe, ApproxResult.ok, ApproxInt.exact, hm] at months
        contradiction
      · omega

end LexKernel
