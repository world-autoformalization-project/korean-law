import LexKernel.Semantics.DutySuccessors

/-! Synthetic transfer, exercise and receipt rulings. No statutory package
    adopts these assumptions. All support is supplied by real WFS runs. -/
namespace LexKernel.DutySuccessorTests
open DutySuccessors Semantics

private def day (n : Nat) : Date := ⟨2026,4,n⟩
private def old : Parties := ⟨"debtor","original"⟩
private def buyer : Parties := ⟨"debtor","successor"⟩
private def plan (payee := old) (allow : Option String := none)
    (deny : Option String := none) : Plan :=
  {origin := "loan",objectId := "debt",jurisdiction := "test",through := day 8,knownAt := day 10
   receipts := [⟨"wire",payee,allow,deny⟩],target := buyer}

private def input (paid : Nat) (moved := 4) : Case :=
  {timeline := ⟨day 15,fun k => ([("funded",2),("wire",paid),("assignment",moved)].lookup k).map day⟩
   fact := fun k => if ["funding","paid","assigned","power","permitted","barred"].contains k
     then some (.flag true) else none
   slot := fun _ => none}

private def law (xs : List StatutoryRule) : StatutePackage :=
  {statuteId := "fixture",title := "fixture",lawPath := "fixture",rules := xs}

private def base : StatutoryRule where
  id := "grant"
  title := "fixture"
  source := ⟨"example","example",day 1,none,"fixture"⟩
  proponent := "successor"
  pre := .fact "power" "power"
  primary := .position (.power "agent" "bank" {id := "act"})

private def payment := {base with
  id := "pay",exerciseAt := some "wire"
  primary := .institution "payment" ["debt"],outputs := [("sum",.const 60)]
  pre := .both (.supportedBy base.id base.primary) (.fact "paid" "paid")}

private def assignment := {base with
  id := "assign",exerciseAt := some "assignment",primary := .institution "assigned" ["debt"]
  pre := .both (.supportedBy base.id base.primary) (.fact "assigned" "assigned")}

private def duty : ObligationSpec where
  duty := .duty old.debtor old.creditor {id := "repay"}
  objectId := "debt"
  jurisdiction := "test"
  amountKey := some "sum"
  accrual := some {trigger := {event := "funded"},onExpiry := .survives}
  performances := [⟨payment.id,payment.primary⟩]
  transfers := [⟨⟨assignment.id,assignment.primary⟩,buyer.debtor,buyer.creditor⟩]

private def origin := {base with
  id := "loan",pre := .fact "funding" "funding",primary := .position duty.duty
  obligation := some duty,outputs := [("sum",.const 100)]}

private def receipt (id : String) (positive := true) := {base with
  id,establishedAt := some "wire",primary := (Receipt.mk "wire" old none none).issue "loan" positive
  pre := if positive then .fact "permitted" "permitted" else .fact "barred" "barred"}

private def first := [base,origin,payment,assignment,receipt "allow",receipt "deny" false]
private def higher (p : Plan) := ConditionExpr.cmp .gt p.balance (.const 50)
private def collectible := Judgment.institution "collect" ["debt","successor"]
private def enforce := Judgment.institution "enforce" ["debt","successor"]
private def later (p : Plan) := [
  {base with id := "threshold",pre := .both p.owed (higher p),primary := collectible},
  {base with id := "collection",pre := .supportedBy "threshold" collectible,primary := enforce},
  {base with id := "exception",pre := p.owed,exc := some (higher p),primary := .institution "exceptionResult" []}]

private def runCase (p : Plan) (raw : Case) (rules := first) (l := EvalLayer.pleadingClosure) :=
  DutySuccessors.run p [law rules] [law (later p)] raw l

private def readCase (p : Plan) (raw : Case) (rules := first) (l := EvalLayer.pleadingClosure) :
    Option (Truth3 × Option Nat × Truth3 × Truth3) := do
  let r ← (runCase p raw rules l).toOption
  let [a] := r.stage.assessments | none
  return (a.same,r.stage.record.balance,r.support "collection" enforce,
    r.support "exception" (.institution "exceptionResult" []))

-- After assignment, payment to the original recipient is open in the
-- absence of a separate ruling. A derived interval used as an exception
-- stays open, including at civil pleading closure.
#guard readCase (plan old) (input 5) == some (.tFalse,none,.tUnknown,.tUnknown)
#guard readCase (plan old) {input 5 with procedure := .openRecord} ==
  some (.tFalse,none,.tUnknown,.tUnknown)
#guard readCase (plan old) (input 5) first .epistemic == some (.tFalse,none,.tUnknown,.tUnknown)
#guard readCase (plan old) (input 3) == some (.tTrue,some 40,.tFalse,.tTrue)
#guard readCase (plan buyer) (input 5) == some (.tTrue,some 40,.tFalse,.tTrue)
#guard readCase (plan buyer) (input 4) == some (.tUnknown,none,.tUnknown,.tUnknown)
#guard readCase (plan old) (input 4) == some (.tUnknown,none,.tUnknown,.tUnknown)
#guard readCase (plan buyer) (input 9) == some (.tTrue,some 100,.tTrue,.tFalse)

private def allowed := plan old (some "allow")
private def denied := plan old none (some "deny")
#guard readCase allowed (input 5) == some (.tFalse,some 40,.tFalse,.tTrue)
#guard readCase denied (input 5) == some (.tFalse,some 100,.tTrue,.tFalse)
#guard readCase {allowed with receipts := [⟨"wire",old,some "allow",some "deny"⟩]} (input 5) ==
  some (.tFalse,none,.tUnknown,.tUnknown)

-- A public alternative cannot restore a defeated private path.
private def defeated := {receipt "allow" with exc := some (.fact "paid" "paid")}
private def alternative := [base,origin,payment,assignment,defeated,receipt "other"]
#guard readCase allowed (input 5) alternative == readCase (plan old) (input 5)
#guard readCase (plan old (some "other")) (input 5) alternative == readCase allowed (input 5)
#guard readCase allowed (input 5) ([base,origin,payment,assignment,
    {receipt "allow" with source := {base.source with endDate := some (day 6)}}]) ==
  readCase allowed (input 5)

private def permittedOn (n : Nat) (k : String) := if k == "permitted" then some (day n) else none
#guard readCase allowed {input 5 with evidenceFrom := permittedOn 6} == readCase (plan old) (input 5)
#guard readCase allowed {input 5 with disclosed := permittedOn 11} == readCase (plan old) (input 5)
#guard readCase allowed {input 5 with disclosed := permittedOn 10} == readCase allowed (input 5)
#guard readCase (plan buyer) {input 5 with recorded := (fun k => if k == "assignment" then some (day 11) else none)} ==
  some (.tUnknown,none,.tUnknown,.tUnknown)

-- The quantity is an interval, including when the exact balance is unknown.
private def bounds : Except String Bool := do
  let r ← runCase (plan old) (input 5)
  return r.amount.val.lo == some 40 && r.amount.val.hi == some 100 &&
    r.stage.original.balance == some 40 && r.stage.record.balance.isNone

#guard bounds.toOption == some true
#guard readCase (plan old) (input 3 9) == some (.tTrue,some 40,.tFalse,.tFalse)
#guard readCase (plan old) (input 3) [base,origin,{payment with outputs := [("sum",.const 100)]},
    assignment] == some (.tTrue,some 0,.tFalse,.tFalse)

-- An unresolved legal status is protected in either polarity. An ordinary
-- omitted observation retains its own procedural treatment.
private def asException (mode : Procedure) (layer : EvalLayer)
    (condition := (plan old).owed) : Option (Truth3 × Truth3) := do
  let p := plan old
  let c := {input 5 with procedure := mode, fact := fun k => if k == "assigned" then none else (input 5).fact k}
  let rule := {base with id := "exception",primary := collectible,exc := some condition}
  let r ← (DutySuccessors.run p [law first] [law [rule]] c layer).toOption
  return (r.stage.owed,r.support rule.id rule.primary)

#guard asException .openRecord .pleadingClosure == some (.tUnknown,.tUnknown)
#guard asException .civilPleading .adjudicative == some (.tUnknown,.tUnknown)
#guard asException .civilPleading .pleadingClosure == some (.tUnknown,.tUnknown)
#guard asException .civilPleading .pleadingClosure (.neg (plan old).owed) == some (.tUnknown,.tUnknown)
#guard asException .civilPleading .pleadingClosure (.fact "missing" "missing") ==
  some (.tUnknown,.tTrue)
#guard asException .civilPleading .pleadingClosure
  (.neg (.cmp .lt (.const 51) (.add (plan old).balance (.const 1)))) == some (.tUnknown,.tUnknown)

private def rejected (p : Plan) (raw : Case) := (runCase p raw).toOption.isNone
#guard rejected {allowed with through := day 11} (input 5)
#guard rejected {allowed with knownAt := day 15} (input 5)
#guard rejected {allowed with objectId := "other"} (input 5)
#guard rejected (plan buyer (some "allow")) (input 5)
#guard rejected {allowed with receipts := []} (input 5)
#guard rejected {allowed with receipts := allowed.receipts ++ allowed.receipts} (input 5)
private def spoof (p : Plan) (c : Case) : Case :=
  match p.balance with
  | .input key => {c with fact := fun k => if k == key then some (.number 0) else c.fact k}
  | _ => c

#guard rejected allowed (spoof allowed (input 5))
#guard rejected allowed {input 5 with derivedKeys := ["unrelated"]}
private def marked (p : Plan) (c : Case) : Case :=
  match p.owed with
  | .fact key .. => {c with derivedKeys := [key]}
  | _ => c

#guard rejected allowed (marked allowed (input 5))
#guard rejected allowed {input 5 with assessment := fun _ => some ⟨true,"basis","reason"⟩}
#guard rejected allowed {input 5 with slot := fun _ => some (.proved .primaFacie)}
#guard rejected allowed {input 5 with disclosed := fun _ => some (day 16)}

private def badUse (rule : StatutoryRule) :=
  (DutySuccessors.run allowed [law first] [law [rule]] (input 5)).toOption.isNone

#guard badUse {base with id := "bad",primary := collectible,pre := (plan buyer).owed}
#guard badUse {base with id := "bad",primary := collectible,pre := allowed.owed,establishedAt := some "wire"}
#guard badUse {base with id := "bad",primary := collectible,pre := .judgment payment.primary}

-- Replacing the source with an earlier payment cannot carry the
-- later balance or its resulting permission into that history.
private def paymentDates := do
  let late ← runCase (plan buyer) (input 9)
  let paid ← runCase (plan buyer) (input 5)
  return (paid.support "collection" enforce,late.support "collection" enforce)
#guard paymentDates.toOption == some (.tFalse,.tTrue)

example {p a b raw layer} (r : DutySuccessors.Result p a b raw layer)
    (_other : Case) (_laws : List StatutePackage) (_plan : Plan) (_layer : EvalLayer)
    (_source : HistoryEffects) : DutySuccessors.run p a b raw layer = .ok r := by
  fail_if_success have : DutySuccessors.Result p a b raw layer :=
    {r with source := _source,result := (r.consumer.effectsAt r.input _source.layer).result,decided := rfl}
  fail_if_success have : DutySuccessors.Result p a b _other layer := r
  fail_if_success have : DutySuccessors.Result p _laws b raw layer := r
  fail_if_success have : DutySuccessors.Result p a _laws raw layer := r
  fail_if_success have : DutySuccessors.Result _plan a b raw layer := r
  fail_if_success have : DutySuccessors.Result p a b raw _layer := r
  exact r.replay

end LexKernel.DutySuccessorTests
