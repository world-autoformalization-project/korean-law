import LexKernel.Semantics.CycleDiagnostics
import LexKernel.Ports.Judgment

namespace LexKernel.Application
open Lean Semantics Ports

private def nodeReference (p : CoreProgram) (i : Nat) : Json := Id.run do
  if let some r := p.rules[i]? then return .mkObj [("rule",.str r.id)]
  let index := i - p.rules.length
  match p.judgments[index]? with
  | some (.declared k) => return .mkObj [("judgment",judgment k.val)]
  | some (.supportPath id j) =>
    if let some (.declared k) := p.judgments[j]? then
      return .mkObj [("producer",.str id),("judgment",judgment k.val)]
    return .mkObj [("producer",.str id),("judgmentIndex",toJson j)]
  | _ => return .mkObj [("judgmentIndex",toJson index)]

/-- Project the graph and fixed point of one computation together.
    A shared graph must be the graph of the same program. -/
def resolutionFields (name : String) (p : CoreProgram) (env : CaseEnv) (l : EvalLayer)
    (r : RefEvalResult) (_computed : r = refEvalProgram p env l)
    (graph := p.graph) (_same : graph = p.graph := by rfl) : List (String × Json) :=
  let d := diagnoseCycles p env l r graph
  let summary := (name,Json.str d.status.label)
  if d.status == .decided then [summary] else
  let witness := fun (w : StepWitness) => Json.mkObj [
    ("source",nodeReference p w.source),("target",nodeReference p w.target),
    ("negative",toJson w.negative),("lower",toJson w.lower),("upper",toJson w.upper)]
  let edges := d.structural.inputs.foldl (fun n i => n + i.targets.length) 0
  [summary,("cycleDiagnostics",Json.mkObj [
    ("structural",.mkObj [("legacyStatus",.str d.structural.status.legacyLabel),
      ("positiveRecursion",toJson d.structural.positive),("cyclicEdges",toJson edges)]),
    ("oneStep",.mkObj [("positiveRecursion",toJson d.positive),
      ("witnesses",toJson (d.witnesses.map witness))])])]

end LexKernel.Application
