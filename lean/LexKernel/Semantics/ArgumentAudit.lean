import LexKernel.Semantics.SupportTrace
import LexKernel.Semantics.StatutoryArguments

/-! Compare the same recorded case with and without authored arguments.
    Reachability over the compiled graph describes possible dependencies.
    It cannot establish that any particular argument caused a change. -/
namespace LexKernel.Semantics.ArgumentAudit
open Justification

structure Layers where
  epistemic : Truth3
  adjudicative : Truth3
  closure : Truth3
  deriving Repr, DecidableEq

/-- A path can be structurally exposed even when all its values agree.
    If a changed value lacks even a potential dependency, fail the audit. -/
structure Observation where
  baseline : Layers
  joined : Layers
  potentialArguments : List String
  accounted : potentialArguments = [] → baseline = joined

def Observation.changed (o : Observation) (l : EvalLayer) : Bool :=
  let read := fun (x : Layers) => match l with
    | .epistemic => x.epistemic
    | .adjudicative => x.adjudicative
    | .pleadingClosure => x.closure
  read o.baseline != read o.joined

/-- Only statutory rows have a baseline. No default verdict is assigned
    to a new argument, an unavailable rule or an undeclared support path. -/
structure Report where
  rules : List (String × Observation)
  judgments : List (Judgment × Observation)
  paths : List ((String × Judgment) × Observation)

def Report.status (r : Report) (id : String) := r.rules.lookup id
def Report.lookup (r : Report) (k : Judgment) := r.judgments.lookup k.canonical
def Report.support (r : Report) (id : String) (k : Judgment) :=
  r.paths.lookup (id,k.canonical)

private def readNode (d : Decision) (i : Nat) : Layers :=
  ⟨d.epistemic.ruleTruth i,d.adjudicative.ruleTruth i,d.closure.ruleTruth i⟩

/-- Argument compilation changes evidence constants by layer. The attack
    and warrant lists are common. Check that the underlying history layers
    also agree on node identities and signed edges before sharing the graph. -/
private def checkTopology (p : Program) (c : Case) (joined : CoreProgram)
    (arguments : List String) : Except String Unit := do
  let ids := p.rules.map (·.id)
  let first := p.historyLayer c .epistemic
  let graph := first.graph
  unless first.rules.map (·.id) == ids &&
      first.judgments.take p.keys.length == p.keys.map Judgment.ir &&
      joined.rules.map (·.id) == ids ++ arguments &&
      joined.judgments.take first.judgments.length == first.judgments do
    throw "unexpected argument graph layout"
  for l in [EvalLayer.adjudicative, .pleadingClosure] do
    let other := p.historyLayer c l
    unless other.rules.map (·.id) == ids && other.judgments == first.judgments &&
        other.graph == graph do throw "inconsistent statutory layer dependencies"

private def observe (baseline joined : Decision) (graph : List (List SignedNode))
    (arguments : List (String × Nat)) (atOccurrence : Nat → List String) (before after : Nat) : Except String Observation := do
  let reached := if arguments.isEmpty then [] else reachable graph (fun _ => true) (after,false)
  -- At a filtered cutoff, a current premise may already be a constant.
  -- Its audited dependencies belong to the graph that supplied it.
  let inherited := reached.flatMap fun (i,_) => atOccurrence i
  let ids := arguments.filterMap fun (id,i) =>
    if inherited.contains id || reached.any (·.1 == i) then some id else none
  let b := readNode baseline before
  let j := readNode joined after
  if h : ids = [] → b = j then return ⟨b,j,ids,h⟩
  else throw "unexplained change in statutory result"

/-- One trusted comparison boundary. Both evaluations use the same packages,
    selection policy, record cutoff and procedural closure. A combined result
    cannot be supplied by the caller in place of the independent baseline. -/
def auditCase (laws : List StatutePackage) (c : Case) (ctx : Context) (d : Dispute)
    (warrants : List StatutoryArguments.Warrant := []) : Except String Report := do
  let s ← selectUnstipulated laws c
  let r ← StatutoryArguments.resolve s ctx d warrants
  let p := r.selection
  let arguments := d.arguments.map (·.id)
  let prog := r.program
  checkTopology p c.atRecord prog arguments
  let indexed := arguments.zip ((List.range arguments.length).map (p.rules.length + ·))
  let compare := observe (p.historyDecision c) r.decision prog.graph indexed r.occurrenceContributors
  let rows := p.rules.zip (List.range p.rules.length)
  let rules ← rows.mapM fun (rule,i) => do
    return (rule.id, ← compare i i)
  let judgments ← (p.keys.zip (List.range p.keys.length)).mapM fun (k,j) => do
    return (k, ← compare (p.rules.length+j) (prog.rules.length+j))
  let paths ← rows.mapM fun (rule,i) =>
    rule.claims.mapM fun k => do
      let before := supportNode p i rule k
      let path := JudgmentKeyIR.supportPath rule.id (p.keys.indexOf k)
      let after := if prog.judgments.contains path then
          prog.rules.length + prog.judgments.indexOf path else i
      return ((rule.id,k), ← compare before after)
  return ⟨rules,judgments,paths.flatten⟩

end LexKernel.Semantics.ArgumentAudit
