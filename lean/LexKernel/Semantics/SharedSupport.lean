import LexKernel.Semantics.CommonTruth
import LexKernel.Semantics.Compile

/-!
An assessment may support a finding in a particular proceeding while
leaving the evidence open. Only shared information travels from that
assessment to the separate question of a change in the legal system.
-/
namespace LexKernel

/-- Only compare the same declared conclusion of the same producer.
    This projection does not replace the decision of either layer. -/
def Program.sharedSupport (p : Program) (d : Decision) (r : StatutoryRule) (k : Judgment) : Truth3 :=
  (p.supportTruth d.epistemic r k).common (p.supportTruth d.closure r k)

/-- A gap in the named edition remains open in both layers, even when
    another producer supports the same public conclusion. -/
theorem Program.sharedSupport_gap (p : Program) (d : Decision) (r : StatutoryRule) (k : Judgment)
    (declared : r.claims.contains k.canonical = true) (gap : p.missingOrigin r.id k = true) :
    p.sharedSupport d r k = .tUnknown := by
  have absent : ∀ row ∈ p.rules, row.id ≠ r.id := by
    have h := gap
    simp [missingOrigin,missingEdition] at h
    exact h.1.2
  have missing : p.rules.findIdx?
      (fun row => row.id == r.id && row.claims.contains k.canonical) = none := by
    simp [List.findIdx?_eq_none_iff]
    intro row member same
    exact False.elim (absent row member same)
  simp only [sharedSupport,supportTruth,declared,missing,gap]
  rfl

theorem Program.sharedSupport_determined (p : Program) (d : Decision) (r : StatutoryRule)
    (k : Judgment) (h : p.sharedSupport d r k ≠ .tUnknown) :
    p.supportTruth d.epistemic r k = p.sharedSupport d r k ∧
      p.supportTruth d.closure r k = p.sharedSupport d r k := by
  unfold sharedSupport Truth3.common at *
  split at h
  · rename_i same
    rw [if_pos same,eq_of_beq same]
    exact ⟨rfl,rfl⟩
  · contradiction

end LexKernel
