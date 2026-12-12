import LexKernel.NormativeIR.Grounding

/-! Attendance, passage and rejection attach to the same assembly and motion. -/
namespace LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
open Grounding

private def vote (predicate : String) : Signature :=
  ⟨predicate,[⟨"assembly",.party⟩,⟨"motion",.action⟩],by decide⟩

def ordinaryQuorum : Signature := vote "assembly_ordinary_quorum"

def motionPassed : Signature := vote "assembly_motion_passed"

def motionRejectedOnTie : Signature := vote "assembly_motion_rejected_on_tie"

end LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
