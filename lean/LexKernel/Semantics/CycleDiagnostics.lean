import LexKernel.Semantics.Dependencies

namespace LexKernel.Semantics

/-- A single changed output bit when one signed input coordinate is flipped.
    Lower and upper are separate experiments; the other coordinate is fixed.
    Different edges need not be witnessed by the same experiment. -/
structure StepWitness where
  source : Nat
  target : Nat
  negative : Bool
  lower : Bool
  upper : Bool
  deriving DecidableEq, Repr

structure CycleDiagnostics where
  structural : ResidualCycles
  status : ResidualStatus
  positive : Bool
  witnesses : List StepWitness

private def probe (p : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (r : RefEvalResult) (upper : Bool) (input : CycleInputs) : Array Bool :=
  let pos := if upper then r.upper else r.lower
  let neg := if upper then r.lower else r.upper
  let flip := fun xs => List.set xs input.source (!(getBool xs input.source))
  let changed := if input.negative then stepProgram p env layer upper pos (flip neg)
    else stepProgram p env layer upper (flip pos) neg
  changed.toArray

/-- The conservative graph remains intact for provenance. Probe only signed
    coordinates on residual cycles, sharing each result across all targets.
    This does not re-run a fixed point, posit a case completion, or infer why
    a bit is unknown. An insensitive edge may still matter jointly with others. -/
def diagnoseCycles (p : CoreProgram) (env : CaseEnv) (layer : EvalLayer)
    (r : RefEvalResult) (graph : List (List SignedNode) := p.graph) : CycleDiagnostics := Id.run do
  let structural := residualCycles graph r
  if structural.inputs.isEmpty then return ⟨structural,structural.status,false,[]⟩
  let lower := (stepProgram p env layer false r.lower r.upper).toArray
  let upper := (stepProgram p env layer true r.upper r.lower).toArray
  let mut edges : Array (List SignedNode) := Array.mkArray graph.length []
  let mut witnesses := []
  for input in structural.inputs do
    let afterLower := probe p env layer r false input
    let afterUpper := probe p env layer r true input
    for target in input.targets do
      let lo := lower[target]? != afterLower[target]?
      let hi := upper[target]? != afterUpper[target]?
      if lo || hi then
        edges := edges.modify target ((input.source,input.negative) :: ·)
        witnesses := ⟨input.source,target,input.negative,lo,hi⟩ :: witnesses
  let confirmed := residualCycles edges.toList r
  return ⟨structural,confirmed.status,confirmed.positive,witnesses.reverse⟩

end LexKernel.Semantics
