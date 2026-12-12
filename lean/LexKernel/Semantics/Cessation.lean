import LexKernel.Semantics.SharedSupport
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
  deriving DecidableEq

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
    match p.sharedSupport d r r.primary with
    | .tTrue =>
      if chosen.isSome then throw "incompatible cessation grounds"
      chosen := some (Outcome.mk r.id (← path.boundary.read c.atRecord))
    | .tFalse => pure ()
    | .tUnknown => unresolved := true
  if unresolved then throw "undetermined cessation boundary"
  return chosen

/-- The legal boundary can precede this edition. Its intersection with the
    edition is then the empty interval [start, start). -/
def Outcome.stop (o : Outcome) (start : Date) : Date :=
  let d := o.endDate.getD start
  if d.le start then start else d

/-- Only an actual shortening turns the removed support into a gap. -/
def shorten (r : StatutoryRule) (stop : Date) : StatutoryRule :=
  if r.source.endDate.all (stop.lt ·) then
    {r with source := {r.source with endDate := some stop}, closedHistory := false}
  else r

def Edition.limit (e : Edition) (o : Outcome) (m : StatutePackage) (r : StatutoryRule) :=
  if e.matches m r then shorten r (o.stop r.source.startDate) else r

def close (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule) : StatutoryRule :=
  (Edition.mk t none).limit o m r

theorem outside (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (other : t.matches m r = false) : close o t m r = r := by simp [close,Edition.limit,Edition.matches,other]

theorem preserves_basis (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule) :
    (close o t m r).pre = r.pre ∧ (close o t m r).conclusions = r.conclusions ∧
    (close o t m r).source.sha256 = r.source.sha256 := by
  unfold close Edition.limit shorten
  split <;> try split
  all_goals exact ⟨rfl,rfl,rfl⟩

/-- Revision cannot reopen an expired edition. -/
theorem never_extends (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (endDate : Date) (h : r.source.endDate = some endDate) :
    ∃ stop, (close o t m r).source.endDate = some stop ∧ stop.toOrd ≤ endDate.toOrd := by
  unfold close Edition.limit shorten
  split
  · simp only [h,Option.all_some]
    split
    · rename_i lt
      exact ⟨_,rfl,Nat.le_of_lt (of_decide_eq_true lt)⟩
    · exact ⟨_,h,Nat.le_refl _⟩
  · exact ⟨_,h,Nat.le_refl _⟩

/-- A selected norm cannot be used on or after its legal boundary. -/
theorem boundary_respected (o : Outcome) (t : Target) (m : StatutePackage) (r : StatutoryRule)
    (hit : t.matches m r = true) (day : Date)
    (after : (o.stop r.source.startDate).toOrd ≤ day.toOrd) :
    ((close o t m r).source.endDate.map (day.lt ·)).getD true = false := by
  simp [close,Edition.limit,Edition.matches,hit,shorten]
  cases prev : r.source.endDate with
  | none => simp [Date.lt,after]
  | some d =>
    simp [Date.lt]
    split <;> simp [prev,Date.lt] <;> omega

/-- Split rules may share one source. Different starts, article labels or
    digests under the same source ID require disambiguation. -/
def Edition.validate (e : Edition) (laws : List StatutePackage) : Except String Unit := do
  let [m] := laws.filter (fun m => m.rules.any (e.matches m))
    | throw "unknown or ambiguous reviewed edition"
  let targets := m.rules.filter (e.matches m)
  if e.target.source.isNone && targets.length != m.rules.length then
    throw "partial selection of a whole statute"
  for r in targets do
    let s := r.source
    unless r.rank == .statute && !isBlankString m.statuteId && !isBlankString s.id &&
        !isBlankString s.sha256 && Date.parse s.startDate.iso == some s.startDate &&
        s.endDate.all (fun d => Date.parse d.iso == some d && s.startDate.le d) do
      throw "expected reviewed statutory text"
    for other in targets do
      let o := other.source
      if s.id == o.id && (s.startDate != o.startDate || s.sha256 != o.sha256 || s.article != o.article) then
        throw "ambiguous reviewed source"

theorem Edition.other_start (t : Target) (o : Outcome) (m : StatutePackage) (r : StatutoryRule)
    (day : Date) (other : day ≠ r.source.startDate) :
    (Edition.mk t (some day)).limit o m r = r := by
  simp [limit,Edition.matches,other]

theorem Edition.empty_at_inception (e : Edition) (o : Outcome) (m : StatutePackage)
    (r : StatutoryRule) (hit : e.matches m r = true)
    (ordered : ∀ d, r.source.endDate = some d → r.source.startDate.toOrd < d.toOrd ∨ d = r.source.startDate)
    (past : (o.endDate.getD r.source.startDate).toOrd ≤ r.source.startDate.toOrd) :
    (e.limit o m r).source.endDate = some r.source.startDate := by
  have stop : o.stop r.source.startDate = r.source.startDate := by
    simp [Outcome.stop,Date.le,past]
  simp only [limit,hit,if_true,shorten,stop]
  cases prev : r.source.endDate with
  | none => rfl
  | some d =>
    rcases ordered d prev with lt | rfl
    · simp [Date.lt,lt]
    · simp [Date.lt,prev]

def project (laws : List StatutePackage) (t : Target) (outcome : Option Outcome)
    (editionFrom : Option Date := none) : Except String (List StatutePackage) := do
  let e := Edition.mk t editionFrom
  e.validate laws
  let some o := outcome | return laws
  return laws.map fun pkg => {pkg with rules := pkg.rules.map (e.limit o pkg)}

end LexKernel.Cessation
