import LexKernel.Laws.RoadOccupation
import LexKernel.Laws.Statutes.ConstitutionalCourtAct
import LexKernel.Laws.Statutes.AdministrativeLitigationAct
import LexKernel.Laws.Statutes.CivilProcedureAct
import LexKernel.Laws.Joint
import LexKernel.Laws.Profiles
import LexKernel.Laws.Constitution.RepublicOfKorea
import LexKernel.Laws.Statutes.CriminalAct
import LexKernel.Laws.Statutes.NationalAssemblyAct
import LexKernel.Laws.Statutes.CriminalProcedureAct
import LexKernel.Laws.Statutes.CivilCode
import LexKernel.Laws.Statutes.HousingLease
import LexKernel.Laws.Decrees.HousingLeaseDecree

import LexKernel.Laws.Decrees.RoadActDecree

namespace LexKernel.Laws

def reviewPolicy : Cessation.Policy :=
  ⟨"constitutionalReview","reviewedNorm",Statutes.ConstitutionalCourtAct.cessation⟩

def enactments : List Enactment.Profile := [RoadOccupation.occupation,RoadOccupation.review]

def registry : List StatutePackage :=
  [Statutes.CivilCode.statute, Statutes.HousingLease.statute, Decrees.HousingLeaseDecree.statute, Statutes.CriminalAct.statute, Statutes.CriminalProcedureAct.statute, Statutes.ConstitutionalCourtAct.statute, Constitution.RepublicOfKorea.statute,
    Statutes.NationalAssemblyAct.statute, Statutes.CivilProcedureAct.statute, Statutes.PromulgationAct.statute, Statutes.RoadAct.statute,
    Decrees.RoadActDecree.statute, Statutes.AdministrativeBasicAct.statute,
    Statutes.AdministrativeLitigationAct.statute]

open Statutes.HousingLease Decrees.HousingLeaseDecree

theorem decree_authorized :
    Authorizes RULE_HL_8_1 RULE_HL_DEC_10_11_2023
      ⟨"RULE-HL-8-1", "smallTenantDeposit", "임차인 및 보증금 중 일정액의 범위와 기준"⟩ := by
  unfold Authorizes
  decide

theorem earlier_decree_authorized :
    Authorizes RULE_HL_8_1 RULE_HL_DEC_10_11_2021
      ⟨"RULE-HL-8-1", "smallTenantDeposit", "임차인 및 보증금 중 일정액의 범위와 기준"⟩ := by
  unfold Authorizes
  decide

end LexKernel.Laws
