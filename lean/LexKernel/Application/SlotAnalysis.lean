import LexKernel.Application.Assessment
import LexKernel.Application.Justification
import LexKernel.Ports.SlotAnalysis
import LexKernel.Semantics.Analysis
import LexKernel.Semantics.ExpressionCheck

namespace LexKernel.Application.SlotAnalysis
open Lean Semantics Ports Completion

/-- An assumption replaces an open observation only. All dates, including
    the start of a weak observation, are carried into historical replay. -/
def supply (c : Case) (a : Assignment) (legal : List String := []) : Case :=
  c.assumeSlots legal a.lookup

theorem unselected (c : Case) (a : Assignment) (k : String) (h : a.lookup k = none) :
    (supply c a).slot k = c.slot k := by simp [supply,Case.assumeSlots,h]

theorem supplied (c : Case) (a : Assignment) (s : Slot) (b : Bool)
    (h : a.lookup s.id = some b) :
    ((supply c a).slot s.id).map (·.resolvesTo3Opt (some s.standard)) =
      some (if b then Truth3.tTrue else .tFalse) := by
  cases b <;> simp [supply,Case.assumeSlots,h] <;> cases s.standard <;> rfl

theorem supplied_legal (c : Case) (a : Assignment) (legal : List String) (k : String) (b : Bool)
    (kind : legal.contains k = true) (h : a.lookup k = some b) :
    (supply c a legal).slot k = c.slot k ∧
    (supply c a legal).legalTruth k = (if b then .tTrue else .tFalse) := by
  have member : k ∈ legal := by simpa using kind
  cases b <;> simp [supply,Case.assumeSlots,Case.legalTruth,member,h,optBoolToTruth3]

private def declaration (owners : List (String × String)) (selected : List String)
    (s : StatutorySlot) : Except String Json := do
  let r := s.rule
  let some owner := owners.lookup r.id | throw ("missing declaration owner: " ++ r.id)
  return Json.mkObj [
    ("statuteId",.str owner),("rule",.str r.id),("source",.str r.source.id),
    ("article",.str r.source.article),("from",toJson r.source.startDate),
    ("untilExclusive",toJson r.source.endDate),("anchor",.str r.anchor),
    ("derivedFrom",toJson r.derivedFrom),("selected",toJson (selected.contains r.id)),
    ("branch",.str (if s.branch == .preconditions then "preconditions" else "exceptions"))]

private def column (c : Case) (q : Ports.SlotAnalysis.Query) (slot : OpenSlot) (mixed : Bool) : Json :=
  match slot with
  | .legal k _ => .mkObj [("id",.str k),("kind",.str "assessment"),
      ("basis",.str (if q.undecided.contains k then "undecided" else "omitted"))]
  | .proof s =>
    let (basis,std) := match c.slot s.id with
      | some (.proved v) => ("belowThresholdProved",some v)
      | some (.disproved v) => ("belowThresholdDisproved",some v)
      | some (.unproven _ v) => ("unproven",some v)
      | _ => (if q.undecided.contains s.id then "undecided" else "omitted",none)
    .mkObj ([("id",.str s.id),("basis",.str basis),("requiredStandard",label s.standard),
      ("submittedStandard",(std.map label).getD .null),
      ("evidenceFrom",toJson ((c.evidenceFrom s.id).map Date.iso)),
      ("disclosed",toJson ((c.disclosed s.id).map Date.iso))] ++
      if mixed then [("assumedStandard",label ProofStandard.beyondReasonableDoubt)] else [])

structure Reading where
  rule : Truth3
  support : Truth3
  judgment : Truth3

private def project (p : Program) [p.OriginTable] (i j : Nat) (r : StatutoryRule)
    (result : RefEvalResult) : Reading :=
  ⟨result.ruleTruth i,p.primarySupport result r,result.ruleTruth j⟩

structure Observation where
  epistemic : Reading
  adjudicative : Reading
  pleadingClosure : Reading

private def layers (f : Reading → Json) (o : Observation) : Json :=
  .mkObj [("epistemic",f o.epistemic), ("adjudicative",f o.adjudicative),
    ("pleadingClosure",f o.pleadingClosure)]

private def reading (r : Reading) : Json :=
  .mkObj [("rule",truth r.rule),("support",truth r.support),("judgment",truth r.judgment)]

private def profile (n : Nat) (a : Assignment) : Except String (Input n) := do
  if h : n = a.length then
    return fun i => if (a.get (Fin.cast h i)).2 then .tTrue else .tFalse
  else throw "slotAnalysis assignment width"

private def expressionCheck {n : Nat} (worlds : List (Input n × Truth3)) : Json :=
  if worlds.isEmpty then .mkObj [("status",.str "noAcceptedRows")] else
  match obstruction worlds with
  | none => .mkObj [("status",.str "representable")]
  | some (pos,neg) =>
    let vector := fun (ρ : Input n) => Json.arr (Array.ofFn (truth ∘ ρ))
    .mkObj [("status",.str "notRepresentable"), ("specified",toJson (cost (pos,neg))),
      ("positive",vector pos),
      ("negative",vector neg),("commonRefinement",vector (combine pos neg))]

private def summarize {n : Nat} (accepted : List (Input n × Observation)) (check : Bool) : Json :=
  let field := fun (f : Observation → Truth3) =>
    let worlds := accepted.map fun (ρ,o) => (ρ,f o)
    let values := worlds.map Prod.snd
    let base := Json.mkObj [("common",((agreed values).map truth).getD .null),
      ("values",toJson (values.eraseDups.map truth))]
    if check then base.setObjVal! "expressionCheck" (expressionCheck worlds) else base
  let layer := fun (f : Observation → Reading) =>
    Json.mkObj [("rule",field (Reading.rule ∘ f)),("support",field (Reading.support ∘ f)),
      ("judgment",field (Reading.judgment ∘ f))]
  .mkObj [("epistemic",layer (·.epistemic)),("adjudicative",layer (·.adjudicative)),
    ("pleadingClosure",layer (·.pleadingClosure))]

private def target (p : Program) [p.OriginTable] (id : String) :
    Except String (StatutoryRule × (Decision → Observation)) := do
  let some i := p.rules.findIdx? (·.id == id) | throw "unknown or inactive slotAnalysis target"
  let some r := p.rules[i]? | throw "invalid slotAnalysis rule index"
  let some j := p.keys.findIdx? (· == r.primary.canonical) | throw "missing primary judgment"
  let projectLayer := project p i (p.rules.length + j) r
  return (r,fun d => ⟨projectLayer d.epistemic,projectLayer d.adjudicative,projectLayer d.closure⟩)

/-- Withheld evidence must not become an editable column when projected away. -/
def checkVisibility (raw : Case) (slots : List String) : Except String Unit := do
  for k in slots do
    unless raw.visibleAtRecord k do throw ("slot not visible at record cutoff: " ++ k)

/-- A typed trial for a family of constrained cases. Validate the base
    record and target once, before any infeasible or rejected rows can
    be discarded. Keep per-assignment errors in the caller's trial log. -/
def prepareTrials (laws : List StatutePackage) (raw : Case) (id : String) (slots : List String) :
    Except String ((Fin slots.length → Bool) → Except String Observation) := do
  let catalog ← prepareCatalog laws
  let base ← assessSelection (← catalog.select raw)
  let p := base.program
  let c := base.input
  let (_,observe) ← target p id
  let q : Ports.SlotAnalysis.Query := ⟨id,slots,some [],[],false⟩
  let _ ← q.choices
  checkVisibility raw slots
  p.checkAnalysisSlots c slots
  let legal := p.legalSlotIds
  return fun bits => do
    let a := slots.zip (Array.ofFn bits).toList
    return observe (← checkedDecision (← catalog.select (supply c a legal)))

/-- Reuse the linked declarations. Every new record rechecks observations,
    recompiles guards, freezes historical premises and runs the fixed point. -/
@[nospecialize] def analyze {laws raw slice} (base : Assessment laws raw slice)
    [base.program.OriginTable] (q : Ports.SlotAnalysis.Query) : Except String Json := do
  checkVisibility raw q.slots
  let p := base.program
  let c := base.input
  let d := base.decision
  let choices ← q.choices
  let catalog ← prepareCatalog laws
  let (r,observe) ← target p q.rule
  let sites := p.slotSites
  let owners := laws.flatMap fun m => m.declaredRuleIds.map (·,m.statuteId)
  let selected := p.rules.map (·.id)
  p.checkAnalysisSlots c q.slots
  let legal := p.legalSlotIds
  let mixed := q.slots.any legal.contains
  let columns ← q.slots.mapM fun k => do
    let locations := sites.filter (·.slotId == k)
    let some s := locations.head? | throw ("unknown analysis slot: " ++ k)
    let refs ← locations.mapM (declaration owners selected)
    let value := (column c q s.question mixed).setObjVal! "question" (.str s.question.label)
    let value := value.setObjVal! "declarations" (toJson refs)
    match s.question.proofPolicy with
    | some policy => return value.setObjVal! "burdenBearer" (.str policy.bearer)
    | none => return value
  let mut rows := #[]
  let mut accepted := []
  for a in choices do
    let updated := supply c a legal
    let values := ("assignment",toJson (a.map Prod.snd))
    match catalog.select updated slice >>= assessSelection with
    | .error reason => rows := rows.push (Json.mkObj [values,("error",.str reason)])
    | .ok trial =>
      let sample := observe trial.decision
      accepted := (← profile q.slots.length a,sample) :: accepted
      rows := rows.push (Json.mkObj [values,("decision",layers reading sample),
        ("inputContradictions",toJson trial.diagnostics)])
  let result := Json.mkObj ([("rule",.str q.rule),("primary",judgment r.primary.canonical),
    ("scope",.str (if q.explicit.isSome then "listed" else "independent")),
    ("slots",toJson columns),
    ("current",layers reading (observe d)), ("accepted",toJson accepted.length),
    ("summary",summarize accepted.reverse q.expressionCheck),("rows",toJson rows)] ++
    if mixed then [] else [("assumedStandard",label ProofStandard.beyondReasonableDoubt)])
  return result

end LexKernel.Application.SlotAnalysis
