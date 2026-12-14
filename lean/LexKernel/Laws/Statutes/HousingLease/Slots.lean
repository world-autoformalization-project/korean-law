import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease

def residential : Slot where
  id := "HL-SLOT-2-RESIDENTIAL"
  label := "건물의 전부 또는 일부가 주거용이고 임차주택의 일부를 다른 용도로 사용하는 경우도 포함함"
  bearer := "tenant"

def temporary : Slot where
  id := "HL-SLOT-11-TEMPORARY"
  label := "일시사용하기 위한 임대차임이 명백함"
  bearer := "landlord"

def HL_SLOT_6_3_MATERIAL_BREACH : Slot where
  id := "HL-SLOT-6-3-MATERIAL-BREACH"
  label := "임차인으로서의 의무를 현저히 위반한 경우"
  bearer := "landlord"

def dishonestLease : Slot where
  id := "HL-SLOT-6_3-1-2-DISHONEST-LEASE"
  label := "거짓이나 그 밖의 부정한 방법으로 임차함"
  bearer := "landlord"

def adequateCompensation : Slot where
  id := "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION"
  label := "서로 합의하여 임대인이 임차인에게 상당한 보상을 실제 제공함"
  bearer := "landlord"

def subleaseWithoutConsent : Slot where
  id := "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT"
  label := "임대인의 동의 없이 주택의 전부 또는 일부를 전대함"
  bearer := "landlord"

def culpableDamage : Slot where
  id := "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE"
  label := "임차인이 고의 또는 중대한 과실로 주택의 전부 또는 일부를 파손함"
  bearer := "landlord"

def purposeDefeatedByLoss : Slot where
  id := "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS"
  label := "주택의 전부 또는 일부가 멸실되어 임대차의 목적을 달성하지 못함"
  bearer := "landlord"

def recoveryForRebuilding : Slot where
  id := "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING"
  label := "제7호 각 목 중 하나에 따라 주택의 전부 또는 대부분의 철거·재건축을 위해 점유 회복이 필요함"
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

def increaseJustified : Slot where
  id := "HL-SLOT-7-1-INCREASE"
  label := "부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 낮아 증액이 필요함"
  bearer := "landlord"

def reductionJustified : Slot where
  id := "HL-SLOT-7-1-REDUCTION"
  label := "부담의 증감이나 경제사정의 변동으로 약정 차임·보증금이 지나치게 높아 감액이 필요함"
  bearer := "tenant"

def contraryClause := Slot.legal "HL-SLOT-10-CONTRARY"
  "이 약정에 적용되는 주택임대차보호법의 규정과 약정 내용이 충돌하는가"

def unfavorableClause : Slot where
  id := "HL-SLOT-10-UNFAVORABLE"
  label := "해당 약정이 임차인에게 불리함"
  bearer := "tenant"

end LexKernel.Laws.Statutes.HousingLease
