import LexKernel.Semantics.Calendar
import LexKernel.Semantics.Roster

namespace LexKernel
open Semantics

inductive Fact where
  | absent
  | number (n : Int)
  /-- Internal result of aggregation over a partially known relation. -/
  | wonInterval (bounds : { i : ApproxInt // i.wf })
  | text (s : String)
  | flag (b : Bool)
  | evidence (e : EpistemicStatus String)
  deriving DecidableEq

inductive Procedure where
  | civilPleading
  | openRecord
  deriving DecidableEq

/-- An answer about the law in this case, with its asserted basis and reasoning.
    Neither field gives the answer any statutory authority. -/
structure LegalAssessment where
  value : Bool
  basis : String
  reason : String
  deriving DecidableEq

structure Case where
  timeline : EventTimeline
  fact : String → Option Fact
  slot : String → Option (EpistemicStatus String)
  stipulations : List (Judgment × Truth3) := []
  procedure : Procedure := .civilPleading
  rosters : List (String × Roster) := []
  recorded : String → Option Date := fun _ => none
  /-- Undated observations are assertions for the whole case. -/
  evidenceFrom : String → Option Date := fun _ => none

  /-- First appearance of an observation in the record, independently of its onset. -/
  disclosed : String → Option Date := fun _ => none

  assessment : String → Option LegalAssessment := fun _ => none
  /-- Observations delivered by another decision, including an unresolved
      delivery. The channel survives historical replay even when its value
      was unavailable at the earlier date. No input parser sets this field. -/
  derivedKeys : List String := []

def Case.hasSlot (c : Case) (k : String) : Bool :=
  (c.slot k).isSome || (c.assessment k).isSome

def Case.legalTruth (c : Case) (k : String) : Truth3 :=
  optBoolToTruth3 ((c.assessment k).map LegalAssessment.value)

def Case.visibleAtRecord (c : Case) (k : String) : Bool :=
  !((c.evidenceFrom k).any c.timeline.asOf.lt || (c.disclosed k).any c.timeline.asOf.lt)

/-- Normalize before selecting sources or guards. Explicitly withheld records
    are indistinguishable from absent inputs. Scheduled dates without a later
    record date remain available to prospective comparisons. -/
def Case.atRecord (c : Case) : Case :=
  let later := c.timeline.asOf.lt
  let visible := c.visibleAtRecord
  let event := fun k => if (c.recorded k).any later then none else c.timeline.event k
  {c with
    timeline := ⟨c.timeline.asOf,event⟩
    recorded := fun k => if (event k).isSome then c.recorded k else none
    fact := fun k => if visible k then c.fact k else none
    slot := fun k => if visible k then c.slot k else none
    assessment := fun k => if visible k then c.assessment k else none
    evidenceFrom := fun k => if visible k then c.evidenceFrom k else none
    disclosed := fun k => if visible k then c.disclosed k else none}

/-- Once the record is projected, a second pass cannot restore a hidden
    observation or a withheld event. All case channels are included. -/
@[simp] theorem Case.atRecord_idem (c : Case) : c.atRecord.atRecord = c.atRecord := by
  unfold Case.atRecord
  dsimp only
  congr 1
  · congr 1
    funext k
    cases h : (c.recorded k).any c.timeline.asOf.lt <;>
      cases e : c.timeline.event k <;> simp [h,e]
  case e_recorded =>
    funext k
    cases h : (c.recorded k).any c.timeline.asOf.lt <;>
      cases e : c.timeline.event k <;> simp [h,e]
  all_goals
    funext k
    cases a : (c.evidenceFrom k).any c.timeline.asOf.lt <;>
      cases b : (c.disclosed k).any c.timeline.asOf.lt <;> simp [Case.visibleAtRecord,a,b]

def Case.present (c : Case) (key : String) : Bool :=
  (c.fact key).isSome || (c.timeline.event key).isSome || c.hasSlot key

def Case.anchor (c : Case) (key : String) : Date :=
  if key = "asOf" then c.timeline.asOf else (c.timeline.event key).getD c.timeline.asOf

@[simp] theorem Case.anchor_cutoff (c : Case) : c.anchor "asOf" = c.timeline.asOf := by
  simp [Case.anchor]

def Case.absent (c : Case) (key : String) : Truth3 :=
  match c.fact key with
  | none => .tUnknown
  | some .absent => .tTrue
  | _ => .tFalse

abbrev Amount := ApproxResult ApproxInt
def amount (v : Int) : Amount := .ok (.exact v)

/-- Follow the same absence branches as evaluation. A known branch that
    ignores an award must not change the treatment of ordinary evidence. -/
def ValueExpr.readsDerived (c : Case) : {u : Dimension} → ValueExpr u → Bool
  | _, .input k => c.derivedKeys.contains k
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    a.readsDerived c || b.readsDerived c
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.readsDerived c
  | _, .ifAbsent k a b =>
    match c.absent k with
    | .tTrue => a.readsDerived c
    | .tFalse => b.readsDerived c
    | .tUnknown => a.readsDerived c || b.readsDerived c
  | _, .const _ | _, .lookup .. | _, .count .. => false

def Case.derivedComparison {u : Dimension} (c : Case) (a b : ValueExpr u) : Bool :=
  !c.derivedKeys.isEmpty && (a.readsDerived c || b.readsDerived c)

def ValueExpr.eval (c : Case) (tables : List BiTemporalTable) :
    {u : Dimension} → ValueExpr u → Amount
  | _, .const v => amount v
  | _, .count id ks => .ok (countRange (c.rosters.lookup id) ks).val
  | u, .input k =>
    match c.fact k with
    | some (.number n) => amount n
    | some (.wonInterval i) => if u == .won then .ok i.val else .definitelyErr
    | none | some .absent => .ok .top
    | _ => .definitelyErr
  | _, .add a b => aiAdd (eval c tables a) (eval c tables b)
  | _, .least a b => aiMin (eval c tables a) (eval c tables b)
  | _, .greatest a b => aiMax (eval c tables a) (eval c tables b)
  | _, .scale a n => aiMul (eval c tables a) (amount n)
  | _, .divFloor a d _ => aiFdiv (eval c tables a) (amount d)
  | _, .applyRate a b => aiFdiv (aiMul (eval c tables a) (eval c tables b)) (amount 10000)
  | _, .percentToBps a => aiMul (eval c tables a) (amount 100)
  | _, .ifAbsent k a b => aiIf (.ok (c.absent k)) (eval c tables a) (eval c tables b)
  | _, .lookup id col region anchor =>
    match tables.find? (·.id == id), c.fact region with
    | some t, some (.text v) =>
      if anchor != "asOf" && (c.timeline.event anchor).isNone then .ok .top
      else lookupTableApproxInt t.rows (c.anchor anchor) [(region, .strVal v)] col none
    | some _, none => .ok .top
    | _, _ => .definitelyErr

def compareAmounts : CmpOp → Amount → Amount → ApproxResult ApproxBool
  | .lt => aiLt
  | .le => aiLe
  | .gt => aiGt
  | .ge => aiGe
  | .eq => aiEq
  | .ne => aiNe

end LexKernel
