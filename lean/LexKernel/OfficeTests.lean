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
    id := "authority", title := "authority", source := ⟨"source","sample",⟨2025,1,1⟩,none,""⟩
    pre := 사실 "grant" "company power", proponent := "company", primary := sign.position "client" }
  let exercise := { power with
    id := "exercise", exerciseAt := some e.event
    pre := e.condition a power.id "client"
    primary := Judgment.institution "signed" [e.person.id] }
  let c : Case := {
    timeline := ⟨⟨2026,1,20⟩,fun k =>
      let dates := [("signature",day),("service",3),("appointmentDate",4),("expiry",6)]
      (dates.lookup k).map (fun d => ⟨2026,1,d⟩)⟩
    fact := fun k => if k == "missing" then none else some (.flag (k != "grant" || granted))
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

end LexKernel.OfficeTests
