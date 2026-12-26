import LexKernel.Semantics.JointResolution
import LexKernel.Laws.Registry

/-! Hypothetical challenges to actual compiled rules. None is registered law. -/
namespace LexKernel.StatutoryArgumentsTests
open Semantics Semantics.Justification Semantics.StatutoryArguments
open Laws.Statutes.HousingLease Laws.Decrees.HousingLeaseDecree

private def ctx : Context := ⟨"opposability","hearing"⟩
private def record : Case where
  timeline := ⟨⟨2026,4,2⟩, fun k =>
    if ["housingDeliveryDate","residentRegistrationDate"].contains k then some ⟨2026,4,1⟩ else none⟩
  fact k :=
    if ["housingDelivered","residentRegistrationFiled","ownershipTransferred",
        "leaseholdRegistrationCompleted","registrationNamesTenant","isPriorRegisteredTenant"].contains k then some (.flag true)
    else if k == "subsequentToLeaseholdRegOrder" then some (.flag false)
    else if k == "claim" then some (.evidence (.proved .primaFacie)) else none
  slot _ := none

private def original := RULE_HL_3_1
private def alternative := RULE_HL_3_3_5_PRESERVE
private def downstream := RULE_HL_3_4
private def shared := Judgment.institution "opposing_power" ["tenant","house"]
private def objection : Argument :=
  {id := "objection", inference := "objection grounds", conclusion := .institution "review" []}
private def attack : Dispute :=
  {arguments := [objection], attacks := [⟨objection.id,.inference original.id⟩]}
private def warrant : Warrant :=
  ⟨objection.id,alternative.id,shared,.challenge original.id .literal .advantageous⟩
private def run (d : Dispute) (ws : List Warrant := [warrant]) (c := record) (context := ctx) := do
  let s ← selectUnstipulated Laws.registry c [original.id,alternative.id,downstream.id]
  resolve s context d ws

private def inspectPaths (d : Dispute) (context := ctx) := do
  let r ← run d [warrant] record context
  return [← r.status .epistemic original.id, ← r.support .epistemic alternative.id shared,
    ← r.lookup .epistemic shared, ← r.status .epistemic downstream.id,
    ← r.status .epistemic objection.id]

#guard (inspectPaths attack).toOption == some [.tFalse,.tTrue,.tTrue,.tTrue,.tTrue]
private def preferred := {attack with preferences := [⟨ctx,original.id,objection.id,"scope"⟩]}
#guard (inspectPaths preferred).toOption == some [.tTrue,.tTrue,.tTrue,.tTrue,.tTrue]
-- An indirect reverse path cancels the ground for blocking this attack.
-- It does not grant any new argument permission to attack another statute.
private def circular := {preferred with preferences := preferred.preferences ++
  [Preference.mk ctx objection.id alternative.id "timing", Preference.mk ctx alternative.id original.id "scope"]}
#guard (inspectPaths circular).toOption == some [.tFalse,.tTrue,.tTrue,.tTrue,.tTrue]
#guard (inspectPaths preferred ⟨"other","hearing"⟩).toOption ==
  some [.tFalse,.tTrue,.tTrue,.tTrue,.tTrue]
#guard (inspectPaths {preferred with attacks := [⟨objection.id,.undercut original.id⟩]}).toOption ==
  some [.tFalse,.tTrue,.tTrue,.tTrue,.tTrue]

-- Negative cycle across both sorts. Alternative support cannot satisfy
-- the required path. A two-pass algorithm would give a definite answer.
private def cycle := do
  let r ← run attack [{warrant with producer := original.id}]
  return [← r.support .epistemic original.id shared, ← r.lookup .epistemic shared,
    ← r.status .epistemic objection.id]
#guard cycle.toOption == some [.tUnknown,.tTrue,.tUnknown]

private def allegation := EvidenceRef.fact "claim"
private def disputed : Dispute := {attack with
  arguments := [{objection with evidenceReferences := [allegation]}]
  burdens := [⟨ctx,allegation,"applicant",some .highProbability⟩]}
private def risks (c : Case) := do
  let r ← run disputed [warrant] c
  return [← r.status .epistemic original.id, ← r.status .adjudicative original.id,
    ← r.status .pleadingClosure original.id]
#guard (risks record).toOption == some [.tUnknown,.tTrue,.tTrue]
#guard (risks {record with disclosed := fun k =>
  if k == "claim" then some ⟨2026,4,3⟩ else none}).toOption == some [.tUnknown,.tUnknown,.tUnknown]

-- A supplemental producer can feed the actual art. 3(4) condition, but cannot
-- lend either of the two statutory producers its success.
private def supply : Dispute :=
  {arguments := [{objection with conclusion := shared}], attacks := []}
private def supplyResult := do
  let c := {record with
    fact := fun k =>
      if ["housingDelivered","leaseholdRegistrationCompleted"].contains k then some (.flag false)
      else record.fact k
    assessment := fun k => if k == unfavorableClause.id then some ⟨true,"제10조","임차인의 이익을 제한함"⟩
      else if k == contraryClause.id then
      some ⟨true,"주택임대차보호법 제4조","임차인의 유효 주장 없이 최단기간을 단축하는 약정"⟩ else none
    slot := fun k => if k == unfavorableClauseFacts.id then
      some (.proved .highProbability) else none}
  let s ← selectUnstipulated Laws.registry c [original.id,alternative.id,downstream.id,RULE_HL_10.id]
  let r ← resolve s ctx supply [⟨objection.id,RULE_HL_10.id,RULE_HL_10.primary,.supply shared .literal .advantageous⟩]
  return [← r.status .epistemic downstream.id, ← r.support .epistemic original.id shared,
    ← r.support .epistemic alternative.id shared, ← r.support .epistemic objection.id shared]
#guard supplyResult.toOption == some [.tTrue,.tFalse,.tFalse,.tTrue]

-- Native statutory rebuttal reaches the added witness, without defeating
-- the argument's inference. The decree cannot challenge its parent act.
private def eligible := Judgment.institution "super_priority_eligible" ["tenant","house"]
private def rebuttal := do
  let c := {record with fact := fun k =>
    if k == "subsequentToLeaseholdRegOrder" then some (.flag true) else record.fact k}
  let s ← selectUnstipulated Laws.registry c [RULE_HL_3_3_6.id,RULE_HL_8_1.id]
  let d : Dispute := {arguments := [{objection with conclusion := eligible}],attacks := []}
  let r ← resolve s ctx d [⟨objection.id,RULE_HL_3_3_6.id,RULE_HL_3_3_6.primary,.supply eligible .literal .advantageous⟩]
  return [← r.status .epistemic objection.id, ← r.support .epistemic objection.id eligible,
    ← r.lookup .epistemic eligible, ← r.status .epistemic RULE_HL_8_1.id]
#guard rebuttal.toOption == some [.tTrue,.tFalse,.tFalse,.tFalse]
private def escalation := do
  let decree := RULE_HL_DEC_11_2023
  let s ← selectUnstipulated Laws.registry record [original.id,decree.id]
  resolve s ctx attack [⟨objection.id,decree.id,decree.primary,.challenge original.id .literal .advantageous⟩]
#guard escalation.toOption.isNone
#guard (run attack []).toOption.isNone
#guard (run supply []).toOption.isNone
#guard (run supply [{warrant with permission := .supply downstream.primary .literal .advantageous}]).toOption.isNone
#guard (resolveCase Laws.registry {record with stipulations := [(shared,.tTrue)]}
  ctx attack [warrant]).toOption.isNone

private def expired := do
  let c := {record with timeline := ⟨⟨1800,1,1⟩,fun _ => none⟩}
  resolveCase Laws.registry c ctx supply
#guard expired.toOption.isNone
#guard (run attack [{warrant with key := downstream.primary}]).toOption.isNone
#guard (run {attack with arguments := [{objection with inference := original.id}]}).toOption.isNone
#guard (run {disputed with evidence := [(allegation,.proved .highProbability)]}).toOption.isNone
#guard (run {disputed with burdens := disputed.burdens ++ disputed.burdens}).toOption.isNone
#guard (run {attack with arguments := [{objection with premises := [.institution "missing" []]}]}).toOption.isNone

-- Appending an argument cannot fill a gap in the registered history.
-- An undeclared reference or stale selection still fails validation.
private def standalone : Dispute := {arguments := [objection],attacks := []}
private def inquiry := {original with pre := ConditionExpr.normValid "expired"}
private def old := {original with
  pre := .fact "claim" "claim"
  id := "expired"
  source := {alternative.source with endDate := some ⟨2026,4,2⟩}}
private def selected (others : List StatutoryRule) : StatutePackage :=
  {lawPath := "test", statuteId := "test", title := "test", rules := inquiry :: others}
private def extended (closed : Bool) (d : Dispute) := do
  let pkg := selected [{old with closedHistory := closed}]
  let result ← resolveCase [pkg] record ctx d
  result.status .pleadingClosure inquiry.id
#guard (extended false {arguments := [],attacks := []}).toOption == some .tUnknown
#guard (extended false standalone).toOption == some .tUnknown
#guard (extended true standalone).toOption == some .tFalse
#guard (resolveCase [selected []] record ctx standalone).toOption.isNone
-- The former API accepted another rule with the same ID and a new guard.
-- Both the guard and the input now belong to the successful compilation.
example {laws c slice} (s : UnstipulatedProgram laws c slice) (_other : Case) :
    UnstipulatedProgram laws c slice := by
  fail_if_success exact {s with program := {s.program with keys := []}}
  fail_if_success exact {s with program := {s.program with
    rules := s.program.rules.map (fun r => {r with pre := .fact "truth" "new input"})}}
  fail_if_success exact (show UnstipulatedProgram laws _other slice from s)
  exact s

example {laws c slice} (s : UnstipulatedProgram laws c slice) :
    Except String (StatutoryArguments.Resolution laws c slice ctx standalone []) := by
  fail_if_success exact resolve s.program c ctx standalone
  fail_if_success exact resolve s.program c ctx {arguments := [], attacks := []}
  exact resolve s ctx standalone

-- Even a verified graph cannot be replayed as another record's answer.
example {laws c slice d ws} (r : StatutoryArguments.Resolution laws c slice ctx d ws)
    (_other : Case) (_foreign : Program) (_another : Dispute) :
    r.operative.Stable r.decision.closure := by
  fail_if_success have _ : StatutoryArguments.Resolution laws _other slice ctx d ws := r
  fail_if_success have _ : StatutoryArguments.Resolution laws c slice ctx _another ws := r
  fail_if_success have _ : Frame := r.operative _foreign _other r.operative.programWf
  fail_if_success have _ : StatutoryArguments.Resolution laws c slice ctx d ws :=
    {r with toOutcome := {r.toOutcome with selection := _foreign}}
  exact r.sound.1

#guard (selectUnstipulated Laws.registry
  {record with timeline := ⟨⟨1999,1,1⟩,fun _ => none⟩} [original.id]).toOption.isNone
#guard (selectUnstipulated Laws.registry {record with stipulations := [(shared,.tTrue)]}
  [original.id]).toOption.isNone

-- An omitted exception is not a failed positive allegation. Check the
-- actual selector and the correlative key in the same model.
private def procedure (mode : Procedure) := do
  let acq := RULE_HL_3_3_5_ACQUIRE
  let c := {record with procedure := mode, fact := fun k =>
    if k == "isPriorRegisteredTenant" then some (.flag false)
    else if k == "subsequentToLeaseholdRegOrder" then none else record.fact k}
  let s ← selectUnstipulated Laws.registry c [acq.id]
  let .position pos := acq.primary | throw "expected position"
  let a := {objection with premises := [.position pos.correlative]}
  let r ← resolve s ctx {arguments := [a],attacks := []}
  return [← r.status .adjudicative a.id, ← r.status .pleadingClosure a.id]
#guard (procedure .civilPleading).toOption == some [.tUnknown,.tTrue]
#guard (procedure .openRecord).toOption == some [.tUnknown,.tUnknown]

namespace Scope

private def reader (id : String) (premises : List Judgment := []) : Argument :=
  {id,inference := "read." ++ id,conclusion := .institution id [],premises}

private def examine (target : Justification.Target) (repeatPublic := false)
    (protect := false) : Except String (List Truth3) := do
  let d : Dispute := {
    arguments := [objection,reader "direct" [shared],
      reader "first" (if repeatPublic then [shared] else []),reader "second"]
    attacks := [⟨objection.id,target⟩]
    preferences := if protect then [⟨ctx,"first",objection.id,"scope"⟩] else [] }
  let r ← run d [⟨"first",original.id,shared,.read⟩,⟨"second",alternative.id,shared,.read⟩]
  return [← r.status .epistemic "direct",← r.status .epistemic "first",
    ← r.status .epistemic "second",← r.support .epistemic original.id shared,
    ← r.lookup .epistemic shared]

private def denied := some [Truth3.tFalse,.tFalse,.tFalse,.tTrue,.tTrue]
#guard (examine (.premise shared)).toOption == denied
#guard (examine (.premise shared) true).toOption == denied
#guard (examine (.path original.id shared)).toOption == some [.tTrue,.tFalse,.tTrue,.tTrue,.tTrue]
#guard (examine (.path original.id shared) false true).toOption == some (List.replicate 5 .tTrue)
#guard (examine (.path original.id original.primary)).toOption.isNone
#guard (examine (.path downstream.id shared)).toOption.isNone

private def paired (layer : EvalLayer) : Except String (Truth3 × Truth3) := do
  let d := {disputed with attacks := []}
  let separate := {d with evidence := [(allegation,.proved .primaFacie)]}
  let joined ← resolveCase [] record ctx d
  return (← separate.resolve ctx objection.conclusion layer,← joined.lookup layer objection.conclusion)

#guard (paired .epistemic).toOption == some (.tUnknown,.tUnknown)
#guard (paired .adjudicative).toOption == some (.tFalse,.tFalse)
#guard (paired .pleadingClosure).toOption == some (.tFalse,.tFalse)
end Scope

end LexKernel.StatutoryArgumentsTests
