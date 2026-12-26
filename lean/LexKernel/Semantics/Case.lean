import LexKernel.Semantics.PathInput
import LexKernel.Semantics.Calendar
import LexKernel.Semantics.Roster

/-! Observations, their record cutoff and their legal onset. This layer
    does not select a rule, evaluate a quantity or interpret an observation. -/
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
  /-- Raw graph for a projection in this record. Its observed values and
      dates are checked against this query before accepting the record. -/
  pathQuery : Option Reachability.Snapshot := none

/-- One scoped record. Grouping and allocation may consume it after
    validation but do not define the shape of the input. -/
structure RelationRow where
  id : String
  scope : String
  bindings : List (String × String)
  input : Case
  unresolved : List String := []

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
    pathQuery := c.pathQuery.filter (fun s => !later s.observed)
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
  case e_pathQuery =>
    cases c.pathQuery with
    | none => rfl
    | some s => cases h : c.timeline.asOf.lt s.observed <;> simp [Option.filter,h]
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

/-- Shared by the direct evaluator and the transport decoder. The decoder
    also enumerates optional observations outside the statutory vocabulary. -/
def Case.checkCutoff (c : Case) : Except String Unit := do
  unless c.timeline.asOf.isValid do throw "invalid cutoff"
  if (c.timeline.event "asOf").isSome then throw "asOf is reserved"

def Case.checkEvidenceDates (c : Case) (k : String) : Except String Unit := do
  let onset := c.evidenceFrom k
  let disclosed := c.disclosed k
  if !onset.all Date.isValid || !disclosed.all Date.isValid then throw ("invalid observation date: " ++ k)
  if (onset.isSome || disclosed.isSome) && (c.fact k).isNone && !c.hasSlot k && !c.derivedKeys.contains k then
    throw ("date without evidence: " ++ k)

def Case.checkEventDates (c : Case) (k : String) : Except String Unit := do
  let event := c.timeline.event k
  let recorded := c.recorded k
  unless event.all Date.isValid && recorded.all Date.isValid do throw ("invalid event date: " ++ k)
  if let some known := recorded then
    let some date := event | throw ("record without event: " ++ k)
    unless date.le known do throw ("record before event: " ++ k)

/-- At a past exercise, a current record may identify the relevant details
    without establishing their values on that earlier date. -/
def Case.deferred (c : Case) (k : String) : Bool :=
  (c.evidenceFrom k).any (c.timeline.asOf.lt ·)

/-- The guard, evaluator and trace must all see the same public judgment,
    including a stipulation written from its counterparty's perspective. -/
def Case.stipulation (c : Case) (k : Judgment) : Option Truth3 :=
  (c.stipulations.find? (fun s => s.1.canonical == k.canonical)).map Prod.snd

/-- Change the observation cutoff without discarding any raw entries.
    Use atRecord to hide unavailable information after checking the input. -/
def Case.withCutoff (c : Case) (d : Date) : Case :=
  {c with timeline := {c.timeline with asOf := d}}

@[simp] theorem Case.withCutoff_last (c : Case) (a b : Date) :
    (c.withCutoff a).withCutoff b = c.withCutoff b := rfl

/-- Re-evaluate a projected record at an earlier exercise. Retrospective
    evidence stays available when it speaks to that date. Preserve the
    onset marker even after hiding the value so replay cannot enable a
    fallback. Scheduled events remain available for comparison. -/
def Case.atExercise (c : Case) (date : Date) : Case :=
  let event := c.timeline.event
  let visible := fun k => !(c.evidenceFrom k).any (date.lt ·)
  {c with
    timeline := ⟨date,event⟩
    pathQuery := c.pathQuery.filter (fun s => !date.lt s.observed)
    fact := fun k => if visible k then c.fact k else none
    assessment := fun k => if visible k then c.assessment k else none
    slot := fun k => if visible k then c.slot k else none}

@[simp] theorem Case.atExercise_idem (c : Case) (d : Date) :
    (c.atExercise d).atExercise d = c.atExercise d := by
  unfold Case.atExercise
  dsimp only
  congr 1
  case e_pathQuery =>
    cases c.pathQuery with
    | none => rfl
    | some s => cases h : d.lt s.observed <;> simp [Option.filter,h]
  all_goals funext k <;> cases h : (c.evidenceFrom k).any (d.lt ·) <;> simp [h]

theorem Case.onset_deferred (c : Case) (d : Date) (k : String)
    (later : (c.evidenceFrom k).any (d.lt ·) = true) :
    (c.atExercise d).deferred k = true ∧
    (c.atExercise d).fact k = none ∧ (c.atExercise d).slot k = none ∧
    (c.atExercise d).assessment k = none := by
  simp [Case.deferred,Case.atExercise,later]

def evidence (c : Case) (k : String) : Option (EpistemicStatus String) :=
  match c.fact k with
  | some (.evidence e) => some e
  | some (.flag true) => some (.proved .beyondReasonableDoubt)
  | some (.flag false) => some (.disproved .beyondReasonableDoubt)
  | _ => none

theorem Case.stipulation_correlative (c : Case) (p : Position) :
    c.stipulation (.position p.correlative) = c.stipulation (.position p) := by
  simp [stipulation,Judgment.canonical,correlative_identity]

/-- Ordinary submissions are distinct from an internal stage's derived
    record. A declaration authorizes a judgment in either correlative
    form, never another judgment with a similar display name. -/
def Case.checkOriginal (c : Case) (allowed : List Judgment) : Except String Unit :=
  if c.derivedKeys.isEmpty then
    if decide (c.stipulations.map (·.1.canonical)).Nodup then
      if c.stipulations.all (fun x =>
          allowed.any (·.canonical == x.1.canonical)) then .ok ()
      else .error "non-stipulable judgment"
    else .error "duplicate stipulation"
  else .error "expected original observations"

end LexKernel
