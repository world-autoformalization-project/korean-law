/**
 * 주택임대차보호법 Plane 1 빈 StatutorySlot 선언 (Zero Interpretive Leakage)
 * 해석 요소(Factor) 및 구체적 판단 기준은 Plane 2(InterpretivePlugin)에서만 구현한다.
 * v0.3: 미사용 유령 슬롯 `justCauseRenewalArt6_3` 제거 (제6조의3 제1항 단서 1~9호 한정열거 정합성 확보).
 */

import type { StatutorySlot } from "../../../domain/index.ts";

export const HOUSING_LEASE_SLOTS = Object.freeze({
  materialBreachArt6: Object.freeze({
    slotId: "HL-SLOT-6-3-MATERIAL-BREACH",
    label: "임차인으로서의 의무를 현저히 위반한 경우",
    slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
    sourceRecordId: "HL-ART-6-1-3",
    proofStandard: "highProbability",
  } satisfies StatutorySlot),

  actualResidenceArt6_3_8: Object.freeze({
    slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
    label: "임대인(직계존비속 포함)이 목적 주택에 실제 거주하려는 경우",
    slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
    sourceRecordId: "HL-ART-6_3-1-2",
    proofStandard: "highProbability",
  } satisfies StatutorySlot),

  seriousReasonArt6_3_9: Object.freeze({
    slotId: "HL-SLOT-6_3-1-9-SERIOUS-REASON",
    label: "임차인 의무의 현저한 위반 또는 임대차를 계속하기 어려운 중대한 사유",
    slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
    sourceRecordId: "HL-ART-6_3-1-2",
    proofStandard: "highProbability",
  } satisfies StatutorySlot),

  justCauseThirdPartyLeaseArt6_3_5: Object.freeze({
    slotId: "HL-SLOT-6_3-5-JUST-CAUSE-THIRD-PARTY",
    label: "실거주 거절 후 제3자 임대에 대한 정당한 사유",
    slotKind: { kind: "normativeSlot", burdenBearer: "landlord" },
    sourceRecordId: "HL-ART-6_3-5-6",
    proofStandard: "highProbability",
  } satisfies StatutorySlot),

  inappropriateRentArt7: Object.freeze({
    slotId: "HL-SLOT-7-1-INAPPROPRIATE-RENT",
    label: "조세·공과금·경제사정 변동으로 약정 차임·보증금이 적절하지 아니하게 된 때",
    slotKind: { kind: "empiricalSlot", unit: "economic_change_ratio" },
    sourceRecordId: "HL-ART-7-1-2",
    proofStandard: "highProbability",
  } satisfies StatutorySlot),
});
