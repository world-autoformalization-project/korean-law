import LexKernel.Semantics.Selection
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

private def signal := Judgment.revision base.id "adjusted"
private def authority := {base with
  id := "special", pre := .fact "trigger" "trigger"
  primary := .position (.power "A" "B" {id := "adjust"}), additional := [signal]}

private def change : Revision where
  id := "adjusted"
  authority := authority.id
  priority := 10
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

private def fallback := {change with id := "fallback",authority := "recent",priority := 1}
private def recent := {authority with
  id := fallback.authority,source := {source with startDate := ⟨2025,1,1⟩}
  additional := [.revision base.id fallback.id]}
private def record : Case := {
  timeline := ⟨⟨2026,1,1⟩, fun _ => none⟩
  fact := fun _ => some (.flag true)
  slot := fun _ => none }
private def run (sources : List StatutoryRule) (options := [change])
    (edit : List StatutoryRule → List StatutoryRule := id) (slice : List String := []) :
    Option (List (String × Truth3)) := do
  let rows ← (revisions base options).toOption
  let rules := edit rows ++ sources
  let p ← (buildProgram [{lawPath := "test",statuteId := "test",title := "test",rules}]
    record slice).toOption
  let result := (p.decideCase record).closure
  return (p.rules.zip (List.range p.rules.length)).filterMap fun (r,i) =>
    if r.id == base.id || r.derivedFrom == some base.id then some (r.id,result.ruleTruth i)
    else none

-- The actual producer must declare this particular change. Possessing
-- a power, changing another path or acting as a lower source cannot do it.
#guard (run []).isNone
#guard (run [{authority with additional := []}]).isNone
#guard (run [{authority with additional := [.revision "other" change.id]}]).isNone
#guard (run [{authority with additional := [.revision base.id fallback.id]}]).isNone
#guard (run [{authority with rank := .contract}]).isNone
#guard (run [{authority with overrides := [⟨base.id,.exclude,.lexSpecialis⟩]}]).isNone
#guard (run [authority] (edit := List.take 1)).isNone
#guard (run [authority] (edit := List.drop 1)).isNone
#guard (run [authority] (edit := List.map fun r =>
  if r.id == change.id then {r with pre := base.pre} else r)).isNone
#guard (run [authority] (edit := List.map fun r =>
  if r.id == change.id then {r with closedHistory := true} else r)).isNone
#guard (run [authority] (edit := List.map fun r =>
  if r.id == change.id then {r with source := recent.source} else r)).isNone
#guard (run [authority] (edit := List.map fun r =>
  if r.id == change.id then {r with references := [base.id,base.id]} else r)).isNone

-- The alternative shares the base edition's validity. Defeating an
-- individual application or rebutting the trigger are separate actions.
private def attack (kind : Defeat) := {base with
  id := "block", primary := .institution "block" [], overrides := [⟨base.id,kind,.lexSpecialis⟩]}
#guard run [authority,attack .invalidate] == some [(base.id,.tFalse),(change.id,.tFalse)]
#guard run [authority,attack .exclude] == some [(base.id,.tFalse),(change.id,.tTrue)]
#guard run [authority,{attack .exclude with overrides := [],rebuts := [signal]}] ==
  some [(base.id,.tTrue),(change.id,.tFalse)]

-- Local precedence is invariant to declaration order and edition dates.
private def preferred := some [(base.id,Truth3.tFalse),(change.id,.tTrue),(fallback.id,.tFalse)]
#guard run [authority,recent] [change,fallback] == preferred
#guard run [recent,authority] [fallback,change] == preferred
private def omitPrior (r : StatutoryRule) :=
  match r.pre with
  | .both test (.both required _) =>
    if r.id == fallback.id then {r with pre := .both test (.both required base.pre)} else r
  | _ => r
#guard (run [authority,recent] [change,fallback] (edit := List.map omitPrior)).isNone
#guard (run [authority,recent] [change,{fallback with priority := change.priority}]).isNone
#guard (run [authority,{recent with rank := .contract}] [change,fallback]
  (slice := [base.id])).isNone
#guard (run [authority,{recent with rank := .contract}]
  [change,{fallback with priority := 20}]).isNone

-- An unrecorded edition leaves both alternatives open. Explicit closure
-- allows the base, or the next independently supported alternative.
private def expired := {authority with source := {source with endDate := some ⟨2026,1,1⟩}}
#guard run [expired] == some [(base.id,.tUnknown),(change.id,.tUnknown)]
#guard run [{expired with closedHistory := true}] == some [(base.id,.tTrue),(change.id,.tFalse)]
#guard run [expired,recent] [change,fallback] ==
  some [(base.id,.tFalse),(change.id,.tUnknown),(fallback.id,.tUnknown)]
#guard run [{expired with closedHistory := true},recent] [change,fallback] ==
  some [(base.id,.tFalse),(change.id,.tFalse),(fallback.id,.tTrue)]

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
