import LexKernel.NormativeIR.Grounding

/-! Each ground is specific to a defendant and the conduct charged. -/
namespace LexKernel.Laws.Statutes.CriminalAct.Concepts
open Grounding

private def offence (predicate : String) : Signature :=
  ⟨predicate,[⟨"defendant",.party⟩,⟨"chargedAct",.action⟩],by decide⟩

def underCriminalAge : Signature := offence "under_criminal_age"

def negligenceBasis : Signature := offence "negligence_special_basis"

def justifiedDefense : Signature := offence "justified_defense"

end LexKernel.Laws.Statutes.CriminalAct.Concepts
