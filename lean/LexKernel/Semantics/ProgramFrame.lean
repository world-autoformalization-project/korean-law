import LexKernel.Semantics.Frame
import LexKernel.Semantics.CompiledSafety
import LexKernel.Semantics.Transitions

namespace LexKernel
open Semantics

private theorem constantAnd {v : Truth3} {body : CoreCond} (h : body.wf) :
    ((CoreCond.cConst (.ok v)).cAnd body).wf :=
  ⟨⟨.inl rfl,h⟩,.inl rfl⟩

/-- Freezing authority and exercise changes two premises into K₃ constants.
    The delay is lowered by the ordinary compiler and the exception survives. -/
theorem Program.occurrenceLayer_wf (p : Program) (c : Case) (l : EvalLayer)
    (today : Option CurrentExtension) : (p.occurrenceLayer c l today).1.wf := by
  let q := p.historyPremises c l today
  intro row member
  change row ∈ ((if _ then (q.compile c.atRecord l,_) else _).1 : CoreProgram).rules at member
  split at member
  · exact q.compile_wf _ _ row member
  simp only [List.mem_map] at member
  obtain ⟨_,⟨⟨base,r⟩,inZip,rfl⟩,rfl⟩ := member
  have hw := q.compile_wf c.atRecord l base (List.of_mem_zip inZip).1
  simp only
  split
  · exact ⟨.inl rfl, hw.2⟩
  · exact ⟨constantAnd (constantAnd (q.lower_wf c.atRecord l r.proponent false _)),hw.2⟩
  · exact hw

theorem Program.historyLayer_wf (p : Program) (c : Case) (l : EvalLayer) :
    (p.historyLayer c l).wf :=
  p.occurrenceLayer_wf c l none

/-- A cutoff dispute also participates in the same-day batch when a
    future edition forces that batch to be calculated separately. -/
def Program.occurrenceFrame (p : Program) (c : Case) (l : EvalLayer)
    (today : Option CurrentExtension) : Frame × (Nat → List String) :=
  let report := p.occurrenceLayer c.atRecord l today
  (⟨report.1,p.environment c.atRecord,l,p.occurrenceLayer_wf _ _ _,p.environment_wf _⟩,report.2)

/-- Compilation and environment see the same cutoff, even for an argument
    that adds a public premise to the statutory program. -/
def Program.frame (p : Program) (c : Case) (l : EvalLayer) : Frame :=
  ⟨p.historyLayer c.atRecord l,p.environment c.atRecord,l,
    p.historyLayer_wf _ _,p.environment_wf _⟩

theorem Program.frame_occurrence (p : Program) (c : Case) (l : EvalLayer) :
    p.frame c l = (p.occurrenceFrame c l none).1 := rfl

def Program.operativeFrame (p : Program) (c : Case) : Frame :=
  p.frame c c.procedure.closureLayer

theorem Program.closure_eq (p : Program) (c : Case) :
    (p.historyDecision c).closure = (p.operativeFrame c).eval := by
  simp only [Program.historyDecision,Program.operativeFrame,Procedure.closureLayer,Case.atRecord]
  split <;> rfl

theorem Program.effects_eq (p : Program) (c : Case) :
    (p.effectLayers c).closure.result = (p.operativeFrame c).eval :=
  (congrArg Decision.closure (p.effectLayers_decision c)).trans (p.closure_eq c)

end LexKernel
