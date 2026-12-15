import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.Administration.Judgments

def abroad := Slot.legal "AL-SLOT-5-RETRIAL"
  "이 제3자의 해당 재심청구가 국외에서의 청구에 해당함"

def related := Slot.legal "AL-SLOT-30-RELATED"
  "이 사건에 관하여 기속되는 다른 관계행정청임"

def overlapFacts : Slot :=
  ⟨"AL-SLOT-30-OVERLAP-FACTS","취소된 부분과 후속 처분의 해당 부분에서 공통으로 문제 된 행위·기간 등의 사실이 있음","applicant",.highProbability⟩

def overlap := Slot.legal "AL-SLOT-30-OVERLAP-ASSESSMENT"
  "이 부분의 처분 사유와 기간은 앞서 취소된 부분의 기초 사실과 중복되는가"

def inconsistent := Slot.legal "AL-SLOT-30-CONFLICT"
  "이 부분의 후속 처분이 주문과 그 전제가 된 위법사유에 관한 판단에 저촉됨"

def competence := Slot.legal "AL-SLOT-30-COMPETENCE"
  "이전 신청을 다시 처리할 권한이 해당 처분청에 있음"

def compliance := Slot.legal "AL-SLOT-30-COMPLIANCE"
  "이 재처분이 판결 취지에 부합함"

def injuredFacts : Slot :=
  ⟨"AL-SLOT-31-INJURY-FACTS","취소판결의 해당 부분으로 제삼자의 지위나 이익에 주장된 변화가 발생함","thirdParty",.highProbability⟩

def injured := Slot.legal "AL-SLOT-31-INJURY-ASSESSMENT"
  "그 변화가 이 제삼자의 권리 또는 이익의 침해에 해당하는가"

def excusedFacts : Slot :=
  ⟨"AL-SLOT-31-EXCUSE-FACTS","이 제삼자가 참가하지 못한 원인으로 주장된 사정이 있었음","thirdParty",.highProbability⟩

def excused := Slot.legal "AL-SLOT-31-EXCUSE-ASSESSMENT"
  "그 사정은 이 제삼자에게 책임 없는 사유인가"

def materialFacts : Slot :=
  ⟨"AL-SLOT-31-MATERIAL-FACTS","이 제삼자가 제시하려는 구체적인 공격 또는 방어방법의 내용에 관한 사실이 있음","thirdParty",.highProbability⟩

def material := Slot.legal "AL-SLOT-31-MATERIAL-ASSESSMENT"
  "그 방법이 판결 결과에 영향을 미칠 수 있는가"

end LexKernel.Laws.Statutes.Administration.Judgments
