import LexKernel.Semantics.Composition

namespace LexKernel.CompositionTests
open Composition

private def producer : StatutoryRule where
  id := "A"
  title := "claim"
  source := ⟨"demo","1",⟨2020,1,1⟩,none,"test"⟩
  proponent := "applicant"
  pre := .fact "eligible" "eligible"
  primary := .institution "allowed" ["A"]
  outputs := [("claim",.const 100),("cap",.const 100)]

private def rival : StatutoryRule :=
  {producer with
    id := "B"
    pre := .fact "rival" "rival"
    primary := .institution "allowed" ["B"]}

private def consumer (id : String) (pre : ConditionExpr) : StatutoryRule :=
  {producer with id, pre, primary := .institution id [], outputs := []}

private def pkg (rs : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "demo", statuteId := "demo", title := "demo", rules := rs}]

private def sample (other : Option Bool) : Case where
  timeline := ⟨⟨2026,3,1⟩,fun k => if k == "receipt" then some ⟨2026,1,1⟩ else none⟩
  fact k := if k == "rival" then other.map Fact.flag
    else if ["eligible","exercise","authorized"].contains k then some (.flag true) else none
  slot _ := none

private def a : ClaimPort := ⟨"A","one","pool","claim","cap"⟩
private def b : ClaimPort := ⟨"B","two","pool","claim","cap"⟩
private def plan : Plan := {claims := [a,b], openWorld := false}

-- For positive debt, a zero balance means exactly that the award equals the principal.
private def zeroBalance := consumer "zero"
  (.both (.cmp .gt a.principal (.const 0)) (.cmp .eq a.award a.principal))
private def extinct := consumer "extinct" (.judgment zeroBalance.primary)
private def noVote : StatutoryRule :=
  { (consumer "vote" (.judgment extinct.primary)) with
    primary := .position (.noRight "one" "board" {id := "vote"}) }

private def vote (other : Option Bool) (openWorld := false) := do
  let r ← Composition.run (pkg [producer,rival]) (pkg [zeroBalance,extinct,noVote])
    (sample other) {plan with openWorld}
  let some x := r.awards.head? | throw "missing award"
  return (x.allocation.lo,x.allocation.hi,r.closure.ruleTruth 2)

#guard (vote (some false)).toOption == some (100,some 100,.tTrue)
#guard (vote none).toOption == some (50,some 100,.tUnknown)
#guard (vote (some true)).toOption == some (50,some 50,.tFalse)
#guard (vote (some false) true).toOption == some (0,some 100,.tUnknown)

private def tomorrow : Date := ⟨2026,3,2⟩
private def scheduled (r : StatutoryRule) :=
  {r with anchor := "schedule", source := {r.source with startDate := tomorrow}}
private def forecast := scheduled (consumer "future" producer.pre)
private def atTransfer (rows : List StatutoryRule) := do
  let c := {sample (some false) with timeline := ⟨⟨2026,3,1⟩,fun k =>
    if k == "schedule" then some tomorrow else none⟩}
  let r ← Composition.run (pkg rows) (pkg [zeroBalance,extinct,noVote]) c plan
  let some x := r.awards.head? | throw "missing award"
  return (x.allocation.lo,x.allocation.hi,r.closure.ruleTruth 2)

-- A missing scheduled claim is not transferable. A missing premise
-- leaves a support gap instead of a guaranteed payment.
#guard (atTransfer [scheduled producer,rival]).toOption.isNone
#guard (atTransfer [{producer with pre := .supportedBy forecast.id forecast.primary},rival,forecast]).toOption ==
  some (0,some 100,.tUnknown)
#guard (atTransfer [producer,rival,forecast]).toOption == some (100,some 100,.tTrue)

private def reject (r : StatutoryRule) (c := sample none) (bindings := plan) :=
  (Composition.run (pkg [producer,rival]) (pkg [r]) c bindings).toOption.isNone

private def shadow : Case :=
  { (sample none) with fact := fun k =>
    match a.award with
    | .input key => if k == key then some (.number 100) else (sample none).fact k
    | _ => none }

-- Classifying an unanswered exception as a delivered judgment changes
-- civil closure. Only an actual link may reserve that uncertainty.
private def uncertain := {producer with exc := some (.fact "stopped" "stopped")}
private def original := sample (some false)
private def tagged := {original with derivedKeys := ["stopped"]}
private def sourceValue (c : Case) := do
  let r ← Composition.run (pkg [uncertain,rival]) (pkg [zeroBalance]) c plan
  return r.sourceDecision.closure.ruleTruth 0

#guard (sourceValue original).toOption == some .tTrue
#guard (sourceValue tagged).toOption.isNone
#guard reject zeroBalance tagged
#guard reject zeroBalance shadow
#guard reject {zeroBalance with anchor := "@stage/alternate"}
#guard reject {zeroBalance with exc := some (.temporal (.dayLE (.event "@stage/aux") .asOf))}
#guard reject {zeroBalance with outputs := [("value",.lookup "caps" "cap" "region" "@stage/t")]}
#guard reject zeroBalance {(sample none) with stipulations := [(noVote.primary,.tTrue)]}
#guard reject zeroBalance (sample none) {claims := [a,a]}
#guard reject zeroBalance (sample none) {claims := [{a with claimOutput := "missing"}]}
#guard reject zeroBalance (sample none) {claims := [b]}
#guard reject (consumer "unbound" (.judgment producer.primary))
#guard reject {zeroBalance with primary := producer.primary}
#guard (Composition.run (pkg [{producer with pre := zeroBalance.pre}])
  (pkg [zeroBalance]) (sample none) {claims := [a]}).toOption.isNone

private def spec : TransitionSpec :=
  ⟨"grant","A","B","contract","J","cancel","exercise","receipt",0,"observed",none⟩
private def grant : StatutoryRule :=
  {producer with
    id := "grant"
    pre := .fact "authorized" "authorized"
    primary := .position (.power "A" "B" {id := "cancel"})
    outputs := []}
private def act : StatutoryRule :=
  {producer with
    id := "act"
    transition := some spec
    pre := spec.condition spec.authorization "exercise"
    primary := .institution "ended" ["contract"]
    outputs := []}
private def port : StatePort := ⟨"act","A","contract","J"⟩
private def effect := consumer "return" port.premise

private def stateCase (exercise : Bool) (prior : Option Bool) : Case :=
  { (sample none) with
    fact := fun k => if k == "observed" then prior.map Fact.flag
      else if k == "exercise" then some (.flag exercise) else (sample none).fact k }

private def stateEffect (exercise : Bool) (prior : Option Bool) := do
  let r ← Composition.run (pkg [grant,act]) (pkg [effect]) (stateCase exercise prior)
    {states := [port]}
  return (r.sourceDecision.closure.ruleTruth 1,r.closure.ruleTruth 0)

#guard (stateEffect true none).toOption == some (.tTrue,.tTrue)
#guard (stateEffect false none).toOption == some (.tFalse,.tUnknown)
#guard (stateEffect false (some true)).toOption == some (.tFalse,.tTrue)
#guard (stateEffect false (some false)).toOption == some (.tFalse,.tFalse)
#guard (stateEffect true (some false)).toOption.isNone
#guard (Composition.run (pkg [grant,act]) (pkg [effect]) (sample none)
  {states := [{port with objectId := "different"}]}).toOption.isNone

-- The grant existed at receipt, but expired before the assessment date.
private def expiredGrant := {grant with source := {grant.source with endDate := some ⟨2026,2,1⟩}}
#guard ((Composition.run (pkg [expiredGrant,act]) (pkg [effect]) (sample none)
  {states := [port]}).toOption.map fun r => r.closure.ruleTruth 0) == some .tTrue

private def transferred (policy : TransitionExpiry) := do
  let old := {act with transitionExpiry := some policy,source := expiredGrant.source}
  let r ← Composition.run (pkg [expiredGrant,old]) (pkg [effect]) (sample none) {states := [port]}
  let [s] := r.states | throw "missing historical state"
  return (r.producer.rules.isEmpty,s.selectorSource.endDate,r.closure.ruleTruth 0)
#guard (transferred .survives).toOption == some (true,some ⟨2026,2,1⟩,.tTrue)
#guard (transferred .unresolved).toOption == some (true,some ⟨2026,2,1⟩,.tUnknown)

-- Today's award must not be read as an authorization at an earlier receipt.
#guard ((Composition.run (pkg [producer,rival]) (pkg [{grant with pre := zeroBalance.pre},act])
  (sample (some false)) plan).toOption.map fun r => r.closure.ruleTruth 1) == some .tUnknown

-- One failed act plus an independent effective act for the same scoped state.
private def alternate : StatutoryRule :=
  let s := {spec with exercise := "eligible"}
  {act with id := "independent", transition := some s, pre := s.condition s.authorization "alternate"}

private def independent := do
  let r ← Composition.run (pkg [grant,act,alternate]) (pkg [effect])
    (stateCase false none) {states := [port]}
  let some s := r.states.head? | throw "missing state"
  return (r.sourceDecision.closure.ruleTruth 1, r.closure.ruleTruth 0, r.prior s, (r.related s).length)

#guard independent.toOption == some (.tFalse,.tTrue,.tUnknown,2)

-- Direct Lean callers may supply an unfiltered record.
private def afterDate (key : String) (k : String) : Option Date :=
  if k == key then some ⟨2026,4,1⟩ else none

-- An unassessed legal condition can reach a civil exception through
-- either a dated transition or an allocation. Resolve neither by default.
private def priority := ConditionExpr.slot (.legal "scope" "special provision applies")
private def review (v : Option Bool) : Case :=
  {sample none with assessment := fun k =>
    if k == "scope" then v.map (fun b => ⟨b,"scope","covered transaction"⟩) else none}
private def exceptWhen (id : String) (e : ConditionExpr) :=
  {consumer id producer.pre with exc := some e}
private def stateExceptions (c : Case) := do
  let r ← Composition.run (pkg [{grant with pre := priority},act])
    (pkg [exceptWhen "one" port.premise,exceptWhen "two" (.neg port.premise)]) c {states := [port]}
  return (r.closure.ruleTruth 0,r.closure.ruleTruth 1)

#guard (stateExceptions (review none)).toOption == some (.tUnknown,.tUnknown)
#guard (stateExceptions {review (some true) with disclosed := afterDate "scope"}).toOption ==
  some (.tUnknown,.tUnknown)
#guard (stateExceptions (review (some true))).toOption == some (.tFalse,.tTrue)
#guard (stateExceptions (stateCase false (some false))).toOption == some (.tTrue,.tFalse)

private def amountExceptions (c : Case) := do
  let stage := {producer with pre := priority}
  let paid := ConditionExpr.cmp .gt (.add a.award (.const 1)) (.const 1)
  let missing := ConditionExpr.fact "omitted" "ordinary evidence"
  let inactive := ConditionExpr.cmp .gt
    (.ifAbsent "eligible" a.award (.input "otherAmount")) (.const 0)
  let r ← Composition.run (pkg [stage]) (pkg [
    exceptWhen "one" paid,exceptWhen "two" (.neg paid),
    exceptWhen "three" (.either paid missing),exceptWhen "four" (.both paid missing),
    exceptWhen "five" inactive]) c {claims := [a],openWorld := false}
  return (List.range 5).map r.closure.ruleTruth

#guard (amountExceptions (review none)).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown,.tTrue,.tTrue]
#guard (amountExceptions (review (some true))).toOption ==
  some [.tFalse,.tTrue,.tFalse,.tTrue,.tTrue]
#guard (amountExceptions (review (some false))).toOption ==
  some [.tTrue,.tFalse,.tTrue,.tTrue,.tTrue]
#guard (amountExceptions {review none with procedure := .openRecord}).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown,.tUnknown,.tUnknown]

private def positive := consumer "positive" (.cmp .gt a.award (.const 0))
private def nominal := consumer "nominal" (.cmp .gt a.principal (.const 0))
private def atRecord (input : Case) (claim := producer) := do
  let r ← Composition.run (pkg [claim,rival]) (pkg [positive,nominal]) input plan
  let some x := r.awards.head? | throw "missing award"
  return (x.origin.support,x.allocation.lo,x.allocation.hi,r.closure.ruleTruth 0,r.closure.ruleTruth 1)

-- Face value is nominal even on rejection. A supported positive award is a distinct premise.
#guard (atRecord (sample (some false)) {producer with pre := rival.pre}).toOption ==
  some (.tFalse,0,some 0,.tFalse,.tTrue)
private def contested (key : Judgment) := do
  let claim := {producer with additional := [nominal.primary]}
  let attack := {rival with rebuts := [key],outputs := []}
  let res ← Composition.run (pkg [claim,attack]) (pkg [positive]) (sample (some true))
    {claims := [a],openWorld := false}
  let some x := res.awards.head? | throw "missing award"
  return (x.origin.support,x.allocation.lo,x.allocation.hi,res.closure.ruleTruth 0)

#guard (contested producer.primary).toOption == some (.tFalse,0,some 0,.tFalse)
#guard (contested nominal.primary).toOption == some (.tTrue,100,some 100,.tTrue)
#guard (atRecord {(sample (some false)) with evidenceFrom := afterDate "eligible"}).toOption ==
  some (.tUnknown,0,some 100,.tUnknown,.tTrue)
#guard (atRecord {(sample (some false)) with disclosed := afterDate "eligible"}).toOption ==
  some (.tUnknown,0,some 100,.tUnknown,.tTrue)

private def slotted := {producer with pre := .slot (.proof ⟨"test","test","applicant",.highProbability⟩)}
private def withSlot : Case :=
  {(sample (some false)) with
    slot := fun k => if k == "test" then some (.proved .highProbability) else none}
#guard (atRecord withSlot slotted).toOption == some (.tTrue,100,some 100,.tTrue,.tTrue)
#guard (atRecord {withSlot with disclosed := afterDate "test"} slotted).toOption ==
  some (.tUnknown,0,some 100,.tUnknown,.tTrue)

-- A hidden numerical input cannot become a definite allocation.
private def withMoney : Case :=
  {(sample (some false)) with
    fact := fun k => if k == "amount" then some (.number 100) else (sample (some false)).fact k
    evidenceFrom := afterDate "amount"}
#guard (atRecord withMoney {producer with outputs := [("claim",.input "amount"),("cap",.const 100)]}).toOption.isNone

private def lateRecord (c : Case) := do
  let r ← Composition.run (pkg [grant,act]) (pkg [effect]) c {states := [port]}
  return (r.sourceCase.timeline.event "receipt", r.closure.ruleTruth 0)

#guard (lateRecord {(sample none) with recorded := afterDate "receipt"}).toOption == some (none,.tUnknown)
#guard (lateRecord {(stateCase false (some true)) with disclosed := afterDate "observed"}).toOption ==
  some (some ⟨2026,1,1⟩,.tUnknown)

-- Even metadata hidden by normalization cannot own a generated binding.
private def datedShadow : Case :=
  {shadow with disclosed := fun k =>
    match a.award with
    | .input key => afterDate key k
    | _ => none }
#guard reject zeroBalance datedShadow

-- Both stages use the same visible record. Exact as-of onset is inclusive.
private def ordinary := consumer "ordinary" (.fact "eligible" "eligible")
private def current (date : Date) := do
  let start := fun (k : String) => if k == "eligible" then some date else none
  let c := {(sample (some false)) with evidenceFrom := start}
  let r ← Composition.run (pkg [producer,rival]) (pkg [positive,ordinary]) c plan
  return (r.closure.ruleTruth 0,r.closure.ruleTruth 1)
#guard (current ⟨2026,3,1⟩).toOption == some (.tTrue,.tTrue)
#guard (current ⟨2026,3,2⟩).toOption == some (.tUnknown,.tUnknown)

-- A single evidence record must keep its meanings when cut into stages.
private def sourceQuestion (q : ConditionExpr) := { producer with pre := q }
private def targetQuestion (q : ConditionExpr) := consumer "target" q
private def staged (q r : ConditionExpr) :=
  Composition.run (pkg [sourceQuestion q]) (pkg [targetQuestion r]) (sample none) {}

private def incompatible (q r : ConditionExpr) :=
  (checkedRules (pkg [sourceQuestion q,targetQuestion r])).toOption.isNone &&
  (staged q r).toOption.isNone && (staged r q).toOption.isNone

private def payment : ConditionExpr := .fact "eligible" "payment received"
private def notice : ConditionExpr := .fact "eligible" "notice received"
private def paid : ConditionExpr := .slot (.proof ⟨"issue","paid","creditor",.highProbability⟩)
private def amt : ConditionExpr := .cmp (u := .won) .gt (.input "n") (.const 0)
#guard incompatible payment notice
#guard incompatible paid (.slot (.proof ⟨"issue","paid","debtor",.highProbability⟩))
#guard incompatible paid (.slot (.proof ⟨"issue","paid","creditor",.primaFacie⟩))
#guard incompatible paid (.fact "issue" "paid")
#guard incompatible amt (.fact "n" "paid")
#guard incompatible amt (.cmp (u := .months) .gt (.input "n") (.const 0))
#guard (staged payment (.fact "eligible" "payment received" (some .primaFacie))).toOption.isSome
#guard (staged payment (.fact "separate" "payment received")).toOption.isSome
#guard (staged paid paid).toOption.isSome
#guard (staged amt amt).toOption.isSome

private def dormant := {producer with source := {producer.source with startDate := ⟨2030,1,1⟩}}
#guard (Composition.run (pkg [dormant]) (pkg [targetQuestion notice]) (sample none) {}).toOption.isNone
#guard (Composition.run (pkg [dormant]) (pkg [targetQuestion producer.pre]) (sample none) {}).toOption.isSome

private def roll : RosterSpec := ⟨"panel",["chair","member"],["chair"],[("chair",2),("member",1)]⟩
private def elect (r : StatutoryRule) (s := roll) :=
  {r with roster := some s, pre := .cmp .ge (.count s.id ["member"]) (.const 1)}
private def memberList := rosterOf [⟨"M","member",.tTrue⟩] false
private def panelCase := {sample none with rosters := [("panel",memberList)]}
private def withRolls (one two : StatutoryRule) (c := panelCase) := do
  let res ← Composition.run (pkg [one]) (pkg [two]) c {}
  return (res.sourceCase.rosters.length,res.input.rosters.length,
    res.producer.rules.head?.map (fun _ => res.sourceDecision.closure.ruleTruth 0),res.closure.ruleTruth 0)
private def approved := consumer "approved" producer.pre
#guard (withRolls (elect producer) approved).toOption == some (1,0,some .tTrue,.tTrue)
#guard (withRolls producer (elect approved)).toOption == some (0,1,some .tTrue,.tTrue)
#guard (withRolls producer approved).toOption.isNone
#guard (withRolls (elect producer) (elect approved) {panelCase with
  rosters := panelCase.rosters ++ panelCase.rosters}).toOption.isNone
#guard (withRolls (elect producer) (elect approved {roll with
  classes := ["member","chair"], weights := [("member",1),("chair",1)]})).toOption == some (1,1,some .tTrue,.tTrue)
#guard (withRolls (elect producer) (elect approved {roll with unique := []}) (sample none)).toOption.isNone
#guard (withRolls (elect dormant) (elect approved {roll with unique := []})).toOption.isNone
#guard (withRolls (elect dormant) approved).toOption.isNone
#guard (withRolls (elect dormant) (elect approved)).toOption == some (0,1,none,.tTrue)
#guard (withRolls (elect producer) (elect approved {roll with
  classes := ["member","guest"],unique := [],weights := []}) (sample none)).toOption.isNone
#guard (checkedRules (pkg [elect producer,elect approved {roll with unique := []}])).toOption.isNone

-- The state is negative today, but a previous filing cannot rely on it.
private def historicalNegation := do
  let filing := {grant with
    id := "filing-grant",rank := .constitution
    primary := .position (.power "C" "D" {id := "file"})}
  let valid := {effect with
    rank := .constitution,exerciseAt := some "receipt"
    pre := .both (.supportedBy filing.id filing.primary) (.neg port.premise)}
  let r ← Composition.run (pkg [grant,act]) (pkg [filing,valid]) (stateCase false (some false)) {states := [port]}
  let changed := {r.input with evidenceFrom := fun _ => none}
  return (r.closure.ruleTruth 1,(r.consumer.historyDecision changed).closure.ruleTruth 1)

#guard historicalNegation.toOption == some (.tUnknown,.tTrue)

example {a b raw plan} (r : Composition.Result a b raw plan) (_other : Case)
    (_laws : List StatutePackage) (_plan : Plan) :
    Composition.run a b raw plan = .ok r := by
  let changed := {r.input with evidenceFrom := fun _ => none}
  fail_if_success have : Composition.Result a b raw plan :=
    {r with input := changed,closure := (r.consumer.historyDecision changed).closure,concluded := rfl}
  fail_if_success have : Composition.Result a b _other plan := r
  fail_if_success have : Composition.Result _laws b raw plan := r
  fail_if_success have : Composition.Result a _laws raw plan := r
  fail_if_success have : Composition.Result a b raw _plan := r
  exact r.replay

end LexKernel.CompositionTests
