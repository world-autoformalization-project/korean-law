import LexKernel.NormativeIR.Enactment
import LexKernel.Laws.Decrees.RoadActDecree
import LexKernel.Laws.Statutes.NationalAssemblyAct
import LexKernel.Laws.Statutes.AdministrativeLitigationAct
import LexKernel.Laws.Statutes.CivilProcedureAct

/-! The texts are registered editions. The acts assigned to these editions
    and the ordinary commencement route are hypothetical proceedings. -/
namespace LexKernel.Laws.RoadOccupation
open Enactment Statutes Constitution.RepublicOfKorea

def law : Measure :=
  ⟨⟨"road-bill"⟩,⟨2025,8,1⟩,RULE_KR_53_1.id,
    Constitution.RepublicOfKorea.Concepts.firstPublication.templatePosition "assembly",
    RULE_KR_53_1_PUBLISH.id,"billPromulgationDate",RULE_KR_53_7.id,
    Constitution.RepublicOfKorea.Concepts.promulgatedLawInForce,.enact RoadAct.statute⟩
def decree : Measure :=
  ⟨⟨"lamp-decree"⟩,⟨2026,9,18⟩,RoadAct.RULE_ROAD_61_3.id,
    RoadAct.decreePower.templatePosition "assembly",
    RoadAct.RULE_ROAD_61_3_ISSUE.id,"decreePublicationDate",RoadAct.RULE_ROAD_61_3_START.id,
    RoadAct.Concepts.decreeInForce,.enact Decrees.RoadActDecree.statute⟩

def plan (standing : List StatutePackage) : Plan where
  authorities := [Constitution.RepublicOfKorea.statute,NationalAssemblyAct.statute,PromulgationAct.statute]
  standing := standing
  measures := [decree,law]

private def supervision := [RULE_KR_65_1,RULE_KR_65_2,RULE_KR_65_2_EXERCISE,
  RULE_KR_65_3,RULE_KR_71,NationalAssemblyAct.RULE_NA_134_1,NationalAssemblyAct.RULE_NA_134_2]

def occupation : Enactment.Profile where
  name := "roadOccupation"
  plan := plan []
  proceedings := [
    (law.id, [RULE_KR_49_QUORUM,RULE_KR_49_PASS,RULE_KR_49_TIE] ++ legislationRules ++ supervision),
    (decree.id, [RULE_KR_75,PromulgationAct.RULE_PROM_13,RoadAct.RULE_ROAD_61_3,
      RoadAct.RULE_ROAD_61_3_ISSUE,RoadAct.RULE_ROAD_61_3_START] ++ supervision)]
  dispute := [Decrees.RoadActDecree.RULE_ROAD_DEC_55_1,RoadAct.RULE_ROAD_61_1,RoadAct.RULE_ROAD_61_1_PERMIT]

def reviewLaws := [AdministrativeBasicAct.statute,AdministrativeLitigationAct.statute,
  CivilProcedureAct.statute]

def review : Enactment.Profile :=
  {occupation with name := "roadOccupationReview", plan := plan reviewLaws
                   dispute := occupation.dispute ++ AdministrativeBasicAct.statute.rules ++
                     AdministrativeLitigationAct.statute.rules}

end LexKernel.Laws.RoadOccupation
