import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile
import LexKernel.Semantics.Specialize
import LexKernel.NormativeIR.Office
import LexKernel.Semantics.Transitions

namespace LexKernel.OfficeTests
open Office

private def seat : Seat := ⟨⟨"company"⟩,⟨"director"⟩⟩
private def sign : Power := ⟨seat,{id := "sign"},⟨"contract-A"⟩⟩
private def principal : Exercise := ⟨sign,⟨"P"⟩,"signature"⟩
private def deputy : Exercise := ⟨sign,⟨"D"⟩,"signature"⟩
private def suspension : Mandate where
  seat := seat
  person := principal.person
  basis := 사실 "order" "restriction"
  starts := some "service"
  ends := some "expiry"

private def mandates : Authority where
  holders := [{seat,person := principal.person,basis := 사실 "tenure" "director in office"}]
  substitutes := [{deputy.specific (사실 "appointment" "appointed to sign") with
    starts := some "appointmentDate"}]
  suspensions := [suspension]

private def check (e : Exercise) (day : Nat) (a := mandates)
    (granted := true) : Option (Truth3 × Truth3) := do
  let power : StatutoryRule := {
    id := "authority", title := "authority", source := ⟨"source","sample",⟨2025,1,1⟩,none,"fixture"⟩
    pre := 사실 "grant" "company power", proponent := "company", primary := sign.position "client" }
  let exercise := { power with
    id := "exercise", exerciseAt := some e.event
    pre := e.condition a power.id "client"
    primary := Judgment.institution "signed" [e.person.id] }
  let c : Case := {
    timeline := ⟨⟨2026,1,20⟩,fun k =>
      let dates := [("signature",day),("service",3),("appointmentDate",4),("expiry",6)]
      (dates.lookup k).map (fun d => ⟨2026,1,d⟩)⟩
    fact := fun k => if ["grant","tenure","appointment","order"].contains k then
      some (.flag (k != "grant" || granted)) else none
    slot := fun _ => none }
  let pkg : StatutePackage := {
    title := "sample", lawPath := "test", statuteId := "example", rules := [power,exercise] }
  let p ← (buildProgram [pkg] c).toOption
  let result := (p.historyDecision c).closure
  return (result.ruleTruth 0,result.ruleTruth 1)

#guard check principal 2 == some (.tTrue,.tTrue)
#guard check principal 3 == some (.tTrue,.tFalse)
#guard check principal 6 == some (.tTrue,.tTrue)
#guard check deputy 3 == some (.tTrue,.tFalse)
#guard check deputy 4 == some (.tTrue,.tTrue)
#guard check deputy 4 mandates false == some (.tFalse,.tFalse)
#guard check deputy 4 {mandates with suspensions := [{suspension with person := deputy.person}]} ==
  some (.tTrue,.tFalse)
#guard check deputy 4 {mandates with substitutes := [deputy.specific (사실 "missing" "unresolved")]} ==
  some (.tTrue,.tUnknown)
#guard check principal 3 {mandates with suspensions :=
  [{suspension with seat := {seat with office := ⟨"auditor"⟩}},
   {suspension with seat := {seat with institution := ⟨"another company"⟩}},
   {suspension with act := some {id := "rescind"}},
   {suspension with context := some ⟨"contract-B"⟩}]} == some (.tTrue,.tTrue)

-- A mandate for the requested exercise cannot repair an unrelated grant.
private def wrongSeat := {principal with power := {sign with
  seat := {seat with office := ⟨"auditor"⟩}}}
private def wrongMatter := {principal with power := {sign with context := ⟨"contract-B"⟩}}
private def authorizedElsewhere (e : Exercise) : Authority :=
  {holders := [e.specific (사실 "tenure" "director in office")]}

#guard (check wrongSeat 2 (authorizedElsewhere wrongSeat)).isNone
#guard (check wrongMatter 2 (authorizedElsewhere wrongMatter)).isNone
#guard (sign.position "client").ir != (wrongMatter.power.position "client").ir
#guard (sign.position "client").canonical != (wrongSeat.power.position "client").canonical
#guard sign.position "client" != sign.template "client"
#guard sign.action.flip.flip == sign.action

theorem canonical_identity (p q : Power) (a b : String) :
    (p.position a).canonical = (q.position b).canonical ↔ p = q ∧ a = b :=
  Power.identity p q a b

private def bind (scope object : String) :=
  Grounding.bindAction scope [⟨"contract-A",.action,object⟩]

theorem bound_identity (s t x y : String) :
    bind s x (sign.action true) = bind t y (sign.action true) ↔ s = t ∧ x = y := by
  simp [bind,Grounding.bindAction,Power.action,sign,List.find?]

#guard bind "a" "x" sign.action == sign.action
#guard bind "b" "y" (bind "a" "x" (sign.action true)) == bind "a" "x" (sign.action true)
#guard Grounding.bindAction "a" [⟨"contract-A",.party,"x"⟩] (sign.action true) == sign.action true

end LexKernel.OfficeTests
