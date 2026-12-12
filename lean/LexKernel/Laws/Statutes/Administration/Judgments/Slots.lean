import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.Administration.Judgments

def abroad : Slot :=
  ⟨"AL-SLOT-5-RETRIAL","이 제3자의 해당 재심청구가 국외에서의 청구에 해당함","thirdParty",.highProbability⟩

def related : Slot :=
  ⟨"AL-SLOT-30-RELATED","이 사건에 관하여 기속되는 다른 관계행정청임","applicant",.highProbability⟩

def overlap : Slot :=
  ⟨"AL-SLOT-30-OVERLAP","후속 처분의 이 사유와 기간이 취소된 부분의 기초 사실과 중복됨","applicant",.highProbability⟩

def inconsistent : Slot :=
  ⟨"AL-SLOT-30-CONFLICT","이 부분의 후속 처분이 주문과 그 전제가 된 위법사유에 관한 판단에 저촉됨","applicant",.highProbability⟩

def competence : Slot :=
  ⟨"AL-SLOT-30-COMPETENCE","이전 신청을 다시 처리할 권한이 해당 처분청에 있음","agency",.highProbability⟩

def compliance : Slot :=
  ⟨"AL-SLOT-30-COMPLIANCE","이 재처분이 판결 취지에 부합함","agency",.highProbability⟩

def injured : Slot :=
  ⟨"AL-SLOT-31-INJURY","취소판결의 해당 부분으로 제3자의 권리 또는 이익이 침해됨","thirdParty",.highProbability⟩

def excused : Slot :=
  ⟨"AL-SLOT-31-EXCUSE","참가하지 못한 사유가 이 제3자에게 책임 없는 사유임","thirdParty",.highProbability⟩

def material : Slot :=
  ⟨"AL-SLOT-31-MATERIAL","제출하지 못한 공격 또는 방어방법이 판결 결과에 영향을 미칠 수 있음","thirdParty",.highProbability⟩

end LexKernel.Laws.Statutes.Administration.Judgments
