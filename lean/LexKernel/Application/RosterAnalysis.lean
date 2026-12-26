import LexKernel.Semantics.Completion
import LexKernel.Application.Assessment
import LexKernel.Ports.Judgment

/-! Exact over the unknown memberships of one closed roster. Evidence,
    procedure, other rosters and all remaining uncertainty stay as supplied. -/
namespace LexKernel.Application.RosterAnalysis
open Ports (truth)
open Lean Semantics

export Completion (Assignment assignments assignments_length mem_assignments assignments_unique)

structure Sample where
  choices : Assignment
  epistemic : Truth3
  adjudicative : Truth3
  pleadingClosure : Truth3

private def witness (a : Assignment) : Json :=
  .mkObj (a.map fun (id,b) => (id,toJson b))

/-- Reuse one membership choice at every occurrence of every count in the case.
    No row is deleted, so the same witnesses can be replayed by setting included. -/
private def fill (r : Roster) (a : Assignment) : Roster :=
  rosterOf (r.rows.map fun m =>
    { m with included := (a.lookup m.id).map (fun b => if b then .tTrue else .tFalse)
        |>.getD (r.membership m) }) false

def samples (laws : List StatutePackage) (c : Case) (slice : List String)
    (roster rule : String) : Except String (List String × List Sample) := do
  let some r := c.rosters.lookup roster | throw ("missing roster: " ++ roster)
  if r.openWorld then throw "rosterAnalysis requires a closed roster"
  let ids := (r.rows.filter fun m => r.membership m == .tUnknown).map (·.id)
  if ids.length > 8 then throw "rosterAnalysis limit: 8 uncertain members"
  let selected ← selectProgram laws c slice
  let p := selected.program
  let c := selected.input
  let rules := p.rules.map (·.id)
  unless rules.contains rule do throw ("unknown or inactive rosterAnalysis target: " ++ rule)
  let index := rules.indexOf rule
  let rows ← (assignments ids).mapM fun a => do
    let updated := c.rosters.map fun (k,v) => (k, if k == roster then fill r a else v)
    let completed := {c with rosters := updated}
    -- Membership changes cannot alter rule or version selection. Recheck
    -- the roster and every case-level consistency constraint before counting.
    checkRosters p.rules updated
    let decision ← (checkedDecision p completed).mapError fun reason =>
      "invalid roster completion " ++ (witness a).compress ++ ": " ++ reason
    return Sample.mk a (decision.epistemic.ruleTruth index)
      (decision.adjudicative.ruleTruth index) (decision.closure.ruleTruth index)
  return (ids, rows)

private def layer (rows : List Sample) (value : Sample → Truth3) : Json :=
  let buckets := [("true",Truth3.tTrue),("false",.tFalse),("unknown",.tUnknown)].map fun (key,v) =>
    (key, rows.filter (fun s => value s == v))
  let witnesses := buckets.filterMap fun (key,xs) => xs.head?.map (fun s => (key,witness s.choices))
  let consensus := match witnesses with
    | [(key,_)] => key
    | _ => "mixed"
  .mkObj [("consensus",.str consensus),
    ("common",(Completion.agreed (rows.map value)).map truth |>.getD .null),
    ("counts",.mkObj (buckets.map fun (key,xs) => (key,toJson xs.length))),
    ("witnesses",.mkObj witnesses)]

def analyze (laws : List StatutePackage) (c : Case) (slice : List String)
    (roster rule : String) : Except String Json := do
  let (ids,rows) ← samples laws c slice roster rule
  return .mkObj [("roster",.str roster), ("rule",.str rule),
    ("uncertainMembers",toJson ids), ("assignments",toJson rows.length),
    ("epistemic",layer rows Sample.epistemic),
    ("adjudicative",layer rows Sample.adjudicative),
    ("pleadingClosure",layer rows Sample.pleadingClosure)]

end LexKernel.Application.RosterAnalysis
