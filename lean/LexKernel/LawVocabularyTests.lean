import LexKernel.Semantics.Compile
import LexKernel.Semantics.Selection
import LexKernel.Laws.Registry
import LexKernel.Semantics.Grounding

/-! Registered premises with explicit row scoping for a single WFS run.
    The test projections are not additional statutory declarations. -/
namespace LexKernel.LawVocabularyTests
open Grounding Laws.Statutes Laws.Constitution

-- The tenant claims enabling conduct from the landlord.
private def enablingDuty : Judgment :=
  .position (.duty "landlord" "tenant" {id := "enable_tenant_use_and_profit_from_leased_property"})
#guard CivilCode.RULE_CIVIL_618.primary.canonical == enablingDuty.canonical
#guard CivilCode.RULE_CIVIL_618.primary.canonical !=
  (Judgment.position (.duty "tenant" "landlord" {id := "enable_tenant_use_and_profit_from_leased_property"})).canonical
#guard CivilCode.RULE_CIVIL_618.additional == [CivilCode.Concepts.leaseFormed.template]

private def record : Case where
  timeline := ⟨⟨2026,5,2⟩,fun k =>
    if ["housingDeliveryDate","residentRegistrationDate","civilActDate"].contains k
      then some ⟨2026,5,1⟩ else none⟩
  fact k :=
    if k == "otherRow" then some (.flag false)
    else if ["thisRow","housingDelivered","residentRegistrationFiled","assemblyOrdinaryVote"].contains k
      then some (.flag true) else none
  assessment k := if k == CivilCode.materialMistake.id then
    some ⟨true,"민법 제109조","목적물의 동일성에 관한 착오로 가정"⟩ else none
  slot k :=
    if k == CivilCode.materialMistakeFacts.id then some (.proved .highProbability)
    else if k == CivilCode.grossNegligenceFacts.id then some (.disproved .highProbability)
    else none
  rosters := [("assemblyMembers",rosterOf [⟨"member","yes",.tTrue⟩] false)]

/-- Project one declared conclusion. The shared statutory condition holds
    in the record, but the evidence is applicable only to the first row.
    Read the public judgment, so a colliding second key will also read true. -/
private def pair (law : StatutoryRule) (s : Signature) (x y : Judgment) :
    Except String (List Truth3) := do
  unless law.conclusions.contains s.template do throw "undeclared relation"
  let row := fun (tag : String) (j : Judgment) =>
    {law with
      id := law.id ++ "/" ++ tag
      pre := .both law.pre (.fact tag "record applies to this row")
      primary := j, additional := []}
  -- Keep the declarations used by the housing scope guard in this miniature registry.
  let dependencies := if law.id == HousingLease.RULE_HL_3_1.id then
    [HousingLease.Scope.covered,HousingLease.Scope.excluded,CivilCode.RULE_CIVIL_618] else []
  let rules := [row "thisRow" x,row "otherRow" y] ++ dependencies
  let c := if law.roster.isSome then record else {record with rosters := []}
  let p ← buildProgram [{lawPath := "example",title := "example",statuteId := "example",rules}] c
  let r := (p.decideCase c).closure
  let read := fun j => r.ruleTruth (p.rules.length + p.keys.indexOf j)
  return [read x,read y]

private def separate := some [Truth3.tTrue,.tFalse]

-- The same tenant can have two contracts concerning the same house.
private def opposition := HousingLease.Concepts.opposingPower
private def perLease := opposition.within ⟨"lease",.contract⟩ (by decide)
private def lease (id : String) :=
  perLease.ground (⟨id⟩,⟨"same tenant"⟩,⟨"same house"⟩,())

#guard (pair HousingLease.RULE_HL_3_1 opposition (lease "one") (lease "two")).toOption == separate
#guard (pair HousingLease.RULE_HL_3_1 opposition (lease "one") (lease "one")).toOption ==
  some [.tTrue,.tTrue]

-- Agency and principal roles remain distinct even with the same entity ID.
private def received := CivilCode.Concepts.noticeReceived
private def attributed := CivilCode.Concepts.representedNotice
private def samePeople (role : String) :=
  [arg "civilAct" (⟨"transaction"⟩ : Entity .action),
   arg "counterparty" (⟨"other"⟩ : Entity .party),
   arg role (⟨"same person"⟩ : Entity .party)]
#guard (received.instantiate (samePeople "canceller")).toOption.isSome
#guard (received.instantiate (samePeople "declarant")).toOption.isNone
#guard (attributed.instantiate (samePeople "canceller")).toOption.isNone
#guard (attributed.instantiate (samePeople "declarant")).toOption.isSome
#guard (received.instantiate (samePeople "canceller")).toOption !=
  (attributed.instantiate (samePeople "declarant")).toOption

private def mistake := CivilCode.Concepts.mistakeGround
#guard (pair CivilCode.RULE_CIVIL_109_1 mistake
  (mistake.ground (⟨"one"⟩,())) (mistake.ground (⟨"two"⟩,()))).toOption == separate

-- Distinct motions at the same assembly and distinct branches of one estate.
private def quorum := RepublicOfKorea.Concepts.ordinaryQuorum
private def motion (id : String) := quorum.ground (⟨"assembly"⟩,⟨id⟩,())
#guard (pair RepublicOfKorea.RULE_KR_49_QUORUM quorum (motion "one") (motion "two")).toOption ==
  separate

private def limit := CivilCode.Concepts.branchLimit
private def withinEstate := limit.within ⟨"estate",.asset⟩ (by decide)
private def branch (id : String) :=
  withinEstate.ground (⟨"same estate"⟩,⟨"substitutes"⟩,⟨id⟩,())
#guard CivilCode.RULE_CIVIL_1010_1.primary == limit.template
#guard branch "one" != branch "two"

-- Both sides of a delegation use the same concept declaration.
#guard Laws.Decrees.HousingLeaseDecree.RULE_HL_DEC_11_2023.primary ==
  HousingLease.Concepts.decreeThresholdMet.template
#guard HousingLease.RULE_HL_8_1.additional.contains HousingLease.Concepts.superPriorityEligible.template
#guard CriminalAct.RULE_CA_9.additional.contains CriminalAct.Concepts.underCriminalAge.template
#guard CriminalProcedureAct.RULE_CPA_307_2.primary == CriminalProcedureAct.Concepts.chargedFactsEstablished.template

end LexKernel.LawVocabularyTests
