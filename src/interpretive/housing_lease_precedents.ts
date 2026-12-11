/**
 * Plane 2 Reference InterpretivePlugin — Housing Lease Protection Act (주택임대차보호법)
 *
 * Strictly isolated inside `src/interpretive/` (ArchRule 5 firewall):
 * Plane 1 (`domain/`, `ports/`, `application/`, `laws/`) NEVER imports this module.
 * Instead, callers attach this plugin via `evaluatePackageWithPlugin` to resolve
 * Plane 1's empty `StatutorySlot`s using structured judicial factor models.
 */

import type { EpistemicStatus, FactMap, StatutorySlot } from "../domain/index.ts";
import type {
  InterpretiveOverlay,
  InterpretivePlugin,
  PrecedentFactor,
  SlotResolution,
} from "../ports/index.ts";

function resolveActualResidenceSlot(slot: StatutorySlot, facts: FactMap): SlotResolution | null {
  const hasConcretePlan = facts.landlordConcreteResidencePlan === true;
  const hasCircumstantialNeed =
    facts.workplaceOrSchoolProximity === true || facts.familyCareOrHealthNeed === true;
  const hasContradictoryListing = facts.listedPropertyForSaleOrNewLease === true;
  const hasPriorFalseRefusal = facts.priorFalseRefusalHistory === true;

  const hasAnyFactorInput =
    facts.landlordConcreteResidencePlan !== undefined ||
    facts.workplaceOrSchoolProximity !== undefined ||
    facts.familyCareOrHealthNeed !== undefined ||
    facts.listedPropertyForSaleOrNewLease !== undefined ||
    facts.priorFalseRefusalHistory !== undefined;

  if (!hasAnyFactorInput) return null;

  const factors: PrecedentFactor[] = [];
  if (hasConcretePlan) {
    factors.push({
      name: "구체적 입주·거주 계획 소명",
      polarity: "pro",
      citation: "대법원 2023. 12. 7. 선고 2022다279795 판결 취지(실거주 의사 진정성 종합판단)",
    });
  }
  if (hasCircumstantialNeed) {
    factors.push({
      name: "직장·통학·가족 돌봄 등 객관적 주거 필요성",
      polarity: "pro",
      citation: "대법원 2022다279795 판결(주거 상황·사회적 환경 종합고려)",
    });
  }
  if (hasContradictoryListing) {
    factors.push({
      name: "거절 통지 전후 제3자 매도·신규 임대 중개 의뢰 정황",
      polarity: "con",
      citation: "대법원 2022다279795 판결(실거주 의사 모순 정황)",
    });
  }
  if (hasPriorFalseRefusal) {
    factors.push({
      name: "동일 임대인의 과거 실거주 허위 거절 전력",
      polarity: "con",
      citation: "Plane 2 신빙성 감쇄 요소",
    });
  }

  const proCount = factors.filter((f) => f.polarity === "pro").length;
  const conCount = factors.filter((f) => f.polarity === "con").length;

  const resolvedStatus =
    conCount > 0
      ? ({ kind: "disproved", std: "highProbability", evidenceRef: "plane2:contradictory-factors" } as const)
      : proCount >= 2
        ? ({ kind: "proved", std: "highProbability", evidenceRef: "plane2:corroborated-residence-factors" } as const)
        : ({ kind: "unproven", burdenBearer: "landlord", std: "highProbability" } as const);

  return Object.freeze({
    slotId: slot.slotId,
    resolvedStatus,
    authority: "supremeCourtPanel",
    citations: Object.freeze(["대법원 2023. 12. 7. 선고 2022다279795 판결"]),
    evaluatedFactors: Object.freeze(factors),
    rationale:
      resolvedStatus.kind === "proved"
        ? "구체적 거주 계획과 객관적 주거 필요성이 모두 소명되고 모순 정황이 없어 실거주 의사 진정성 인정."
        : resolvedStatus.kind === "disproved"
          ? "실거주 의사와 모순되는 매도·임대 의뢰 또는 허위 거절 정황이 확인되어 실거주 사유 불인정."
          : "임대인의 주관적 의사 표명만으로는 고도의 개연성 기준에 미달하여 입증책임자(임대인) 불이익(Non Liquet) 귀결.",
  });
}

function resolveInappropriateRentSlot(slot: StatutorySlot, facts: FactMap): SlotResolution | null {
  const cpiChangePct = typeof facts.cpiOrTaxChangePct === "number" ? facts.cpiOrTaxChangePct : null;
  const marketDivergencePct =
    typeof facts.marketRentDivergencePct === "number" ? facts.marketRentDivergencePct : null;

  if (cpiChangePct === null && marketDivergencePct === null) return null;

  const significantChange =
    (cpiChangePct !== null && Math.abs(cpiChangePct) >= 3) ||
    (marketDivergencePct !== null && Math.abs(marketDivergencePct) >= 5);

  const resolvedStatus: EpistemicStatus = significantChange
    ? { kind: "proved", std: "highProbability", evidenceRef: "plane2:economic-change-threshold" }
    : { kind: "unproven", burdenBearer: "requestingParty", std: "highProbability" };

  return Object.freeze<SlotResolution>({
    slotId: slot.slotId,
    resolvedStatus,
    authority: "scholarlyDoctrine",
    citations: Object.freeze(["주택임대차보호법 제7조 경제사정 변동 기준(Plane 2 참조 플러그인)"]),
    rationale: significantChange
      ? "물가·조세 변동(>=3%) 또는 시세 괴리(>=5%)가 확인되어 차임·보증금 부적절성 요건 충족."
      : "유의미한 경제사정 변동 근거가 부족하여 증감 청구 당사자 입증 부족(Non Liquet).",
  });
}

export const housingLeasePrecedentPlugin: InterpretivePlugin = Object.freeze<InterpretivePlugin>({
  pluginId: "kr-housing-lease-precedents-v1",
  name: "대한민국 주택임대차보호법 판례·해석 참조 플러그인 (Plane 2)",
  targetLawSlug: "housing_lease",
  version: "0.4.0",
  resolveSlot(slot: StatutorySlot, facts: FactMap): SlotResolution | null {
    switch (slot.slotId) {
      case "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE":
        return resolveActualResidenceSlot(slot, facts);
      case "HL-SLOT-7-1-INAPPROPRIATE-RENT":
        return resolveInappropriateRentSlot(slot, facts);
      default:
        return null;
    }
  },
  overlays: Object.freeze<ReadonlyArray<InterpretiveOverlay>>([
    {
      overlayId: "OV-HL-6_3-1-ECONTRARIO",
      targetRuleId: "RULE-HL-6_3-1",
      op: "eContrario",
      direction: "advantageous",
      authority: "supremeCourtPanel",
      citation: "주택임대차보호법 제6조의3 제1항 단서 한정열거 구조",
      rationale: "한정열거(exhaustive)된 제1~9호 거절사유 외의 사유로는 계약갱신요구를 거절할 수 없음.",
    },
  ]),
});
