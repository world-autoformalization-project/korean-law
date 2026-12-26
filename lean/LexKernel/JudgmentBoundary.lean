import LexKernel.ExpressiveBoundary
import LexKernel.Semantics.KernelTheorems

/-!
Simultaneous epistemic judgments of a fixed CoreProgram over an unbounded
space of named, partial facts. All other inputs retain CaseEnv defaults.
Only truth at designated indices is observed. Rule identity and provenance
are outside the equivalence.
-/
namespace LexKernel.JudgmentBoundary
open Semantics ExpressiveBoundary

abbrev Record := String → Truth3
abbrev Target (n : Nat) := Record → Fin n → Truth3

variable {n : Nat}

/-- One finite list suffices across all records and outputs. -/
def Supports (ks : List String) (f : Target n) : Prop :=
  ∀ s t, (∀ k ∈ ks, s k = t k) → f s = f t

def Monotone (f : Target n) : Prop :=
  ∀ s t, (∀ k, (s k).infoLe (t k) = true) → ∀ i, (f s i).infoLe (f t i) = true

def read (p : CoreProgram) (s : Record) (j : Fin p.judgments.length) : Truth3 :=
  (refEvalProgram p (facts s) .epistemic).judgmentTruth p j.val

/-- The designated indices are fixed before the input is known.
    A program can have auxiliary judgments and arbitrary dependencies. -/
def Realizes (p : CoreProgram) (js : List JudgmentKeyIR) (f : Target js.length) : Prop :=
  ∃ ix : Fin js.length → Fin p.judgments.length,
    (∀ i, p.judgments.get (ix i) = js.get i) ∧ ∀ s i, read p s (ix i) = f s i

private theorem facts_wf (s : Record) : (facts s).wf :=
  ⟨fun _ => Or.inl rfl, fun _ => Or.inl rfl, fun _ _ h => by contradiction⟩

private theorem read_mono {p : CoreProgram} (wf : p.wf) : Monotone (read p) := by
  intro s t h j
  have refines : (facts s).infoLe (facts t) := by
    refine ⟨fun k => ⟨fun x => x, fun v hv => ?_⟩, fun _ => rfl,
      fun _ => ApproxResult.infoLe_refl truth3_infoLe_refl _, fun _ => rfl, fun _ => trivial⟩
    cases hv
    exact ⟨_, rfl, h k⟩
  have bounds := epistemic_precision_monotonicity p wf (facts_wf s) (facts_wf t) refines
  have safe := aft_wfs_converges_and_consistent p wf (facts t) (facts_wf t) .epistemic
  have lt := Nat.add_lt_add_left j.isLt p.rules.length
  have lower := bounds.1 _ lt
  have upper := bounds.2 _ lt
  have consistent := safe.2.2.1 _ lt
  unfold read RefEvalResult.judgmentTruth
  dsimp only
  generalize getBool (refEvalProgram p (facts s) .epistemic).lower _ = a at lower ⊢
  generalize getBool (refEvalProgram p (facts s) .epistemic).upper _ = b at upper ⊢
  generalize getBool (refEvalProgram p (facts t) .epistemic).lower _ = c at lower consistent ⊢
  generalize getBool (refEvalProgram p (facts t) .epistemic).upper _ = d at upper consistent ⊢
  revert lower upper consistent
  cases a <;> cases b <;> cases c <;> cases d <;> decide

theorem necessary {p : CoreProgram} {js : List JudgmentKeyIR} {f : Target js.length}
    (wf : p.wf) (rep : Realizes p js f) : Supports (factKeys p.rules) f ∧ Monotone f := by
  obtain ⟨ix, _, eq⟩ := rep
  constructor
  · intro s t h
    funext i
    rw [← eq, ← eq, read, read, facts_ext p s t h .epistemic]
  · intro s t h i
    rw [← eq, ← eq]
    exact read_mono wf s t h (ix i)

-- Extend a finite profile with unknowns. Repeated names read their first column.
private def fill : (ks : List String) → (Fin ks.length → Truth3) → Record
  | [], _ => fun _ => .tUnknown
  | k :: ks, xs => fun a => if a = k then xs ⟨0, Nat.zero_lt_succ _⟩ else fill ks (fun i => xs i.succ) a

private theorem fill_agrees (ks : List String) (s : Record) (a : String) (mem : a ∈ ks) :
    fill ks (fun i => s (ks.get i)) a = s a := by
  induction ks with
  | nil => contradiction
  | cons k ks ih =>
    simp only [fill]
    split
    · subst a; rfl
    · exact ih ((List.mem_cons.mp mem).resolve_left (by assumption))

private theorem fill_mono (ks : List String) (x y : Fin ks.length → Truth3)
    (h : ∀ i, (x i).infoLe (y i) = true) (k : String) :
    (fill ks x k).infoLe (fill ks y k) = true := by
  induction ks with
  | nil => rfl
  | cons a ks ih =>
    simp only [fill]
    split
    · exact h _
    · exact ih _ _ (fun i => h i.succ)

private def producer (ks : List String) (f : Target n) (i : Fin n) : CoreRule :=
  let pre := synthesize ks.length (fun x => f (fill ks x) i) fun j => .atom (.fact (ks.get j))
  ⟨toString i.val, 0, "", pre, none, [i.val], [], [], []⟩

/-- Materialize one independent rule per output. Neither the function nor a
    record oracle is available to the resulting program. -/
def compile (ks : List String) (js : List JudgmentKeyIR) (f : Target js.length) : CoreProgram :=
  ⟨(Array.ofFn (producer ks f)).toList, js⟩

section
variable (ks : List String) (js : List JudgmentKeyIR) (f : Target js.length)

private theorem count : (compile ks js f).rules.length = js.length := by simp [compile]

private theorem lookup (i : Fin js.length) :
    (compile ks js f).rules[i.val]? = some (producer ks f i) := by
  rw [List.getElem?_eq_getElem (by rw [count]; exact i.isLt)]
  simp [compile]

theorem compile_wf : (compile ks js f).wf := by
  intro r hr
  obtain ⟨i, hi, eq⟩ := List.mem_iff_getElem.mp hr
  rw [count] at hi
  have h := lookup ks js f ⟨i, hi⟩
  rw [List.getElem?_eq_getElem (by rw [count]; exact hi), eq] at h
  rw [Option.some.inj h]
  exact ⟨synthesize_wf _ _ (fun _ => trivial), trivial⟩

private theorem undefeated (idx : Nat) (neg : List Bool) :
    ruleDefeatedBy (compile ks js f) idx neg = false := by
  unfold ruleDefeatedBy
  rw [List.any_eq_false]
  intro k hk
  rw [List.mem_range, count] at hk
  rw [lookup ks js f ⟨k, hk⟩]
  simp [producer, CoreRule.targetsRule]

private theorem unrebutted (j rank : Nat) (neg : List Bool) :
    judgmentRebuttedAtRank (compile ks js f) j rank neg = false := by
  unfold judgmentRebuttedAtRank
  rw [List.any_eq_false]
  intro k hk
  rw [List.mem_range, count] at hk
  rw [lookup ks js f ⟨k, hk⟩]
  simp [producer]

private theorem support (s : Record) (i : Fin js.length) (up : Bool) (pos neg : List Bool) :
    getBool (stepProgram (compile ks js f) (facts s) .epistemic up pos neg)
      ((compile ks js f).rules.length + i.val) = getBool pos i.val := by
  unfold stepProgram
  dsimp only
  rw [getBool_mkBoolList _ _ _ (by exact Nat.add_lt_add_left i.isLt _),
    if_neg (Nat.not_lt.mpr (Nat.le_add_right _ _)), Nat.add_sub_cancel_left]
  simp only [facts, count]
  apply Bool.eq_iff_iff.mpr
  rw [List.any_eq_true]
  constructor
  · rintro ⟨k, hk, ok⟩
    rw [List.mem_range] at hk
    rw [lookup ks js f ⟨k, hk⟩] at ok
    simp [producer, unrebutted] at ok
    exact ok.2 ▸ ok.1
  · intro ok
    refine ⟨i.val, List.mem_range.mpr i.isLt, ?_⟩
    rw [lookup ks js f i]
    simp [producer, unrebutted, ok]

variable (finite : Supports ks f) (mono : Monotone f)
include finite mono

-- The rule at i reads only facts. At a fixed point its unique supported
-- judgment therefore has the same bit as the precondition at this bound.
private theorem bit (s : Record) (i : Fin js.length) (up : Bool) (pos neg : List Bool)
    (fixed : stepProgram (compile ks js f) (facts s) .epistemic up pos neg = pos) :
    getBool pos ((compile ks js f).rules.length + i.val) =
      if up then canBeTrue (.ok (f s i)) else isDefTrue (.ok (f s i)) := by
  have via := support ks js f s i up pos neg
  rw [fixed] at via
  rw [via]
  have eval : evalCondPolarity (compile ks js f) (facts s) .epistemic "" false pos neg
      (producer ks f i).pre = .ok (f s i) := by
    have preserves : PreservesInfo (fun x => f (fill ks x) i) :=
      fun x y h => mono _ _ (fill_mono ks x y h) i
    have eq := synthesize_correct (compile ks js f) (facts s) .epistemic "" pos neg
      _ preserves (fun j => .atom (.fact (ks.get j))) (fun j => s (ks.get j))
      (fun _ _ => rfl) false
    rw [finite _ s (fill_agrees ks s)] at eq
    exact eq
  have lt : i.val < (compile ks js f).rules.length := by rw [count]; exact i.isLt
  conv => lhs; rw [← fixed]
  unfold stepProgram
  dsimp only
  rw [getBool_mkBoolList _ _ _ (Nat.lt_of_lt_of_le lt (Nat.le_add_right _ _)),
    if_pos lt, lookup ks js f i]
  simp only [ruleBodyActive, undefeated, Bool.not_false, Bool.and_true]
  simp only [show (producer ks f i).exc = none from rfl,
    show (producer ks f i).proponent = "" from rfl, eval, Bool.and_true]

theorem compile_correct (s : Record) (i : Fin js.length) :
    read (compile ks js f) s i = f s i := by
  obtain ⟨_, _, _, _, _, lo, hi⟩ := aft_wfs_converges_and_consistent
    _ (compile_wf ks js f) _ (facts_wf s) .epistemic
  unfold read RefEvalResult.judgmentTruth
  dsimp only
  rw [bit ks js f finite mono s i false _ _ lo, bit ks js f finite mono s i true _ _ hi]
  cases f s i <;> rfl

end

/-- Auxiliary rules, cycles and attacks add no further truth functions
    in this fixed, independent fact environment. -/
theorem realizable_iff (js : List JudgmentKeyIR) (f : Target js.length) :
    (∃ p : CoreProgram, p.wf ∧ Realizes p js f) ↔ (∃ ks, Supports ks f) ∧ Monotone f := by
  constructor
  · rintro ⟨p, wf, rep⟩
    obtain ⟨finite, mono⟩ := necessary wf rep
    exact ⟨⟨_, finite⟩, mono⟩
  · rintro ⟨⟨ks, finite⟩, mono⟩
    exact ⟨compile ks js f, compile_wf ks js f, id, fun _ => rfl, compile_correct ks js f finite mono⟩

/-- Eliminate dependencies for truth comparison only. The construction is
    exponential in the number of distinct names, even for a short program. -/
def flatten (p : CoreProgram) : CoreProgram :=
  compile ((factKeys p.rules).foldr List.insert []) p.judgments (read p)

theorem flatten_correct (p : CoreProgram) (wf : p.wf) :
    (flatten p).wf ∧ ∀ s i, read (flatten p) s i = read p s i := by
  have sub (ks : List String) : ks ⊆ ks.foldr List.insert [] := by
    induction ks with
    | nil => exact List.Subset.refl _
    | cons k ks ih =>
      intro a ha
      rw [List.foldr_cons, List.mem_insert_iff]
      exact (List.mem_cons.mp ha).imp_right (fun h => ih h)
  refine ⟨compile_wf _ _ _, compile_correct _ _ _ ?_ (read_mono wf)⟩
  intro s t agree
  funext i
  rw [read, read, facts_ext p s t (fun _ h => agree _ (sub _ h)) .epistemic]

end LexKernel.JudgmentBoundary
