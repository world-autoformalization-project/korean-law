import LexKernel.Semantics.Transitions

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
  let result := (p.historyDecision c).closure
  let some r := (p.obligations c result).head? | throw "missing duty"
  return [r.created,r.outstanding,r.discharged,r.violated.getD .tUnknown]

#guard (run (record none)).toOption == some [.tTrue,.tUnknown,.tUnknown,.tUnknown]
#guard (run (record none (some true))).toOption == some [.tTrue,.tTrue,.tFalse,.tTrue]
#guard (run (record (some 7))).toOption == some [.tTrue,.tFalse,.tTrue,.tFalse]
#guard (run (record (some 8))).toOption == some [.tTrue,.tFalse,.tTrue,.tTrue]
-- Even an independently authorized payment before the loan is no discharge.
#guard (run (record (some 1))).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse]
#guard (run {record (some 7) with evidenceFrom := fun _ => some (day 9)}).toOption ==
  some [.tTrue,.tUnknown,.tUnknown,.tFalse]
#guard (run {record (some 7) with recorded := fun _ => some (day 20)}).toOption ==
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

-- Release and performance both extinguish the obligation. Only the first
-- can explain the extinction. Neither declaration order nor a tie breaks it.
private def alternatives (a b : Option Nat) (status := Truth3.tTrue) :=
  let performance : DutyContribution :=
    ⟨⟨"transfer",paid⟩,some "payment",⟨a.map day,true,.tTrue⟩⟩
  let release : DutyContribution :=
    ⟨⟨"release",.institution "waived" ["loan"]⟩,some "waiver",⟨b.map day,true,status⟩⟩
  let r : ObligationRecord := ⟨origin.id,spec,.tTrue,[performance],[release],none⟩
  [r.outstanding,r.discharged,r.released]

#guard alternatives (some 6) (some 7) == [.tFalse,.tTrue,.tFalse]
#guard alternatives (some 7) (some 6) == [.tFalse,.tFalse,.tTrue]
#guard alternatives (some 6) (some 6) == [.tFalse,.tUnknown,.tUnknown]
#guard alternatives (some 6) none .tUnknown == [.tFalse,.tUnknown,.tUnknown]
#guard alternatives (some 6) (some 7) .tUnknown == [.tFalse,.tTrue,.tFalse]

end LexKernel.ObligationTests
