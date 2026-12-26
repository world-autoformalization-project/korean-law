import LexKernel.Expressiveness

/-!
# Expressive boundary of executable conditions

No additional connective or evaluator. Tables are used at construction time.
For independent facts the representable error-free functions are exactly the
information-monotone ones. This result concerns outputs, not their provenance.
-/

namespace LexKernel.ExpressiveBoundary
open Semantics

variable {n : Nat}

def PreservesInfo (f : (Fin n → Truth3) → Truth3) : Prop :=
  ∀ ρ σ, (∀ i, (ρ i).infoLe (σ i) = true) → (f ρ).infoLe (f σ) = true

/-- The last disjunct lets the unknown branch specify less information than
    even two identical definite branches. It cannot override a known selector. -/
private def select (x t f u : CoreCond) : CoreCond :=
  ((x.cAnd t).cOr (x.cNot.cAnd f)).cOr
    ((u.cAnd (x.cOr f)).cAnd (x.cNot.cOr t))

private def pick (x t f u : Truth3) : Truth3 :=
  match x with
  | .tTrue => t
  | .tFalse => f
  | .tUnknown => u

private theorem select_table (x t f u : Truth3)
    (ht : u.infoLe t = true) (hf : u.infoLe f = true) :
    abOr (abOr (abAnd (.ok x) (.ok t)) (abAnd (abNot (.ok x)) (.ok f)))
      (abAnd (abAnd (.ok u) (abOr (.ok x) (.ok f))) (abOr (abNot (.ok x)) (.ok t))) =
        .ok (pick x t f u) := by
  cases u <;> cases t <;> cases f <;> first | contradiction | cases x <;> rfl

private def cons (x : Truth3) (xs : Fin n → Truth3) : Fin (n+1) → Truth3 :=
  Fin.cases x xs

private theorem cons_mono {x y : Truth3} {xs ys : Fin n → Truth3}
    (h : x.infoLe y = true) (hs : ∀ i, (xs i).infoLe (ys i) = true) :
    ∀ i, (cons x xs i).infoLe (cons y ys i) = true := by
  intro i
  cases i using Fin.cases with
  | zero => exact h
  | succ i => exact hs i

def synthesize : (n : Nat) → ((Fin n → Truth3) → Truth3) → (Fin n → CoreCond) → CoreCond
  | 0, f, _ => .cConst (.ok (f Fin.elim0))
  | n+1, f, xs =>
    let branch := fun v => synthesize n (fun vs => f (cons v vs)) (fun i => xs i.succ)
    select (xs 0) (branch .tTrue) (branch .tFalse) (branch .tUnknown)

/-- Substitution is valid for any conditions whose observations agree at both
    polarities of this iterate. In particular, epistemic fact leaves qualify. -/
theorem synthesize_correct (p : CoreProgram) (e : CaseEnv) (l : EvalLayer)
    (who : String) (pos neg : List Bool)
    (f : (Fin n → Truth3) → Truth3) (hf : PreservesInfo f)
    (xs : Fin n → CoreCond) (ρ : Fin n → Truth3)
    (reads : ∀ i b, evalCondPolarity p e l who b pos neg (xs i) = .ok (ρ i)) (b : Bool) :
    evalCondPolarity p e l who b pos neg (synthesize n f xs) = .ok (f ρ) := by
  induction n generalizing b with
  | zero =>
    have h : Fin.elim0 = ρ := funext fun i => Fin.elim0 i
    rw [synthesize, evalCondPolarity, h]
  | succ n ih =>
    let tail := fun i : Fin n => ρ i.succ
    have branch (v : Truth3) (q : Bool) :
        evalCondPolarity p e l who q pos neg
          (synthesize n (fun vs => f (cons v vs)) (fun i => xs i.succ)) =
          .ok (f (cons v tail)) :=
      ih _ (fun _ _ hs => hf _ _ (cons_mono (truth3_infoLe_refl v) hs))
        _ tail (fun i => reads i.succ) q
    have order (v : Truth3) :
        (f (cons .tUnknown tail)).infoLe (f (cons v tail)) = true :=
      hf _ _ (cons_mono (by cases v <;> rfl) (fun i => truth3_infoLe_refl (tail i)))
    simp only [synthesize, select, eval_cOr, eval_cAnd, eval_cNot, reads, branch]
    rw [select_table _ _ _ _ (order .tTrue) (order .tFalse)]
    have h : cons (ρ 0) tail = ρ := by
      funext i
      cases i using Fin.cases <;> rfl
    cases hx : ρ 0 <;> rw [hx] at h <;> simp only [pick, h]

theorem synthesize_wf (f : (Fin n → Truth3) → Truth3) (xs : Fin n → CoreCond)
    (h : ∀ i, (xs i).wf) : (synthesize n f xs).wf := by
  induction n with
  | zero => exact Or.inl rfl
  | succ n ih =>
    have branch (v : Truth3) :
        (synthesize n (fun vs => f (cons v vs)) (fun i => xs i.succ)).wf :=
      ih _ _ (fun i => h i.succ)
    simp only [synthesize,select,CoreCond.cOr,CoreCond.cAnd,CoreCond.cNot,CoreCond.wf,
      h,branch,ApproxResult.nonEmpty,ApproxResult.ok,Option.isSome_some,true_or,and_self]

/-- A fixed naming convention. No fact can inspect more than one coordinate. -/
def inputs (ρ : Fin n → Truth3) : CaseEnv where
  factVal k := .ok (if h : 0 < k.length ∧ k.length ≤ n then
    ρ ⟨k.length - 1, by omega⟩ else .tUnknown)

def projection (i : Fin n) : CoreCond :=
  .atom (.fact (String.mk (List.replicate (i.val + 1) 'x')))

private theorem projection_reads (ρ : Fin n → Truth3) (i : Fin n) (b : Bool) :
    evalCondPolarity ⟨[], []⟩ (inputs ρ) .epistemic "" b [] [] (projection i) = .ok (ρ i) := by
  simp [projection, evalCondPolarity, evalAtomPolarity, inputs, String.length, show i.val + 1 ≤ n from i.isLt]

def run (ρ : Fin n → Truth3) (c : CoreCond) (b : Bool := false) :=
  evalCondPolarity ⟨[], []⟩ (inputs ρ) .epistemic "" b [] [] c

private theorem run_mono (ρ σ : Fin n → Truth3) (h : ∀ i, (ρ i).infoLe (σ i) = true)
    (c : CoreCond) (b : Bool) :
    ApproxResult.infoLe ApproxBool.le (run ρ c b) (run σ c b) := by
  have same (v : ApproxResult ApproxBool) : ApproxResult.infoLe ApproxBool.le v v :=
    ApproxResult.infoLe_refl truth3_infoLe_refl v
  induction c generalizing b with
  | cConst _ => exact same _
  | atom a =>
    cases a with
    | fact k _ _ =>
      simp only [run, evalCondPolarity, evalAtomPolarity, inputs]
      split
      · refine ⟨fun h => h, fun v hv => ?_⟩
        cases hv
        exact ⟨_, rfl, h _⟩
      · exact same _
    | slot _ _ _ _ | assessment _ | fixedJudgment _ | judgment _ | normValid _ => exact same _
  | nand a d ha hd =>
    exact abNot_info_monotone (abAnd_info_monotone (ha (!b)) (hd (!b)))

/-- A precise result cannot start failing under refinement. Exclude the
    empty set of outcomes (neither a normal value nor an error). -/
theorem run_refines {ρ σ : Fin n → Truth3} {c : CoreCond} {v : Truth3}
    (h : ∀ i, (ρ i).infoLe (σ i) = true) (ok : run ρ c = .ok v)
    (inhabited : (run σ c).nonEmpty) :
    ∃ w, run σ c = .ok w ∧ v.infoLe w = true := by
  have rel := run_mono ρ σ h c false
  rw [ok] at rel
  have safe : (run σ c).canErr = false := by
    cases he : (run σ c).canErr with
    | false => rfl
    | true => exact False.elim (Bool.false_ne_true (rel.1 he))
  cases he : (run σ c).val with
  | none => simp [ApproxResult.nonEmpty,he,safe] at inhabited
  | some w =>
    obtain ⟨u, hu, le⟩ := rel.2 _ he
    cases hu
    refine ⟨w, ?_, le⟩
    generalize run σ c = r at he safe ⊢
    cases r
    simp_all only [ApproxResult.ok]

theorem synthesis {f : (Fin n → Truth3) → Truth3} (hf : PreservesInfo f) :
    (synthesize n f projection).wf ∧ ∀ ρ, run ρ (synthesize n f projection) = .ok (f ρ) :=
  ⟨synthesize_wf _ _ (fun _ => trivial),
    fun ρ => synthesize_correct _ _ _ _ _ _ f hf _ ρ (projection_reads ρ) false⟩

/-- All finite arities, including zero. The converse even allows arbitrary
    embedded error constants, provided the final result is always error-free. -/
theorem representable_iff (f : (Fin n → Truth3) → Truth3) :
    (∃ c : CoreCond, ∀ ρ, run ρ c = .ok (f ρ)) ↔ PreservesInfo f := by
  constructor
  · rintro ⟨c, hc⟩ ρ σ h
    have rel := run_mono ρ σ h c false
    rw [hc, hc] at rel
    obtain ⟨v, hv, le⟩ := rel.2 _ rfl
    cases hv
    exact le
  · intro hf
    exact ⟨_,(synthesis hf).2⟩


/-! A fixed program can observe only finitely many fact names, even through
    cycles, attacks, exceptions and repeated fixed-point iteration. -/

private def keys : CoreCond → List String
  | .atom (.fact k _ _) => [k]
  | .nand x y => keys x ++ keys y
  | _ => []

private def ruleKeys (r : CoreRule) : List String :=
  keys r.pre ++ (match r.exc with | none => [] | some c => keys c)

/-- An upper bound on the fact names a fixed program reads, including exceptions. -/
def factKeys (rs : List CoreRule) := rs.flatMap ruleKeys

def facts (s : String → Truth3) : CaseEnv where
  factVal k := .ok (s k)

section
variable (p : CoreProgram) (s t : String → Truth3)
  (agree : ∀ k ∈ factKeys p.rules, s k = t k)
  (l : EvalLayer)

include agree in
private theorem cond_eq (who : String) (x y : List Bool) (c : CoreCond)
    (hc : keys c ⊆ factKeys p.rules) (b : Bool) :
    evalCondPolarity p (facts s) l who b x y c =
    evalCondPolarity p (facts t) l who b x y c := by
  induction c generalizing b with
  | cConst _ => rfl
  | atom a =>
    cases a with
    | fact k _ _ =>
      simp only [evalCondPolarity, evalAtomPolarity, facts, agree k (hc (by simp [keys]))]
    | slot _ _ _ _ | assessment _ | fixedJudgment _ | judgment _ | normValid _ => rfl
  | nand a d ha hd =>
    rw [keys,List.append_subset] at hc
    rw [evalCondPolarity, evalCondPolarity,
      ha hc.1, hd hc.2]

include agree in
private theorem body_eq (r : CoreRule) (hr : r ∈ p.rules) (upper : Bool) (x y : List Bool) :
    ruleBodyActive p (facts s) l upper r x y = ruleBodyActive p (facts t) l upper r x y := by
  have h : ruleKeys r ⊆ factKeys p.rules :=
    fun _ hk => List.mem_flatMap.mpr ⟨_, hr, hk⟩
  rw [ruleKeys,List.append_subset] at h
  unfold ruleBodyActive
  rw [cond_eq p s t agree l _ _ _ r.pre h.1]
  cases he : r.exc with
  | none => rfl
  | some c =>
    rw [he] at h
    have hc : keys c ⊆ factKeys p.rules := h.2
    have same (u : CoreCond) (n : Bool) :
        u.reserve (facts s) n = u.reserve (facts t) n ∧
        keys (u.reserve (facts t) n) = keys u := by
      induction u generalizing n with
      | cConst => exact ⟨rfl,rfl⟩
      | atom a =>
        cases a <;> try exact ⟨rfl,rfl⟩
        rename_i v
        cases v <;> exact ⟨rfl,rfl⟩
      | nand a b ha hb =>
        simp only [CoreCond.reserve,keys,(ha (!n)).1,(hb (!n)).1,(ha (!n)).2,(hb (!n)).2,
          and_self]
    have h' : keys (c.reserve (facts t) true) ⊆ factKeys p.rules := by rw [(same c true).2]; exact hc
    simp only [cond_eq p s t agree l _ _ _ c hc,(same c true).1,
      cond_eq p s t agree l _ _ _ _ h']

include agree in
private theorem step_eq (upper : Bool) (x y : List Bool) :
    stepProgram p (facts s) l upper x y = stepProgram p (facts t) l upper x y := by
  unfold stepProgram
  apply congrArg (mkBoolList _)
  funext idx
  split
  · cases hr : p.rules[idx]? with
    | none => rfl
    | some r =>
      have hm : r ∈ p.rules := by
        obtain ⟨hi, hri⟩ := List.getElem?_eq_some_iff.mp hr
        rw [← hri]
        exact List.getElem_mem _
      simp only [body_eq p s t agree l r hm]
  · rfl

include agree in
theorem facts_ext :
    refEvalProgram p (facts s) l = refEvalProgram p (facts t) l := by
  have loop (fuel : Nat) (x y : List Bool) :
      refWfsLoop p (facts s) l fuel x y = refWfsLoop p (facts t) l fuel x y := by
    induction fuel generalizing x y with
    | zero => rfl
    | succ n ih => simp only [refWfsLoop, step_eq p s t agree l, ih]
  simp only [refEvalProgram, loop]

end

private def longest : List String → Nat
  | [] => 0
  | k :: ks => max k.length (longest ks)

private def bound (rs : List CoreRule) := longest (factKeys rs)

def record (s : String → Bool) : CaseEnv :=
  facts fun k => if s k then .tTrue else .tFalse

theorem finite_observation (p : CoreProgram) (s t : String → Bool)
    (agree : ∀ k : String, k.length ≤ bound p.rules → s k = t k) (l : EvalLayer) :
    refEvalProgram p (record s) l = refEvalProgram p (record t) l := by
  apply facts_ext
  intro k hk
  have le (ks : List String) (mem : k ∈ ks) : k.length ≤ longest ks := by
    induction ks with
    | nil => contradiction
    | cons a ks ih =>
      rw [longest]
      rcases List.mem_cons.mp mem with rfl | tail
      · exact Nat.le_max_left _ _
      · exact Nat.le_trans (ih tail) (Nat.le_max_right _ _)
  rw [agree k (le _ hk)]

/-- Even an arbitrary decoder of the entire fixed point cannot implement the
    unbounded universal quantifier over independently named Boolean facts. -/
theorem no_unbounded_forall (p : CoreProgram) (l : EvalLayer) (read : RefEvalResult → Bool) :
    ¬ ∀ s : String → Bool, read (refEvalProgram p (record s) l) = true ↔ ∀ k, s k = true := by
  intro h
  let s : String → Bool := fun _ => true
  let fresh := String.mk (List.replicate (bound p.rules + 1) 'x')
  let t : String → Bool := fun k => decide (k ≠ fresh)
  have he := finite_observation p s t (by
    intro k hk
    have ne : k ≠ fresh := by
      intro hke
      rw [hke] at hk
      simp [fresh, String.length] at hk
      omega
    simp [s, t, ne]) l
  have hs := (h s).mpr (fun _ => rfl)
  rw [he] at hs
  have bad := (h t).mp hs fresh
  simp [t] at bad

private def excludedMiddle : CoreProgram :=
  let x := CoreCond.atom (.fact "x")
  ⟨[⟨"r", 0, "", x.cOr x.cNot, none, [0], [], [], []⟩], [(Judgment.institution "j" []).ir]⟩

private def outcome (v : Truth3) : Truth3 :=
  let e : CaseEnv := { factVal := fun k => .ok (if k = "x" then v else .tUnknown) }
  (refEvalProgram excludedMiddle e .epistemic).judgmentTruth excludedMiddle 0

/-- Both coherent Boolean completions yield true. WFS on the partial input
    leaves the very same derived judgment unknown. -/
theorem partial_not_exact :
    outcome .tUnknown = .tUnknown ∧ outcome .tTrue = .tTrue ∧ outcome .tFalse = .tTrue := by
  decide

/-- Lack of a producer, self-support and a negative loop have distinct
    grounds for the WFS result. The first two share a truth value. -/
private def cycleResult (pre : Option CoreCond) : Truth3 :=
  let rs := pre.toList.map fun c => CoreRule.mk "r" 0 "" c none [0] [] [] []
  let p : CoreProgram := ⟨rs, [(Judgment.institution "j" []).ir]⟩
  let e : CaseEnv := { factVal := fun _ => .ok .tUnknown }
  (refEvalProgram p e .epistemic).judgmentTruth p 0

theorem support_boundary :
    cycleResult none = .tFalse ∧
    cycleResult (some (.atom (.judgment 0))) = .tFalse ∧
    cycleResult (some (CoreCond.atom (.judgment 0)).cNot) = .tUnknown ∧
    cycleResult (some (.atom (.fact "x"))) = .tUnknown := by
  decide

end LexKernel.ExpressiveBoundary
