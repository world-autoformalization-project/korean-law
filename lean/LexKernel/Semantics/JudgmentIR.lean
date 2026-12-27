import LexKernel.NormativeIR.Judgment
import LexKernel.Semantics.AbstractTruth

/-!
# LexKernel.Semantics.JudgmentIR — Universal Law-Agnostic CoreProgram IR (v0.7 S6)

Pure, finite, law-agnostic intermediate representation for Lean 4 universal reference
evaluation (`RefEvaluator.lean`) and kernel invariants (`KernelTheorems.lean`).

Design principles:
- Declared judgments retain their typed canonical identity. Norm validity, measures
  and producer-specific witnesses have separate keys.
- **Normative defeat**: `exclude` (rule applicability), `rebut` (conclusion
  `JudgmentKeyIR` against equal/lower rank producers), `invalidate` (`normValid`).
- **Parametric 3-layer evaluation** (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`).
- **Zero Mathlib**, 100% pure Lean 4.14.0 core, `DecidableEq` + `Repr` for fast `by decide`.
-/

namespace LexKernel.Semantics

/-- Canonical identity keys and internal support witnesses. -/
inductive JudgmentKeyIR where
  | normValid         (normId : String)
  | supportPath       (producer : String) (judgmentIdx : Nat)
  | declared          (key : { j : Judgment // j.canonical = j })
  | measure           (measureId : String) (args : List String)
  deriving Repr, DecidableEq

/-- Parametric evaluation layer enforcing `epistemic ⊑_p adjudicative ⊑_p pleadingClosure`. -/
inductive EvalLayer where
  | epistemic
  | adjudicative
  | pleadingClosure
  deriving Repr, DecidableEq

/-- Atomic condition leaf in `CoreProgram`.
    `judgment idx` references `prog.judgments[idx]` (decoupled from concrete producer rule IDs).
    `normValid ruleIdx` references norm validity of `prog.rules[ruleIdx]`. -/
inductive CoreAtom where
  | fact      (key : String) (burdenBearer : Option String := none) (role : Option PropositionRole := none)
  | slot      (slotId : String) (reqStd : ProofStandard) (burdenBearer : String) (role : Option PropositionRole := none)
  | assessment (slotId : String)
  | fixedJudgment (value : Truth3)
  | judgment  (judgmentIdx : Nat)
  | normValid (ruleIdx : Nat)
  deriving Repr, DecidableEq

/-- Fixed-guard condition AST evaluated over `ApproxResult ApproxBool` / split-polarity WFS bounds. -/
inductive CoreCond where
  | cConst (v : ApproxResult ApproxBool)
  | atom   (a : CoreAtom)
  | nand (a b : CoreCond)
  deriving Repr, DecidableEq

/-- One connective. The true operand avoids duplicating the subtree at a negation. -/
def CoreCond.cNot (a : CoreCond) := a.nand (.cConst (.ok .tTrue))
def CoreCond.cAnd (a b : CoreCond) := (a.nand b).cNot
def CoreCond.cOr (a b : CoreCond) := a.cNot.nand b.cNot

/-- Law-agnostic rule node inside a `CoreProgram`.
    Rules reference judgments by index `0 .. prog.judgments.length - 1`, and rule-targeted
    `exclude` / `invalidate` edges by rule index `0 .. prog.rules.length - 1`. -/
structure CoreRule where
  id          : String
  rankLevel   : Nat
  proponent   : String
  pre         : CoreCond
  exc         : Option CoreCond
  conclusions : List Nat     -- judgment indices produced when this rule is accepted
  excludes    : List Nat     -- rule indices excluded by this rule (`exclude`)
  invalidates : List Nat     -- rule indices invalidated by this rule (`invalidate`)
  rebuts      : List Nat     -- judgment indices rebutted by this rule (`rebut`, rank ≥ producer)
  deriving Repr, DecidableEq

/-- Complete finite legal program subject to universal AFT Judgment-WFS evaluation. -/
structure CoreProgram where
  rules     : List CoreRule
  judgments : List JudgmentKeyIR
  deriving Repr, DecidableEq

/-- A named attack has to be addressed in the exact producer list in use.
    No index is reserved for a producer missing from that list. -/
def CoreProgram.targetIndices (ids targets : List String) : List Nat :=
  targets.filterMap fun id => ids.findIdx? (· == id)

theorem CoreProgram.targetIndices_sound {ids targets : List String} {i : Nat}
    (found : i ∈ targetIndices ids targets) :
    ∃ h : i < ids.length, ids[i] ∈ targets := by
  obtain ⟨name,named,index⟩ := List.mem_filterMap.mp found
  obtain ⟨h,ok,_⟩ := List.findIdx?_eq_some_iff_getElem.mp index
  exact ⟨h,by rw [beq_iff_eq.mp ok]; exact named⟩

theorem CoreProgram.targetIndices_complete {ids targets : List String} {id : String}
    (present : id ∈ ids) (named : id ∈ targets) :
    ∃ i ∈ targetIndices ids targets, ids[i]? = some id := by
  cases h : ids.findIdx? (· == id) with
  | none =>
    simp [List.findIdx?_eq_none_iff] at h
    exact (h id present rfl).elim
  | some i =>
    obtain ⟨ok,same,_⟩ := List.findIdx?_eq_some_iff_getElem.mp h
    exact ⟨i,List.mem_filterMap.mpr ⟨id,named,h⟩, by rw [List.getElem?_eq_getElem ok,beq_iff_eq.mp same]⟩

/-- Concrete/partial case environment over AFT `ApproxResult ApproxBool`.
    - `factVal k`: epistemic truth of fact `k` (omitted → `ok .tUnknown`).
    - `factExplicitUnproven k`: true iff fact `k` is explicitly `.unproven` (for L2 Rosenberg burden,
      distinct from omitted input which stays `.tUnknown` in both L1 and L2).
    - `slotVal s`: epistemic status of open-texture slot `s` (`(val, explicitUnproven)`).
    - `stipulated j`: optional directly stipulated judgment `j` (`none` = rely on producers,
      `some (ok .tTrue)` = stipulated true subject to statutory `rebut`, `some (ok .tFalse)` =
      explicitly stipulated false constraining `j`, `some (ok .tUnknown)` = uncertain stipulation). -/
structure CaseEnv where
  factVal              : String → ApproxResult ApproxBool
  factExplicitUnproven : String → Bool := fun _ => false
  slotVal              : String → ApproxResult ApproxBool := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven : String → Bool := fun _ => false
  stipulated           : Nat → Option (ApproxResult ApproxBool) := fun _ => none

/-- All embedded `cConst` leaves in a `CoreCond` are non-empty `ApproxResult`s. -/
def CoreCond.wf : CoreCond → Prop
  | .cConst v   => v.nonEmpty
  | .atom _     => True
  | .nand a b => a.wf ∧ b.wf

namespace CoreCond

/-- A failed read cannot support an additional path. Full frozen
    premises have an empty path and retain their recorded truth. -/
def readConjunct : List Bool → CoreCond → CoreCond
  | [],c => c
  | side :: rest,.nand (.nand a b) (.cConst (.ok .tTrue)) =>
    readConjunct rest (if side then b else a)
  | _ :: _,_ => .cConst (.ok .tUnknown)

theorem readConjunct_wf (path : List Bool) (e : CoreCond) (h : e.wf) :
    (readConjunct path e).wf := by
  induction path generalizing e with
  | nil => exact h
  | cons side tail ih =>
    unfold readConjunct
    split
    · contradiction
    · rename_i s t a b eq
      cases eq
      cases side
      · exact ih _ h.1.1
      · exact ih _ h.1.2
    · exact .inl rfl

end CoreCond

def CoreRule.wf (r : CoreRule) : Prop :=
  r.pre.wf ∧ (match r.exc with | none => True | some e => e.wf)

def CoreProgram.wf (prog : CoreProgram) : Prop :=
  ∀ r ∈ prog.rules, r.wf

/-- Every fact, slot, and stipulation in `CaseEnv` is a non-empty `ApproxResult`. -/
def CaseEnv.wf (e : CaseEnv) : Prop :=
  (∀ k, (e.factVal k).nonEmpty) ∧
  (∀ s, (e.slotVal s).nonEmpty) ∧
  (∀ j r, e.stipulated j = some r → r.nonEmpty)

/-- Precision order on optional stipulated judgments (preserves presence/absence). -/
def optApproxInfoLe (a b : Option (ApproxResult ApproxBool)) : Prop :=
  match a, b with
  | none, none         => True
  | some r1, some r2   => ApproxResult.infoLe ApproxBool.le r1 r2
  | _, _               => False

/-- Precision order `e1 ⊑_p e2` on `CaseEnv` (for fixed explicit-unproven annotations). -/
def CaseEnv.infoLe (e1 e2 : CaseEnv) : Prop :=
  (∀ k, ApproxResult.infoLe ApproxBool.le (e1.factVal k) (e2.factVal k)) ∧
  (∀ k, e1.factExplicitUnproven k = e2.factExplicitUnproven k) ∧
  (∀ s, ApproxResult.infoLe ApproxBool.le (e1.slotVal s) (e2.slotVal s)) ∧
  (∀ s, e1.slotExplicitUnproven s = e2.slotExplicitUnproven s) ∧
  (∀ j, optApproxInfoLe (e1.stipulated j) (e2.stipulated j))

/-- Exact concrete boolean element (`ok .tTrue`, `ok .tFalse`, or `definitelyErr` — excludes `.tUnknown` and `mayErr`). -/
def ApproxResult.isConcreteBool (r : ApproxResult ApproxBool) : Prop :=
  r = ApproxResult.ok .tTrue ∨ r = ApproxResult.ok .tFalse ∨ r = ApproxResult.definitelyErr

/-- A concrete world `w` is in `γ(env)` iff `env ⊑_p w` and every fact/slot/stipulation in `w`
    is exact (`ok .tTrue`, `ok .tFalse`, or `definitelyErr`). -/
def CaseEnv.isConcrete (w : CaseEnv) : Prop :=
  (∀ k, (w.factVal k).isConcreteBool) ∧
  (∀ s, (w.slotVal s).isConcreteBool) ∧
  (∀ j r, w.stipulated j = some r → r.isConcreteBool)

def CaseEnv.inGamma (env w : CaseEnv) : Prop :=
  env.infoLe w ∧ w.isConcrete

end LexKernel.Semantics

namespace LexKernel

/-- No external spelling or formatting participates in the logical identity. -/
def Judgment.ir (j : Judgment) : Semantics.JudgmentKeyIR :=
  .declared ⟨j.canonical, j.canonical_idem⟩

theorem Judgment.ir_eq_iff (a b : Judgment) :
    a.ir = b.ir ↔ a.canonical = b.canonical := by
  simp [ir]

theorem Judgment.ir_eq_iff_mem_views (a b : Judgment) :
    a.ir = b.ir ↔ a ∈ b.views :=
  (ir_eq_iff a b).trans (mem_views_iff a b).symm

end LexKernel
