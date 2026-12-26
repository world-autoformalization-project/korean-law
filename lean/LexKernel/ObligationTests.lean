import LexKernel.Semantics.Enactment
import LexKernel.Application.Effects

/-! Synthetic debt repayment. The deadline, release event and collection
    power are assumptions of the example, not additional statutes. -/
namespace LexKernel.ObligationTests

private def day (n : Nat) : Date := ⟨2026,3,n⟩
private def paid := Judgment.institution "paid" ["loan"]
private def missed := Judgment.institution "overdue" ["loan"]
private def authority := Judgment.position (.power "borrower" "creditor" {id := "transfer"})
private def spec : ObligationSpec where
  duty := .duty "borrower" "creditor" {id := "repay"}
  objectId := "loan"
  jurisdiction := "example"
  performances := [⟨"transfer",paid⟩]
  violation := some ("default",missed)

private def origin : StatutoryRule where
  id := "loan"
  title := "repayment"
  source := ⟨"example","example",day 1,none,"fixture"⟩
  proponent := "creditor"
  pre := .temporal (.dayLE (.event "funded") .asOf)
  primary := .position spec.duty
  obligation := some spec

private def grant := {origin with
  id := "grant", pre := .fact "authorized" "transfer authorized", primary := authority, obligation := none}

private def transfer := {grant with
  id := "transfer", exerciseAt := some "payment"
  exc := undatedAbsence "payment" (사실 "unpaid" "payment absent today")
  pre := .supportedBy grant.id authority 그리고 사실 "received" "payment received"
  primary := paid}

private def late := {grant with
  id := "default"
  pre := spec.missed origin.id (pastDue "funded" 5)
    (.guarded ["payment"] (pastDue "funded" 5 (.event "payment")) (사실 "unpaid" "payment absent today"))
  primary := missed
  additional := [.position (.power "creditor" "borrower" {id := "collect"})]}

private def record (payment : Option Nat) (unpaid : Option Bool := none) : Case where
  timeline := ⟨day 18,fun k => if k == "funded" then some (day 2)
    else if k == "payment" then payment.map day else none⟩
  fact k := if k == "unpaid" then unpaid.map Fact.flag else
    if ["authorized","received"].contains k then some (.flag true) else none
  slot _ := none

private def run (c : Case) (extra : List StatutoryRule := []) (s := spec) :
    Except String (List Truth3) := do
  let rules := [{origin with obligation := some s},grant,transfer,late] ++ extra
  let p ← buildProgram [{lawPath := "example",title := "example",statuteId := "example",rules}] c
  let some r := (p.effectsAt c .pleadingClosure).obligations.head? | throw "missing duty"
  return [r.created,r.outstanding,r.discharged,r.violated.getD .tUnknown]

#guard (run (record none)).toOption == some [.tTrue,.tUnknown,.tUnknown,.tUnknown]
#guard (run (record none (some true))).toOption == some [.tTrue,.tTrue,.tFalse,.tTrue]
#guard (run (record (some 7))).toOption == some [.tTrue,.tFalse,.tTrue,.tFalse]
#guard (run (record (some 8))).toOption == some [.tTrue,.tFalse,.tTrue,.tTrue]
-- Even an independently authorized payment before the loan is no discharge.
#guard (run (record (some 1))).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse]
-- The two factual premises arise later. The payment event has a separate clock.
#guard (run {record (some 7) with evidenceFrom := fun k =>
    if ["authorized","received"].contains k then some (day 9) else none}).toOption ==
  some [.tTrue,.tUnknown,.tUnknown,.tFalse]
#guard (run {record (some 7) with recorded := fun k =>
    if ["funded","payment"].contains k then some (day 20) else none}).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown,.tUnknown]

-- An observation supporting the public conclusion cannot repair a defeated
-- statutory path. Rebutting the violation leaves late performance intact.
private def attack (k : Judgment) := {grant with
  id := "attack",primary := .institution "objection" [],rebuts := [k]}
#guard (run (record (some 8)) [attack paid]).toOption == some [.tTrue,.tTrue,.tFalse,.tTrue]
#guard (run (record (some 8)) [attack missed]).toOption == some [.tTrue,.tFalse,.tTrue,.tFalse]
#guard (run (record (some 8)) [attack origin.primary]).toOption ==
  some [.tFalse,.tFalse,.tFalse,.tFalse]
#guard (run (record none) [] {spec with performances := [⟨"grant",authority⟩]}).toOption.isNone
#guard (run (record none) [] {spec with duty := .power "a" "b" {id := "transfer"}}).toOption.isNone

-- A creditor's claim can declare this debt. The obligation still names a
-- debtor, and the grant to receive performance still names a power.
private def debtAs (declared : Position) (duty := spec.duty) := do
  let loan := {origin with primary := .position declared,obligation := some {spec with duty}}
  let pay := {transfer with
    pre := .both (.supportedBy grant.id (.position (.liability "creditor" "borrower" {id := "transfer"})))
      (.fact "received" "payment received")}
  let c := record (some 7)
  let rules := [loan,grant,pay,late]
  let p ← buildProgram [{lawPath := "example",title := "example",statuteId := "example",rules}] c
  let some r := (p.effectsAt c .pleadingClosure).obligations.head? | throw "missing obligation"
  return (r.created,r.discharged,r.spec.duty)

#guard (debtAs spec.duty.correlative).toOption == some (.tTrue,.tTrue,spec.duty)
#guard (debtAs spec.duty.opposite).toOption.isNone
#guard (debtAs (.claim "borrower" "creditor" {id := "repay"})).toOption.isNone
#guard (debtAs spec.duty spec.duty.correlative).toOption.isNone

-- Release and performance both extinguish the obligation. Only the first
-- can explain the extinction. Neither declaration order nor a tie breaks it.
private def alternatives (a b : Option Nat) (status := Truth3.tTrue) :=
  let performance : DutyContribution :=
    ⟨⟨"transfer",paid⟩,some "payment",⟨a.map day,true,.tTrue⟩,none⟩
  let release : DutyContribution :=
    ⟨⟨"release",.institution "waived" ["loan"]⟩,some "waiver",⟨b.map day,true,status⟩,none⟩
  let r : ObligationRecord := {rule := origin.id,spec,created := .tTrue,performances := [performance],releases := [release],violated := none}
  [r.outstanding,r.discharged,r.released]

#guard alternatives (some 6) (some 7) == [.tFalse,.tTrue,.tFalse]
#guard alternatives (some 7) (some 6) == [.tFalse,.tFalse,.tTrue]
#guard alternatives (some 6) (some 6) == [.tFalse,.tUnknown,.tUnknown]
#guard alternatives (some 6) none .tUnknown == [.tFalse,.tUnknown,.tUnknown]
#guard alternatives (some 6) (some 7) .tUnknown == [.tFalse,.tTrue,.tFalse]

/-! Historical support paths. A funded loan has a one-day creation window.
    The rule may subsequently disappear from the compiled program. -/
private def accrued (policy := DutyExpiry.survives) : ObligationSpec :=
  {spec with accrual := some {
    trigger := {event := "funded"}, onExpiry := policy, violationAfter := some 6}}

private def window (s : ObligationSpec) : StatutoryRule :=
  {origin with obligation := some s, pre := .both origin.pre (.temporal (.dayLE .asOf (.event "funded")))}

private def packageOf (rs : List StatutoryRule) : StatutePackage :=
  {statuteId := "test", title := "test", lawPath := "test", rules := rs}

private def history (c : Case) (s := accrued) (untilDate := some (day 5))
    (extra : List StatutoryRule := []) : Except String (List Truth3) := do
  let expired := Enactment.untilDate (packageOf [window s]) untilDate
  let p ← buildProgram [expired,packageOf ([grant,transfer,late] ++ extra)] c
  let operative := p.effectsAt c .pleadingClosure
  let d := operative.result
  let some r := operative.obligations.head? | throw "missing historical duty"
  return [r.created,r.outstanding,r.discharged,r.released,r.terminated,
    r.violated.getD .tUnknown,p.supportTruth d late missed]

private def openLoan := record none (some true)
private def outstanding : Option (List Truth3) := some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse,.tTrue,.tTrue]

#guard (history openLoan).toOption == outstanding
#guard (history openLoan accrued none).toOption == outstanding
#guard (history openLoan (accrued .terminates)).toOption ==
  some [.tTrue,.tFalse,.tFalse,.tFalse,.tTrue,.tFalse,.tFalse]
#guard (history openLoan (accrued .unresolved)).toOption ==
  some [.tTrue,.tUnknown,.tFalse,.tFalse,.tUnknown,.tUnknown,.tUnknown]
#guard (history (record (some 10))).toOption ==
  some [.tTrue,.tFalse,.tTrue,.tFalse,.tFalse,.tTrue,.tTrue]
#guard (history (record (some 10)) (accrued .terminates)).toOption ==
  some [.tTrue,.tFalse,.tFalse,.tFalse,.tTrue,.tFalse,.tFalse]
#guard (history (record (some 4)) (accrued .unresolved)).toOption ==
  some [.tTrue,.tFalse,.tTrue,.tFalse,.tFalse,.tFalse,.tFalse]
#guard (history (record (some 1))).toOption ==
  some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse,.tFalse,.tFalse]
#guard (history openLoan accrued (some (day 2))).toOption ==
  some [.tFalse,.tFalse,.tFalse,.tFalse,.tFalse,.tFalse,.tFalse]

private def expiredPayment (c : Case) : Except String Truth3 := do
  let p ← buildProgram [packageOf [window accrued,grant,late],
    Enactment.untilDate (packageOf [transfer]) (some (day 5))] c
  let some r := (p.effectsAt c .pleadingClosure).obligations.head? | throw "no duty"
  return r.discharged

#guard (expiredPayment (record none)).toOption == some .tUnknown
#guard (expiredPayment (record (some 4))).toOption == some .tTrue
#guard (expiredPayment (record (some 5))).toOption == some .tFalse

-- Neither a subsequent rebuttal nor a subsequent expiry rewrites the
-- historical support for a creation, performance or independent violation.
private def objection (k : Judgment) := {attack k with
  source := {grant.source with startDate := day 12}}
#guard (history openLoan accrued none [objection origin.primary]).toOption == outstanding
#guard (history openLoan accrued none [objection missed]).toOption ==
  some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse,.tTrue,.tFalse]
#guard (history (record (some 10)) accrued none [objection paid]).toOption ==
  some [.tTrue,.tFalse,.tTrue,.tFalse,.tFalse,.tTrue,.tTrue]
#guard (history openLoan accrued none [attack origin.primary]).toOption ==
  some [.tFalse,.tFalse,.tFalse,.tFalse,.tFalse,.tFalse,.tFalse]
#guard (history {openLoan with recorded := fun k => if k == "funded" then some (day 19) else none}).toOption ==
  some [.tUnknown,.tUnknown,.tFalse,.tFalse,.tFalse,.tUnknown,.tUnknown]

private def releaseSpec := {accrued with performances := [⟨"other",paid⟩],releases := spec.performances}
private def other := {transfer with
    id := "other",
    pre := .both transfer.pre (.cmp (u := .scalar) .eq (.const 0) (.const 1))}
#guard (history (record (some 10)) releaseSpec (some (day 5)) [other]).toOption ==
  some [.tTrue,.tFalse,.tFalse,.tTrue,.tFalse,.tTrue,.tTrue]

-- A separate principal for each period. Even the same two parties and
-- identical public duty cannot merge two independent origin paths.
private def installment (id : String) (won : Int) := {transfer with
  id, exerciseAt := some id, outputs := [("due",.const won)], exc := none}

private def month (id : String) (amount : Int) (payments : List String) (change := false) :=
  let s := {spec with
             objectId := id, amountKey := some "due", violation := none
             accrual := some {trigger := {event := id},onExpiry := .survives}
             performances := payments.map fun name => ⟨name,paid⟩
             transfers := if change then [⟨⟨"cede",paid⟩,"borrower","assignee"⟩] else []}
  {origin with
    id,obligation := some s,outputs := [("due",.const amount)],
    pre := .temporal (.dayLE (.event id) .asOf)}

private def periods (n : Nat) (reused := false) : Except String
    (List (Option Nat × Option Position × Truth3)) := do
  let events := [("first",2),("part",3),("cede",4),("second",9),("last",12),("secondPay",15)]
  let c := {record none with timeline := ⟨day n,fun k => (events.lookup k).map day⟩}
  let rules := [grant,month "first" 100 ["part","last"] true,
    month "second" 70 [if reused then "part" else "secondPay"],
    installment "part" 25,installment "last" 75,installment "secondPay" 40,installment "cede" 1]
  let p ← buildProgram [packageOf rules] c
  return (p.effectsAt c .pleadingClosure).obligations.map fun r =>
    (r.balance,r.currentDuty,r.discharged)

#guard (periods 3).toOption == some [(some 75,some spec.duty,.tFalse),(some 0,none,.tFalse)]
#guard (periods 10).toOption == some [
  (some 75,some (.duty "borrower" "assignee" {id := "repay"}),.tFalse),
  (some 70,some spec.duty,.tFalse)]
#guard (periods 18).toOption == some [(some 0,none,.tTrue),(some 30,some spec.duty,.tFalse)]
#guard (periods 18 true).toOption.isNone
#guard (history openLoan {accrued with accrual := some {
  trigger := {event := "asOf"}, onExpiry := .survives}}).toOption.isNone

-- A wire and its independent support paths share a date. A separate
-- wire on that very day remains a separate payment.
private def wires (xs : List StatutoryRule) (principal : Int := 100) :
    Except String (EffectLayers × ObligationRecord) := do
  let dates := [("first",2),("wire",3),("otherWire",3),("next",4)]
  let c := {record none with timeline := ⟨day 10,fun k => (dates.lookup k).map day⟩}
  let loan := month "first" principal (xs.map (·.id))
  let p ← buildProgram [packageOf ([grant,loan] ++ xs)] c
  let h := p.effectLayers c
  let [r] := h.closure.obligations | throw "missing wire obligation"
  return (h,r)

private def wire (id : String) (won : Int) (event := "wire") :=
  {installment id won with exerciseAt := some event}
private def a := wire "a" 50
private def b := wire "b" 50
private def uncertain (r : StatutoryRule) :=
  {r with pre := .both r.pre (.fact "uncertain" "uncertain basis")}

private def assess (xs : List StatutoryRule) (principal : Int := 100) := do
  let (_,r) ← (wires xs principal).toOption
  let events := PaymentEvent.collect r.performances
  return (r.balance,r.discharged,r.outstanding,events.length,
    PaymentEvent.total events none false,PaymentEvent.total events none true)

#guard assess [a,b] == some (some 50,.tFalse,.tTrue,1,some 50,some 50)
#guard assess [a,wire "b" 50 "otherWire"] == some (some 0,.tTrue,.tFalse,2,some 100,some 100)
#guard assess [a,wire "b" 80] == some (none,.tFalse,.tTrue,1,some 50,some 80)
#guard assess [wire "b" 80,a] == assess [a,wire "b" 80]
#guard assess [a,wire "b" 120] == some (none,.tUnknown,.tUnknown,1,some 50,some 120)
#guard assess [a,wire "b" 80] 50 == some (some 0,.tTrue,.tFalse,1,some 50,some 80)
#guard assess [a,uncertain b] == assess [a]
#guard assess [uncertain a,uncertain b] == some (none,.tFalse,.tTrue,1,some 0,some 50)
#guard assess [a,uncertain (wire "b" 20)] == some (none,.tFalse,.tTrue,1,some 20,some 50)
#guard assess [a,{b with outputs := [("due",.input "unpriced")]}] ==
  some (none,.tUnknown,.tUnknown,1,some 0,none)
#guard assess [a,b,wire "c" 50 "next"] == some (some 0,.tTrue,.tFalse,2,some 100,some 100)

private def cutoff : Except String Bool := do
  let (_,r) ← wires [a,b,wire "c" 50 "next"]
  let total := PaymentEvent.total (PaymentEvent.collect r.performances)
  return total (some (day 3)) true == some 50 && total (some (day 4)) false == some 100

#guard cutoff.toOption == some true

private def wireAudit : Except String Bool := do
  let defeated := {wire "b" 120 with exc := some (.fact "received" "payment received")}
  let (layers,r) ← wires [a,defeated]
  let staticRule := Ports.exportRule [a,defeated] (month "first" 100 ["a","b"])
  let paths ← (← (← staticRule.getObjVal? "obligation").getObjVal? "performances").getArr?
  if (← paths.toList.mapM (·.getObjVal? "event")) != [.str "wire",.str "wire"] then return false
  let some entry := (Application.obligationRows layers).head? | throw "missing obligation"
  let groups := Lean.toJson [Lean.Json.mkObj [
    ("event",.str "wire"),("occurred",Lean.toJson (day 3)),("effective",.str "true"),
    ("lowerWon",.num 50),("upperWon",.num 50)]]
  for key in ["epistemic","adjudicative","pleadingClosure"] do
    let layer ← (← entry.getObjVal? "layers").getObjVal? key
    if (← layer.getObjVal? "paymentEvents") != groups then return false
  let [first,second] := (← (← entry.getObjVal? "performances").getArr?).toList | return false
  return r.balance == some 50 && (← first.getObjVal? "effective") == .str "true" &&
    (← first.getObjVal? "won") == .num 50 && (← second.getObjVal? "won") == .null &&
    (← second.getObjVal? "effective") == .str "false" &&
    (← entry.getObjVal? "paymentEvents") == groups

#guard wireAudit.toOption == some true

-- Conditional amounts remain available for bounds. An amount on a
-- defeated or unresolved path is not a confirmed principal or payment.
private def disputedAmounts (key : Judgment) (openIssue := false) : Except String Bool := do
  let dates := [("first",2),("wire",3)]
  let c := {record none with timeline := ⟨day 10,fun k => (dates.lookup k).map day⟩}
  let other := Judgment.institution "other" []
  let debt := {month "first" 100 ["a"] with additional := [other]}
  let attack := {grant with
    id := "attack", primary := .institution "opposition" [], rebuts := [key]
    pre := if openIssue then .fact "uncertain" "uncertain" else grant.pre}
  let p ← buildProgram [packageOf [grant,debt,a,attack]] c
  let [entry] := Application.obligationRows (p.effectLayers c) | return false
  let layers ← entry.getObjVal? "layers"
  let principal := if key == debt.primary then Lean.Json.null else .num 100
  for field in ["epistemic","adjudicative","pleadingClosure"] do
    let layer ← layers.getObjVal? field
    if (← layer.getObjVal? "principalWon") != principal then return false
    let [path] := (← (← layer.getObjVal? "performances").getArr?).toList | return false
    let applied := if key == other then Lean.Json.num 50 else .null
    if (← path.getObjVal? "won") != applied then return false
  return (← entry.getObjVal? "principalWon") == principal

#guard (disputedAmounts (.position spec.duty)).toOption == some true
#guard (disputedAmounts (.position spec.duty) true).toOption == some true
#guard (disputedAmounts paid).toOption == some true
#guard (disputedAmounts paid true).toOption == some true
#guard (disputedAmounts (.institution "other" [])).toOption == some true

private def doubleAllocation : Except String Program :=
  buildProgram [packageOf [grant,month "first" 100 ["a"],month "second" 100 ["b"],a,b]] (record none)

#guard doubleAllocation.toOption.isNone

-- Distinct dates for creation, expiry, breach, and late performance.
-- The same below-threshold proof may be assigned different risks.
private def risks (who : String) := ConditionExpr.fact "risk" "risk" (some .highProbability) (some who)
-- Freezing an uncertain legal premise at accrual must not turn it into
-- an omitted objection. Compare the event day with the next day.
private def unresolvedDebt (n : Nat) (mode : Procedure) : Except String Truth3 := do
  let debt := {window accrued with pre := .fact "loanEstablished" "funding in dispute"}
  let probe := {grant with
    id := "observer", primary := .institution "unencumbered" ["loan"]
    exc := some (.supportedBy debt.id debt.primary)}
  let c := {openLoan with procedure := mode, timeline := {openLoan.timeline with asOf := day n}}
  let p ← buildProgram [packageOf [debt,grant,transfer,late,probe]] c
  return p.supportTruth (p.historyDecision c).closure probe probe.primary

#guard [Procedure.civilPleading,.openRecord].all fun mode =>
  [2,3].all fun n => (unresolvedDebt n mode).toOption == some .tUnknown

private def dutyLayers (atOrigin : Bool) (withPayment := false) (c := openLoan) :
    Except String (List (Truth3 × Truth3 × Truth3 × Truth3)) := do
  let debt := window accrued
  let original := if atOrigin then {debt with pre := .both debt.pre (risks "borrower")} else debt
  let payment := {transfer with pre := .both transfer.pre (risks "creditor")}
  let violation := {late with exc := some (.fact "excuse" "excuse")}
  let row := if withPayment then record (some 10) else c
  let row := {row with fact := fun k =>
    if k == "risk" then some (.evidence (.proved .primaFacie)) else row.fact k}
  let p ← buildProgram [Enactment.untilDate (packageOf [original]) (some (day 5)),
    packageOf [grant,payment,violation]] row
  let h := p.effectLayers row
  [h.epistemic,h.adjudicative,h.closure].mapM fun layer => do
    let [d] := layer.obligations | throw "one obligation expected"
    return (d.created,d.outstanding,d.discharged,d.violated.getD .tFalse)

#guard (dutyLayers true).toOption == some [
  (.tUnknown,.tUnknown,.tFalse,.tUnknown),(.tTrue,.tTrue,.tFalse,.tUnknown),
  (.tTrue,.tTrue,.tFalse,.tTrue)]
#guard (dutyLayers false true).toOption == some [
  (.tTrue,.tUnknown,.tUnknown,.tUnknown),(.tTrue,.tTrue,.tFalse,.tUnknown),
  (.tTrue,.tTrue,.tFalse,.tTrue)]
#guard (dutyLayers true false {openLoan with
    evidenceFrom := fun k => if k == "risk" then some (day 3) else none}).toOption ==
  some (List.replicate 3 (.tUnknown,.tUnknown,.tFalse,.tUnknown))

private def trigger (response : Option Nat) : Option Date :=
  let a : Accrual := {
    trigger := {event := "initial",days := 6},onExpiry := .survives
    alternative := some {event := "response",withinDays := 5,trigger := {event := "alternate"}}}
  a.date ⟨day 20,fun k => if k == "initial" then some (day 2)
    else if k == "alternate" then some (day 10) else response.map day⟩

#guard [none,some 1,some 2,some 7,some 8].map trigger == [8,8,10,10,8].map (some ∘ day)

end LexKernel.ObligationTests
