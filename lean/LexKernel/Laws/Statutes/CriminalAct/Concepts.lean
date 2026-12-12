import LexKernel.NormativeIR.Grounding

/-! Each ground is specific to a defendant and the conduct charged. -/
namespace LexKernel.Laws.Statutes.CriminalAct.Concepts
open Grounding

private def offence (predicate : String) : Signature :=
  ⟨predicate,[⟨"defendant",.party⟩,⟨"chargedAct",.action⟩],by decide⟩

/-- One legal question per defendant, charged act and relevant element.
    A general exception to nonpunishment need not penalize negligence. -/
private def element (predicate : String) : Signature :=
  ⟨predicate,[⟨"defendant",.party⟩,⟨"chargedAct",.action⟩,⟨"offenceElement",.scope⟩],by decide⟩

def unawarenessException : Signature := element "ca_13_unawareness_exception"
def negligenceProvision : Signature := element "ca_14_negligence_penalty"

def underCriminalAge : Signature := offence "under_criminal_age"

def negligenceBasis : Signature := offence "negligence_special_basis"

def justifiedDefense : Signature := offence "justified_defense"

end LexKernel.Laws.Statutes.CriminalAct.Concepts
