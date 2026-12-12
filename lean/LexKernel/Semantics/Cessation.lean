import LexKernel.NormativeIR.Cessation
import LexKernel.Semantics.Transitions

/-! A recorded adjudication can close the temporal interval of an identified
    norm. This is a projection over the selected corpus, never an edit to the
    source, the court record or the fact finder. -/
namespace LexKernel.Cessation
open Semantics

structure Outcome where
  producer : String
  endDate : Option Date -- none means inception, not open-ended

private def Boundary.read (b : Boundary) (c : Case) : Except String (Option Date) := do
  let event := fun k => do
    let some d := c.timeline.event k | throw "unavailable commencement event"
    unless d.le c.timeline.asOf do throw "future commencement event"
    pure d
  match b with
  | .inception => return none
  | .event k => return some (← event k)
  | .dayAfter k => return some (← event k).next

/-- A selected ground needs positive independent support. Missing information
    may not be silently turned into either continued validity or cessation. -/
def resolve (paths : List Path) (p : Program) (d : Decision) (c : Case) :
    Except String (Option Outcome) := do
  let mut chosen := none
  let mut unresolved := false
  for path in paths do
    let some r := p.rules.find? (·.id == path.producer) | throw "unavailable cessation authority"
    let e := p.supportTruth d.epistemic r r.primary
    let a := p.supportTruth d.closure r r.primary
    if e == .tTrue && a == .tTrue then
      if chosen.isSome then throw "incompatible cessation grounds"
      chosen := some (Outcome.mk r.id (← path.boundary.read c.atRecord))
    else if e != .tFalse || a != .tFalse then unresolved := true
  if unresolved then throw "undetermined cessation boundary"
  return chosen

def close (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule) : StatutoryRule :=
  if t.matches m r then
    let stop := o.endDate.getD r.source.startDate
    let last := match r.source.endDate with
      | some earlier => if earlier.lt stop then earlier else stop
      | none => stop
    -- A removed basis is a gap for its consumers. A missing proof rule cannot
    -- establish the negation of its conclusion. Preserve prior closure only
    -- when the reviewed boundary did not shorten this edition.
    {r with
      source := {r.source with endDate := some last}
      closedHistory := r.closedHistory && r.source.endDate == some last}
  else r

theorem outside (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (other : t.matches m r = false) : close o t m r = r := by simp [close,other]

theorem preserves_basis (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule) :
    (close o t m r).pre = r.pre ∧ (close o t m r).conclusions = r.conclusions ∧
    (close o t m r).source.sha256 = r.source.sha256 := by
  unfold close
  split <;> exact ⟨rfl,rfl,rfl⟩

/-- Revision cannot reopen an expired edition. -/
theorem never_extends (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (endDate : Date) (h : r.source.endDate = some endDate) :
    ∃ stop, (close o t m r).source.endDate = some stop ∧ stop.toOrd ≤ endDate.toOrd := by
  unfold close
  split
  · simp only [h]
    split
    · exact ⟨_,rfl,Nat.le_refl _⟩
    · rename_i hlt
      simp [Date.lt] at hlt
      exact ⟨_,rfl,hlt⟩
  · exact ⟨_,h,Nat.le_refl _⟩

/-- A selected norm cannot be used on or after its legal boundary. -/
theorem boundary_respected (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (hit : t.matches m r = true) (day : Date)
    (after : (o.endDate.getD r.source.startDate).toOrd ≤ day.toOrd) :
    ((close o t m r).source.endDate.map (day.lt ·)).getD true = false := by
  simp only [close,hit,if_true]
  cases r.source.endDate with
  | none => simp [Date.lt,after]
  | some d =>
    simp only
    split
    · rename_i earlier
      simp [Date.lt] at earlier ⊢
      exact Nat.le_trans (Nat.le_of_lt earlier) after
    · simp [Date.lt,after]

def project (laws : List StatutePackage) (t : Target) (outcome : Option Outcome) :
    Except String (List StatutePackage) := do
  let [m] := laws.filter (·.statuteId == t.statute) | throw "unknown or ambiguous reviewed statute"
  let targets := m.rules.filter (t.matches m)
  if targets.isEmpty || targets.any (·.rank != .statute) then throw "expected reviewed statutory text"
  let some o := outcome | return laws
  return laws.map fun pkg => {pkg with rules := pkg.rules.map (close o t pkg)}

end LexKernel.Cessation
