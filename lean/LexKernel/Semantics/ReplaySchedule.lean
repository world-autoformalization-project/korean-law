import LexKernel.Semantics.Program
import LexKernel.Semantics.Case
import LexKernel.Semantics.AccrualDates

/-! One calendar of batches for record admission and historical evaluation. -/
namespace LexKernel

def Program.dutyRules (p : Program) :=
  p.declarationRules.filterMap fun r => do
    let s ← r.obligation
    return (r,s,← s.accrual)

/-- Only an already arisen contribution of an expired record-date edition
    is a candidate. A missing date or a still pending delay creates none.
    Other anchors retain the selection made by the statutory declaration. -/
def StatutoryRule.pastTransition (r : StatutoryRule) (t : EventTimeline) :
    Option (Date × Date) := do
  let s ← r.transition
  let stop ← r.source.endDate
  guard (r.anchor == "asOf" && stop.le t.asOf)
  let event ← t.event s.event
  let onset := event.elapsed s.afterMonths
  guard (r.source.startDate.le event && event.lt stop && onset.lt stop)
  return (onset,stop)

theorem StatutoryRule.pastTransition_before_end (r : StatutoryRule) (t : EventTimeline)
    (onset stop : Date) (h : r.pastTransition t = some (onset,stop)) :
    r.source.endDate = some stop ∧ onset.lt stop = true ∧ stop.le t.asOf = true := by
  unfold pastTransition at h
  cases tr : r.transition <;> simp [tr] at h
  rename_i s
  cases ed : r.source.endDate <;> simp [ed] at h
  rename_i endDate
  cases day : t.event s.event <;> simp [day] at h
  simp [guard] at h
  split at h <;> simp_all <;> try contradiction
  split at h <;> simp_all <;> contradiction

def Program.pastTransitions (p : Program) (t : EventTimeline) :=
  p.editions.filterMap fun r => do
    let (onset,stop) ← r.pastTransition t
    return (r,onset,stop)

/-- Exercises after the record, exercises to examine in a dated batch,
    and the complete sequence including accrual and expiry boundaries. -/
structure ReplaySchedule where
  future : List String := []
  dated : List (Date × StatutoryRule) := []
  days : List Date := []

def Program.replaySchedule (p : Program) (c : Case) : ReplaySchedule := Id.run do
  let source := p.declarationRules
  -- A program without dated premises, transitions or accruals has no
  -- batches at any layer. Avoid sorting the empty schedule even in proofs.
  unless source.any (fun r => r.premiseDate.isSome || r.transition.isSome ||
      r.obligation.any (·.accrual.isSome)) do return {}
  let events := source.filterMap fun r =>
    (r.premiseDate.orElse fun _ => r.transition.map (·.event)).map (r,·)
  -- Normally today's fixed point already evaluates today's exercises.
  -- A future-anchored edition in it requires the same filtered batch as a
  -- past day. All exercises in that batch still see one common fixed point.
  let projected := p.rules.any (fun r => c.timeline.asOf.lt r.source.startDate)
  let mut future := []
  let mut dated := []
  for (r,k) in events do
    if (c.timeline.event k).any (c.timeline.asOf.lt ·) then
      future := r.id :: future
    else if let some date := c.timeline.event k then
      if date.lt c.timeline.asOf || projected then dated := (date,r) :: dated
  let extra := (p.dutyRules.flatMap fun (_,_,a) =>
    (a.date c.timeline).toList ++ (a.checkpoint c.timeline).toList)
    |>.filter fun d => d.lt c.timeline.asOf || (projected && d == c.timeline.asOf)
  let boundaryDays := (p.pastTransitions c.timeline).flatMap fun (_,onset,stop) => [onset,stop.previous]
  return ⟨future,dated,(dated.map Prod.fst ++ extra ++ boundaryDays).eraseDups.mergeSort Date.le⟩

end LexKernel
