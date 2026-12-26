import LexKernel.Semantics.ObservationKeys
import LexKernel.Semantics.PathRecord

/-! Admit facts and evidence against the entire static vocabulary before applying the record cutoff. -/
namespace LexKernel.ObservationKeys

/-- All readers of a fact, including bare presence tests, share its channel.
    No truth assignment or burden is applied before the record cutoff. -/
private def checkFactRecord (c : Case) (k : String) : Except String Unit := do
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

def checkEvidence (v : ObservationKeys) (raw : Case) (flags proofs : List String)
    (constraints : List InputConstraint) (tables : List BiTemporalTable) : Except String Unit := do
  v.checkEvidenceChannels raw flags proofs constraints tables
  raw.checkGraph flags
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
  c.checkGraph v.facts
  v.checkSlots c
  for k in v.facts.eraseDups do checkFactRecord c k
  for k in v.events do checkEventRecord c k
  for k in v.rosters do
    if c.present k || (c.disclosed k).isSome || (c.evidenceFrom k).isSome || (c.recorded k).isSome then
      throw ("misplaced roster: " ++ k)

/-- Admission checks the whole declared vocabulary before any temporal
    projection, even when a graph-dependent rule is not in force. -/
theorem graph_of_checkRecord {v : ObservationKeys} {c : Case}
    (ok : v.checkRecord c = .ok ()) : c.checkGraph v.facts = .ok () := by
  unfold checkRecord at ok
  cases cutoff : c.checkCutoff with
  | error => rw [cutoff] at ok; cases ok
  | ok =>
    rw [cutoff] at ok
    cases graph : c.checkGraph v.facts with
    | error => rw [graph] at ok; cases ok
    | ok => rfl

end LexKernel.ObservationKeys
