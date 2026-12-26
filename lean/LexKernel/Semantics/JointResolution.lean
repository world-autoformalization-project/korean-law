import LexKernel.Semantics.StatutoryArguments
import LexKernel.Semantics.CyclicComposition

namespace LexKernel.Semantics.StatutoryArguments
open Justification

variable {laws : List StatutePackage} {c : Case} {slice : List String} {ctx : Context}
  {d : Dispute} {ws : List Warrant}

/-- Every successful resolution carries its operative graph and environment.
    A second program or a second input cannot be supplied to this theorem. -/
theorem Resolution.sound (r : Resolution laws c slice ctx d ws) :
    r.operative.Stable r.decision.closure ∧
    ∀ other, r.operative.Stable other →
      stateLe r.operative.size r.decision.closure.lower other.lower ∧
      stateLe r.operative.size other.upper r.decision.closure.upper := by
  rw [r.closure_eq]
  exact ⟨r.operative.stable,fun _ => r.operative.encloses⟩

theorem Resolution.selected_eq (r : Resolution laws c slice ctx d ws)
    (known : extraPremises r.selected.program d = []) :
    r.selection = r.selected.program :=
  r.selection_eq.trans (withPremises_unchanged _ _ known)

/-- Includes public judgments and producer-specific paths via their offsets
    in the combined graph. Unresolved coordinates may still be refined. -/
theorem Resolution.definite (r : Resolution laws c slice ctx d ws)
    {other : RefEvalResult} (stable : r.operative.Stable other)
    (i : Nat) (hi : i < r.program.rules.length + r.program.judgments.length)
    (settled : r.decision.closure.ruleTruth i ≠ .tUnknown) :
    other.ruleTruth i = r.decision.closure.ruleTruth i := by
  rw [r.closure_eq] at settled ⊢
  exact r.operative.definite stable ⟨i,hi⟩ settled

theorem Resolution.built (r : Resolution laws c slice ctx d ws) :
    ∃ p, buildProgram laws c slice = .ok p ∧ r.selection = withPremises p d :=
  ⟨r.selected.program,r.selected.built,r.selection_eq⟩

end LexKernel.Semantics.StatutoryArguments

namespace LexKernel.CyclicComposition.Joint
open Semantics Semantics.StatutoryArguments
open Semantics.Justification (Context Dispute)

variable {packages : List StatutePackage} {raw : Case} (j : Joint packages raw)

/-- Use after link. The linked declarations and original record cannot be
    replaced by a second selection or a different case during resolution. -/
def resolveArguments (ctx : Context) (d : Dispute) (ws : List Warrant := []) :
    Except String (Resolution packages raw [] ctx d ws) :=
  resolve j.toUnstipulatedProgram ctx d ws

theorem arguments_selection (ctx : Context) (d : Dispute) (ws : List Warrant)
    (r : Resolution packages raw [] ctx d ws) :
    r.selection = withPremises j.program d :=
  r.selection_eq.trans (congrArg (withPremises · d)
    (r.selected.unique j.toUnstipulatedProgram))

theorem empty_arguments (ctx : Context) :
    (j.resolveArguments ctx {arguments := [], attacks := []}).toOption.map (·.decision) =
      some j.decision :=
  conservative j.toUnstipulatedProgram ctx

end LexKernel.CyclicComposition.Joint
