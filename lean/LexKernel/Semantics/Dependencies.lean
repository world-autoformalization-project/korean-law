import LexKernel.Semantics.RefEvaluator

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
      if a.targetsRule i then some (j,true) else none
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

/-- Only the strongest residual negative-cycle classification is used for
    the legacy scalar. Positive recursion is an independent property. -/
inductive ResidualStatus where
  | decided | unresolved | evenNegative | oddNegative
  deriving DecidableEq, Repr

def ResidualStatus.label : ResidualStatus → String
  | .decided => "CONVERGED"
  | .unresolved => "UNRESOLVED"
  | .evenNegative => "WELL_FOUNDED_UNDECIDED"
  | .oddNegative => "ODD_CYCLE_UNDECIDED"

def ResidualStatus.legacyLabel (s : ResidualStatus) : String :=
  if s == .unresolved then "EPISTEMICALLY_UNDECIDED" else s.label

/-- Targets depending on one coordinate of the split-polarity operator. -/
structure CycleInputs where
  source : Nat
  negative : Bool
  targets : List Nat

structure ResidualCycles where
  status : ResidualStatus
  positive : Bool
  inputs : List CycleInputs

/-- Retain only edges on a closed walk of undecided nodes. For a dependency
    target → source, a path back from source to target closes the walk.
    Collect each source's dependents together so they can share a probe. -/
def residualCycles (graph : List (List SignedNode)) (result : RefEvalResult) : ResidualCycles := Id.run do
  let openBits := (result.lower.zipWith (· != ·) result.upper).toArray
  let unknown := fun i => (openBits[i]?).getD false
  let nodes := (List.range graph.length).filter unknown
  if nodes.isEmpty then return ⟨.decided,false,[]⟩
  let mut dependents : Array (List SignedNode) := Array.mkArray graph.length []
  for target in nodes do
    for (source,neg) in ((graph[target]?).getD []).eraseDups do
      if unknown source then
        dependents := dependents.modify source ((target,neg) :: ·)
  let mut status := ResidualStatus.unresolved
  let mut positive := false
  let mut inputs := []
  let positiveGraph := graph.map (·.filter (!·.2))
  for source in nodes do
    let outgoing := (dependents[source]?).getD []
    if outgoing.isEmpty || ((graph[source]?).getD []).isEmpty then continue
    let reached := reachable graph unknown (source,false)
    for neg in [false,true] do
      let targets := outgoing.filterMap fun (target,sign) => do
        guard (sign == neg && (reached.contains (target,true) || reached.contains (target,false)))
        return target
      if targets.isEmpty then continue
      inputs := ⟨source,neg,targets.reverse⟩ :: inputs
      if neg then
        if targets.any (fun i => reached.contains (i,false)) then status := .oddNegative
        else if status != .oddNegative then status := .evenNegative
      else if !positive then
        let same := reachable positiveGraph unknown (source,false)
        positive := targets.any fun i => same.contains (i,false)
  return ⟨status,positive,inputs.reverse⟩

/-- Legacy structural label only. It cannot establish the cause of an
    unknown value. Public consumers use the checked one-step diagnostics. -/
def classify (graph : List (List SignedNode)) (result : RefEvalResult) : String :=
  (residualCycles graph result).status.legacyLabel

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
