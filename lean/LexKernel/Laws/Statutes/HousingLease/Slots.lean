import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease

def HL_SLOT_6_3_MATERIAL_BREACH : Slot where
  id := "HL-SLOT-6-3-MATERIAL-BREACH"
  label := "임차인으로서의 의무를 현저히 위반한 경우"
  bearer := "landlord"

def HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE : Slot where
  id := "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"
  label := "임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우"
  bearer := "landlord"

def HL_SLOT_6_3_1_9_SERIOUS_REASON : Slot where
  id := "HL-SLOT-6_3-1-9-SERIOUS-REASON"
  label := "임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유"
  bearer := "landlord"

def HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY : Slot where
  id := "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY"
  label := "실거주 거절 후 제3자 임대에 대한 정당한 사유"
  bearer := "landlord"

def HL_SLOT_7_1_INAPPROPRIATE_RENT : Slot where
  id := "HL-SLOT-7-1-INAPPROPRIATE-RENT"
  label := "조세·공과금·경제사정 변동으로 약정 차임·보증금이 적절하지 아니하게 된 때"
  bearer := "$proponent"

end LexKernel.Laws.Statutes.HousingLease
