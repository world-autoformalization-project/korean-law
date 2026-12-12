import LexKernel.Semantics.Transitions

/-! One observation, separate proceedings. Only the evidence and its dates
    move. Each program supplies its own proof standard and burden. -/
namespace LexKernel.SlotEvidence

structure Stage where
  name : String
  laws : List StatutePackage
  target : Slot
  procedure : Procedure

private def transfer {α : Type} (f : String → Option α) (source target k : String) :=
  if k = target then f source else if k = source then none else f k

/-- The common record is normalized before binding. Validation of the
    unfiltered input and of all declared policies belongs to compare. -/
def Stage.input (s : Stage) (source : String) (raw : Case) : Case :=
  let c := raw.atRecord
  {c with
    procedure := s.procedure
    rosters := c.stageRosters (s.laws.flatMap StatutePackage.rules)
    slot := transfer c.slot source s.target.id
    evidenceFrom := transfer c.evidenceFrom source s.target.id
    disclosed := transfer c.disclosed source s.target.id}

theorem Stage.at_exercise (s : Stage) (source : String) (raw : Case) (d : Date) :
    ((s.input source raw).atExercise d).slot s.target.id =
      (raw.atRecord.atExercise d).slot source := by
  simp [input, Case.atExercise, transfer]

theorem Stage.source_removed (s : Stage) (source : String) (raw : Case)
    (separate : source ≠ s.target.id) :
    (s.input source raw).slot source = none ∧
    (s.input source raw).evidenceFrom source = none ∧ (s.input source raw).disclosed source = none := by
  simp [input, transfer, separate]

theorem Stage.unrelated (s : Stage) (source : String) (raw : Case) (k : String)
    (other : k ≠ s.target.id) (different : k ≠ source) :
    (s.input source raw).slot k = raw.atRecord.slot k := by
  simp [input, transfer, other, different]

structure Assessment (source : String) (raw : Case) where
  stage : Stage
  program : Program
  decision : Decision
  built : buildProgram stage.laws (stage.input source raw) = .ok program
  decided : decision = program.historyDecision (stage.input source raw)

private def validate (source : String) (raw : Case) (stages : List Stage) : Except String Unit := do
  let names := stages.map Stage.name
  let ids := stages.map (·.target.id)
  if names.isEmpty || names.any isBlankString || names.eraseDups != names || ids.eraseDups != ids then
    throw "missing or duplicate proceeding or destination"
  let reserved := fun k => k == "asOf" || (raw.timeline.event k).isSome ||
    (raw.recorded k).isSome || (raw.rosters.lookup k).isSome || (raw.fact k).isSome
  if !raw.stipulations.isEmpty || isBlankString source || reserved source || ids.contains source then
    throw "ambiguous evidence source or stipulated result"
  let dates := [some raw.timeline.asOf,raw.evidenceFrom source,raw.disclosed source]
  if (raw.timeline.event "asOf").isSome || dates.any (·.any fun d => Date.parse d.iso != some d) then
    throw "invalid observation date or cutoff"
  match raw.slot source with
  | some (.proved _) | some (.disproved _) => pure ()
  | some (.unproven who _) => if isBlankString who then throw "empty burden bearer"
  | some _ => throw "presumption or fiction is not an observation"
  | none =>
    if (raw.evidenceFrom source).isSome || (raw.disclosed source).isSome then
      throw "dates without slot evidence"
  let mut all := []
  for s in stages do
    let key := s.target.id
    if reserved key || (raw.slot key).isSome || (raw.evidenceFrom key).isSome ||
        (raw.disclosed key).isSome then throw ("occupied destination: " ++ key)
    let rules ← checkedRules s.laws
    let slots := (rules.flatMap StatutoryRule.leaves).filterMap fun | .slot x => some x | _ => none
    unless slots.any (·.id == key) do throw ("undeclared destination: " ++ key)
    checkSlotSchema (s.target :: slots)
    all := rules ++ all
  let leaves := all.flatMap StatutoryRule.leaves
  let quantities := all.flatMap StatutoryRule.inputs
  checkSharedObservations all
  checkRosters (all.filter (·.activeAt raw.atRecord)) raw.rosters
  if (quantities.lookup source).isSome || all.any (fun r => r.roster.any (·.id == source)) || leaves.any (fun
      | .slot x => x.id == source
      | .fact k .. => k == source
      | _ => false) then throw "source must be independent of statutory inputs"

private def assess (source : String) (raw : Case) (s : Stage) :
    Except String (Assessment source raw) := do
  let c := s.input source raw
  match h : buildProgram s.laws c with
  | .error e => throw e
  | .ok p =>
    let d := p.historyDecision c
    let _ ← p.transitions c d.closure
    return ⟨s,p,d,h,rfl⟩

/-- The author names each permitted use explicitly. No conclusions, earlier
    burden resolutions or modified cases pass between proceedings. -/
def compare (source : String) (raw : Case) (stages : List Stage) :
    Except String (List (Assessment source raw)) := do
  validate source raw stages
  stages.mapM (assess source raw)

end LexKernel.SlotEvidence
