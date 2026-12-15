import LexKernel.Semantics.ArgumentAudit

namespace LexKernel.ArgumentPremiseTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def day : Date := ⟨2026,4,2⟩
private def ctx : Context := ⟨"question","hearing"⟩
private def sample : Case where
  timeline := ⟨day,fun _ => none⟩
  fact _ := none
  slot _ := none

private def yes : ConditionExpr := .cmp (u := .scalar) .eq (.const 0) (.const 0)
private def basis : StatutoryRule where
  id := "basis"
  title := "fixture"
  source := ⟨"src","1",⟨2025,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := yes
  primary := .institution "basis" []

private def target := {basis with id := "target", pre := .neg yes, primary := .institution "target" []}
private def witness := {basis with
  id := "witness", pre := .supportedBy basis.id basis.primary, primary := .institution "path" []}
private def key := Judgment.institution "registered" []
private def other := Judgment.institution "unrelated" []
private def later := {basis with
  id := "later", primary := key, additional := [other], source := {basis.source with startDate := day.next}}
private def reader := {basis with id := "reader", primary := .institution "reader" [], pre := .judgment key}
private def claim : Argument := {
  id := "claim", inference := "grounds", conclusion := target.primary, premises := [key,key]}
private def add : Warrant := ⟨claim.id,basis.id,basis.primary,.supply target.primary .literal .advantageous⟩
private def challenge : Warrant := ⟨claim.id,basis.id,basis.primary,.challenge target.id .literal .advantageous⟩
private def rival := {claim with conclusion := .institution "objection" []}
private def supply : Dispute := {arguments := [claim], attacks := []}
private def attack : Dispute := {arguments := [rival], attacks := [⟨rival.id,.inference target.id⟩]}

private def laws (watch := false) (closed := false) (external := false) (live := false) :
    List StatutePackage :=
  let source := if external then [] else [{later with closedHistory := closed}]
  let voters := if watch then [reader] else []
  let t := if live then {target with pre := yes} else target
  [{
    lawPath := "fixture",title := "fixture",statuteId := "fixture",
    rules := [basis,witness,t] ++ source ++ voters, stipulable := if external then [key] else []}]

private def trial (watch closed external contest : Bool) : Except String (List Truth3) := do
  let packages := laws watch closed external contest
  let d := if contest then attack else supply
  let ws := if contest then [challenge] else [add]
  let r ← resolveCase packages sample ctx d ws
  let audit ← ArgumentAudit.auditCase packages sample ctx d ws
  let some path := audit.support basis.id basis.primary | throw "missing private path"
  let some question := audit.lookup key | throw "missing question"
  unless (r.selection.keys.filter (· == key)).length == 1 &&
      !r.selection.keys.contains other && question.baseline == question.joined &&
      path.baseline == path.joined && path.joined.epistemic == .tTrue do throw "altered history"
  return [question.baseline.epistemic, ← r.lookup .epistemic key, ← r.lookup .epistemic target.primary,
    ← r.status .epistemic claim.id, ← r.support .epistemic basis.id basis.primary]

-- An unrelated present-day reader cannot change either permission. Only
-- the requested public key enters the audit, even for repeated premises.
#guard [true,false].all fun watch => [true,false].all fun contest =>
  (trial watch false false contest).toOption == some [.tUnknown,.tUnknown,.tUnknown,.tUnknown,.tTrue] &&
  (trial watch false true contest).toOption == some [.tUnknown,.tUnknown,.tUnknown,.tUnknown,.tTrue] &&
  (trial watch true false contest).toOption ==
    some [.tFalse,.tFalse,if contest then .tTrue else .tFalse,.tFalse,.tTrue]

private def unrelated : Dispute := {arguments := [{rival with premises := []}], attacks := []}
private def authority (w : Warrant) (d : Dispute) := resolveCase (laws false) sample ctx d [w]
#guard (authority {add with producer := later.id, key} supply).toOption.isNone
#guard (authority ⟨rival.id,later.id,key,.read⟩ {attack with attacks := []}).toOption.isNone
#guard (authority {challenge with permission := .challenge later.id .literal .advantageous}
  {attack with attacks := [⟨rival.id,.inference later.id⟩]}).toOption.isNone
#guard (authority {add with permission := .supply key .literal .advantageous}
  {supply with arguments := [{claim with conclusion := key,premises := []}]}).toOption.isNone
#guard [true,false].all fun watch =>
  (resolveCase (laws watch false true) sample ctx
    {unrelated with arguments := [{rival with conclusion := key,premises := []}]}).toOption.isNone

-- An explicit slice cannot draw a premise from outside its boundary.
private def sliced := do
  let s ← selectUnstipulated (laws false) sample [basis.id,target.id]
  resolve s ctx supply [add]
#guard sliced.toOption.isNone

-- Empty and unrelated networks keep all original coordinates. An active
-- producer remains authoritative without registering its absent sibling.
private def intact (active : Bool) (d : Dispute) := do
  let packages : List StatutePackage := (laws false false false false).map fun (m : StatutePackage) =>
    if active then {m with rules := m.rules ++ [{basis with id := "live",primary := key}]} else m
  let s ← selectUnstipulated packages sample
  let r ← resolve s ctx d (if active then [add] else [])
  return (r.selection.keys == s.program.keys && r.selection.origins == s.program.origins &&
    (r.lookup .epistemic key).toOption == (if active then some Truth3.tTrue else none))
#guard (intact false {arguments := [],attacks := []}).toOption == some true
#guard (intact false unrelated).toOption == some true
#guard (intact true supply).toOption == some true

end LexKernel.ArgumentPremiseTests
