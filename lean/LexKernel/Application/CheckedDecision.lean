import LexKernel.Semantics.Transitions

namespace LexKernel.Application

/-- Inspect the witnesses in the actual decision. Removing a stipulation
    can change both the selected guard and the result of negative recursion.
    A rebutted producer is not a surviving witness. -/
def checkStipulationSupport (p : Program) (c : Case) (d : Decision) : Except String Unit := do
  let keys := c.stipulations.map fun s => s.1.canonical
  unless keys.eraseDups == keys do throw "duplicate stipulation"
  for key in keys do
    unless p.keys.contains key do throw "no in-force judgment for stipulation"
  let disputed := c.stipulations.filterMap fun (k,v) =>
    if v == .tTrue then none else some k.canonical
  if disputed.isEmpty then return
  let conflict := fun (day : DutyDay) =>
    letI := day.program.originTable
    day.program.rules.any fun r => disputed.any fun key =>
      r.claims.contains key && day.program.supportTruth day.result r key == .tTrue
  let layers : List (Semantics.EvalLayer × Semantics.RefEvalResult) :=
    [(.epistemic,d.epistemic),(.adjudicative,d.adjudicative)] ++
    (if c.procedure == .civilPleading then [(.pleadingClosure,d.closure)] else [])
  for (layer,result) in layers do
    if conflict ⟨p,c,result⟩ || (p.replayedDays c layer).any conflict then
      throw "stipulation contradicts established support"

def checkStipulations (p : Program) (c : Case) : Except String Unit :=
  checkStipulationSupport p c (p.historyDecision c)

def checkedDecision (p : Program) (c : Case) : Except String Decision := do
  let d := p.historyDecision c
  checkStipulationSupport p c d
  let _ ← p.transitions c d.closure
  return d

end LexKernel.Application
