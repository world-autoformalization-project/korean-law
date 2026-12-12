import LexKernel.NormativeIR.Profile

namespace LexKernel.Laws.Statutes.CivilProcedureAct.Concepts
open Grounding

def cure (name : String) : Signature :=
  ⟨name,[⟨"cureApplicant",.party⟩,⟨"missedAct",.action⟩],by decide⟩

def cureAvailable := cure "procedural_cure_available"
def cureStartReached := cure "procedural_cure_obstacle_ended"
def noCourtAdjustment := cure "procedural_cure_excludes_court_adjustment"
def cureTerms := [cureStartReached,cureAvailable,noCourtAdjustment]

private def instrument (name : String) : Signature :=
  ⟨name,[⟨"decision",.action⟩,⟨"claim",.right⟩],by decide⟩

private def person (name : String) : Signature :=
  ⟨name,[⟨"decision",.action⟩,⟨"claim",.right⟩,⟨"affected",.party⟩],by decide⟩

def finalityBar := instrument "civil_finality_bar"
def finalJudgment := instrument "civil_final_judgment"
def operativeScope := instrument "civil_operative_scope"
def setOffScope := instrument "civil_set_off_scope"
def setOffCovered := instrument "civil_set_off_portion_covered"
def presumedLater := person "civil_succession_presumed_later"
def reachesPerson := person "civil_effect_reaches_person"
def provisional := person "civil_provisional_timing_for_person"
def applyTiming := instrument "civil_provisional_timing"
def applyBeneficiary := instrument "civil_provisional_beneficiary"
def provisionallyCovered := person "civil_provisional_effect"
def binding := person "civil_res_judicata"

def profile : Profile := ⟨"civilJudgment",[finalityBar,finalJudgment,operativeScope,
  setOffScope,setOffCovered,presumedLater,reachesPerson,provisional,applyTiming,applyBeneficiary,
  provisionallyCovered,binding]⟩

end LexKernel.Laws.Statutes.CivilProcedureAct.Concepts
