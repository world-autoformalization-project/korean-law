import LexKernel.Semantics.Compile

namespace LexKernel.Semantics

/-- The second coordinate records an odd number of negative edges. -/
abbrev SignedNode := Nat × Bool

def CoreCond.dependencies (p : CoreProgram) (neg : Bool) : CoreCond → List SignedNode
  | .atom (.judgment j) => [(p.rules.length + j,neg)]
  | .atom (.normValid r) => (List.range p.rules.length).filterMap fun i => do
      guard ((← p.rules[i]?).invalidates.contains r)
      return (i,!neg)
  | .nand a b => a.dependencies p (!neg) ++ b.dependencies p (!neg)
  | _ => []

def CoreCond.slots : CoreCond → List String
  | .atom (.slot k ..) | .atom (.assessment k) => [k]
  | .nand a b => a.slots ++ b.slots
  | _ => []

def CoreProgram.graph (p : CoreProgram) : List (List SignedNode) :=
  let rows := p.rules.zip (List.range p.rules.length)
  let byRule := rows.map fun (r,i) =>
    let attacks := rows.filterMap fun (a,j) =>
      if a.excludes.contains i || a.invalidates.contains i then some (j,true) else none
    r.pre.dependencies p false ++ (r.exc.map (·.dependencies p true)).getD [] ++ attacks
  let byKey := (List.range p.judgments.length).map fun j =>
    rows.flatMap fun (r,i) =>
      (if r.conclusions.contains j then [(i,false)] else []) ++
      (if r.rebuts.contains j then [(i,true)] else [])
  byRule ++ byKey

def reachable (graph : List (List SignedNode)) (allowed : Nat → Bool)
    (start : SignedNode) : List SignedNode :=
  let rec loop : Nat → List SignedNode → List SignedNode → List SignedNode
    | 0, seen, _ => seen
    | _+1, seen, [] => seen
    | fuel+1, seen, (n,parity)::queue =>
      let next := ((graph[n]?).getD []).map fun (k,b) => (k,parity != b)
      let fresh := next.eraseDups.filter fun node => allowed node.1 && !seen.contains node
      loop fuel (seen ++ fresh) (queue ++ fresh)
  loop (graph.length * 2) [start] [start]

def classify (graph : List (List SignedNode)) (result : RefEvalResult) : String := Id.run do
  let unknown := fun i => result.ruleTruth i == .tUnknown
  let nodes := (List.range graph.length).filter unknown
  if nodes.isEmpty then return "CONVERGED"
  let mut evenCycle := false
  for i in nodes do
    for (j,neg) in (graph[i]?).getD [] do
      if neg && unknown j then
        let reached := reachable graph unknown (j,true)
        if reached.contains (i,true) then return "ODD_CYCLE_UNDECIDED"
        if reached.contains (i,false) then evenCycle := true
  return if evenCycle then "WELL_FOUNDED_UNDECIDED" else "EPISTEMICALLY_UNDECIDED"

/-- A conservative dependency closure. It includes unsatisfied branches. -/
def slotDependencies (p : CoreProgram) (g : List (List SignedNode)) (i : Nat) : List String :=
  ((reachable g (fun _ => true) (i,false)).flatMap fun (j,_) =>
    match p.rules[j]? with
    | some r => r.pre.slots ++ (r.exc.map CoreCond.slots).getD []
    | none => []).eraseDups

theorem odd_cycle_detected :
    classify [[(1,false)],[(0,true)]] ⟨[false,false],[true,true]⟩ = "ODD_CYCLE_UNDECIDED" := by decide

theorem mutual_defeat_detected :
    classify [[(1,true)],[(0,true)]] ⟨[false,false],[true,true]⟩ = "WELL_FOUNDED_UNDECIDED" := by decide

theorem resolved_attacker_breaks_cycle :
    classify [[(1,true)],[(0,true)]] ⟨[false,false],[true,false]⟩ = "EPISTEMICALLY_UNDECIDED" := by decide

end LexKernel.Semantics
