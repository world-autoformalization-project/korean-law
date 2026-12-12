import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CivilProcedureAct

def unavoidable : Slot :=
  ⟨"CIVPROC-173-UNAVOIDABLE","당사자가 책임질 수 없는 사유로 해당 불변기간을 지킬 수 없었음","cureApplicant",.highProbability⟩

def admissibleAppeal : Slot :=
  ⟨"CIVPROC-498-ADMISSIBLE","선고된 이 부분에 대한 상소가 적법함","appellant",.highProbability⟩
def operativePart : Slot :=
  ⟨"CIVPROC-216-OPERATIVE","후소에서 다투는 이 판단이 전소 주문에 포함됨","proponent",.highProbability⟩
def successor : Slot :=
  ⟨"CIVPROC-218-SUCCESSOR","효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당함","proponent",.highProbability⟩
def custodian : Slot :=
  ⟨"CIVPROC-218-HOLDER","효력 대상자가 당사자 또는 효력이 미치는 승계인을 위하여 이 청구의 목적물을 소지함","proponent",.highProbability⟩
def beneficiary : Slot :=
  ⟨"CIVPROC-218-BENEFICIARY","이 효력 대상자를 위하여 다른 사람이 원고나 피고가 된 경우임","proponent",.highProbability⟩
def sameIssue : Slot :=
  ⟨"CIVPROC-216-IDENTITY","해당 판단과 저촉되는 후소 쟁점이 동일한 대상과 기준시점의 권리관계에 관한 것임","proponent",.highProbability⟩

end LexKernel.Laws.Statutes.CivilProcedureAct
