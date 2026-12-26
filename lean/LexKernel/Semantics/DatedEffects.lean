import LexKernel.Semantics.Catalog
import LexKernel.Semantics.Transitions

namespace LexKernel
open Semantics

/-- The day is both the legal cutoff and the disclosure cutoff. Each replay
    selects from the original record, even when a later replay exists. -/
structure DatedEffects (laws : List StatutePackage) (raw : Case) (layer : EvalLayer) where
  day : Date
  original : raw.stipulations.isEmpty = true ∧ raw.derivedKeys.isEmpty = true
  valid : day.isValid = true ∧ raw.timeline.asOf.lt day = false
  selection : Selection laws (raw.withCutoff day) []
  history : HistoryEffects
  computed : selection.program.effectsAt (raw.withCutoff day) layer = history
  rows : List TransitionRecord
  projected : history.transitions = .ok rows

namespace DatedEffects
variable {laws : List StatutePackage} {raw : Case} {layer : EvalLayer}

def program (s : DatedEffects laws raw layer) := s.selection.program

/-- Any two queries at the same cutoff must use identical selections,
    histories and transition rows, regardless of the requesting interpreter. -/
theorem unique (s t : DatedEffects laws raw layer) (same : s.day = t.day) : s = t := by
  obtain ⟨d,_,_,a,h,ha,r,hr⟩ := s
  obtain ⟨e,_,_,b,g,hb,w,hw⟩ := t
  change d = e at same
  subst e
  cases a.unique b
  subst h g
  cases Except.ok.inj (hr.symm.trans hw)
  rfl

theorem at_own_date (s : DatedEffects laws raw layer) (r : TransitionRecord)
    (h : r ∈ s.rows) :
    ∃ p rows, buildProgram laws (raw.withCutoff s.day) = .ok p ∧
      (p.effectsAt (raw.withCutoff s.day) layer).transitions = .ok rows ∧ r ∈ rows :=
  ⟨s.selection.program,s.rows,s.selection.built,by rw [s.computed,s.projected],h⟩

def read (catalog : Catalog laws) (raw : Case) (layer : EvalLayer)
    (day : Date) : Except String (DatedEffects laws raw layer) := do
  if original : raw.stipulations.isEmpty = true ∧ raw.derivedKeys.isEmpty = true then
    if valid : day.isValid = true ∧ raw.timeline.asOf.lt day = false then
      let c := raw.withCutoff day
      let selection ← catalog.select c
      let history := selection.program.effectsAt c layer
      let rows ← certifyResult history.transitions
      return ⟨day,original,valid,selection,history,rfl,rows.val,rows.property⟩
    else throw "invalid effect date"
  else throw "expected original observations"

end DatedEffects
end LexKernel
