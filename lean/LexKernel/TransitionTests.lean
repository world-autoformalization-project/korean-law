import LexKernel.Semantics.Declarations
import LexKernel.Semantics.Transitions

/-! Synthetic examples, independent of the statute registry. The voting
    threshold and protected class are fixture assumptions. -/
namespace LexKernel.TransitionTests

private def grant : TransitionSpec :=
  ⟨"grant","A","B","contract","J","cancel","sent","receipt",0,"ended",none⟩

theorem no_grant_bypass :
    grant.requiresGrant (.neg grant.authorization) = false ∧
    grant.requiresGrant (.either grant.authorization (.absent "other")) = false ∧
    grant.requiresGrant (.guarded ["flag"] grant.authorization (.absent "other")) = false ∧
    grant.requiresGrant (.both grant.authorization (.absent "other")) = true := by decide

private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def apr : Date := ⟨2026,4,1⟩

theorem event_order_reflects_observations (t : EventTimeline) (a b : Date)
    (ha : t.event "grant" = some a) (hb : t.event "receipt" = some b) :
    (TemporalEffect.onOrBefore "grant" "receipt").holds t = some (a.le b) := by
  simp [TemporalEffect.holds, ha, hb]

theorem event_order_requires_observation (t : EventTimeline)
    (ha : t.event "grant" = none) :
    (TemporalEffect.onOrBefore "grant" "receipt").holds t = none := by
  simp [TemporalEffect.holds, ha]

private def days (a b : Date) (n : Nat) :=
  (TemporalEffect.dayLE (.fixed a) .asOf n).holds ⟨b,fun _ => none⟩
#guard days ⟨2024,2,28⟩ ⟨2024,3,1⟩ 2 == some true
#guard days ⟨2025,2,28⟩ ⟨2025,3,1⟩ 2 == some false
#guard days ⟨2025,2,29⟩ ⟨2025,3,1⟩ 0 == none
#guard days ⟨2025,12,20⟩ ⟨2026,1,4⟩ 15 == some true
#guard days ⟨2025,12,20⟩ ⟨2026,1,3⟩ 15 == some false
#guard days jan jan 0 == some true

theorem fixed_bound_requires_event (t : EventTimeline) (k : String) (d : Date)
    (h : t.event k = none) :
    (TemporalEffect.dayLE (.event k) (.fixed d)).holds t = none := by
  simp [TemporalEffect.holds,DatePoint.resolve,h]

private def cancellation : InstitutionalAct where
  scope := ⟨["A","B"], "contract", "J", some jan, none⟩
  occurred := some mar
  power := .tTrue
  exercise := .tTrue
  lawful := .tUnknown
  establishes := false

private def contract (who : String) (recordDate : Date) : StateQuery :=
  ⟨feb,recordDate,who,"contract","J"⟩

private def remains := cancellation.applyTo (fun _ => .tTrue)

theorem retroactive_between_parties_only :
    remains (contract "A" feb) = .tTrue ∧
    remains (contract "A" mar) = .tFalse ∧
    remains (contract "B" apr) = .tFalse ∧
    remains (contract "purchaser" apr) = .tTrue ∧
    remains {contract "A" apr with objectId := "other"} = .tTrue ∧
    remains {contract "A" apr with jurisdiction := "other"} = .tTrue := by decide

/-- A seat is vacant or occupied by a voter. Vacancies cannot supply
    affirmative votes. A motion needs a majority of occupied seats. -/
private def resolution (seats : List (Option Bool)) : InstitutionalAct :=
  let voters := seats.filterMap id
  let adopted := 2 * (voters.filter id).length > voters.length
  { scope := ⟨["agency"],"motion","J",some mar,some apr⟩
    occurred := some feb
    power := .tTrue, exercise := .tTrue, lawful := .tFalse
    formalities := if adopted then .tTrue else .tFalse }

private def decision (seats : List (Option Bool)) (onDate : Date) : Truth3 :=
  (resolution seats).applyTo (fun _ => .tFalse) ⟨onDate,apr,"agency","motion","J"⟩

theorem institutional_decision_with_vacancy :
    let seats := [none,some true,some true,some false]
    (resolution seats).lawful = .tFalse ∧
    (resolution seats).valid feb = .tTrue ∧
    decision seats feb = .tFalse ∧ decision seats mar = .tTrue ∧
    decision seats apr = .tFalse ∧
    decision [none,some true,some false] mar = .tFalse ∧
    decision [none,none] mar = .tFalse := by decide

theorem independent_ground_survives :
    let possible := {cancellation with establishes := true, power := .tUnknown}
    possible.applyTo (fun _ => .tTrue) (contract "A" mar) = .tTrue ∧
    possible.applyTo (fun _ => .tFalse) (contract "A" mar) = .tUnknown := by decide

end LexKernel.TransitionTests
