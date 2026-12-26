import LexKernel.Application.Allocation
import LexKernel.Ports.InputFields

/-! Synthetic programs only. No registered law or source is amended for this test. -/
namespace LexKernel.AllocationTests
open Application Lean Ports

private def unitPlan : Grouping := ⟨"owner","team","value",[],[]⟩
private def x : AggregateCap := ⟨"pool","x","xLimit",none⟩
private def y : AggregateCap := ⟨"pool","y","yLimit",none⟩
#guard ((toJson x).getObjVal? "entitlementId").toOption == some .null
#guard ((toJson {x with entitlementId := some "basis"}).getObjVal? "entitlementId").toOption ==
  some (.str "basis")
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
  -- Only the amount producer's own primary judgment warrants allocation.
  for (key,n) in [(one.primary,0),(Judgment.validity "act" .valid,60)] do
    let attack := {ordinary with pre := one.pre, rebuts := [key]}
    let disputed ← run [attack,one,two]
    unless (← amounts disputed).contains ("x","A",n,n) do throw "wrong allocation path"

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
  let bound := [x,y].map (fun cap => {cap with entitlementId := some parent.id})
  let j ← run [parent,first,second] bound
  unless (← size j "boundEffects") == 3 do throw "shared parent bound twice"
  unless (run [parent,first,{second with grouping := none}] bound).toOption.isNone do
    throw "incompatible grouping for shared parent accepted"
  let denied := {parent with pre := .cmp .lt value (.const 50)}
  let rejected ← run [one,denied,second] [x,{y with entitlementId := some parent.id}]
  unless (← size rejected "boundEffects") == 1 &&
      (← amounts rejected) == [("x","A",60,60),("y","A",0,0)] do
    throw "an individual grant cannot authorize a grouped award"
  -- Delegation and a required entitlement are independent in both directions.
  unless (← amounts (← run [denied,first,second])) == [("x","A",60,60),("y","A",120,120)] do
    throw "delegation alone imposed a new eligibility condition"
  unless (← amounts (← run [denied,one,two] bound)) == [("x","A",0,0),("y","A",0,0)] do
    throw "an explicit entitlement was ignored without delegation"
  let past := {parent with source := {parent.source with endDate := some ⟨2025,1,1⟩}}
  unless (← amounts (← run [past,first,second] bound)) == [("x","A",0,60),("y","A",0,120)] do
    throw "an open entitlement history lost the possible award"
  unless (← amounts (← run [{past with closedHistory := true},first,second] bound)) ==
      [("x","A",0,0),("y","A",0,0)] do throw "closed absence left an award possible"
  for id in [" ","absent",one.id,two.id] do
    unless (checkedRules [program [one,two] [{x with entitlementId := some id},y]]).toOption.isNone do
      throw "unbound or redundant entitlement reference"

-- A rebuttal of one finding cannot lower the source ceiling of a sibling
-- position. The amount path also reads objections to its parent grant.
private def supportPaths : Except String Unit := do
  let issue := Judgment.finding "act" (.opposability "payor") true
  let individual := {ordinary with additional := [issue]}
  let parent := {ordinary with id := "parent", pre := one.pre, primary := .institution "grant" []}
  let amount := one
  let rebut := fun (id : String) (key : Judgment) (slot : OpenSlot) =>
    {ordinary with id, pre := .slot slot, primary := .institution id [], rebuts := [key]}
  let laws := [program [individual,parent,amount,
    rebut "a" issue (.legal "findingQuestion" "finding"),
    rebut "b" parent.primary (.proof ⟨"grantQuestion","grant","owner",.highProbability⟩)]
    [{x with entitlementId := some parent.id}]]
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

-- The same producer can carry two separately authorized amounts. Each
-- amount has its own support. A shared conclusion keeps both paths.
private def distinctEntitlements (reverse allowSecond : Bool) : Except String Unit := do
  let basis := fun (id : String) => {ordinary with
    id, primary := .institution id [], pre := .slot (.legal id id)}
  let first := basis "xGrant"
  let second := basis "yGrant"
  let producer := {one with outputs := one.outputs ++ two.outputs}
  let caps := [{x with entitlementId := some first.id},{y with entitlementId := some second.id}]
  let pkg := program [first,second,producer] (if reverse then caps.reverse else caps)
  let member := fun id =>
    let r := row id
    {r with input := {r.input with assessment := fun k =>
      if k == first.id || k == second.id then some ⟨k == first.id || allowSecond,"test","test"⟩
      else none}}
  let j ← distribution [pkg] [member "B",member "A"] false
  let paid ← amounts j
  let expected := if allowSecond then 120 else 0
  unless paid.contains ("x","A",60,60) && paid.contains ("y","A",expected,expected) &&
      (← size j "boundEffects") == 1 do throw "entitlements crossed"
  let checkRecords := fun (records : Json) (keys : List String) => do
    let rows ← records.getArr?
    unless rows.size == 2 do throw "wrong member count"
    for id in ["A","B"] do
      let some entry := rows.find? (fun e => optional e "relation" == .str id) | throw "lost member"
      let deps ← (← entry.getObjVal? "slotDependencies").getArr?
      unless deps.size == keys.length && keys.all (fun k => deps.contains (.str k)) do
        throw "missing or unrelated dependency"
  for group in ← (← j.getObjVal? "groups").getArr? do
    let paths ← group.getObjVal? "sharedSupport"
    let path := optional paths producer.id
    if optional group "amount" == .str "x" then checkRecords path [first.id]
    else if allowSecond then checkRecords path [second.id]
    else unless path == .null do throw "denied amount supported"
  for field in ["boundEffects","boundValidities"] do
    let some effect := (← (← j.getObjVal? field).getArr?)[0]? | throw "missing shared effect"
    let records ← (← effect.getObjVal? "support").getObjVal? "records"
    checkRecords records (if allowSecond then [first.id,second.id] else [first.id])

#guard (distinctEntitlements false true).toOption.isSome
#guard (distinctEntitlements true true).toOption.isSome
#guard (distinctEntitlements true false).toOption.isSome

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

-- The proof slot only selects the branch. An assertion made in A
-- cannot authorize proposals or change the dependencies of B.
private def guardedMembers : Except String Unit := do
  let proof := ConditionExpr.slot (.proof ⟨"pick","detail","owner",.highProbability⟩)
  let pre := ConditionExpr.guarded ["value"] (.guarded ["pick"] ordinary.pre (.neg ordinary.pre)) proof
  let own := {ordinary with pre}
  let a := row "A"
  let a := {a with input := {a.input with
    slot := fun k => if k == "pick" then some (.disproved .highProbability) else none}}
  let result ← distribution [program [own,one] [x]] [a,row "B"] false
  for record in ← (← result.getObjVal? "relationSupport").getArr? do
    unless optional record "proofSlotIds" == .arr #[] do throw "selector admitted as proof"
  let effects ← (← result.getObjVal? "boundEffects").getArr?
  let individual := effects.filter (fun e => optional e "rule" == .str own.id)
  unless individual.size == 1 do throw "wrong individual choice"
  for e in effects do
    let records ← (← (← e.getObjVal? "support").getObjVal? "records").getArr?
    let ownEffect := optional e "rule" == .str own.id
    for r in records do
      let expected := if ownEffect then ["pick"] else []
      unless optional r "slotDependencies" == toJson expected &&
          (!ownEffect || optional r "relation" == .str "A") do throw "wrong selector origin"

#guard guardedMembers.toOption.isSome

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

-- Each row has 40, but their combined 80 is above the limit of 50.
-- A wrapper around the same right cannot authorize a second payment
-- using the individual inputs, including through an institutional step.
private def basis := {ordinary with id := "basis", norms := [⟨⟨"test"⟩,ordinary.primary⟩]}
private def shared := {x with entitlementId := some basis.id}
private def individual := {two with grouping := none}
private def via := {ordinary with
  id := "relay",primary := .institution "relay" []
  pre := .supportedBy basis.id basis.primary}
private def aliasRule := {ordinary with id := "alias", pre := .judgment via.primary}
private def second := {y with entitlementId := some aliasRule.id}

private def reject (r : Except String Json) := match r with
  | .error msg => msg == "incompatible grouping for dependent support"
  | .ok _ => false

private def dependentPlans : Except String Unit := do
  for order in [[shared,second],[second,shared]] do
    unless reject (run [basis,via,aliasRule,one,individual] order) do throw "forwarded entitlement"
  unless reject (run [basis,one,via,aliasRule] [shared]) do throw "ungrouped effect"
  -- The same group may use the whole chain. Common observations alone
  -- allow distinct plans and the dormant relay has no exported effect.
  let uniform ← run [basis,via,aliasRule,one,two] [shared,second]
  unless (← amounts uniform) == [("x","A",0,0),("y","A",0,0)] do throw "same context"
  let separate ← run [basis,via,one,individual] [shared,y]
  unless (← amounts separate) == [("x","A",0,0),("y","A",60,60),("y","B",60,60)] do
    throw "independent observation"

#guard dependentPlans.toOption.isSome
#guard reject (run [basis,one,{individual with normPremises := basis.norms}] [shared,y])
#guard reject (run [basis,one,{individual with exc := some (.judgment basis.primary)}] [shared,y])
#guard reject (run [basis,one,{via with id := "two"}] [shared]) -- mutex count
private def attacked := {one with rebuts := [individual.primary]}
#guard reject (run [attacked,individual])
#guard (run [attacked,{individual with rank := .constitution}]).toOption.isSome
private def contrary := {individual with
  pre := .judgment (.position (.duty "payor" "owner" {id := "individual"}))}
#guard reject (run [basis,one,contrary] [shared,y])
-- A named ground is independent even when the conclusions coincide.
private def independent := {basis with id := "separate"}
private def precise := {individual with pre := .supportedBy independent.id basis.primary}
#guard (run [basis,independent,one,precise] [shared,y]).toOption.isSome
-- Exclusion defeats a rule's conclusion, but does not invalidate it.
private def background := {ordinary with primary := .institution "basis" []}
private def requiresValidity := {individual with pre := .normValid background.id}
private def invalidation := {one with overrides := [⟨background.id,.invalidate,.lexSpecialis⟩]}
private def exclusion := {one with overrides := [⟨background.id,.exclude,.lexSpecialis⟩]}
#guard reject (run [background,invalidation,requiresValidity])
#guard (run [background,exclusion,requiresValidity]).toOption.isSome
#guard reject (run [background,exclusion,{individual with pre := .judgment background.primary}])

-- Naming two intermediates cannot hide that the right they read is
-- reported per contract. At 40+40 it is true only on the group total.
private def right := {ordinary with pre := one.pre}
private def relay (name : String) (src : StatutoryRule) := {ordinary with
  id := name,primary := .institution name [],pre := .supportedBy src.id src.primary}
private def doubleAlias (src : StatutoryRule) :=
  run [src,relay "left" src,relay "right" src,one,individual]
    [{x with entitlementId := some "left"},{y with entitlementId := some "right"}]
#guard reject (doubleAlias right)
#guard reject (run [right,{one with pre := .judgment right.primary}] [x])
#guard reject (run [basis,{one with normPremises := basis.norms}] [x])
-- An intermediate criterion may be recalculated. Even a sibling
-- position on the same rule does not turn it into a projected effect.
#guard (doubleAlias {background with pre := one.pre}).toOption.isSome
#guard (doubleAlias {background with pre := one.pre,additional := [right.primary]}).toOption.isSome

#guard check.toOption.isSome
#guard (run [one,two] [x,{y with scopeRole := "other"}]).toOption.isNone
#guard (run [one,two] [x,x]).toOption.isNone
#guard (run [one,two] [x,{y with capKey := "missing"}]).toOption.isNone
#guard (run [one,two] []).toOption.isNone
#guard (run [one,two,{two with id := "extra"}]).toOption.isNone

-- A value outside the allocation domain is different from an actual zero.
private def funded (amount limit : Int) := {one with
  outputs := [("x",.const amount),("xLimit",.const limit)]}
#guard (run [ordinary,funded 0 0] [x]).toOption.isSome
#guard (run [ordinary,funded (-1) 20] [x]).toOption.isNone
#guard (run [ordinary,funded 20 (-1)] [x]).toOption.isNone

-- Actor A is synthesized from a missing binding. Naming the same JSON
-- array in B used to create a conflict between unrelated parties.
private def collision (who : String) := do
  let a := {row "A" with bindings := [("payor","org")]}
  let b := {row "B" with
    bindings := [("owner",who),("payor","org")]
    input := {(row "B").input with fact := fun k => if k == "value" then some (.number 60) else none}}
  let denial := {ordinary with
    id := "deny", pre := .cmp .gt value (.const 50)
    primary := .position (.noRight "owner" "payor" {id := "individual"})}
  let json ← distribution [program [ordinary,denial,one] [x]] [a,b] false
  size json "conflicts"

#guard (collision "other").toOption == some 0
#guard (collision (toJson ("A","owner")).compress).toOption.isNone
#guard (collision (toJson ("team","S","family")).compress).toOption.isNone
#guard (collision "　").toOption.isNone
#guard (claimGroups none [{row "A" with bindings := [("owner","[1]")]}] false).toOption.isNone
#guard (claimGroups (some unitPlan) [{row "A" with
    bindings := [("team","family")], unresolved := ["team"]}] false).toOption.isNone
#guard (claimGroups none [{row "A" with scope := "　"}] false).toOption.isNone

private def family := ["A","B"].map fun id =>
  {row id with bindings := [("owner",id),("team","family"),("payor","org")]}
private def familyActors : Except String (List String) := do
  let j ← distribution [program [one,two] [x,y]] family false
  let effects ← (← j.getObjVal? "boundEffects").getArr?
  effects.toList.mapM fun e => do string (← e.getObjVal? "effect") "actor"

#guard familyActors.toOption == some (List.replicate 2 (toJson ("team","S","family")).compress)

end LexKernel.AllocationTests
