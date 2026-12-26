import LexKernel.Semantics.ArgumentAudit

/-! Synthetic cases for a grant, its exercise, and an objection at the
    assessment cutoff. The future edition is deliberately selected first. -/
namespace LexKernel.ArgumentOccurrenceTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def day (n : Nat) : Date := ⟨2026,1,n⟩
private def row (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨id,id,day 1,none,"fixture"⟩
  proponent := "agency"
  pre := pre
  primary := .institution id []

private def grant := {row "grant" (.fact "qualified" "qualified") with
  primary := .position (.power "agency" "applicant" {id := "license"})}
private def issue := {row "issue" (.both (.supportedBy grant.id grant.primary)
  (.fact "issued" "issued")) with exerciseAt := some "order"}
private def benefit := row "benefit" (.supportedBy issue.id issue.primary)
private def ruling := row "ruling" (.fact "determined" "determined")
private def future := {row "unrelated" (.fact "separate" "separate") with
  anchor := "scheduled", source := ⟨"later","later",day 10,none,"fixture"⟩}
private def corpus (extra : List StatutoryRule) : List StatutePackage :=
  [{statuteId := "service",lawPath := "service",title := "test",
    rules := extra ++ [grant,issue,benefit,ruling]}]
private def record (order scheduled : Nat) : Case where
  timeline := ⟨day 9,fun k => if k == "order" then some (day order)
    else if k == "scheduled" then some (day scheduled) else none⟩
  fact k := if ["determined","qualified","issued","separate"].contains k then some (.flag true) else none
  slot _ := none

private def ctx : Context := ⟨"license","hearing"⟩
private def objection : Argument :=
  {id := "objection", inference := "grounds", conclusion := .institution "review" []}
private def attack : Dispute :=
  {arguments := [objection], attacks := [⟨objection.id,.inference grant.id⟩]}
private def warrant (source : StatutoryRule) : Warrant :=
  ⟨objection.id,source.id,source.primary,.challenge grant.id .literal .advantageous⟩

-- Today the grant and its exercise share an objection. A completed
-- exercise still reads the grant at the earlier date.
private def check (whenIssued scheduled : Nat) (expected : Truth3)
    (extra : List StatutoryRule := [future]) : Except String Bool := do
  let s ← resolveCase (corpus extra) (record whenIssued scheduled) ctx attack [warrant ruling]
  for l in [EvalLayer.epistemic,.adjudicative,.pleadingClosure] do
    unless (← s.status l grant.id) == .tFalse && (← s.support l grant.id grant.primary) == .tFalse &&
        (← s.status l objection.id) == .tTrue && (← s.status l issue.id) == expected &&
        (← s.status l benefit.id) == expected do return false
  return true

#guard (check 9 9 .tFalse []).toOption == some true
#guard (check 9 9 .tFalse).toOption == some true
#guard (check 9 10 .tFalse).toOption == some true
#guard (check 8 9 .tTrue).toOption == some true
#guard (check 8 10 .tTrue).toOption == some true

private def exposure (whenIssued : Nat) : Option Bool := do
  let r ← (ArgumentAudit.auditCase (corpus [future]) (record whenIssued 10) ctx attack [warrant ruling]).toOption
  let target ← r.support issue.id issue.primary
  let consequence ← r.status benefit.id
  let independent ← r.status ruling.id
  let expected := if whenIssued == 9 then [objection.id] else []
  return target.potentialArguments == expected && consequence.potentialArguments == expected &&
    target.changed .epistemic == (whenIssued == 9) &&
    consequence.changed .pleadingClosure == (whenIssued == 9) &&
    independent.potentialArguments.isEmpty

#guard exposure 9 == some true
#guard exposure 8 == some true

-- The same filtered batch must relocate attacks on arguments too.
private def reply : Argument :=
  {id := "reply", inference := "answer", conclusion := .institution "reply" []}
private def answered := {attack with
  arguments := [objection,reply]
  attacks := ⟨reply.id,.inference objection.inference⟩ :: attack.attacks}
private def readIssue (laws : List StatutePackage) (d : Dispute) (w : Warrant) := do
  let r ← resolveCase laws (record 9 10) ctx d [w]
  r.status .adjudicative issue.id
#guard (readIssue (corpus [future]) answered (warrant ruling)).toOption == some .tTrue

-- A future producer selected by a scheduled event cannot supply today's
-- private warrant. Open coverage is unresolved. Explicit closure settles
-- the unavailability without importing the later grant.
private def futureWarrant (closed : Bool) :=
  let later := {future with closedHistory := closed}
  readIssue (corpus [later]) attack (warrant later)
#guard (futureWarrant false).toOption == some .tUnknown
#guard (futureWarrant true).toOption == some .tTrue

-- The objection depends on the exercise it contests. Freezing the
-- exercise before adding the dispute would spuriously break the cycle.
private def loop := {attack with
  arguments := [{objection with premises := [issue.primary]}]}
#guard (readIssue (corpus []) loop (warrant ruling)).toOption == some .tUnknown
#guard (readIssue (corpus [future]) loop (warrant ruling)).toOption == some .tUnknown

-- An authorized alternative can supply a public prerequisite, while
-- the witness named in the private prerequisite remains false.
private def relay := {row "relay" (.judgment grant.primary) with
  primary := .position (.power "agency" "applicant" {id := "second license"})}
private def publicIssue := {issue with
  id := "public"
  primary := .institution "public" []
  pre := .both (.supportedBy relay.id relay.primary) (.fact "issued" "issued")}
private def supply := do
  let a := {objection with conclusion := grant.primary}
  let w : Warrant := ⟨a.id,ruling.id,ruling.primary,.supply grant.primary .literal .advantageous⟩
  let input := record 9 10
  let c := {input with fact := fun k => if k == "qualified" then some (.flag false) else input.fact k}
  let r ← resolveCase (corpus [future,relay,publicIssue]) c ctx {arguments := [a],attacks := []} [w]
  return [← r.status .epistemic publicIssue.id,← r.status .epistemic issue.id]
#guard supply.toOption == some [.tTrue,.tFalse]

end LexKernel.ArgumentOccurrenceTests
