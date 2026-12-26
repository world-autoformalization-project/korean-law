import LexKernel.Semantics.LocalEffects

/-! Synthetic issuance and follow-on inspection. Declaration order and
    causal execution order are independent choices in this experiment. -/
namespace LexKernel.LocalEffects.Tests

private def day (n : Nat) : Date := ⟨2026,1,n⟩
private def spec (event : String) : TransitionSpec :=
  ⟨"grant","A","B","site","J","permit","performed",event,0,"status-" ++ event,none⟩

private def status (event : String) : Judgment := .institution event ["site"]

private def record (event : String) (whenAct : Nat) : TransitionRecord :=
  {rule := event,spec := spec event,identity := (spec event).identity,result := status event
   act := {scope := ⟨["A","B"],"site","J",some (day (whenAct + 1)),none⟩
           occurred := some (day whenAct),power := .tTrue,exercise := .tTrue,lawful := .tUnknown}}

private def issue := record "issue" 2
private def inspect := record "inspect" 5
private def first : Step := ⟨day 5,issue,none,rfl,rfl,rfl⟩
private def second : Step := ⟨day 9,inspect,some (relation issue),rfl,rfl,rfl⟩
private def independent : Step := ⟨day 9,inspect,none,rfl,rfl,rfl⟩
private def empty : State := fun _ => .tFalse
private def point := (relation inspect,day 9)

theorem writes_alone_insufficient :
    ¬first.writes.overlaps second.writes ∧
    first.checkIndependent second = false ∧
    Step.replay [first,second] empty point = .tTrue ∧
    Step.replay [second,first] empty point = .tFalse :=
  ⟨Step.different_targets _ _ (by decide),rfl,rfl,rfl⟩

theorem dependent_not_commutative :
    second.apply (first.apply empty) ≠ first.apply (second.apply empty) := by
  intro h
  have bad := congrFun h point
  change Truth3.tTrue = .tFalse at bad
  contradiction

theorem independent_commute (st : State) :
    first.apply (independent.apply st) = independent.apply (first.apply st) :=
  Step.commute _ _ _ (Step.checked _ _ rfl)

-- No effect before commencement or recorded occurrence, and no later
-- event can supply the earlier inspection's premise.
private def late : Step := ⟨day 5,record "issue" 6,none,rfl,rfl,rfl⟩
#guard Step.replay [late,second] empty point == .tFalse
#guard Step.replay [first,{second with asOf := day 5}] empty (relation inspect,day 5) == .tFalse
#guard Step.replay [first,{second with asOf := day 6}] empty (relation inspect,day 6) == .tTrue
#guard Step.replay [{first with asOf := day 9},second] empty point == .tFalse
example (s : Step) : s.record ≠ {issue with supersedes := ["prior"]} := by
  intro h
  have := s.plain
  simp [h] at this
example (s : Step) : s.record ≠ {issue with act :=
    {issue.act with power := .tFalse,basis := .assessed (day 9) .tTrue .tTrue}} := by
  intro h
  have := s.exercise
  simp [h] at this
#guard ({first with record := {issue with act := {issue.act with knownFrom := some (day 8)}}}
    : Step).apply empty (relation issue,day 5) == .tFalse

private def grant : StatutoryRule where
  id := "grant"
  title := "fixture"
  source := ⟨"source","test",day 1,none,"fixture"⟩
  proponent := "A"
  pre := .fact "power" "power"
  primary := .position (.power "A" "B" {id := "permit"})

private def transition (name : String) :=
  let s := spec name
  {grant with
    id := name,pre := s.condition s.authorization "performed",primary := status name,transition := some s}

private def law : StatutePackage :=
  {statuteId := "sample",title := "fixture",lawPath := "fixture",
   rules := [grant,transition "issue",transition "inspect"]}

private def input : Case where
  timeline := ⟨day 9,fun k => ([("issue",2),("inspect",5)].lookup k).map day⟩
  fact k := if ["power","performed"].contains k then some (.flag true) else none
  slot _ := none

private def plan : List Request := [⟨"issue",none⟩,⟨"inspect",some "issue"⟩]

private def projected (reversed : Bool) (c := input) (m := law) :
    Except String (Truth3 × Truth3 × Truth3) := do
  let rules := if reversed then m.rules.reverse else m.rules
  let evaluate := run [{m with rules}] c
  let current ← evaluate plan "issue" empty
  let forward ← evaluate plan "inspect" empty
  let backward ← evaluate plan.reverse "inspect" empty
  return (current.answer,forward.answer,backward.answer)

#guard (projected false).toOption == some (.tTrue,.tTrue,.tFalse)
#guard (projected true).toOption == some (.tTrue,.tTrue,.tFalse)

-- Power first disclosed on day 8 changes the current issue result but
-- cannot supply the day 5 premise, even when querying on day 9.
private def delayed (n : Nat) := {input with
  timeline := {input.timeline with asOf := day n}
  disclosed := fun k => if k == "power" then some (day 8) else none}
#guard (projected false (delayed 6)).toOption == some (.tUnknown,.tUnknown,.tFalse)
#guard (projected false (delayed 9)).toOption == some (.tTrue,.tUnknown,.tFalse)
#guard (projected true (delayed 9)).toOption == some (.tTrue,.tUnknown,.tFalse)
#guard (run [law] input plan "inspect" empty).toOption.map (fun r => r.steps.map Step.asOf) ==
  some [day 5,day 9]
private def recordedLater := {input with
  recorded := fun k => if k == "issue" then some (day 8) else none}
private def moved (name : String) (n : Nat) := {input with timeline := {input.timeline with
  event := fun k => if k == name then some (day n) else input.timeline.event k}}
#guard (projected false recordedLater).toOption == some (.tTrue,.tUnknown,.tFalse)
#guard (projected false (moved "issue" 6)).toOption == some (.tTrue,.tFalse,.tFalse)
#guard (run [law] input [⟨"inspect",some "absent"⟩] "inspect" empty).toOption.isNone

-- The same rule on two separate days may be needed for one result.
private def again := {transition "again" with
  primary := status "issue",transition := some {spec "again" with observed := (spec "issue").observed}}
private def chain : StatutePackage := {law with rules := law.rules ++ [again]}
private def trace := (run [chain] (moved "again" 7) (plan ++ [⟨"again",some "inspect"⟩]) "issue" empty).toOption
#guard trace.map (fun r => r.steps.map (fun s => (s.record.rule,s.asOf.day))) ==
  some [("issue",9),("issue",5),("inspect",7),("again",9)]

-- Expiry of the issuance on day 7 leaves the inspection's day 5
-- prerequisite intact. The current issuance itself has ended.
private def expires : StatutePackage := {law with rules := [grant,
  {transition "issue" with source := {grant.source with endDate := some (day 7)}
                           transitionExpiry := some .terminates},transition "inspect"]}
#guard (projected false input expires).toOption == some (.tFalse,.tTrue,.tFalse)
#guard (projected true input expires).toOption == some (.tFalse,.tTrue,.tFalse)
#guard (projected false (delayed 9) expires).toOption == some (.tFalse,.tUnknown,.tFalse)

private def area : EffectScope := ⟨["A","B"],"site","J",some (day 2),some (day 8)⟩
private def part : EffectScope := {area with persons := ["B"],begins := some (day 5)}
private def atB (n : Nat) : StateQuery := ⟨day n,day 9,"B","site","J"⟩
private def points := [atB 4,atB 5,atB 7,atB 8,{atB 6 with person := "A"},{atB 6 with objectId := "other"}]
#guard ((region area).witnesses (region part) points).map (·.asOf.day) == [5,7]
#guard (points.filter ((region area).minus (region part)).hit).map (·.asOf.day) == [4,6]

private def finding : Option Cessation.Finding :=
  let result : Cessation.Outcome := ⟨"court",some (day 5)⟩
  if h : result.endDate.all Date.isValid then
    some ⟨"cut",{target := ⟨"sample",some "source"⟩,fromDate := some (day 1)},day 8,result,h⟩
  else none
private def remains (r : StatutoryRule) (n known : Nat) :=
  let cuts := Editions.visible finding.toList (day known)
  (Editions.valid.minus (Editions.removed cuts)).hit ⟨law,r,day n⟩

#guard remains grant 5 7
#guard remains grant 4 8
#guard !remains grant 5 8
#guard remains {grant with source := {grant.source with startDate := day 2}} 5 8

private def debt : ObligationRecord :=
  {rule := "debt",created := .tTrue,principal := some 100,releases := [],violated := none
   spec := {duty := .duty "A" "B" {id := "pay"},objectId := "invoice",jurisdiction := "J"
            performances := [⟨"transfer",status "paid"⟩],amountKey := some "due"}
   performances := [⟨⟨"transfer",status "paid"⟩,some "wire",⟨some (day 2),true,.tTrue⟩,some 25⟩]}

private def division : Option (Nat × List Bool × List Bool) := do
  let d ← Amounts.divide debt 30
  let offsets : List (Amounts.Unit debt) := [⟨0⟩,⟨29⟩,⟨30⟩,⟨74⟩,⟨75⟩]
  return (d.total,offsets.map d.parts.1.hit,offsets.map d.parts.2.hit)

#guard division == some (75,[true,true,false,false,false],[false,false,true,true,false])
#guard (Amounts.divide debt 76).isNone
#guard (Amounts.divide {debt with principal := none} 30).isNone

-- A valid prior state is allowed without a requested change. It does not
-- exempt the record from selection and transition validation.
#guard (run [law] input [] "inspect" empty).toOption.map Result.answer == some .tFalse
#guard (run [law] {input with timeline := {input.timeline with asOf := day 33}}
    [] "inspect" (fun _ => .tTrue)).toOption.isNone
#guard (run [law] {input with fact := fun _ => some (.number 1)}
    [] "inspect" (fun _ => .tTrue)).toOption.isNone

example {laws c layer requests target initial}
    (r : Result laws c layer requests target initial) (_other : State) :
    Result laws c layer requests target initial := by
  fail_if_success exact ⟨point,[],_other⟩
  fail_if_success exact (show Result laws c layer requests target _other from r)
  fail_if_success exact {r with toTrace := {r.toTrace with observations := []}}
  exact r

example {laws c layer requests target initial message}
    (failed : run laws c requests target initial layer = .error message) :
    ¬ Nonempty (Result laws c layer requests target initial) := by
  rintro ⟨r⟩
  rw [r.replay] at failed
  contradiction

end LexKernel.LocalEffects.Tests
