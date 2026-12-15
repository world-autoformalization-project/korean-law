import LexKernel.NormativeIR.Revision
import LexKernel.Semantics.Compile

namespace LexKernel.RevisionTests

private def source : Source := ⟨"source","1",⟨2024,1,1⟩,none,"test"⟩
private def base : StatutoryRule where
  id := "main"
  title := "base"
  source := source
  proponent := "A"
  pre := .fact "eligible" "eligible"
  primary := .position (.claim "A" "B" {id := "pay"})
  outputs := [("limit",.const 100)]

private def signal := Judgment.institution "special" ["A"]
private def authority := {base with
  id := "special", pre := .fact "trigger" "trigger"
  primary := .position (.power "A" "B" {id := "adjust"}), additional := [signal]}

private def change : Revision where
  id := "adjusted"
  authority := authority
  trigger := signal
  admission := {required := some (.fact "additional" "additional")}
  consequence := {outputs := [("limit",.least (.const 100) (.const 80))]}

private def scenario (trigger : Option Bool) (extra : Bool) (alternative := false) (stip := false) : Option (Truth3 × Truth3) := do
  let rules ← (revisions base [change]).toOption
  let c : Case := {
    timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
    fact := fun k => match k with
      | "eligible" => some (.flag true)
      | "additional" => some (.flag extra)
      | _ => trigger.map Fact.flag
    slot := fun _ => none
    stipulations := if stip then [(signal,.tTrue)] else [] }
  let independent := {authority with id := "independent", pre := base.pre}
  let p ← (buildProgram [⟨[],[],"test","test","test",authority::(rules ++ if alternative then [independent] else []),[],[],[]⟩] c).toOption
  let d := p.decideCase c
  return (d.closure.ruleTruth 1,d.closure.ruleTruth 2)

-- Integration tests run at elaboration time.
#guard (revisions base [change,change]).toOption.isNone
#guard scenario none true == some (.tUnknown,.tUnknown)
#guard scenario (some true) false == some (.tFalse,.tFalse)
#guard scenario (some true) true == some (.tFalse,.tTrue)
#guard scenario (some false) true == some (.tTrue,.tFalse)

-- Neither a different producer nor a stipulated proposition stands in for this authority.
#guard scenario (some false) true true == some (.tTrue,.tFalse)
#guard scenario (some false) true false true == some (.tTrue,.tFalse)

private def contested (attacker : NormRank) (fire : Option Bool) :
    Option (Truth3 × Truth3 × List Judgment) := do
  let target := {base with additional := [signal], authorizes := ["sample"]}
  let other := {authority with
    id := "rebut", rank := attacker, additional := [],
    delegatedFrom := if attacker == .presidentialDecree then some ⟨base.id,"sample","test"⟩ else none
    rebuts := [.position (.duty "B" "A" {id := "pay"})]}
  let c : Case := {
    timeline := ⟨⟨2026,1,1⟩, fun _ => none⟩
    fact := fun k => if k == "eligible" then some (.flag true) else fire.map Fact.flag
    slot := fun _ => none }
  let p ← (buildProgram [⟨[],[],"test","test","test",[target,other],[],[],[]⟩] c).toOption
  let result := (p.decideCase c).closure
  return (result.ruleTruth 0,p.supportTruth result target base.primary,p.established result target)

-- A rebut to the correlative reaches only the contested position, even under uncertainty.
#guard contested .statute (some true) == some (.tTrue,.tFalse,[signal])
#guard contested .statute none == some (.tTrue,.tUnknown,[signal])
#guard contested .presidentialDecree (some true) == some (.tTrue,.tTrue,[base.primary,signal])

end LexKernel.RevisionTests
