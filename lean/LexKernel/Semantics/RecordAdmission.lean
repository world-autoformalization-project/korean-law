import LexKernel.Semantics.Inquiries
import LexKernel.Semantics.PathRecord

/-! Admit facts and evidence against the entire static vocabulary before applying the record cutoff. -/
namespace LexKernel

/-- Knowing the syntax of a selector precedes knowing which tokens the
    visible record supplies. Missing selectors remain open. -/
def Case.checkSelector (c : Case) (k : String) (allowed : String → Bool := fun _ => true) :
    Except String Unit :=
  match c.fact k with
  | none => .ok ()
  | some (.text token) =>
    if allowed token then .ok () else .error ("unknown table key " ++ k)
  | _ => .error ("invalid table key " ++ k)

namespace ObservationKeys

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

/-- Ordinary evidence and disclosed argument premises share a shape.
    A missing entry differs from an explicit absence marker on a quantity. -/
private def checkFlag (c : Case) (k : String) : Except String Unit := do
  match c.fact k with
  | none | some (.flag _) | some (.evidence _) => pure ()
  | _ => throw ("expected boolean evidence: " ++ k)

private def checkNumericFacts (v : ObservationKeys) (c : Case) : Except String Unit := do
  for (k,u) in v.units do
    match c.fact k with
    | none | some .absent | some (.number _) => pure ()
    | some (.wonInterval _) => unless u == .won do throw ("expected won input: " ++ k)
    | _ => throw ("expected integer input: " ++ k)

/-- Check the type of every declared value once, before disclosure,
    edition selection, slicing or replay. A bare presence test does not
    prescribe a type. Proof burdens depend on the actual edition. -/
def checkValues (v : ObservationKeys) (c : Case) : Except String Unit := do
  for k in v.flags do checkFlag c k
  v.checkNumericFacts c
  for k in v.selectors do c.checkSelector k

def checkEvidence (v : ObservationKeys) (raw : Case) (flags proofs : List String)
    (constraints : List InputConstraint) (tables : List BiTemporalTable) : Except String Unit := do
  Inquiry.checkEvidence (Inquiry.fromInputs constraints) (flags ++ proofs)
  v.checkEvidenceChannels raw flags proofs constraints tables
  raw.checkGraph flags
  for k in flags do
    checkFactRecord raw k
    checkFlag raw k
  for k in proofs do
    checkSlotRecord raw k
    checkProofRecord raw k

/-- Run on the original record. Selection by disclosure date, branch or
    version must not turn a legal conclusion into a submitted observation. -/
def checkRecord (v : ObservationKeys) (c : Case) : Except String Unit := do
  c.checkCutoff
  c.checkGraph v.facts
  v.checkValues c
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

theorem values_of_checkRecord {v : ObservationKeys} {c : Case}
    (ok : v.checkRecord c = .ok ()) : v.checkValues c = .ok () := by
  unfold checkRecord at ok
  cases cut : c.checkCutoff with
  | error => rw [cut] at ok; cases ok
  | ok =>
    rw [cut] at ok
    cases graph : c.checkGraph v.facts with
    | error => rw [graph] at ok; cases ok
    | ok =>
      rw [graph] at ok
      cases h : v.checkValues c with
      | error => rw [h] at ok; cases ok
      | ok => rfl

end ObservationKeys
end LexKernel
