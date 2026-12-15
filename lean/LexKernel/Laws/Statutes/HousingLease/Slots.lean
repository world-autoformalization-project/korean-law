import LexKernel.NormativeIR.Rule

namespace LexKernel.Laws.Statutes.HousingLease

def residential := Slot.legal "HL-SLOT-2-RESIDENTIAL"
  "건물의 전부 또는 일부가 주거용이고 임차주택의 일부를 다른 용도로 사용하는 경우도 포함함"

def temporary := Slot.legal "HL-SLOT-11-TEMPORARY"
  "일시사용하기 위한 임대차임이 명백함"

def HL_SLOT_6_3_MATERIAL_BREACHFacts : Slot where
  id := "HL-SLOT-6-3-MATERIAL-BREACH-FACTS"
  label := "임차인의 의무 위반으로 주장된 행위 또는 부작위가 있었음"
  bearer := "landlord"

def HL_SLOT_6_3_MATERIAL_BREACH := Slot.legal "HL-SLOT-6-3-MATERIAL-BREACH-ASSESSMENT"
  "그 경위가 임차인으로서의 의무를 현저히 위반한 경우인가"

def dishonestLeaseFacts : Slot where
  id := "HL-SLOT-6_3-1-2-DISHONEST-LEASE-FACTS"
  label := "임차인이 해당 진술이나 행동을 통해 실제로 이 주택을 임차함"
  bearer := "landlord"

def dishonestLease := Slot.legal "HL-SLOT-6_3-1-2-DISHONEST-LEASE-ASSESSMENT"
  "그 방법이 거짓이나 그 밖의 부정한 방법에 해당하는가"

def adequateCompensationFacts : Slot where
  id := "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-FACTS"
  label := "서로 합의하여 임대인이 임차인에게 실제 보상을 제공함"
  bearer := "landlord"

def adequateCompensation := Slot.legal "HL-SLOT-6_3-1-3-ADEQUATE-COMPENSATION-ASSESSMENT"
  "그 보상이 상당한가"

def subleaseWithoutConsentFacts : Slot where
  id := "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-FACTS"
  label := "임차인이 제삼자에게 주택의 전부 또는 일부를 사용하게 한 경위와 동의에 관한 주장 사실이 있음"
  bearer := "landlord"

def subleaseWithoutConsent := Slot.legal "HL-SLOT-6_3-1-4-SUBLEASE-WITHOUT-CONSENT-ASSESSMENT"
  "그 사용관계가 임대인의 동의 없는 전대에 해당하는가"

def culpableDamageFacts : Slot where
  id := "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-FACTS"
  label := "임차인의 행동이나 부작위로 주택의 전부 또는 일부가 파손됨"
  bearer := "landlord"

def culpableDamage := Slot.legal "HL-SLOT-6_3-1-5-CULPABLE-DAMAGE-ASSESSMENT"
  "그 파손이 임차인의 고의 또는 중대한 과실로 인한 것인가"

def purposeDefeatedByLossFacts : Slot where
  id := "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-FACTS"
  label := "주택의 전부 또는 일부가 멸실됨"
  bearer := "landlord"

def purposeDefeatedByLoss := Slot.legal "HL-SLOT-6_3-1-6-PURPOSE-DEFEATED-BY-LOSS-ASSESSMENT"
  "그 멸실로 임대차의 목적을 달성할 수 없는가"

def recoveryForRebuildingFacts : Slot where
  id := "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-FACTS"
  label := "철거·재건축의 대상 범위와 사유를 뒷받침한다고 주장한 구체적 사정이 있음"
  bearer := "landlord"

def recoveryForRebuilding := Slot.legal "HL-SLOT-6_3-1-7-RECOVERY-FOR-REBUILDING-ASSESSMENT"
  "제7호 각 목 중 하나에 해당하여 전부 또는 대부분의 철거·재건축을 위한 점유 회복이 필요한가"

def HL_SLOT_6_3_1_8_ACTUAL_RESIDENCE : Slot where
  id := "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE"
  label := "임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우"
  bearer := "landlord"

def HL_SLOT_6_3_1_9_SERIOUS_REASONFacts : Slot where
  id := "HL-SLOT-6_3-1-9-SERIOUS-REASON-FACTS"
  label := "임차인의 행동이나 임대차 계속에 관해 주장된 사정이 있었음"
  bearer := "landlord"

def HL_SLOT_6_3_1_9_SERIOUS_REASON := Slot.legal "HL-SLOT-6_3-1-9-SERIOUS-REASON-ASSESSMENT"
  "임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유에 해당하는가"

def HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTYFacts : Slot where
  id := "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-FACTS"
  label := "실거주 거절 후 제삼자 임대의 원인으로 주장된 사정이 있었음"
  bearer := "landlord"

def HL_SLOT_6_3_5_JUST_CAUSE_THIRD_PARTY := Slot.legal "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY-ASSESSMENT"
  "그 사정이 제삼자 임대의 정당한 사유에 해당하는가"

def increaseJustifiedFacts : Slot where
  id := "HL-SLOT-7-1-INCREASE-FACTS"
  label := "증액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음"
  bearer := "landlord"

def increaseJustified := Slot.legal "HL-SLOT-7-1-INCREASE-ASSESSMENT"
  "그 변동으로 약정 차임 또는 보증금이 증액을 청구할 만큼 적절하지 아니하게 되었는가"

def reductionJustifiedFacts : Slot where
  id := "HL-SLOT-7-1-REDUCTION-FACTS"
  label := "감액 근거로 든 부담이나 경제사정의 변동과 약정액에 관한 사실이 있음"
  bearer := "tenant"

def reductionJustified := Slot.legal "HL-SLOT-7-1-REDUCTION-ASSESSMENT"
  "그 변동으로 약정 차임 또는 보증금이 감액을 청구할 만큼 적절하지 아니하게 되었는가"

def contraryClause := Slot.legal "HL-SLOT-10-CONTRARY"
  "이 약정에 적용되는 주택임대차보호법의 규정과 약정 내용이 충돌하는가"

def unfavorableClauseFacts : Slot where
  id := "HL-SLOT-10-UNFAVORABLE-FACTS"
  label := "해당 약정의 내용과 그에 따른 임차인의 부담이나 이익에 관한 주장 사실이 있음"
  bearer := "tenant"

def unfavorableClause := Slot.legal "HL-SLOT-10-UNFAVORABLE-ASSESSMENT"
  "그 약정은 임차인에게 불리한가"

end LexKernel.Laws.Statutes.HousingLease
