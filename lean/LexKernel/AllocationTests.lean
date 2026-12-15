import LexKernel.Application.Allocation

/-! Synthetic programs only. No registered law or source is amended for this test. -/
namespace LexKernel.AllocationTests
open Application Lean Ports

private def unitPlan : Grouping := ⟨"owner","team","value",[],[]⟩
private def x : AggregateCap := ⟨"pool","x","xLimit"⟩
private def y : AggregateCap := ⟨"pool","y","yLimit"⟩
private def value : Money := .input "value"

private def ordinary : StatutoryRule where
  id := "ordinary"
  title := "individual"
  source := ⟨"sample","test",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "owner"
  pre := .cmp .lt value (.const 50)
  primary := .position (.claim "owner" "payor" {id := "individual"})

private def one : StatutoryRule :=
  { ordinary with
    id := "one", grouping := some unitPlan
    pre := .cmp .gt value (.const 50)
    primary := .position (.claim "owner" "payor" {id := "shared"})
    additional := [.validity "act" .valid]
    outputs := [("x",value),("xLimit",.const 60)] }

private def two : StatutoryRule :=
  { ordinary with
    id := "two", grouping := some unitPlan
    pre := .cmp .le value (.const 80)
    primary := .position (.noRight "owner" "payor" {id := "shared"})
    additional := [.validity "act" .void]
    outputs := [("y",.scale value 2),("yLimit",.const 120)] }

private def program (rules : List StatutoryRule) (caps : List AggregateCap) : StatutePackage where
  lawPath := "fixture"
  title := "test"
  statuteId := "sample"
  rules := rules
  aggregateCaps := caps
  mutexes := [⟨["one","two"],1⟩]

private def row (id : String) : RelationRow where
  id := id
  scope := "S"
  bindings := [("owner","person"),("payor","org")]
  input := { timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩
             fact := fun k => if k == "value" then some (.number 40) else none
             slot := fun _ => none }

private def run (rules : List StatutoryRule) (caps : List AggregateCap := [x,y])
    (incomplete := false) := distribution [program rules caps] [row "A",row "B"] incomplete

private def amounts (j : Json) : Except String (List (String × String × Nat × Nat)) := do
  (← (← j.getObjVal? "allocations").getArr?).toList.mapM fun a => do
    return (← string a "amount", ← string a "id",
      ← (← a.getObjVal? "lo").getNat?, ← (← a.getObjVal? "hi").getNat?)

private def size (j : Json) (key : String) : Except String Nat := do
  return (← (← j.getObjVal? key).getArr?).size

private def check : Except String Unit := do
  let rules := [ordinary,one,two]
  let j ← run rules
  unless optional j "amounts" == toJson ["x","y"] &&
      (← amounts j) == [("x","A",60,60),("y","A",120,120)] &&
      (← size j "groups") == 2 && (← size j "boundEffects") == 4 &&
      (← size j "boundValidities") == 2 && (← size j "conflicts") == 2 &&
      (← size j "mutexViolations") == 0 do throw "joint projection"
  let opposed := fun (r : StatutoryRule) yes =>
    {r with additional := [.finding "act" (.opposability "payor") yes]}
  let findings ← run [opposed one true,opposed two false]
  unless (← size findings "boundFindings") == 2 && (← size findings "boundValidities") == 0 &&
      (← size findings "conflicts") == 2 do throw "opposability conflicts lost"
  let opened ← run rules [x,y] true
  unless (← amounts opened) == [("x","A",0,60),("y","A",0,120)] do throw "open bounds"
  -- The second producer qualifies for each row, but fails on the combined input.
  let blocked := {two with pre := .cmp .lt value (.const 80)}
  for caps in [[x,y],[y,x]] do
    let denied ← run [ordinary,one,blocked] caps
    unless (← size denied "boundEffects") == 3 && (← size denied "conflicts") == 0 &&
        (← amounts denied).contains ("y","A",0,0) do throw "leaked individual entitlement"
  let split ← run [ordinary,one,{two with grouping := none}]
  unless (← amounts split) == [("x","A",60,60),("y","A",60,60),("y","B",60,60)] &&
      (← size split "mutexViolations") == 1 do throw "independent partitions"
  let common ← run [ordinary,{one with outputs := one.outputs ++ two.outputs}]
  unless (← size common "boundEffects") == 3 && (← size common "boundValidities") == 1 do
    throw "one producer counted twice"
  let single ← run [ordinary,one] [x]
  unless optional single "amount" == .str "x" && optional single "amounts" == .null &&
      optional single "allocations" == .arr #[.mkObj [("id",.str "A"),("lo",toJson 60),("hi",toJson 60)]] do
    throw "singleton shape"

private def partialMembership : Except String Unit := do
  let a := {row "A" with bindings := [], unresolved := ["team"]}
  let b := {row "B" with bindings := []}
  let rules := [one,{two with grouping := none}]
  let j ← distribution [program rules [x,y]] [a,b] false
  unless (← amounts j) == [("x","A",0,60),("x","B",0,60),("y","A",60,60),("y","B",60,60)] do
    throw "unresolved membership leaked across partitions"
  let gs ← (← j.getObjVal? "groups").getArr?
  unless gs.toList.map (fun g => optional g "amount") == ["x","x","y","y"].map Json.str &&
      gs.toList.map (fun g => optional g "groupingCertain") == [false,false,true,true].map Json.bool do
    throw "group metadata mismatch"
  unless (distribution [program rules [x,y]] [{a with unresolved := ["other"]},b] false).toOption.isNone do
    throw "undeclared role accepted"

private def commonGrant : Except String Unit := do
  let parent := {ordinary with
    id := "parent", pre := .cmp .gt value (.const 0)
    rank := .constitution, authorizes := ["sample"]}
  let grant := some (Delegation.mk "parent" "sample" "sample")
  let first := {one with delegatedFrom := grant}
  let second := {two with delegatedFrom := grant}
  let j ← run [parent,first,second]
  unless (← size j "boundEffects") == 3 do throw "shared parent bound twice"
  unless (run [parent,first,{second with grouping := none}]).toOption.isNone do
    throw "incompatible grouping for shared parent accepted"
  let denied := {parent with pre := .cmp .lt value (.const 50)}
  let rejected ← run [one,denied,second]
  unless (← size rejected "boundEffects") == 1 &&
      (← amounts rejected) == [("x","A",60,60),("y","A",0,0)] do
    throw "an individual grant cannot authorize a grouped award"

-- A rebuttal of one finding cannot lower the source ceiling of a sibling
-- position. The amount path also reads objections to its parent grant.
private def supportPaths : Except String Unit := do
  let issue := Judgment.finding "act" (.opposability "payor") true
  let individual := {ordinary with additional := [issue]}
  let parent := {ordinary with
    id := "parent", rank := .constitution, authorizes := ["sample"],
    pre := one.pre, primary := .institution "grant" []}
  let amount := {one with delegatedFrom := some ⟨parent.id,"sample","sample"⟩}
  let rebut := fun (id : String) (key : Judgment) (slot : OpenSlot) =>
    {ordinary with id, rank := .constitution, pre := .slot slot, primary := .institution id [], rebuts := [key]}
  let laws := [program [individual,parent,amount,
    rebut "a" issue (.legal "findingQuestion" "finding"),
    rebut "b" parent.primary (.proof ⟨"grantQuestion","grant","owner",.highProbability⟩)] [x]]
  let member := fun id =>
    let r := row id
    {r with input := {r.input with
      assessment := fun k => if k == "findingQuestion" then some ⟨false,"scope","reason"⟩ else none
      slot := fun k => if k == "grantQuestion" then some (.disproved .highProbability) else none}}
  let result ← distribution laws [member "B",member "A"] false
  let records ← (← result.getObjVal? "relationSupport").getArr?
  unless records.size == 2 do throw "missing individual records"
  for record in records do
    unless optional record "proofSlotIds" == toJson ["grantQuestion"] do
      throw "legal question admitted as proof"
  let dependency := fun (id : String) (keys : List String) => Json.mkObj [
    ("relation",.str id),("slotDependencies",toJson keys),("stipulationDependencies",.arr #[])]
  for (field,count) in [("boundEffects",3),("boundFindings",2),("boundValidities",1)] do
    unless (← size result field) == count do throw ("missing " ++ field)
    for effect in ← (← result.getObjVal? field).getArr? do
      let support ← effect.getObjVal? "support"
      let grouped := (← string effect "rule") == amount.id
      let id ← string effect "relation"
      let members := if grouped then ["A","B"] else [id]
      let keys := if grouped then ["grantQuestion"] else if field == "boundFindings" then ["findingQuestion"] else []
      unless (← string support "kind") == (if grouped then "group" else "individual") &&
          optional support "records" == toJson (members.map (dependency · keys)) do
        throw ("wrong dependencies on " ++ field)

-- A supplied group interval selects the detailed amount branch. It does
-- not fill the missing individual input in an unrelated ordinary rule.
private def selectedSlots : Except String Unit := do
  let proof := fun k => ConditionExpr.slot (.proof ⟨k,k,"owner",.highProbability⟩)
  let own := {ordinary with pre := .guarded ["value"] (proof "ownFull") (proof "ownMissing")}
  let group := {one with pre := .guarded ["value"] (proof "groupFull") (proof "groupMissing")}
  let absent := {row "A" with input := {(row "A").input with fact := fun _ => none}}
  let result ← distribution [program [own,group] [x]] [row "B",absent] false
  let records ← (← result.getObjVal? "relationSupport").getArr?
  let keys := fun id => (records.find? (fun r => optional r "id" == .str id)).map (optional · "proofSlotIds")
  unless keys "A" == some (toJson ["ownMissing","groupFull"]) &&
      keys "B" == some (toJson ["ownFull","groupFull"]) do
    throw "wrong detail branch"

-- A misplaced proof in a later row is invalid even before disclosure.
private def rawRows (pre : ConditionExpr) (hidden submitted : Bool) : Bool :=
  let r := row "B"
  let input := {r.input with
    slot := fun k => if submitted && k == "detail" then some (.proved .highProbability) else none
    disclosed := fun k => if hidden && k == "detail" then some ⟨2026,1,2⟩ else none}
  let laws := [program [{ordinary with pre},one,two] [x,y]]
  (distribution laws [row "A",{r with input}] false).toOption.isSome

private def legal : ConditionExpr := .slot (.legal "detail" "scope")
private def guarded : ConditionExpr := .guarded ["detail"] (.fact "detail" "detail") ordinary.pre
#guard rawRows legal false false
#guard rawRows guarded false false
#guard rawRows (.slot (.proof ⟨"detail","detail","owner",.highProbability⟩)) true true
#guard !rawRows legal false true
#guard !rawRows legal true true
#guard !rawRows guarded true true

private def roleBindings : Except String Unit := do
  let rule := {one with additional := [
    .finding "document" (.opposability "third") true,
    .finding "document" (.enforceability "performance") true,
    .institution "status" ["object"]]}
  let laws := [program [rule] [x]]
  let accepted := fun (bindings : List (String × String)) =>
    (distribution laws [{row "A" with bindings}] false).toOption.isSome
  unless accepted [("owner","P"),("team","G"),("third","T"),("pool","S")] do
    throw "declared roles rejected"
  for bindings in [[("payor","A"),("payor","B")], [("pool","other")],
      [("performance","P")], [("object","B")], [("payer","X")]] do
    if accepted bindings then throw "non-party or conflicting binding"
  let input := {row "A" with bindings := [("team","G")], unresolved := ["team"]}
  if (distribution laws [input] false).toOption.isSome then throw "contradictory membership"

#guard roleBindings.toOption.isSome
#guard partialMembership.toOption.isSome
#guard commonGrant.toOption.isSome
#guard supportPaths.toOption.isSome
#guard selectedSlots.toOption.isSome
#guard check.toOption.isSome
#guard (run [one,two] [x,{y with scopeRole := "other"}]).toOption.isNone
#guard (run [one,two] [x,x]).toOption.isNone
#guard (run [one,two] [x,{y with capKey := "missing"}]).toOption.isNone
#guard (run [one,two] []).toOption.isNone
#guard (run [one,two,{two with id := "extra"}]).toOption.isNone

end LexKernel.AllocationTests
