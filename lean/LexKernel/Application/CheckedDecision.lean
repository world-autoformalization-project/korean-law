import LexKernel.Semantics.Transitions

namespace LexKernel.Application

/-- Inspect the witnesses in the actual decision. Removing a stipulation
    can change both the selected guard and the result of negative recursion.
    A rebutted producer is not a surviving witness. -/
private def checkStipulationSupport (layers : EffectLayers) : Except String Unit := do
  let p := layers.closure.current.program
  let c := layers.closure.current.input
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
  let runs := [layers.epistemic,layers.adjudicative] ++
    (if c.procedure == .civilPleading then [layers.closure] else [])
  for run in runs do
    if conflict run.current || run.days.any (fun (_,day) => conflict day) then
      throw "stipulation contradicts established support"

def checkStipulations (p : Program) (c : Case) : Except String Unit :=
  checkStipulationSupport (p.effectLayers c)

/-- Checked execution of a particular program. The witness is erased at
    runtime, while clients cannot exchange a record or its computed layers. -/
structure CheckedEffects (p : Program) where
  private mk ::
  input : Case
  layers : EffectLayers
  replayed : layers = p.effectLayers input

/-- Keep each historical witness attached to the evaluated layer, including
    the layer used for checking stipulated premises and state observations. -/
def checkedEffects (p : Program) (c : Case) : Except String (CheckedEffects p) := do
  let layers := p.effectLayers c
  checkStipulationSupport layers
  let _ ← layers.closure.transitions
  return ⟨c,layers,rfl⟩

theorem checkedEffects_input {p : Program} {c : Case} {a : CheckedEffects p}
    (h : checkedEffects p c = .ok a) : a.input = c := by
  cases hc : checkStipulationSupport (p.effectLayers c) <;>
    cases ht : (p.effectLayers c).closure.transitions <;>
    simp [checkedEffects,hc,ht,bind,Except.bind,pure,Except.pure] at h
  subst a
  rfl

def checkedDecision (p : Program) (c : Case) : Except String Decision :=
  (checkedEffects p c).map (·.layers.decision)

end LexKernel.Application
