import LexKernel.Application.CheckedDecision
import LexKernel.Semantics.Catalog

/-! Public reports start from one record selection and its own accepted
    replay. Low-level operations remain available for proofs and for
    explicitly hypothetical changes of the record. -/
namespace LexKernel.Application

/-- Explicit hypotheses for a fixture. They can refer only to a judgment
    already produced by the corpus. The resulting selection is indexed by
    these extended declarations and cannot be reused for the original laws. -/
def fixtureLaws (laws : List StatutePackage) (c : Case) : List StatutePackage :=
  if c.stipulations.isEmpty then laws else
  laws.map fun m =>
    let added := (c.stipulations.map (·.1.canonical)).filter fun j =>
      m.rules.any (fun r => r.declaredConclusions.any (·.canonical == j))
    {m with stipulable := (m.stipulable ++ added).eraseDups}

structure Assessment (laws : List StatutePackage) (raw : Case) (slice : List String := [])
    extends Selection laws raw slice where
  private mk ::
  execution : CheckedEffects program
  admitted : checkedEffects toSelection = .ok execution

variable {laws : List StatutePackage} {raw : Case} {slice : List String}

def assessSelection (s : Selection laws raw slice) : Except String (Assessment laws raw slice) := do
  let ⟨run,h⟩ ← certifyResult (checkedEffects s)
  return ⟨s,run,h⟩

def assess (packages : List StatutePackage) (c : Case) (ids : List String := []) :
    Except String (Assessment packages c ids) := do
  assessSelection (← selectProgram packages c ids)

namespace Assessment

variable (a : Assessment laws raw slice)

def decision := a.execution.layers.decision

theorem validated : checkedDecision a.toSelection = .ok a.decision := by
  rw [checkedDecision,a.admitted]
  rfl

theorem same_input : a.execution.input = a.input :=
  checkedEffects_input a.admitted

theorem same_record : a.execution.input = raw.atRecord := a.same_input.trans a.visible

theorem replay : a.execution.layers = a.program.effectLayers a.input := by
  rw [a.execution.replayed,a.same_input]

theorem unique (b : Assessment laws raw slice) : a = b := by
  have same := a.toSelection.unique b.toSelection
  cases a
  rename_i x r h
  cases b
  rename_i y s k
  have hxy : x = y := same
  subst y
  have hrs := Except.ok.inj (h.symm.trans k)
  subst s
  rfl

end Assessment
end LexKernel.Application
