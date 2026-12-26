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
  consequence := .amend [("limit",.least (.const 100) (.const 80))]

private def scenario (trigger : Option Bool) (extra : Bool) (alternative := false) (stip := false) : Option (Truth3 × Truth3) := do
  let rules := [{base with revisions := [change]}]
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
#guard (expandDeclarations [{base with revisions := [change,change]},authority]).toOption.isNone
#guard (expandDeclarations [{base with revisions := [
    {change with consequence := .amend [("unknown",.const 1)]}]},authority]).toOption.isNone
#guard (expandDeclarations [{base with revisions := [
    {change with consequence := .amend [("limit",.const 1),("limit",.const 2)]}]},authority]).toOption.isNone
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
    (edit : Option (List StatutoryRule → List StatutoryRule) := none) (slice : List String := []) :
    Option (List (String × Truth3)) := do
  let declared := {base with revisions := options} :: sources
  let rules ← match edit with
    | none => some declared
    | some tamper => do
      let expanded ← (expandDeclarations declared).toOption
      pure (tamper (expanded.take (options.length+1)) ++ sources)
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
-- Returned execution paths cannot be submitted again, even unchanged.
#guard (run [authority] (edit := some <| id)).isNone
#guard (run [authority] (edit := some <| List.take 1)).isNone
#guard (run [authority] (edit := some <| List.drop 1)).isNone
#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with pre := base.pre} else r)).isNone
#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with closedHistory := true} else r)).isNone
#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with source := recent.source} else r)).isNone
#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with references := [base.id,base.id]} else r)).isNone

#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with primary := signal, outputs := []} else r)).isNone
#guard (run [authority] (edit := some <| List.map fun r =>
  if r.id == change.id then {r with exc := some (.fact "forged" "reason")} else r)).isNone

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
#guard (run [authority,recent] [change,fallback] (edit := some <| List.map omitPrior)).isNone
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

-- The exclusion of an alternative is not counterproof of a presumption.
private def contrary : ConditionExpr := .fact "contrary" "counterproof"
private def presumed := {base with attribution := .presumption, exc := some contrary}
private def excluded := {change with
  admission := {exception := some (.fact "outside" "exclusion")}}

private def bundle (original : StatutoryRule) (amendment : Revision) : StatutePackage :=
  {lawPath := "test",statuteId := "test",title := "test",
   rules := [{original with revisions := [amendment]},authority]}

private def revised (original : StatutoryRule) (amendment : Revision) : Option StatutoryRule := do
  let rows ← (checkedRules [bundle original amendment]).toOption
  rows.find? (·.id == amendment.id)

private def scopePreserved (path : StatutoryRule) : Bool :=
  match path.counterproof, path.outputs with
  | some (.fact "contrary" _ _ _ _ _), [("limit",.least (.const 100) (.const 80))] => true
  | _,_ => false
#guard (revised presumed excluded).any scopePreserved

private def decision (outside : Option Bool) (rebut : Bool) : Option Truth3 := do
  let input := {record with fact := fun k =>
    if k == "outside" then outside.map Fact.flag
    else if k == "contrary" then some (.flag rebut) else some (.flag true)}
  let p ← (buildProgram [bundle presumed excluded] input).toOption
  return (p.decideCase input).closure.ruleTruth 1
#guard decision (some false) false == some .tTrue
#guard decision (some true) false == some .tFalse
#guard decision none false == some .tUnknown
#guard decision none true == some .tFalse

-- Even an inactive replacement must have its own grounds and complete
-- disposition. Neither the old amount nor the former counterproof survives.
private def fresh : RuleOutcome := {primary := .institution "new" []}
private def replacement := {change with consequence := .replace fresh none}
#guard (bundle presumed replacement).declaredRuleIds == [base.id,change.id,authority.id]
#guard (revised presumed replacement).any fun path =>
  path.primary == fresh.primary && path.attribution == .ordinary && path.exc.isNone &&
    path.outputs.isEmpty && path.additional.isEmpty && path.revisions.isEmpty
#guard (revised presumed {change with consequence := .replace {fresh with attribution := .presumption} none}).isNone
#guard (revised base {change with consequence := .replace {fresh with attribution := .presumption} (some contrary)}).any fun path =>
  path.counterproof.isSome && path.additional.isEmpty
#guard (run [authority] [{change with consequence := .replace {fresh with attribution := .legalFiction " "} none}] (slice := [base.id])).isNone

end LexKernel.RevisionTests
