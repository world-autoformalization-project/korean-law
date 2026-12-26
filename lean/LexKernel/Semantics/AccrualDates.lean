import LexKernel.Semantics.Calendar
import LexKernel.NormativeIR.Rule

/-! Calendar of a duty, independent of its adjudication or subsequent payment. -/
namespace LexKernel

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

end LexKernel
