import LexKernel.Semantics.InputSchema

/-! One declaration of where an observation may enter a statutory program.
    The vocabulary describes channels, not the truth of their contents. -/

namespace LexKernel

def ConditionExpr.leaves : ConditionExpr → List ConditionExpr
  | .both a b | .either a b | .guarded _ a b => a.leaves ++ b.leaves
  | .neg a => a.leaves
  | .clause k a => .clause k a :: a.leaves
  | a => [a]

def StatutoryRule.leaves (r : StatutoryRule) :=
  r.pre.leaves ++ (r.exc.map ConditionExpr.leaves).getD []

/-- A question occurs at a specific precondition or exception of a rule.
    Read label and proof policy from the very same OpenSlot that is evaluated.
    The owning record is kept even for a superseded edition or an adaptation. -/
structure StatutorySlot where
  private mk ::
  rule : StatutoryRule
  branch : BranchKind
  question : OpenSlot

def StatutorySlot.slotId (s : StatutorySlot) : String := s.question.id

def StatutoryRule.slotSites (r : StatutoryRule) : List StatutorySlot :=
  let sites := fun branch leaves =>
    (slotOccurrences leaves).map (StatutorySlot.mk r branch)
  sites .preconditions r.pre.leaves ++ sites .exceptions ((r.exc.map ConditionExpr.leaves).getD [])

theorem StatutoryRule.slotSites_questions (r : StatutoryRule) :
    r.slotSites.map StatutorySlot.question = slotOccurrences r.leaves := by
  simp [slotSites,slotOccurrences,leaves,List.filterMap_append,Function.comp_def]

theorem StatutorySlot.assessment_without_proof (s : StatutorySlot) (id label : String)
    (h : s.question = .legal id label) : s.question.proofPolicy = none := by
  rw [h]; rfl

def ConditionExpr.guardKeys : ConditionExpr → List String
  | .both a b | .either a b => a.guardKeys ++ b.guardKeys
  | .guarded ks a b => ks ++ a.guardKeys ++ b.guardKeys
  | .clause _ a | .neg a => a.guardKeys
  | _ => []

structure TableRead where
  table : String
  column : String
  selector : String
  anchor : String
  deriving DecidableEq

/-- Keep the complete lookup and project its observation names from the
    same traversal used to check the table and column bindings. -/
private inductive Auxiliary
  | presence (key : String)
  | table (read : TableRead)

private def ValueExpr.auxiliary : {u : Dimension} → ValueExpr u → List Auxiliary
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    a.auxiliary ++ b.auxiliary
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => a.auxiliary
  | _, .ifAbsent k a b => .presence k :: (a.auxiliary ++ b.auxiliary)
  | _, .lookup id col k event => [.table ⟨id,col,k,event⟩]
  | _, _ => []

private def StatutoryRule.dates (r : StatutoryRule) : List String :=
  let transition := r.transition.map (fun t => [t.event])
  let effect := r.scopedEffect.map (fun e => [e.beginsEvent,e.occursEvent])
  let accrual := (r.obligation.bind (·.accrual)).map fun a =>
    a.trigger.event :: (a.alternative.map (fun t => [t.event,t.trigger.event])).getD []
  [r.anchor] ++ r.premiseDate.toList ++ r.effectiveUntil.toList ++ r.adaptedGrantEvent.toList ++
    (r.temporal.map (·.eventKeys)).getD [] ++ (r.grouping.map (·.uniformEvents)).getD [] ++
    transition.getD [] ++ effect.getD [] ++ accrual.getD []

structure ObservationKeys where
  flags : List String
  slotDeclarations : List OpenSlot
  quantities : List String
  tableReads : List TableRead
  rosters : List String
  events : List String
  otherFacts : List String
  guards : List String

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

namespace ObservationKeys

def ofRules (rules : List StatutoryRule) : ObservationKeys :=
  let leaves := rules.flatMap StatutoryRule.leaves
  let aux := (rules.flatMap (·.outputs)).flatMap (fun o => o.2.auxiliary) ++
    leaves.flatMap fun
      | .cmp _ a b => a.auxiliary ++ b.auxiliary
      | .absent k => [.presence k]
      | _ => []
  let reads := (aux.filterMap fun | .table r => some r | _ => none).eraseDups
  let flags := leaves.filterMap fun | .fact k .. => some k | _ => none
  let states := (rules.filterMap (·.transition)).flatMap (fun t => t.observed :: t.lawful.toList)
  let dates := rules.flatMap StatutoryRule.dates ++
    (leaves.flatMap fun | .temporal t => t.eventKeys | _ => []) ++
    reads.map (·.anchor)
  { flags := (flags ++ states).eraseDups
    slotDeclarations := (slotOccurrences leaves).eraseDups
    quantities := ((rules.flatMap StatutoryRule.inputs).map Prod.fst).eraseDups
    tableReads := reads
    rosters := ((rules.filterMap (·.roster)).map (·.id)).eraseDups
    events := (dates.filter (· != "asOf")).eraseDups
    otherFacts := ((aux.filterMap fun | .presence k => some k | _ => none) ++
      (rules.filterMap (·.grouping)).flatMap (fun g => g.sumKey :: g.uniformFacts)).eraseDups
    guards := (rules.flatMap (fun r => r.pre.guardKeys ++ (r.exc.map (·.guardKeys)).getD [])).eraseDups }

def slots (v : ObservationKeys) := v.slotDeclarations.map OpenSlot.id

def selectors (v : ObservationKeys) := (v.tableReads.map (·.selector)).eraseDups

def legalKeys (v : ObservationKeys) := legalQuestions v.slotDeclarations

def facts (v : ObservationKeys) := v.flags ++ v.quantities ++ v.selectors ++ v.otherFacts

/-- Fact presence tests may share a key with the fact they inspect. -/
private def checkChannels (v : ObservationKeys) (slotNames : List String) : Except String Unit := do
  let mut used := ["asOf"]
  for names in [v.events,slotNames,v.rosters,v.flags,v.quantities,v.selectors] do
    for k in names do
      if isBlankString k || used.contains k then throw ("conflicting observation channels: " ++ k)
    used := names ++ used
  for k in v.otherFacts do
    if isBlankString k || k == "asOf" || v.events.contains k || slotNames.contains k || v.rosters.contains k then
      throw ("expected a fact channel: " ++ k)
  let channels := v.facts ++ v.events ++ slotNames
  for key in v.guards do
    if v.legalKeys.contains key then throw ("legal answer cannot select a branch by its presence: " ++ key)
    unless channels.contains key do throw ("undeclared guard observation: " ++ key)

def check (v : ObservationKeys) : Except String Unit :=
  v.checkChannels v.slots

private def reservedFacts (constraints : List InputConstraint) (tables : List BiTemporalTable) :=
  let reserved := constraints.flatMap fun
    | .tableKey _ k | .retired k _ => [k]
    | .nonnegative _ ks => ks
    | .ratio _ a b c _ => [a,b,c]
    | .redundant .. | .assessmentContext .. => []
  reserved ++ (tables.flatMap (·.rows)).flatMap fun row => row.matchKeys.map Prod.fst

/-- Inputs constrained by a package can be read even without a corresponding
    expression in an active rule. A table token remains a separate vocabulary. -/
def checkReservedUses (leaves : List ConditionExpr) (constraints : List InputConstraint)
    (tables : List BiTemporalTable) : Except String Unit := do
  let assessments := legalQuestions (slotOccurrences leaves)
  let mut contextual := []
  for constraint in constraints do
    if let .assessmentContext key flag := constraint then
      if contextual.contains key then throw ("duplicate inquiry declaration: " ++ key)
      contextual := key :: contextual
      unless assessments.contains key do throw ("undeclared contextual assessment: " ++ key)
      unless leaves.any (fun | .fact k _ _ _ _ _ => k == flag | _ => false) do
        throw ("undeclared assessment context flag: " ++ flag)
  if assessments.isEmpty then return
  for k in reservedFacts constraints tables do
    if assessments.contains k then throw ("legal assessment used as fact: " ++ k)

/-- All readers of a fact, including bare presence tests, share its channel.
    No truth assignment or burden is applied before the record cutoff. -/
def checkFactRecord (c : Case) (k : String) : Except String Unit := do
  if (c.timeline.event k).isSome || (c.recorded k).isSome || c.hasSlot k ||
      (c.rosters.lookup k).isSome then throw ("misplaced fact: " ++ k)
  let value := c.fact k
  c.checkEvidenceDates k
  if let some (.evidence e) := value then e.checkObservation

private def checkEventRecord (c : Case) (k : String) : Except String Unit := do
  if (c.fact k).isSome || c.hasSlot k || (c.rosters.lookup k).isSome ||
      (c.disclosed k).isSome || (c.evidenceFrom k).isSome then throw ("misplaced event: " ++ k)
  c.checkEventDates k

private def checkSlotRecord (c : Case) (k : String) : Except String Unit := do
  if (c.fact k).isSome || (c.timeline.event k).isSome || (c.recorded k).isSome ||
      (c.rosters.lookup k).isSome then throw ("misplaced slot: " ++ k)
  c.checkEvidenceDates k

private def checkProofRecord (c : Case) (k : String) : Except String Unit := do
  if (c.assessment k).isSome then throw ("expected proof evidence: " ++ k)
  if let some e := c.slot k then e.checkObservation

/-- Check raw answers before the record cutoff, including inactive editions. -/
private def checkSlots (v : ObservationKeys) (c : Case) : Except String Unit := do
  for s in v.slotDeclarations do
    let k := s.id
    checkSlotRecord c k
    match s with
    | .proof _ => checkProofRecord c k
    | .legal .. =>
      if (c.slot k).isSome then throw ("expected legal assessment: " ++ k)
      if let some a := c.assessment k then
        unless hasVisibleText a.basis && hasVisibleText a.reason do
          throw ("missing assessment basis or reason: " ++ k)

/-- A new reader can introduce facts or proof questions without giving
    them a statutory proof standard. It cannot change the channel of an
    existing observation, reuse a legal answer or submit a derived result. -/
def checkEvidence (v : ObservationKeys) (raw : Case) (flags proofs : List String)
    (constraints : List InputConstraint) (tables : List BiTemporalTable) : Except String Unit := do
  let reserved := v.legalKeys ++ raw.derivedKeys ++ reservedFacts constraints tables
  for k in flags ++ proofs do
    if !hasVisibleText k || reserved.contains k then throw ("invalid evidence key: " ++ k)
  let combined := {v with flags := (v.flags ++ flags).eraseDups}
  combined.checkChannels (v.slots ++ proofs).eraseDups
  for k in flags do
    checkFactRecord raw k
    match raw.fact k with
    | none | some (.flag _) | some (.evidence _) => pure ()
    | _ => throw ("expected boolean evidence: " ++ k)
  for k in proofs do
    checkSlotRecord raw k
    checkProofRecord raw k

/-- Run on the original record. Selection by disclosure date, branch or
    version must not turn a legal conclusion into a submitted observation. -/
def checkRecord (v : ObservationKeys) (c : Case) : Except String Unit := do
  c.checkCutoff
  v.checkSlots c
  for k in v.facts.eraseDups do checkFactRecord c k
  for k in v.events do checkEventRecord c k
  for k in v.rosters do
    if c.present k || (c.disclosed k).isSome || (c.evidenceFrom k).isSome || (c.recorded k).isSome then
      throw ("misplaced roster: " ++ k)

end ObservationKeys

/-- A generated value is available exclusively through its typed port.
    Neither its presence, timing nor an alias can be used as a further input. -/
def StatutoryRule.indirectRead (r : StatutoryRule) (reserved : String → Bool) : Bool :=
  let v := ObservationKeys.ofRules [r]
  [v.slots,v.selectors,v.rosters,v.events,v.otherFacts,v.guards].any (·.any reserved) ||
    r.transition.any (fun s => [s.exercise,s.observed].any reserved || s.lawful.any reserved)

def ConditionExpr.invalidPort (leaf : ConditionExpr) (reserved : String → Bool)
    (allowed : List String) : Bool :=
  match leaf with
  | .fact k _ std bearer role fallback =>
    reserved k && (!allowed.contains k || std.isSome || bearer.isSome || role.isSome || fallback != .leaveOpen)
  | _ => false

end LexKernel
