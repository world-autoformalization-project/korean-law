import LexKernel.Ports.CaseInput
import LexKernel.NormativeIR.Enactment

/-! The caller supplies only records. Use the declared instrument to obtain the
    fully typed key, and reject misplaced evidence before filtering by date. -/
namespace LexKernel.Ports.EnactmentInput
open Lean LexKernel.Enactment

structure Request where
  profile : Enactment.Profile
  records : List (Judgment × Case)
  dispute : Case

private def exact (j : Json) (keys : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless keys.contains k do throw ("unexpected enactment field: " ++ k)

private def dates : TemporalEffect → List String
  | .dayLE a b _ => [a,b].filterMap fun | .event k => some k | _ => none
  | .nextDay keys event => keys ++ event.toList
  | .onOrBefore a b | .window a b .. => [a,b]
  | .elapsed k _ => [k]
  | .duration _ => []

private def record (rules : List StatutoryRule) (j : Json) (dispute := false) :
    Except String Case := do
  exact j (["timeline","facts","slotInputs","rosters"] ++ if dispute then ["procedure"] else [])
  let t ← j.getObjVal? "timeline"
  exact t ["asOf","events","recorded","evidenceFrom","disclosed","requiredEvents"]
  let leaves := rules.flatMap StatutoryRule.leaves
  let events := (rules.flatMap fun r => r.anchor :: r.premiseDate.toList) ++
    (leaves.flatMap fun | .temporal e => dates e | _ => [])
  exact (optional t "events" (.mkObj [])) events
  let slots := leaves.filterMap fun | .slot s => some s.id | _ => none
  exact (optional j "slotInputs" (.mkObj [])) slots
  let facts := leaves.filterMap fun | .fact k .. | .absent k => some k | _ => none
  for (k,v) in ← fields (← j.getObjVal? "facts") do
    unless facts.contains k do throw ("unknown or misplaced proceeding fact: " ++ k)
    match ← parseFact v with
    | .flag _ | .evidence _ | .absent => pure ()
    | _ => throw ("expected Boolean evidence: " ++ k)
  let c ← parseCase j
  checkRosters rules c.rosters
  return c

def parse (profiles : List Enactment.Profile) (j : Json) : Except String Request := do
  exact j ["plan","records","dispute"]
  let name ← string j "plan"
  let [profile] := profiles.filter (·.name == name) | throw "unknown or ambiguous enactment plan"
  let dispute ← record profile.dispute (← j.getObjVal? "dispute") true
  let due := profile.plan.measures.filter fun m => m.date.le dispute.timeline.asOf
  let records ← (← (← j.getObjVal? "records").getArr?).toList.mapM fun row => do
    exact row ["instrument","record"]
    let ref ← row.getObjVal? "instrument"
    exact ref ["kind","id"]
    unless (← string ref "kind") == "action" do throw "expected action instrument"
    let id : Instrument := ⟨← string ref "id"⟩
    let [m] := due.filter (·.id == id) | throw "unlisted or future instrument"
    let [(_,inputs)] := profile.proceedings.filter (·.1 == id) | throw "missing or ambiguous input profile"
    let c ← record inputs (← row.getObjVal? "record")
    unless c.timeline.asOf == m.date do throw "wrong commencement cutoff"
    return (← m.key,c)
  -- Validate even rows beyond the first unresolved step.
  unless due.length == records.length && (records.map Prod.fst).eraseDups.length == records.length do
    throw "missing or duplicate instrument record"
  return ⟨profile,records,dispute⟩

end LexKernel.Ports.EnactmentInput
