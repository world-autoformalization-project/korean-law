import LexKernel.Semantics.StatutoryArguments
import LexKernel.Semantics.Joint
import LexKernel.Application.RulePartition
import LexKernel.Ports.Export

/-! A hypothetical public finding and an independent reason for reopening
    it. Only the proof obligation is common to the two routes. -/
namespace LexKernel.RequiredClauseTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def proof : Slot := ⟨"evidence","event established","A",.beyondReasonableDoubt⟩
private def standard := Judgment.institution "proved" ["X"]
private def different := Judgment.institution "other" ["X"]
private def yes := ConditionExpr.temporal (.dayLE .asOf .asOf)
private def gate := ConditionExpr.slot proof
private def marked := ConditionExpr.clause "proof" gate
private def rule : StatutoryRule where
  id := "merits"
  title := "merits"
  source := ⟨"source","1",⟨2020,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .both (.clause "route" (.neg yes)) marked
  primary := standard
  additional := [different]
  requiredClauses := [(standard,"proof")]

private def basis := {rule with
  id := "basis", pre := yes, primary := .institution "authority" [], additional := [], requiredClauses := []}
private def laws (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test",title := "test",statuteId := "test",rules}]
private def accepted (rules : List StatutoryRule) := (checkedRules (laws rules)).isOk
private def omitted := {rule with id := "bypass",pre := yes,requiredClauses := []}
private def otherProof := {proof with id := "lower", standard := .primaFacie}
private def weaker := {rule with id := "weak",pre := .clause "proof" (.slot otherProof)}
private def parallel := {rule with id := "parallel"}
private def renamed := {parallel with
  pre := .clause "other" gate, requiredClauses := [(standard,"other")]}

-- A repeated label alone cannot certify agreement. One mandatory
-- condition may be labelled differently by independent producers.
#guard accepted [rule,parallel]
#guard accepted [rule,renamed]
#guard RulePartition.sameAuthority rule parallel
#guard !RulePartition.sameAuthority rule weaker
#guard !accepted [rule,omitted]
#guard !accepted [omitted,rule]
#guard !accepted [rule,weaker]
#guard !accepted [rule,{parallel with proponent := "B"}]
#guard !accepted [rule,{parallel with pre := .clause "proof" (.slot (.proof {proof with bearer := "B"}))}]
#guard !accepted [rule,{parallel with pre := .clause "proof" (.both yes gate)}]
#guard !accepted [{rule with pre := .either marked yes}]
#guard accepted [{rule with pre := .clause "proof" (.either gate yes)}]
#guard !accepted [{rule with pre := .guarded ["answer"] marked yes}]
#guard !accepted [{rule with pre := .neg marked}]
#guard !accepted [{rule with pre := yes,exc := some marked}]
#guard !accepted [{rule with exc := some marked}]
#guard !accepted [{rule with requiredClauses := [(basis.primary,"proof")]}]
#guard !accepted [{rule with requiredClauses := [(standard,"missing")]}]
#guard !accepted [{rule with requiredClauses := rule.requiredClauses ++ rule.requiredClauses}]

#guard !(checkedRules [{
  lawPath := "test",title := "test",statuteId := "test"
  rules := [rule],stipulable := [standard]}]).isOk

-- A change of law on the same clock may change the test at the boundary.
private def change : Date := ⟨2026,1,1⟩
private def old := {rule with source := {rule.source with endDate := some change}}
private def newRule := {weaker with source := {rule.source with startDate := change}}
#guard accepted [old,newRule]
#guard !accepted [old,{newRule with anchor := "otherEvent"}]

private def adapter (clause : String) := {basis with
  references := [rule.id],mutatis := some ⟨rule.id,"adapted",clause,none⟩}
#guard accepted [rule,adapter "route"]
#guard !accepted [rule,adapter "proof"]

private def authority := {basis with primary := Judgment.revision rule.id "change"}
private def revised (patch : ConsequenceChange) := {rule with revisions := [{
  id := "change",priority := 1,authority := authority.id,consequence := patch}]}
#guard accepted [revised (.amend []),authority]
#guard !accepted [revised (.replace {primary := standard} none),authority]
#guard accepted [revised (.replace {primary := different} none),authority]
#guard ((Ports.exportRule [rule] rule).getObjVal? "requiredClauses").isOk
#guard !((Ports.exportRule [basis] basis).getObjVal? "requiredClauses").isOk

private def ctx : Context := ⟨"event","trial"⟩
private def record (value : Option (EpistemicStatus String)) : Case where
  timeline := ⟨change,fun _ => none⟩
  fact _ := none
  slot k := if k == proof.id || k == otherProof.id then value else none

private def bare (key : Judgment) : Argument := {id := "new",conclusion := key,inference := "argument"}
private def bareNetwork (key := standard) : Dispute := {arguments := [bare key],attacks := []}
private def alternate (v : Option (EpistemicStatus String)) (d := bareNetwork standard)
    (target := standard) (rules := [rule]) (date := change) (event : Option Date := none) : Except String (List Truth3) := do
  let c := {record v with timeline := ⟨date,fun k => if k == "finding" then event else none⟩}
  let w : Warrant := ⟨"new",basis.id,basis.primary,.supply target .literal .disadvantageous⟩
  let r ← resolveCase (laws (basis :: rules)) c ctx d [w]
  [EvalLayer.epistemic,.adjudicative,.pleadingClosure].mapM fun l => r.support l "new" target

private def low := some (EpistemicStatus.proved (Actor := String) .primaFacie)
private def insufficient := some [Truth3.tUnknown,.tFalse,.tFalse]
private def allTrue := some [Truth3.tTrue,.tTrue,.tTrue]

-- No evidence on the supplemental argument is not permission to skip
-- proof. Its ID differs from the party bearing the statutory risk.
#guard (alternate low).toOption == insufficient
#guard (alternate (some (.unproven "B" .highProbability))).toOption == insufficient
#guard (alternate none).toOption == some [.tUnknown,.tUnknown,.tUnknown]
#guard (alternate (some (.disproved .beyondReasonableDoubt))).toOption == some [.tFalse,.tFalse,.tFalse]
#guard (alternate (some (.proved .beyondReasonableDoubt))).toOption == allTrue
#guard (alternate low (bareNetwork different) different).toOption == allTrue
#guard (alternate low (rules := [old,newRule])).toOption == allTrue
#guard (alternate low (rules := [old,newRule]) (date := ⟨2025,12,31⟩)).toOption == insufficient
#guard (alternate low (rules := [newRule]) (date := ⟨2025,12,31⟩)).toOption.isNone
#guard (alternate low (rules := [renamed,rule])).toOption == insufficient
#guard (alternate low (rules := [rule,renamed])).toOption == insufficient

-- Only the full condition survives a frozen historical finding. The
-- deadline would already have passed if it were re-read at the cutoff.
private def past : Date := ⟨2025,6,1⟩
private def dated := {rule with
  establishedAt := some "finding"
  pre := .clause "proof" (.temporal (.dayLE .asOf (.fixed past)))}
#guard !accepted [{rule with establishedAt := some "finding"}]
#guard !accepted [dated,{dated with id := "other"}]
#guard (alternate none (rules := [dated]) (event := some past)).toOption == allTrue
#guard (alternate none (rules := [dated]) (event := some change)).toOption ==
  some [.tFalse,.tFalse,.tFalse]
#guard (alternate none (rules := [dated])).toOption == some [.tUnknown,.tUnknown,.tUnknown]
#guard CoreCond.readConjunct [false] (.cConst (.ok .tTrue)) == .cConst (.ok .tUnknown)

-- A separate exception excludes only the original path.
#guard (alternate (some (.proved .beyondReasonableDoubt))
  (rules := [{rule with pre := marked,exc := some yes}])).toOption == allTrue

private def cited (through : Bool) (threshold : Option ProofStandard) : Dispute :=
  let link := Judgment.institution "bridge" []
  let read := {bare standard with evidenceReferences := [.slot proof.id]}
  { arguments := if through then
      [{read with id := "bridge",conclusion := link},{bare standard with premises := [link]}] else [read]
    attacks := []
    burdens := [⟨ctx,.slot proof.id,"B",threshold⟩] }
#guard (alternate low (cited false none)).toOption == insufficient
#guard (alternate low (cited false (some .primaFacie))).toOption == insufficient
#guard (alternate low (cited true (some .primaFacie))).toOption == insufficient

-- Two descriptions of the same relationship share the requirement.
private def pay : Position := .claim "A" "B" {id := "pay"}
private def payment := {rule with
  primary := .position pay
  requiredClauses := [(.position pay.correlative,"proof")]}
#guard !accepted [payment,{omitted with primary := .position pay.correlative}]
#guard (alternate low (bareNetwork (.position pay.correlative)) (.position pay) [payment]).toOption ==
  insufficient

-- A bound conclusion and its question must refer to the same instance.
private def joined (contexts : List Grounding.Joint.Context) : Except String Bool := do
  let signature : Grounding.Signature := ⟨"proved",[⟨"task",.action⟩],by decide⟩
  let key := signature.template
  let localRule := {rule with primary := key, additional := [], requiredClauses := [(key,"proof")]}
  let family : Grounding.Joint.Family := {name := "example",identity := "task",rules := [rule.id]}
  let (packages,rows) ← Grounding.Joint.instantiate (laws [localRule]) [⟨"example",[signature]⟩] [family]
    (fun _ _ _ => .ok [contexts]) [⟨"example","one",[⟨"task",.action,"bound"⟩]⟩]
  let [copy] ← checkedRules packages | throw "expected one rule"
  let [row] := rows | throw "expected one row"
  let expected := ConditionExpr.slot (.proof {proof with id := row.observation proof.id})
  return copy.primary != key && copy.requiredClause copy.primary == some "proof" &&
    (copy.pre.conjunct "proof").map Prod.snd == some expected

#guard (joined [{}]).toOption == some true
#guard !(joined [{},{owners := [(proof.id,none)]}]).isOk

end LexKernel.RequiredClauseTests
