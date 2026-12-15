import LexKernel.Laws.Statutes.CivilCode
import LexKernel.Laws.Statutes.CivilCode.Capacity
import LexKernel.Semantics.ArgumentAudit

/-! The Civil Code rules below are the actual authored declarations. All
    additional inferences, challenges and permissions are hypothetical test
    inputs. They neither amend the statute nor constitute legal authority. -/
namespace LexKernel.CapacityArgumentTests
open Semantics Semantics.Justification Semantics.StatutoryArguments
open Laws.Statutes.CivilCode

private def laws := [{statute with rules := capacityRules}]
private def ctx : Context := ⟨"minor consent","hearing"⟩
private def consent := RULE_CIVIL_5_1
private def ground := RULE_CIVIL_5_2
private def record : Case where
  timeline := ⟨⟨2026,6,1⟩,fun k =>
    if k == "civilActDate" then some ⟨2026,4,1⟩
    else if k == "cancellationReceiptDate" then some ⟨2026,5,1⟩ else none⟩
  fact k :=
    if k == "completedCivilAgeAtAct" then some (.number 18)
    else if ["validMarriageAsMinorByAct","representativeConsentAtAct","onlyAcquiresRights",
        "onlyReleasedFromDuty","dispositionPermissionAtAct"].contains k then some (.flag false)
    else none
  assessment k := if [capacityTrick.id,consentTrick.id,dispositionScope.id,inducedByFraud.id].contains k then
    some ⟨true,"민법 제6조·제17조·제110조","각 사례에서 해당 사실의 법적 평가를 긍정함"⟩ else none
  slot k := if [capacityTrickFacts.id,consentTrickFacts.id].contains k then
    some (.disproved .highProbability) else none

private def change (key : String) (v : Fact) :=
  {record with fact := fun k => if k == key then some v else record.fact k}

private def trick (s : Slot) (v : Option (EpistemicStatus String) := some (.proved .highProbability)) :=
  {record with slot := fun k => if k == s.id then v else record.slot k}

private def reason : Argument :=
  {id := "review", inference := "test challenge", conclusion := .institution "review_requested" []}
private def loop : Dispute :=
  {arguments := [reason], attacks := [⟨reason.id,.inference consent.id⟩]}
private def license : Warrant :=
  ⟨reason.id,ground.id,ground.primary,.challenge consent.id .literal .advantageous⟩

private def inspect (c : Case) (d := loop) (context := ctx) := do
  let r ← resolveCase laws c context d [license]
  return [← r.status .epistemic consent.id, ← r.support .epistemic ground.id ground.primary,
    ← r.status .epistemic reason.id]

-- §5(1) → §5(2) → objection ⊣ §5(1). The objection needs its own target.
#guard (inspect record).toOption == some [.tUnknown,.tUnknown,.tUnknown]
private def preferred := {loop with preferences := [⟨ctx,consent.id,reason.id,"test preference"⟩]}
#guard (inspect record preferred).toOption == some [.tTrue,.tTrue,.tTrue]
#guard (inspect record preferred ⟨ctx.issue,"appeal"⟩).toOption == some [.tUnknown,.tUnknown,.tUnknown]
#guard (inspect record {preferred with attacks := [⟨reason.id,.undercut consent.id⟩]}).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown]
#guard (inspect (change "representativeConsentAtAct" (.flag true))).toOption ==
  some [.tTrue,.tFalse,.tFalse]
private def permissionAtAct := change "dispositionPermissionAtAct" (.flag true)
private def permissionCase := {permissionAtAct with
  slot := fun k => if k == dispositionScopeFacts.id then some (.proved .highProbability) else record.slot k}
#guard (inspect permissionCase).toOption ==
  some [.tFalse,.tFalse,.tFalse]
#guard (inspect (change "validMarriageAsMinorByAct" (.flag true))).toOption ==
  some [.tFalse,.tFalse,.tFalse]
#guard (inspect (trick capacityTrickFacts)).toOption == some [.tTrue,.tFalse,.tFalse]
#guard (inspect (trick consentTrickFacts)).toOption == some [.tTrue,.tFalse,.tFalse]

-- §6 needs both the permission and a separate scope assessment. In the open
-- record a missing assessment remains unknown for the consent exception.
private def permissionCheck (c : Case) := do
  let r ← resolveCase laws c ctx {arguments := [], attacks := []}
  return [← r.status .epistemic RULE_CIVIL_6.id, ← r.status .adjudicative RULE_CIVIL_6.id,
    ← r.status .epistemic consent.id, ← r.status .pleadingClosure consent.id]
#guard (permissionCheck permissionCase).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse]
#guard (permissionCheck (trick dispositionScopeFacts)).toOption == some [.tFalse,.tFalse,.tTrue,.tTrue]
#guard (permissionCheck permissionAtAct).toOption == some [.tUnknown,.tUnknown,.tUnknown,.tUnknown]
#guard (permissionCheck {permissionAtAct with procedure := .openRecord}).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown,.tUnknown]
#guard (permissionCheck {permissionAtAct with slot :=
  (trick dispositionScopeFacts (some (.proved .primaFacie))).slot}).toOption ==
  some [.tUnknown,.tFalse,.tUnknown,.tTrue]

-- The same public §4 judgment has distinct edition-specific witnesses.
private def dated (date : Option Date) : Case :=
  {(change "completedCivilAgeAtAct" (.number 19)) with
    timeline := ⟨record.timeline.asOf, fun k => if k == "civilActDate" then date else none⟩}
private def majority (date : Date) (source : StatutoryRule) := do
  let r ← resolveCase laws (dated date) ctx {arguments := [reason], attacks := []}
    [⟨reason.id,source.id,source.primary,.read⟩]
  r.status .epistemic reason.id
#guard (majority ⟨2013,6,30⟩ RULE_CIVIL_4_1960).toOption == some .tFalse
#guard (majority ⟨2013,7,1⟩ RULE_CIVIL_4_2013).toOption == some .tTrue
#guard (majority ⟨2013,7,1⟩ RULE_CIVIL_4_1960).toOption.isNone
#guard (inspect (dated (some ⟨2013,6,30⟩))).toOption.isNone
#guard (inspect (dated none)).toOption == some [.tUnknown,.tUnknown,.tUnknown]
#guard (inspect (dated (some ⟨2026,6,2⟩))).toOption == some [.tFalse,.tFalse,.tFalse]

-- An independent argument can use a lower threshold. It cannot lower the
-- statutory slot threshold, replace a missing observation or set its bearer.
private def slotKey := EvidenceRef.slot capacityTrickFacts.id
private def weaker : Dispute := {
  arguments := [{reason with evidenceReferences := [slotKey]}], attacks := []
  burdens := [⟨ctx,slotKey,"thirdParty",some .primaFacie⟩] }
private def slotResult (c : Case) := do
  let r ← resolveCase laws c ctx weaker
  return [← r.status .epistemic reason.id, ← r.status .epistemic RULE_CIVIL_17_1.id,
    ← r.status .adjudicative RULE_CIVIL_17_1.id, ← r.status .adjudicative ground.id]
#guard (slotResult (trick capacityTrickFacts (some (.proved .primaFacie)))).toOption ==
  some [.tTrue,.tUnknown,.tFalse,.tTrue]
#guard (slotResult (trick capacityTrickFacts none)).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown,.tUnknown]
#guard (resolveCase laws record ctx {weaker with evidence := [(slotKey,.proved .highProbability)]}).toOption.isNone

-- Risk of an explicit supply permission. It authorizes a new public path
-- outside the scope of §17's rule-specific exclusion. It cannot revive the
-- excluded §5(2) path, even for a challenge depending on that exact path.
private def alternate := {reason with
  id := "alternative", inference := "hypothetical"
  conclusion := ground.primary}
private def extended := {loop with arguments := [alternate,reason]}
private def supply : Warrant := ⟨alternate.id,consent.id,consent.primary,.supply ground.primary .literal .advantageous⟩
private def bypass (s : Slot) := do
  let c := trick s
  let r ← resolveCase laws c ctx extended [license,supply]
  let p ← buildProgram laws c
  let native := p.historyDecision c
  return [← r.lookup .pleadingClosure ground.primary,
    ← r.support .pleadingClosure alternate.id ground.primary,
    ← r.support .pleadingClosure ground.id ground.primary,
    ← r.status .pleadingClosure reason.id,
    native.closure.judgmentTruth (p.historyLayer c .pleadingClosure) (p.keys.indexOf ground.primary)]
#guard (bypass capacityTrickFacts).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse]
#guard (bypass consentTrickFacts).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse]
#guard (resolveCase laws (trick capacityTrickFacts) ctx extended [license]).toOption.isNone
#guard (resolveCase laws record ctx extended [license,{supply with permission := .read}]).toOption.isNone

-- A third party with protection under §110(3) has no §109(2) path on
-- these facts. Even a successful fraud cancellation supplies neither
-- minority-based authority nor permission to attack the consent rule.
private def both := [{statute with rules := capacityRules ++ cancellationRules}]
private def fraud : Case := {
  record with
  fact := fun k =>
    if ["thirdPartyInduced","counterpartyKnewInducement","cancellerIsDeclarant",
        "cancellationPowerPreserved","cancellationDirectedToCounterparty",
        "civilCounterpartyDetermined"].contains k then some (.flag true)
    else if ["cancellerIsAgent","cancellerIsSuccessor"].contains k then some (.flag false)
    else record.fact k
  slot := fun k =>
    if [capacityTrickFacts.id,inducedByFraudFacts.id,thirdPartyFacts.id,inducementGoodFaith.id,
        mistakeGoodFaith.id].contains k then some (.proved .highProbability)
    else if k == materialMistakeFacts.id then some (.disproved .highProbability)
    else record.slot k
  assessment := fun k => if k == protectedThirdParty.id then
    some ⟨true,"민법 제110조 제3항","원행위에 기초한 후속 거래의 상대방을 보호 범위에 포함했다."⟩
    else record.assessment k }
private def readProtection (source : StatutoryRule) : Warrant :=
  ⟨reason.id,source.id,source.primary,.read⟩
private def protectedPath (source : StatutoryRule) := do
  let r ← resolveCase both fraud ctx {arguments := [reason],attacks := []} [readProtection source]
  return [← r.status .pleadingClosure reason.id, ← r.status .pleadingClosure ground.id,
    ← r.status .pleadingClosure RULE_CIVIL_141.id]
#guard (protectedPath RULE_CIVIL_110_3).toOption == some [.tTrue,.tFalse,.tTrue]
#guard (protectedPath RULE_CIVIL_109_2).toOption == some [.tFalse,.tFalse,.tTrue]
#guard (resolveCase both fraud ctx loop [readProtection RULE_CIVIL_110_3]).toOption.isNone
#guard (resolveCase both fraud ctx loop [{license with
  producer := RULE_CIVIL_110_3.id
  key := RULE_CIVIL_109_2.primary}]).toOption.isNone

-- Even an explicit alternative for the exact typed ground cannot impersonate
-- §5(2). Use same-day receipt so the authority and argument share one WFS.
private def typedAlternative := do
  let key := Concepts.groundKey .minor CIVIL_ART_5_2
  let c := {fraud with
    timeline := ⟨⟨2026,5,1⟩,fraud.timeline.event⟩
    slot := fun k => if [inducedByFraudFacts.id,inducedByDuressFacts.id].contains k then
      some (.disproved .highProbability) else fraud.slot k}
  let r ← resolveCase both c ctx {arguments := [{alternate with conclusion := key}],attacks := []}
    [{supply with permission := .supply key .literal .advantageous}]
  return [← r.lookup .pleadingClosure key, ← r.support .pleadingClosure ground.id key,
    ← r.status .pleadingClosure RULE_CIVIL_140.id, ← r.status .pleadingClosure RULE_CIVIL_142.id,
    ← r.status .pleadingClosure RULE_CIVIL_141.id]
#guard typedAlternative.toOption == some [.tTrue,.tFalse,.tFalse,.tFalse,.tFalse]

-- A named statutory path can itself read a public premise exposed to an
-- alternative producer. A final support check alone misses this dependence.
private def upstream : Argument := {alternate with conclusion := consent.primary}
private def upstreamWarrant : Warrant :=
  ⟨upstream.id,RULE_CIVIL_6.id,RULE_CIVIL_6.primary,.supply consent.primary .literal .advantageous⟩

private def checkUpstream : Option Bool := do
  let report ← (ArgumentAudit.auditCase laws permissionCase ctx
    {arguments := [upstream],attacks := []} [upstreamWarrant]).toOption
  let native ← report.support consent.id consent.primary
  let publicPremise ← report.lookup consent.primary
  let downstream ← report.support ground.id ground.primary
  let applied ← report.status ground.id
  return native.baseline == ⟨.tFalse,.tFalse,.tFalse⟩ && native.joined == native.baseline &&
    native.potentialArguments.isEmpty && publicPremise.changed .epistemic &&
    publicPremise.potentialArguments == [upstream.id] &&
    downstream.baseline == ⟨.tFalse,.tFalse,.tFalse⟩ &&
    downstream.joined == ⟨.tTrue,.tTrue,.tTrue⟩ &&
    downstream.potentialArguments == [upstream.id] && applied.changed .pleadingClosure &&
    (report.support upstream.id consent.primary).isNone && (report.lookup reason.conclusion).isNone
#guard checkUpstream == some true

-- A blocked attack is absent. A failed attacker can still be reachable.
private def auditAttack (c : Case) (d := loop) := do
  let report ← (ArgumentAudit.auditCase laws c ctx d [license]).toOption
  let row ← report.support consent.id consent.primary
  return (row.baseline.epistemic,row.joined.epistemic,row.potentialArguments)
#guard auditAttack record == some (.tTrue,.tUnknown,[reason.id])
#guard auditAttack record preferred == some (.tTrue,.tTrue,[])
#guard auditAttack (trick consentTrickFacts) == some (.tTrue,.tTrue,[reason.id])

-- A direct alternative remains outside §5(2)'s excluded path. Its public
-- conclusion is true only in the joint evaluation.
private def auditDirect : Option Bool := do
  let report ← (ArgumentAudit.auditCase laws (trick capacityTrickFacts) ctx
    {arguments := [alternate],attacks := []} [supply]).toOption
  let path ← report.support ground.id ground.primary
  let key ← report.lookup ground.primary
  return path.baseline.closure == .tFalse && !path.changed .pleadingClosure &&
    path.potentialArguments.isEmpty && key.changed .pleadingClosure &&
    key.potentialArguments == [alternate.id]
#guard auditDirect == some true

-- Evidence and procedure remain distinguishable in *both* evaluations.
private def layerAudit : Option Bool := do
  let c := trick capacityTrickFacts (some (.proved .primaFacie))
  let report ← (ArgumentAudit.auditCase laws c ctx weaker).toOption
  let path ← report.support ground.id ground.primary
  return path.baseline == ⟨.tUnknown,.tTrue,.tTrue⟩ && path.joined == path.baseline &&
    path.potentialArguments.isEmpty
#guard layerAudit == some true

private def exceptionAudit (procedure : Procedure) := do
  let c := {record with procedure, fact := fun k =>
    if k == "onlyAcquiresRights" then none else record.fact k}
  let report ← (ArgumentAudit.auditCase laws c ctx {arguments := [],attacks := []}).toOption
  let path ← report.support ground.id ground.primary
  return (path.baseline,path.joined)
#guard exceptionAudit .civilPleading == some (⟨.tUnknown,.tUnknown,.tTrue⟩,⟨.tUnknown,.tUnknown,.tTrue⟩)
#guard exceptionAudit .openRecord == some (⟨.tUnknown,.tUnknown,.tUnknown⟩,⟨.tUnknown,.tUnknown,.tUnknown⟩)
#guard (ArgumentAudit.auditCase laws record ctx loop []).toOption.isNone
#guard (ArgumentAudit.auditCase laws {record with stipulations := [(consent.primary,.tTrue)]}
  ctx loop [license]).toOption.isNone

end LexKernel.CapacityArgumentTests
