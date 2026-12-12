import LexKernel.NormativeIR.Grounding

namespace LexKernel.Laws.Statutes.RoadAct.Concepts
open Grounding

def decreePublished : Signature :=
  ⟨"road_decree_published",[⟨"decree",.action⟩],by decide⟩

def decreeInForce : Signature :=
  ⟨"road_decree_in_force",[⟨"decree",.action⟩],by decide⟩

def listedKind : Signature :=
  ⟨"road_listed_facility",[⟨"facility",.asset⟩,⟨"roadApplication",.action⟩],by decide⟩

def permitIssued : Signature :=
  ⟨"road_occupation_permit_issued",[⟨"roadAuthority",.party⟩,⟨"applicant",.party⟩,
    ⟨"facility",.asset⟩,⟨"roadApplication",.action⟩],by decide⟩

end LexKernel.Laws.Statutes.RoadAct.Concepts
