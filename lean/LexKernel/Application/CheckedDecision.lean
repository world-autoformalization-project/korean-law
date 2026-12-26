import LexKernel.Semantics.Catalog
import LexKernel.Semantics.Transitions

namespace LexKernel.Application

/-- Inspect the witnesses in the actual decision. Removing a stipulation
    can change both the selected guard and the result of negative recursion.
    A rebutted producer is not a surviving witness. -/
private def checkStipulationSupport (layers : EffectLayers) : Except String Unit := do
  let p := layers.closure.current.program
  let c := layers.closure.current.input
  let keys := c.stipulations.map fun s => s.1.canonical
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

variable {laws : List StatutePackage} {raw : Case} {slice : List String}

private def verifyLayers (layers : EffectLayers) : Except String Unit := do
  checkStipulationSupport layers
  let _ ← layers.closure.transitions

/-- The explanatory trace only needs a program index. Retain the selection
    and the successful consistency checks as erased witnesses, even when
    the full assessment is no longer in scope. -/
structure CheckedEffects (p : Program) where
  private mk ::
  input : Case
  layers : EffectLayers
  selected : ∃ laws raw slice, ∃ s : Selection laws raw slice, s.program = p ∧ s.input = input
  replayed : layers = p.effectLayers input
  verified : verifyLayers layers = .ok ()

/-- Reuse the accepted decision when its editions have all commenced.
    Otherwise the narrower graph needs its own fixed point and checks. -/
def CheckedEffects.authorityDecision {p : Program} (run : CheckedEffects p) :
    Except String { d // d = (p.authorityAtRecord run.input).historyDecision run.input } := do
  if h : p.commencedBy run.input.timeline.asOf then
    return ⟨run.layers.decision, by
      rw [run.replayed, Program.authorityAtRecord, if_pos h, Program.effectLayers_decision]⟩
  let q := p.authorityAtRecord run.input
  let layers := q.effectLayers run.input
  verifyLayers layers
  return ⟨layers.decision, q.effectLayers_decision run.input⟩

def checkedEffects (s : Selection laws raw slice) : Except String (CheckedEffects s.program) :=
  let layers := s.program.effectLayers s.input
  match h : verifyLayers layers with
  | .error msg => .error msg
  | .ok _ => .ok ⟨s.input,layers,⟨laws,raw,slice,s,rfl,rfl⟩,rfl,h⟩

theorem checkedEffects_input {s : Selection laws raw slice} {a : CheckedEffects s.program}
    (h : checkedEffects s = .ok a) : a.input = s.input := by
  simp only [checkedEffects] at h
  split at h
  · contradiction
  · cases h; rfl

def checkedDecision (s : Selection laws raw slice) : Except String Decision :=
  (checkedEffects s).map (·.layers.decision)

end LexKernel.Application
