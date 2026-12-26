import LexKernel.Application.RulePartition
import LexKernel.Semantics.NormSupport

namespace LexKernel.RulePartition.Tests
open Semantics

private def grant : NormRef := ⟨⟨"filing"⟩,.institution "filed" ["party","matter"]⟩
private def claim := ConditionExpr.fact "delivery" "송달" (some .highProbability) (some "A")
private def retry := ConditionExpr.neg (.judgment grant.key)
private def objection : Slot := ⟨"bar","이의 통지","B",.highProbability⟩
private def law := ConditionExpr.slot (.legal "applies" "특례 적용")
private def bar := ConditionExpr.either (.slot objection) law

private def rule (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := "partition fixture"
  source := ⟨"origin","1",⟨2026,1,1⟩,none,"hash"⟩
  proponent := "A"
  pre := pre
  primary := grant.key
  norms := [grant]
  exc := some bar

private def original := rule "one" (.either claim retry)
private def left := rule "left" claim
private def right := rule "right" retry
private def cuts : Split := [("one",["left","right"])]
private def pack (rs : List StatutoryRule) : StatutePackage :=
  {lawPath := "test",statuteId := "test",title := "test",rules := rs,stipulable := [grant.key]}

private def raw : Case where
  timeline := ⟨⟨2026,2,1⟩,fun _ => none⟩
  fact k := if k == "delivery" then some (.evidence (.unproven "A" .highProbability)) else none
  slot k := if k == "bar" then some (.unproven "B" .highProbability) else none
  assessment k := if k == "applies" then some ⟨false,"범위","대상 밖"⟩ else none

private def inspect (c : Case) (family := [right,left]) (budget := 3) :
    Except String (Projection × List Truth3) := do
  let r ← audit [pack [original]] [pack family] c cuts budget
  let d := r.old.decision
  return (r.certificate.projection,[d.epistemic.ruleTruth 0,d.adjudicative.ruleTruth 0,
    d.closure.ruleTruth 0])

-- A source path with a negative self-cycle is split and then reordered.
#guard (inspect raw).toOption == some (⟨[[1,0],[2]]⟩,[.tUnknown,.tUnknown,.tUnknown])
private def shown := {raw with fact := fun k => if k == "delivery" then some (.flag true) else none}
#guard (inspect shown).toOption == some (⟨[[1,0],[2]]⟩,[.tUnknown,.tTrue,.tTrue])
#guard (inspect {shown with slot := fun _ => none}).toOption ==
  some (⟨[[1,0],[2]]⟩,[.tUnknown,.tUnknown,.tTrue])
#guard (inspect {shown with assessment := fun _ => none}).toOption ==
  some (⟨[[1,0],[2]]⟩,[.tUnknown,.tUnknown,.tUnknown])
#guard (inspect {shown with disclosed := fun _ => some ⟨2026,2,2⟩}).toOption.isSome

-- A decided fact can hide a different burden. The declaration check still rejects it.
private def other := {left with pre := .fact "delivery" "송달" (some .highProbability) (some "B")}
#guard !(sameBurdens original [other,right])
#guard (inspect shown [other,right]).toOption.isNone
#guard (inspect raw [left,left]).toOption.isNone
#guard (inspect raw [left,right] 2).toOption.isNone
#guard (inspect raw [{left with norms := []},right]).toOption.isNone
#guard (inspect raw [{left with exc := some (.neg bar)},{right with exc := some (.neg bar)}]).toOption.isNone

-- Same signs but different procedural positions.
private def moved := {left with pre := .both claim (.neg bar),exc := none}
#guard !(sameBurdens left [moved])

-- Removing the default cycle preserves the result on 'shown' under some
-- bounds, but fails the local law for arbitrary positive/negative states.
private def changed := {right with pre := .judgment grant.key}
#guard sameBurdens original [left,changed]
#guard (inspect raw [left,changed]).toOption.isNone

-- If the exception fails on this file, dropping it from the second
-- path is invisible at every approximant. It must still be rejected.
private def joint := {original with pre := .either claim law,exc := some (.slot objection)}
private def first := {left with exc := joint.exc}
private def second := {right with pre := law,exc := none}
private def answered (proved : Bool) : Case := {raw with
  fact := fun k => if k == "delivery" then some (.flag false) else none
  slot := fun k => if k == "bar" then
    some (if proved then .proved .highProbability else .disproved .highProbability) else none
  assessment := fun k => if k == "applies" then some ⟨true,"범위","대상 안"⟩ else none}

#guard sameBurdens joint [first,second]
#guard !sameRoutes joint [first,second]
#guard (audit [pack [joint]] [pack [first,second]] (answered false) cuts 3).toOption.isNone

private def checkException (proved : Bool) : Except String (Truth3 × Truth3) := do
  let c := answered proved
  let p ← buildProgram [pack [joint]] c
  let q ← buildProgram [pack [first,second]] c
  return ((p.historyDecision c).closure.ruleTruth 1,(q.historyDecision c).closure.ruleTruth 2)

#guard (checkException false).toOption == some (.tTrue,.tTrue)
#guard (checkException true).toOption == some (.tFalse,.tTrue)

-- A named norm expands to producer-specific paths. Its consumer gains
-- a second private witness, neither of which is a public stipulation.
private def consume : StatutoryRule := {original with
  id := "consumer", primary := .institution "processed" ["matter"], norms := [],
  normPremises := [grant], pre := .fact "delivery" "송달" (some .highProbability) (some "A"),
  exc := none}

private def named : Except String (List (List Nat) × Truth3) := do
  let r ← audit [pack [original,consume]] [pack [consume,right,left]] shown cuts 7
  return (r.certificate.projection.blocks,r.revised.decision.closure.ruleTruth 0)

#guard named.toOption == some ([[2,1],[0],[4],[3],[6,5]],.tTrue)

-- A stipulation can conceal a lost witness behind an unchanged public judgment.
private def orig := {rule "one" claim with exc := none}
private def attacker := {rule "attacker" law with
  exc := none, primary := .institution "attack" [], norms := []}
private def attack := {attacker with rebuts := [grant.key]}
private def constrained : Case :=
  {answered true with
   fact := fun _ => none, slot := fun _ => none,
   stipulations := [(grant.key,.tFalse)]}
private def status (r : StatutoryRule) : Except String (List Truth3) := do
  let selected ← selectProgram [pack [orig,r]] constrained
  let p := selected.program
  let d ← Application.checkedDecision selected
  return [d.closure.ruleTruth 0,d.closure.ruleTruth 2,p.normSupport d.closure grant]

#guard (status attacker).toOption == some [.tUnknown,.tFalse,.tUnknown]
#guard (status attack).toOption == some [.tUnknown,.tFalse,.tFalse]
#guard (audit [pack [orig,attacker]] [pack [orig,attack]] constrained [] 5).toOption.isNone
#guard !(sameRoutes (rule "ab" (.both claim (.either law bar)))
  [rule "a" (.both (.both claim law) bar)])

private def excludeRule := {attacker with overrides := [⟨"one",.exclude,.lexSpecialis⟩]}
private def invalidRule := {attacker with overrides := [⟨"one",.invalidate,.lexSpecialis⟩]}
#guard (audit [pack [orig,excludeRule]] [pack [orig,invalidRule]] constrained [] 5).toOption.isNone

private def double := {raw with stipulations := [(grant.key,.tTrue),(grant.key,.tFalse)]}
#guard (inspect double).toOption.isNone
#guard (inspect {double with stipulations := double.stipulations.reverse}).toOption.isNone

-- None of these changes affects the truth of delivery on this file.
#guard (audit [pack [original]] [{pack [left,right] with statuteId := "other"}] shown cuts 3).toOption.isNone
#guard (audit [pack [original]] [pack [{left with title := "left"}],pack [right]] shown cuts 3).toOption.isSome
#guard (inspect shown [{left with source := {left.source with sha256 := "changed"}},right]).toOption.isNone
#guard (inspect shown [left,{right with regime := .literalOnly}]).toOption.isNone
#guard (inspect shown [{left with mandatory := false},right]).toOption.isNone
private def baselineChoice : Commitment := {phrase := "송달",choice := "기록일",rationale := "사례"}
#guard (inspect shown [{left with interpretiveCommitments := [baselineChoice]},right]).toOption.isNone
#guard !sameAuthority {left with interpretiveCommitments := [baselineChoice]}
    {left with interpretiveCommitments := [{baselineChoice with status := .settledStatutory}]}

example {before after c cuts} (r : Report before after c cuts) (_other : Case)
    (_foreign : List StatutePackage) :
    sameDecision r.certificate.projection r.old.decision r.revised.decision := by
  fail_if_success have _ : Report before after _other cuts := r
  fail_if_success have _ : Report _foreign after c cuts := r
  fail_if_success have _ : Report before _foreign c cuts := r
  exact r.preserved

end LexKernel.RulePartition.Tests
