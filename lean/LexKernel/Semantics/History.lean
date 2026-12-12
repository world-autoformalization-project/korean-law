import LexKernel.Core

namespace LexKernel.History

/-- A dated candidate for one state, after checking scope, record time
    and authority. Simultaneous opposite changes have no implicit priority. -/
structure Change where
  effectiveFrom : Option Date
  establishes : Bool
  effective : Truth3

private def definite (e : Change) (value : Bool) :=
  e.establishes == value && e.effective == .tTrue && e.effectiveFrom.isSome

/-- A possible last writer survives unless a strictly later definite event
    fixes the opposite state. A missing date never suppresses another event. -/
def possible (prior : Truth3) (changes : List Change) (value : Bool) : Bool :=
  let opposite := fun e => definite e (!value)
  let persists := prior != (if value then Truth3.tFalse else .tTrue) && !changes.any opposite
  persists || changes.any fun x =>
    x.establishes == value && x.effective != .tFalse && !changes.any fun y =>
      opposite y && (x.effectiveFrom.any fun a => y.effectiveFrom.any fun b => a.lt b)

def holdsAt (prior : Truth3) (changes : List Change) : Truth3 :=
  match possible prior changes true, possible prior changes false with
  | true, false => .tTrue
  | false, true => .tFalse
  | _, _ => .tUnknown

private theorem any_perm {α : Type} {xs ys : List α} (h : xs.Perm ys) (f : α → Bool) :
    xs.any f = ys.any f := by
  apply Bool.eq_iff_iff.mpr
  simp only [List.any_eq_true, h.mem_iff]

theorem possible_perm (prior : Truth3) {xs ys : List Change} (h : xs.Perm ys) (v : Bool) :
    possible prior xs v = possible prior ys v := by
  unfold possible
  simp only [any_perm h]

theorem declaration_order_irrelevant (prior : Truth3) {xs ys : List Change} (h : xs.Perm ys) :
    holdsAt prior xs = holdsAt prior ys := by
  simp only [holdsAt, possible_perm prior h]

theorem inert (prior : Truth3) (xs : List Change) (d : Option Date) (v : Bool) :
    holdsAt prior (⟨d,v,.tFalse⟩ :: xs) = holdsAt prior xs := by
  simp [holdsAt, possible, definite, show (Truth3.tFalse == Truth3.tTrue) = false by rfl]

theorem opposite_same_day (prior : Truth3) (d : Date) :
    holdsAt prior [⟨some d,true,.tTrue⟩,⟨some d,false,.tTrue⟩] = .tUnknown := by
  simp [holdsAt,possible,definite,Date.lt]

theorem later_termination (prior : Truth3) (a b : Date) (before : a.lt b = true) :
    holdsAt prior [⟨some a,true,.tTrue⟩,⟨some b,false,.tTrue⟩] = .tFalse := by
  have rev : b.lt a = false := by simp [Date.lt] at *; omega
  simp [holdsAt,possible,definite,before,rev]; rfl

/-- An applicable replacement removes a named contribution, not the event
    that created it. Each active replacement has its own displacement effect:
    replacing its state value does not implicitly reinstate older effects. -/
structure Effect where
  id : String
  change : Change
  supersedes : List String := []
  displacement : Truth3

def Effect.remaining (all : List Effect) (e : Effect) : Change :=
  let replaces := fun (r : Effect) => r.supersedes.contains e.id
  let active := if all.any (fun r => replaces r && r.displacement == .tTrue && r.change.effectiveFrom.isSome)
    then Truth3.tTrue
    else if all.any (fun r => replaces r && r.displacement != .tFalse)
      then .tUnknown else .tFalse
  {e.change with effective := k3And2 e.change.effective (k3Not active)}

def state (prior : Truth3) (effects : List Effect) :=
  holdsAt prior (effects.map (Effect.remaining effects))

theorem state_order_irrelevant (prior : Truth3) {xs ys : List Effect} (h : xs.Perm ys) :
    state prior xs = state prior ys := by
  have same : Effect.remaining xs = Effect.remaining ys := by
    funext e
    simp only [Effect.remaining, any_perm h]
  unfold state
  rw [same]
  exact declaration_order_irrelevant _ (h.map _)

end LexKernel.History
