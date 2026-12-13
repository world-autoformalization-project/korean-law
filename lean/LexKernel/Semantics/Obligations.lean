import LexKernel.Semantics.Compile
import LexKernel.Semantics.History

namespace LexKernel
open Semantics

def Date.afterDays (day : Date) (n : Nat) := Nat.repeat Date.next n day

/-- Test the response against the original event, before applying either
    trigger's displacement. An undated response cannot select a new clock. -/
def TimelyAlternative.inWindow (b : TimelyAlternative) (start : String) (t : EventTimeline) :=
  let reached := fun n => (TemporalEffect.dayLE (.event start) (.event b.event) n).holds t
  reached 0 == some true && reached (b.withinDays + 1) == some false

theorem TimelyAlternative.inWindow_iff (b : TimelyAlternative) (start : String) (t : EventTimeline)
    (a d : Date) (first : t.event start = some a) (response : t.event b.event = some d) :
    b.inWindow start t = true ↔
      a.dayIndex ≤ d.dayIndex ∧ d.dayIndex ≤ a.dayIndex + b.withinDays := by
  simp [inWindow,TemporalEffect.holds,DatePoint.resolve,first,response]
  omega

def Accrual.date (a : Accrual) (t : EventTimeline) :=
  let chosen := match a.alternative with
    | none => a.trigger
    | some b => if b.inWindow a.trigger.event t then b.trigger else a.trigger
  (t.event chosen.event).map (·.afterDays chosen.days)

def Accrual.checkpoint (a : Accrual) (t : EventTimeline) : Option Date := do
  return (← a.date t).afterDays (← a.violationAfter)

/-- The exclusive end is an independent possible cause of extinction. -/
def DutyExpiry.change (policy : DutyExpiry) (endDate : Option Date)
    (day : Date) : Option History.Change := do
  let stop ← endDate
  guard (stop.le day && policy != .survives)
  return ⟨some stop,true,if policy == .terminates then .tTrue else .tUnknown⟩

def DutyExpiry.continues (policy : DutyExpiry) (endDate : Option Date) (day : Date) :=
  k3Not (((policy.change endDate day).map (·.effective)).getD .tFalse)

theorem survives_expiry (endDate : Option Date) (day : Date) :
    DutyExpiry.survives.continues endDate day = .tTrue := by
  cases endDate <;> simp [DutyExpiry.continues,DutyExpiry.change]
  all_goals rfl

/-- A support path evaluated on a particular legal day, using the visible record. -/
structure DutyDay where
  program : Program
  input : Case
  result : RefEvalResult

def DutyDay.support (day : DutyDay) (id : String) (k : Judgment) :=
  match day.program.rules.find? (·.id == id) with
  | some r => day.program.supportTruth day.result r k
  | none => if day.program.missingOrigin id k then .tUnknown else .tFalse

/-- Current support is consulted only for undated declarations. -/
def ObligationSpec.creation (s : ObligationSpec) (id : String) (current : DutyDay)
    (snapshot : Date → Option DutyDay) : Truth3 :=
  let key := Judgment.position s.duty
  match s.accrual with
  | none => current.support id key
  | some a =>
    match a.date current.input.timeline with
    | none => .tUnknown
    | some d =>
      if current.input.timeline.asOf.lt d then .tFalse
      else ((snapshot d).map (·.support id key)).getD .tUnknown

/-- Even when the current edition no longer contains the producer, the
    exact creation path remains the one decided in the trigger's WFS. -/
theorem creation_at_trigger (s : ObligationSpec) (id : String) (current original : DutyDay)
    (snapshot : Date → Option DutyDay) (a : Accrual) (d : Date)
    (dated : s.accrual = some a) (date : a.date current.input.timeline = some d)
    (visible : current.input.timeline.asOf.lt d = false) (found : snapshot d = some original) :
    s.creation id current snapshot = original.support id (.position s.duty) := by
  simp [ObligationSpec.creation,dated,date,visible,found]

/-- An exact positive amount is required for a definite monetary entry. -/
def DutyDay.won (day : DutyDay) (id : String) (key : Option String) : Option Nat := do
  let r ← day.program.rules.find? (·.id == id)
  let expr ← r.outputs.lookup (← key)
  let amount := expr.eval day.input day.program.tables
  let i ← amount.val
  let n ← i.lo
  guard (!amount.canErr && some n == i.hi && n > 0)
  return n.toNat

/-- Each contribution points back to an independently rebuttable judgment. -/
structure DutyContribution where
  path : DutyEvent
  event : Option String
  change : History.Change
  won : Option Nat := none

structure ObligationRecord where
  rule : String
  spec : ObligationSpec
  created : Truth3
  performances : List DutyContribution
  releases : List DutyContribution
  violated : Option Truth3
  source : String := ""
  trigger : Option Date := none
  checkpoint : Option Date := none
  expiredAt : Option Date := none
  expiry : Option History.Change := none
  principal : Option Nat := none
  transfers : List (DutyTransfer × DutyContribution) := []

/-- All live grounds for one exercise describe alternatives for the same
    sum. A missing amount leaves that sum unbounded. -/
structure PaymentEvent where
  event : Option String
  occurred : Option Date
  confirmed : Bool
  least : Nat
  greatest : Option Nat

namespace PaymentEvent

def effective (e : PaymentEvent) := if e.confirmed then Truth3.tTrue else .tUnknown

def lower (e : PaymentEvent) := if e.confirmed then e.least else 0

private def bound (f : Nat → Nat → Nat) (a b : Option Nat) : Option Nat := do
  return f (← a) (← b)

/-- The timeline determines a single day per event. Even for synthetic
    contributions, conflicting dates never select a preferred path. -/
private def combine (x y : PaymentEvent) : PaymentEvent :=
  { event := x.event
    occurred := if x.occurred = y.occurred then x.occurred else none
    confirmed := x.confirmed || y.confirmed
    least := min x.least y.least
    greatest := bound max x.greatest y.greatest }

private def includePath (k : Option String) (p : DutyContribution) (tail : Option PaymentEvent) :=
  if p.event != k || p.change.effective == .tFalse then tail else
  let e : PaymentEvent := ⟨k,p.change.effectiveFrom,p.change.effective == .tTrue,p.won.getD 0,p.won⟩
  some ((tail.map (combine e)).getD e)

private def keys (ps : List DutyContribution) :=
  letI : BEq (Option String) := instBEqOfDecidableEq
  ps.foldr (fun (p : DutyContribution) ks => List.insert p.event ks) ([] : List (Option String))

/-- Group only by exercise key, never by date, amount or public judgment.
    Defeated paths remain in the audit but cannot widen an event's bounds. -/
def collect (ps : List DutyContribution) : List PaymentEvent :=
  (keys ps).filterMap fun k => ps.foldr (includePath k) none

private def amount (cut : Option Date) (possible : Bool) (e : PaymentEvent) : Option Nat :=
  let visible := match cut, e.occurred with
    | some d, some date => date.le d
    | some _, none => possible
    | none, _ => true
  if !visible then some 0 else if possible then e.greatest else some e.lower

def total (events : List PaymentEvent) (cut : Option Date) (possible : Bool) :=
  events.foldr (fun e sum => bound Nat.add (amount cut possible e) sum) (some 0)

private theorem date_swap (a b c : Option Date) :
    (if a = (if b = c then b else none) then a else none) =
    (if b = (if a = c then a else none) then b else none) := by
  (repeat' split) <;> subst_vars <;> first | rfl | contradiction

private theorem greatest_swap (a b c : Option Nat) :
    bound max a (bound max b c) = bound max b (bound max a c) := by
  cases a <;> cases b <;> cases c <;> simp [bound] <;> omega

private theorem path_swap (k : Option String) (x y : DutyContribution) (z : Option PaymentEvent) :
    includePath k x (includePath k y z) = includePath k y (includePath k x z) := by
  unfold includePath
  by_cases hx : (x.event != k || x.change.effective == .tFalse) = true
  · simp [hx]
  by_cases hy : (y.event != k || y.change.effective == .tFalse) = true
  · simp [hy]
  simp only [hx,hy,if_false]
  cases z with
  | none =>
    simp [combine, Bool.or_comm, Nat.min_comm]
    constructor
    · (repeat' split) <;> simp_all
    · cases x.won <;> cases y.won <;> simp [bound,Nat.max_comm]
  | some z =>
    simp [combine,date_swap, Bool.or_left_comm, greatest_swap]
    omega

private theorem path_duplicate (k : Option String) (x : DutyContribution) (z : Option PaymentEvent) :
    includePath k x (includePath k x z) = includePath k x z := by
  unfold includePath
  split
  · rfl
  · cases z with
    | none => cases x.won <;> simp [combine,bound]
    | some z =>
      simp [combine]
      constructor
      · (repeat' split) <;> simp_all
      · cases x.won <;> cases z.greatest <;> simp [bound] <;> omega

private theorem keys_perm {xs ys : List DutyContribution} (h : xs.Perm ys) :
    (keys xs).Perm (keys ys) := by
  induction h with
  | nil => exact .nil
  | cons p _ ih => exact ih.insert p.event
  | swap p q ps => exact List.perm_insert_swap q.event p.event (keys ps)
  | trans _ _ h₁ h₂ => exact h₁.trans h₂

theorem collect_perm {xs ys : List DutyContribution} (h : xs.Perm ys) :
    (collect xs).Perm (collect ys) := by
  have same : (fun k => xs.foldr (includePath k) none) =
      (fun k => ys.foldr (includePath k) none) := by
    funext k
    exact h.foldr_eq' (fun x _ y _ => path_swap k y x) _
  unfold collect
  rw [same]
  exact (keys_perm h).filterMap _

theorem collect_duplicate (p : DutyContribution) (ps : List DutyContribution) :
    collect (p :: p :: ps) = collect (p :: ps) := by
  simp [collect,keys,path_duplicate]

private theorem add_swap (a b c : Option Nat) :
    bound Nat.add a (bound Nat.add b c) = bound Nat.add b (bound Nat.add a c) := by
  cases a <;> cases b <;> cases c <;> simp [bound,Nat.add_left_comm]

theorem total_perm {xs ys : List DutyContribution} (h : xs.Perm ys) (d : Option Date) (possible : Bool) :
    total (collect xs) d possible = total (collect ys) d possible :=
  (collect_perm h).foldr_eq' (fun _ _ _ _ => add_swap _ _) _

/-- An additional producer with the very same dated evidence cannot
    increase either the guaranteed or the possible amount at any cutoff. -/
theorem total_duplicate (ps : List DutyContribution) (p : DutyContribution) (h : p ∈ ps)
    (path : DutyEvent) (d : Option Date) (possible : Bool) :
    total (collect ({p with path} :: ps)) d possible = total (collect ps) d possible := by
  obtain ⟨xs,ys,rfl⟩ := List.mem_iff_append.mp h
  have move : (xs ++ p :: ys).Perm (p :: (xs ++ ys)) := List.perm_middle
  rw [total_perm (move.cons _) d possible,total_perm move d possible]
  change total (collect (p :: p :: (xs ++ ys))) _ _ = _
  rw [collect_duplicate]

end PaymentEvent

private def ObligationRecord.payments (r : ObligationRecord) : List History.Change :=
  if r.spec.amountKey.isNone then r.performances.map (·.change) else
  let events := PaymentEvent.collect r.performances
  events.map fun e =>
    let paid := match r.principal with
      | none => Truth3.tUnknown
      | some n =>
        if (PaymentEvent.total events e.occurred false).any (· ≥ n) then .tTrue
        else if (PaymentEvent.total events e.occurred true).any (· < n) then .tFalse else .tUnknown
    ⟨e.occurred,true,k3And2 e.effective paid⟩

private def ObligationRecord.ended (r : ObligationRecord) : Truth3 :=
  History.holdsAt .tFalse (r.payments ++ r.releases.map (·.change) ++ r.expiry.toList)

/-- A candidate can explain the first extinction unless a strictly earlier
    event of the other kind is certain. Ties and undated evidence admit both. -/
private def possibleFirst (xs ys : List History.Change) : Bool :=
  xs.any fun x => x.effective != .tFalse && !ys.any fun y =>
    y.effective == .tTrue &&
      y.effectiveFrom.any fun a => x.effectiveFrom.any (a.lt ·)

private def ObligationRecord.cause (r : ObligationRecord) (xs ys : List History.Change) : Truth3 :=
  let first := if !possibleFirst xs ys then Truth3.tFalse
    else if possibleFirst ys xs then .tUnknown else .tTrue
  k3And [r.created,r.ended,first]

def ObligationRecord.released (r : ObligationRecord) : Truth3 :=
  r.cause (r.releases.map (·.change)) (r.payments ++ r.expiry.toList)

def ObligationRecord.discharged (r : ObligationRecord) : Truth3 :=
  r.cause r.payments (r.releases.map (·.change) ++ r.expiry.toList)

def ObligationRecord.terminated (r : ObligationRecord) : Truth3 :=
  r.cause r.expiry.toList (r.releases.map (·.change) ++ r.payments)

def ObligationRecord.outstanding (r : ObligationRecord) : Truth3 :=
  k3And2 r.created (k3Not r.ended)

def ObligationRecord.balance (r : ObligationRecord) : Option Nat := do
  guard r.spec.amountKey.isSome
  if r.outstanding == .tFalse then return 0
  guard (r.outstanding == .tTrue)
  let events := PaymentEvent.collect r.performances
  let lower ← PaymentEvent.total events none false
  guard (some lower == PaymentEvent.total events none true)
  return (← r.principal) - lower

/-- Each effective transfer supplies both parties. Concurrent incompatible
    transfers or an unresolved later assignment prevent a definite answer. -/
def ObligationRecord.currentDuty (r : ObligationRecord) : Option Position := do
  guard (r.outstanding == .tTrue)
  let .duty a b t := r.spec.duty | none
  let pair := fun x : DutyTransfer => (x.debtor,x.creditor)
  let candidates := ((a,b) :: r.transfers.map (fun x => pair x.1)).eraseDups
  let some (debtor,creditor) := candidates.find? (fun k =>
    let initial := if k == (a,b) then Truth3.tTrue else .tFalse
    History.holdsAt initial (r.transfers.map fun (x,c) =>
      {c.change with establishes := pair x == k}) == .tTrue) | none
  return .duty debtor creditor t

theorem discharge_ends_duty (r : ObligationRecord) (h : r.discharged = .tTrue) :
    r.outstanding = .tFalse := by
  have closed (a b c : Truth3) (ht : k3And [a,b,c] = .tTrue) :
      k3And2 a (k3Not b) = .tFalse := by
    cases a <;> cases b <;> cases c <;> first | rfl | contradiction
  unfold ObligationRecord.discharged ObligationRecord.cause at h
  exact closed _ _ _ h

end LexKernel
