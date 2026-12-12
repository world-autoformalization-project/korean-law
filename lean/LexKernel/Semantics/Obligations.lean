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

/-- The cumulative sum through a given event cannot include later payments.
    The upper bound permits uncertain amounts and undated payments. -/
private def ObligationRecord.total (r : ObligationRecord) (byDay : Option Date) (possible : Bool) :
    Option Nat := do
  let mut sum := 0
  for p in r.performances do
    if p.change.effective == .tFalse then continue
    if !possible && p.change.effective != .tTrue then continue
    if let some cut := byDay then
      if let some date := p.change.effectiveFrom then
        if cut.lt date then continue
      else if !possible then continue
    if let some n := p.won then sum := sum + n
    else if possible then return ← none
  return sum

private def ObligationRecord.payments (r : ObligationRecord) : List History.Change :=
  if r.spec.amountKey.isNone then r.performances.map (·.change) else
  r.performances.map fun p =>
    let d := p.change.effectiveFrom
    let paid := match r.principal with
      | none => Truth3.tUnknown
      | some n =>
        if (r.total d false).any (· ≥ n) then .tTrue
        else if (r.total d true).any (· < n) then .tFalse else .tUnknown
    {p.change with effective := k3And2 p.change.effective paid}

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
  let lower ← r.total none false
  guard (some lower == r.total none true)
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
