import LexKernel.Semantics.CompiledSafety

/-! Precision across recompilation of a selected statutory program. The
    hypotheses compare only guard selection and the atomic observations the
    selected branches read. No compiled condition or rule equality is assumed. -/

namespace LexKernel.Program
open Semantics

abbrev Refines := ApproxResult.infoLe ApproxBool.le

def factReading (c : Case) (k : String) (std : Option ProofStandard) : Truth3 :=
  match evidence c k with
  | none => .tUnknown
  | some e => e.resolvesTo3Opt std

/-- Only active occurrences impose obligations. A change in the winning guard
    is a change of evidence policy, not an information refinement. -/
def Observations (p : Program) (c d : Case) : ConditionExpr → Prop
  | .fact k _ std _ _ _ => (factReading c k std).infoLe (factReading d k std) = true
  | .temporal t => (optBoolToTruth3 (t.holds c.timeline)).infoLe
      (optBoolToTruth3 (t.holds d.timeline)) = true
  | .absent k => (c.absent k).infoLe (d.absent k) = true
  | .cmp op a b => Refines (compareAmounts op (a.eval c p.tables) (b.eval c p.tables))
      (compareAmounts op (a.eval d p.tables) (b.eval d p.tables))
  | .slot s => Refines ((p.environment c).slotVal s.id) ((p.environment d).slotVal s.id)
  | .judgment _ | .normValid _ | .supportedBy _ _ => True
  | .neg a | .clause _ a => p.Observations c d a
  | .both a b | .either a b => p.Observations c d a ∧ p.Observations c d b
  | .guarded ks a b =>
    guardSelected c ks a = guardSelected d ks a ∧
      if guardSelected c ks a then p.Observations c d a else p.Observations c d b

structure Compatible (p : Program) (c d : Case) : Prop where
  procedure : c.procedure = d.procedure
  stipulated : (p.environment c).stipulated = (p.environment d).stipulated
  pre : ∀ r ∈ p.rules, p.Observations c d r.pre
  exc : ∀ r ∈ p.rules, ∀ e, r.exc = some e → p.Observations c d e

variable (p : Program) (c d : Case)

private abbrev ir (p : Program) (c : Case) := p.compile c .epistemic

private theorem invalidates_eq (i : Nat) (xs : List Bool) :
    ruleInvalidated (ir p c) i xs = ruleInvalidated (ir p d) i xs := by
  simp only [ruleInvalidated, ir, compile, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem defeated_eq (i : Nat) (xs : List Bool) :
    ruleDefeatedBy (ir p c) i xs = ruleDefeatedBy (ir p d) i xs := by
  simp only [ruleDefeatedBy, ir, compile, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem rebutted_eq (i rank : Nat) (xs : List Bool) :
    judgmentRebuttedAtRank (ir p c) i rank xs = judgmentRebuttedAtRank (ir p d) i rank xs := by
  simp only [judgmentRebuttedAtRank, ir, compile, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext k
  cases p.rules[k]? <;> rfl

private theorem ok_refines {v w : Truth3} (h : v.infoLe w = true) :
    Refines (.ok v) (.ok w) := by
  refine ⟨fun h => h, fun _ hv => ?_⟩
  cases hv
  exact ⟨_, rfl, h⟩

private def atBounds (p : Program) (c : Case) (who : String)
    (x y : List Bool) (n : Bool) (e : ConditionExpr) :=
  evalCondPolarity (ir p c) (p.environment c) .epistemic who n x y
    (p.lower c .epistemic who n e)

private theorem lower_refines (who : String) (x y : List Bool) (n : Bool)
    (e : ConditionExpr) (h : p.Observations c d e) :
    Refines (atBounds p c who x y n e) (atBounds p d who x y n e) := by
  induction e generalizing n with
  | fact =>
    simp only [atBounds, lower, eval_observation]
    apply ok_refines
    simpa only [Observations, factReading] using h
  | temporal | absent => exact ok_refines h
  | cmp => simp only [atBounds, lower, eval_observation]; exact h
  | slot s => cases s <;> exact h
  | supportedBy id k =>
    simp only [atBounds, lower]
    split
    · exact ApproxResult.infoLe_refl truth3_infoLe_refl _
    · simp only [evalCondPolarity, evalAtomPolarity, ir, compile, List.length_map]
      exact ApproxResult.infoLe_refl truth3_infoLe_refl _
  | judgment =>
    simp only [atBounds, lower, evalCondPolarity, evalAtomPolarity, ir, compile, List.length_map]
    exact ApproxResult.infoLe_refl truth3_infoLe_refl _
  | normValid id =>
    simp only [atBounds, lower, validityAtom]
    split
    · simp only [evalCondPolarity, evalAtomPolarity, invalidates_eq p c d]
      simp only [ir, compile, List.length_map]
      exact ApproxResult.infoLe_refl truth3_infoLe_refl _
    · exact ApproxResult.infoLe_refl truth3_infoLe_refl _
  | neg _ ih =>
    simp only [atBounds, lower, eval_cNot]
    exact abNot_info_monotone (ih _ h)
  | both _ _ ha hb =>
    rw [Observations] at h
    simp only [atBounds, lower, eval_cAnd]
    exact abAnd_info_monotone (ha _ h.1) (hb _ h.2)
  | either _ _ ha hb =>
    rw [Observations] at h
    simp only [atBounds, lower, eval_cOr]
    exact abOr_info_monotone (ha _ h.1) (hb _ h.2)
  | clause _ _ ih => exact ih n h
  | guarded ks a b ha hb =>
    rw [Observations] at h
    obtain ⟨eq, h⟩ := h
    have branch (z : Case) : atBounds p z who x y n (.guarded ks a b) =
        if guardSelected z ks a then atBounds p z who x y n a else atBounds p z who x y n b := by
      simp only [atBounds, lower, guardSelected]
      exact apply_ite (evalCondPolarity _ _ _ _ _ _ _) _ _ _
    rw [branch, branch, ← eq]
    split at h <;> rename_i cond
    · rw [if_pos cond, if_pos cond]; exact ha n h
    · rw [if_neg cond, if_neg cond]; exact hb n h



private def Tighter (upper a b : Bool) : Prop :=
  if upper then b = true → a = true else a = true → b = true

private theorem tighter_and {u a b e f : Bool}
    (h : Tighter u a b) (j : Tighter u e f) : Tighter u (a && e) (b && f) := by
  cases u <;> simp only [Tighter, Bool.and_eq_true, Bool.false_eq_true, ↓reduceIte] at *
  all_goals exact fun h' => ⟨h h'.1, j h'.2⟩

private theorem unchanged (u a : Bool) : Tighter u a a := by
  cases u <;> exact fun h => h

private theorem nonempty (who : String) (x y : List Bool) (b : Bool) (e : ConditionExpr) :
    (atBounds p c who x y b e).nonEmpty :=
  evalCondPolarity_nonEmpty _ _ (p.environment_wf c) _ _ _ _ _ (p.lower_wf c _ _ _ _) _

private def body (p : Program) (c : Case) (u : Bool) (x y : List Bool) (r : StatutoryRule) :=
  let pre := atBounds p c r.proponent x y false r.pre
  (if u then canBeTrue pre else isDefTrue pre) &&
    match r.exc with
    | none => true
    | some e =>
      let exc := atBounds p c r.proponent x y true e
      if u then canBeFalse exc else isDefFalse exc

private theorem body_refines (h : p.Compatible c d) (u : Bool) (x y : List Bool)
    (r : StatutoryRule) (hr : r ∈ p.rules) :
    Tighter u (body p c u x y r) (body p d u x y r) := by
  unfold body
  apply tighter_and
  · have le := lower_refines p c d r.proponent x y false r.pre (h.pre r hr)
    cases u
    · exact infoLe_isDefTrue le (nonempty p d _ _ _ _ _)
    · exact infoLe_canBeTrue le
  · cases he : r.exc with
    | none => exact unchanged _ _
    | some e =>
      have le := lower_refines p c d r.proponent x y true e (h.exc r hr e he)
      cases u
      · exact infoLe_isDefFalse le (nonempty p d _ _ _ _ _)
      · exact infoLe_canBeFalse le

private def supported (q : CoreProgram) (x y : List Bool) (j : Nat) : Bool :=
  (List.range q.rules.length).any (fun i =>
    match q.rules[i]? with
    | none => false
    | some r => getBool x i && r.conclusions.contains j &&
        !judgmentRebuttedAtRank q j r.rankLevel y)

private theorem supported_eq (x y : List Bool) (j : Nat) :
    supported (ir p c) x y j = supported (ir p d) x y j := by
  simp only [supported, rebutted_eq p c d]
  simp only [ir, compile, List.length_map, List.getElem?_map]
  apply congrArg (List.any _)
  funext i
  cases p.rules[i]? <;> rfl


private def gate (q : CoreProgram) (env : CaseEnv) (u : Bool)
    (x y : List Bool) (j : Nat) : Bool :=
  match env.stipulated j with
  | none => supported q x y j
  | some v =>
    (if u then canBeTrue v else isDefTrue v) &&
      (!judgmentRebuttedAtRank q j 0 y || supported q x y j)

private theorem rule_count : (ir p c).rules.length = p.rules.length := by
  simp only [ir, compile, List.length_map]

private theorem size_eq :
    (ir p c).rules.length + (ir p c).judgments.length =
      (ir p d).rules.length + (ir p d).judgments.length := by
  simp only [ir, compile, List.length_map]

private theorem step_refines (h : p.Compatible c d) (u : Bool) (x y : List Bool)
    (i : Nat) (hi : i < (ir p c).rules.length + (ir p c).judgments.length) :
    Tighter u (getBool (stepProgram (ir p c) (p.environment c) .epistemic u x y) i)
      (getBool (stepProgram (ir p d) (p.environment d) .epistemic u x y) i) := by
  have hd := hi
  rw [size_eq p c d] at hd
  unfold stepProgram
  rw [getBool_mkBoolList _ _ i hi, getBool_mkBoolList _ _ i hd]
  dsimp only
  by_cases hr : i < p.rules.length
  · rw [if_pos (by rwa [rule_count]), if_pos (by rwa [rule_count])]
    simp only [defeated_eq p c d]
    simp only [ir, compile, List.getElem?_map]
    cases found : p.rules[i]? with
    | none => exact unchanged _ _
    | some r =>
      have mem : r ∈ p.rules := by
        obtain ⟨_, he⟩ := List.getElem?_eq_some_iff.mp found
        rw [← he]
        exact List.getElem_mem _
      have refined := body_refines p c d h u x y r mem
      simp only [Option.map, ruleBodyActive, found]
      apply tighter_and _ (unchanged _ _)
      unfold body at refined
      cases he : r.exc <;> rw [he] at refined <;> exact refined
  · rw [if_neg (by rwa [rule_count]), if_neg (by rwa [rule_count])]
    change Tighter u (gate (ir p c) (p.environment c) u x y (i - (ir p c).rules.length))
      (gate (ir p d) (p.environment d) u x y (i - (ir p d).rules.length))
    simp only [rule_count, gate, h.stipulated, supported_eq p c d, rebutted_eq p c d]
    exact unchanged _ _

/-- Actual independent compilations. Both acceptance and support-path bits
    are covered. Adjudication and civil closure are outside this theorem. -/
theorem recompilation_precision (h : p.Compatible c d) :
    let a := (p.decideSnapshot c).epistemic
    let b := (p.decideSnapshot d).epistemic
    let N := (p.compile c .epistemic).rules.length + (p.compile c .epistemic).judgments.length
    stateLe N a.lower b.lower ∧ stateLe N b.upper a.upper :=
  refWfsLoop_precision_compare _ _ (p.compile_wf c .epistemic) (p.compile_wf d .epistemic)
    (size_eq p d c) _ _ (p.environment_wf c) (p.environment_wf d) _ _
    (step_refines p c d h false) (step_refines p c d h true)

private theorem pointwise {a b : RefEvalResult} {N : Nat}
    (h : stateLe N a.lower b.lower ∧ stateLe N b.upper a.upper)
    (consistent : stateLe N b.lower b.upper) (i : Nat) (hi : i < N) :
    (a.ruleTruth i).infoLe (b.ruleTruth i) = true := by
  have lo := h.1 i hi
  have up := h.2 i hi
  have ok := consistent i hi
  unfold RefEvalResult.ruleTruth
  cases ha : getBool a.lower i <;> cases hb : getBool a.upper i <;>
    cases hc : getBool b.lower i <;> cases hd : getBool b.upper i <;>
    simp_all [Truth3.infoLe]

/-- Query the two decisions using their own compiled indices. A definite
    rule or judgment must retain its exact truth value. -/
theorem recompilation_truth (h : p.Compatible c d) :
    let a := (p.decideSnapshot c).epistemic
    let b := (p.decideSnapshot d).epistemic
    let q := p.compile c .epistemic
    let r := p.compile d .epistemic
    (∀ i, i < q.rules.length → (a.ruleTruth i).infoLe (b.ruleTruth i) = true) ∧
    (∀ i, i < q.judgments.length →
      (a.judgmentTruth q i).infoLe (b.judgmentTruth r i) = true) := by
  have cons := (p.compiled_convergence d .epistemic).1
  rw [show (p.compile d .epistemic).rules.length + (p.compile d .epistemic).judgments.length =
      (ir p c).rules.length + (ir p c).judgments.length from size_eq p d c] at cons
  have all := pointwise (p.recompilation_precision c d h) cons
  have len : (p.compile d .epistemic).rules.length = (p.compile c .epistemic).rules.length :=
    (rule_count p d).trans (rule_count p c).symm
  constructor
  · intro i hi
    exact all i (Nat.lt_of_lt_of_le hi (Nat.le_add_right _ _))
  · intro i hi
    unfold RefEvalResult.judgmentTruth
    rw [len]
    exact all _ (Nat.add_lt_add_left hi _)

namespace GuardExample

private def rule : StatutoryRule where
  id := "r"
  title := "two observations"
  source := ⟨"test","1",⟨2026,1,1⟩,none,"test"⟩
  proponent := "A"
  pre := .guarded ["x","y"] (.both (.fact "x" "x") (.fact "y" "y"))
    (.fact "summary" "summary")
  primary := .institution "j" []

private def program : Program := {rules := [rule], keys := [rule.primary], tables := []}

private def scenario (x y : Bool) : Case where
  timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
  fact k := if k == "summary" || (k == "x" && x) || (k == "y" && y) then
      some (.flag true) else none
  slot _ := none

private def status (x y : Bool) := (program.decideSnapshot (scenario x y)).epistemic.ruleTruth 0

theorem guard_switch_can_retract :
    status false false = .tTrue ∧ status true false = .tUnknown ∧ status true true = .tTrue := by
  decide

theorem same_branch_refines :
    program.Compatible (scenario true false) (scenario true true) := by
  refine ⟨rfl,rfl,?_,?_⟩
  · intro r hr
    obtain rfl := List.mem_singleton.mp hr
    exact ⟨rfl, show program.Observations _ _ (.fact "x" "x") ∧
      program.Observations _ _ (.fact "y" "y") from ⟨rfl,rfl⟩⟩
  · intro r hr e he
    obtain rfl := List.mem_singleton.mp hr
    contradiction

theorem switched_branch_incompatible :
    ¬ program.Compatible (scenario false false) (scenario true false) := by
  intro h
  have obs := h.pre rule (List.mem_singleton.mpr rfl)
  have impossible : false = true := obs.1
  contradiction

end GuardExample
end LexKernel.Program
