import LexKernel.Semantics.Allocation
import LexKernel.Semantics.ProRataSafety

/-! Connect actual allocations to the common relation and pro-rata theorems. -/
namespace LexKernel.Relation
open Semantics


private theorem upper {b : Bounds} {x : Nat} (fits : b.contains x) :
    match b.hi with | none => True | some u => x ≤ u := by
  cases h : b.hi
  · trivial
  · exact fits.2 _ h

/-- Every choice of possible membership and amounts yields a share
    inside the returned range, including extra claims in an open world. -/
theorem share_sound {α : Type} (others : Relation α) (weight : α → Bounds)
    (status : Truth3) (amount cap : Bounds) (actual : α → Nat) (a c extra : Nat)
    (own : (amount.includeIf status).contains a) (limit : cap.contains c)
    (fits : ∀ row ∈ others.rows, ((weight row).includeIf (others.membership row)).contains (actual row))
    (closed : others.openWorld = false → extra = 0) :
    (others.share weight status amount cap).contains
      (proRataNat a ((others.rows.map actual).sum + extra) c) := by
  have total := others.aggregate_sound weight actual fits extra closed
  have h := evalParticipantProRataBound_gamma_sound (status == .tTrue)
    (amount.includeIf status).lo (amount.includeIf status).hi
    (others.aggregate weight).lo (others.aggregate weight).hi cap.lo cap.hi
    a _ c (fun _ => own.1) (upper own) total.1 (upper total) limit.1 (upper limit)
  refine ⟨h.1, ?_⟩
  intro hi eq
  have bound := h.2
  change match (others.share weight status amount cap).hi with
    | none => True | some u => proRataNat a ((others.rows.map actual).sum + extra) c ≤ u at bound
  rw [eq] at bound
  exact bound

end LexKernel.Relation
