import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.CivilProcedureAct

def obstacle : Slot :=
  ⟨"CIVPROC-173-OBSTACLE","해당 장애 때문에 당사자가 기간 안에 이 소송행위를 할 수 없었음","cureApplicant",.highProbability⟩
def unavoidable := Slot.legal "CIVPROC-173-UNAVOIDABLE"
  "이 장애가 당사자에게 책임을 돌릴 수 없는 사유에 해당하는가"

def admissibleAppeal := Slot.legal "CIVPROC-498-ADMISSIBLE"
  "선고된 이 부분에 대한 상소제기가 적법한가"

def orderText : Slot :=
  ⟨"CIVPROC-216-ORDER-TEXT","전소 판결의 주문 문언이 확인됨","proponent",.highProbability⟩
def operativePart := Slot.legal "CIVPROC-216-OPERATIVE"
  "후소에서 다투는 이 판단이 전소 주문의 객관적 범위에 포함되는가"
def sameIssue := Slot.legal "CIVPROC-216-IDENTITY"
  "해당 판단과 저촉되는 후소 쟁점이 동일한 대상과 기준시점의 권리관계에 관한 것인가"

def successor := Slot.legal "CIVPROC-218-SUCCESSOR"
  "효력 대상자가 이 청구에 관하여 당사자의 승계인에 해당하는가"
def possession : Slot :=
  ⟨"CIVPROC-218-POSSESSION","효력 대상자가 이 청구의 목적물을 소지하고 있음","proponent",.highProbability⟩
def custodian := Slot.legal "CIVPROC-218-HOLDER"
  "이 소지는 당사자 또는 효력이 미치는 승계인을 위한 소지에 해당하는가"
def litigant : Slot :=
  ⟨"CIVPROC-218-LITIGANT","다른 사람이 이 사건의 원고 또는 피고로 소송을 수행함","proponent",.highProbability⟩
def beneficiary := Slot.legal "CIVPROC-218-BENEFICIARY"
  "그 소송수행이 이 효력 대상자를 위한 소송에 해당하는가"

end LexKernel.Laws.Statutes.CivilProcedureAct
