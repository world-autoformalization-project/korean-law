/**
 * Plane 2 Reference InterpretivePlugin — Housing Lease Protection Act (주택임대차보호법)
 *
 * Strictly isolated inside `src/interpretive/` (ArchRule 5 firewall):
 * Plane 1 (`domain/`, `ports/`, `application/`, `laws/`) NEVER imports this module.
 * Instead, callers attach this plugin via `evaluatePackageWithPlugin` to resolve
 * Plane 1's empty `StatutorySlot`s using structured judicial factor models.
 */

import type { EpistemicStatus, FactMap, StatutorySlot } from "../domain/index.ts";
import {
  minReasoningAuthority,
  type InterpretiveOverlay,
  type InterpretivePlugin,
  type PluginSlotDeclaration,
  type PrecedentFactor,
  type ReasoningAuthority,
  type SlotResolution,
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
      citation: "대법원 2023. 12. 7. 선고 2022다279795 판결(실거주 의사 형성 경위·이사 준비 등 종합 고려)",
      factorAuthority: "judicialHolding",
    });
  }
  if (hasCircumstantialNeed) {
    factors.push({
      name: "직장·통학·가족 돌봄 등 객관적 주거 필요성",
      polarity: "pro",
      citation: "대법원 2023. 12. 7. 선고 2022다279795 판결(임대인 및 가족의 주거 상황·직장·학교 등 종합 고려)",
      factorAuthority: "judicialHolding",
    });
  }
  if (hasContradictoryListing) {
    factors.push({
      name: "거절 통지 전후 제3자 매도·신규 임대 중개 의뢰 정황",
      polarity: "con",
      citation: "대법원 2023. 12. 7. 선고 2022다279795 판결(실거주 의사에 배치·모순되는 언동)",
      factorAuthority: "judicialHolding",
    });
  }
  if (hasPriorFalseRefusal) {
    factors.push({
      name: "동일 임대인의 과거 실거주 허위 거절 전력",
      polarity: "con",
      citation: "Plane 2 모델링 보조 신빙성 감쇄 요소 (2022다279795 직접 판시 아님)",
      factorAuthority: "modelingAssumption",
    });
  }

  const proCount = factors.filter((f) => f.polarity === "pro").length;
  const conCount = factors.filter((f) => f.polarity === "con").length;

  const resolvedStatus: EpistemicStatus =
    conCount > 0
      ? { kind: "disproved", std: "highProbability", evidenceRef: "plane2:heuristic-contradictory-factors" }
      : proCount >= 2
        ? { kind: "proved", std: "highProbability", evidenceRef: "plane2:heuristic-corroborated-factors" }
        : { kind: "unproven", burdenBearer: "landlord", std: "highProbability" };

  const effectiveFactorAuthority: ReasoningAuthority = factors.reduce<ReasoningAuthority>(
    (acc, f) => minReasoningAuthority(acc, f.factorAuthority),
    "judicialHolding",
  );

  return Object.freeze<SlotResolution>({
    slotId: slot.slotId,
    resolvedStatus,
    sourceTier: "pluginInternal",
    factorAuthority: effectiveFactorAuthority,
    aggregationAuthority: "experimentalHeuristic",
    effectiveAuthority: "experimentalHeuristic",
    aggregationMethod: "countScorecard",
    citations: Object.freeze(["대법원 2023. 12. 7. 선고 2022다279795 판결 (판단 요소 출처)"]),
    evaluatedFactors: Object.freeze(factors),
    heuristicWarning:
      "대법원 2022다279795 판결은 제반 사정의 종합적 고려와 임대인의 증명책임을 판시했을 뿐, '긍정 요소 >= 2 / 부정 요소 > 0' 자동 판정 규칙을 설정하지 않았습니다. 본 집계 결과는 experimentalHeuristic입니다.",
    rationale:
      resolvedStatus.kind === "proved"
        ? "[실험적 요소집계 휴리스틱] 대법원 2022다279795 판결의 긍정 판단 요소 2개 이상 확인 및 모순 요소 부재로 실거주 의사 증명 추정."
        : resolvedStatus.kind === "disproved"
          ? "[실험적 요소집계 휴리스틱] 실거주 의사와 모순되는 정황 또는 허위 거절 전력이 확인되어 실거주 사유 반증 처리."
          : "[실험적 요소집계 휴리스틱] 확인된 긍정 판단 요소가 기준 미만이어서 증명책임자(임대인) 불이익(Non Liquet) 귀결.",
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
    ? { kind: "proved", std: "highProbability", evidenceRef: "plane2:heuristic-economic-threshold" }
    : { kind: "unproven", burdenBearer: "$proponent", std: "highProbability" };

  return Object.freeze<SlotResolution>({
    slotId: slot.slotId,
    resolvedStatus,
    sourceTier: "pluginInternal",
    factorAuthority: "modelingAssumption",
    aggregationAuthority: "experimentalHeuristic",
    effectiveAuthority: "experimentalHeuristic",
    aggregationMethod: "deterministicThreshold",
    citations: Object.freeze(["주택임대차보호법 제7조 제1항 (Plane 2 실험적 수치 임계값 휴리스틱; 판례·학설 확정 수치 아님)"]),
    heuristicWarning:
      "물가·조세 3% 및 시세 괴리 5% 임계값은 판례나 통설이 확정한 기준이 아닌 Plane 2 참조용 experimentalHeuristic입니다.",
    rationale: significantChange
      ? "[실험적 임계값 휴리스틱] 물가·조세 변동(>=3%) 또는 시세 괴리(>=5%) 임계값 충족으로 부적절성 인정."
      : "[실험적 임계값 휴리스틱] 실험적 임계값 미달로 증감 청구 당사자 입증 부족(Non Liquet).",
  });
}

export const housingLeasePrecedentPlugin: InterpretivePlugin = Object.freeze<InterpretivePlugin>({
  pluginId: "kr-housing-lease-precedents-v1",
  name: "대한민국 주택임대차보호법 판례 요소·실험적 휴리스틱 참조 플러그인 (Plane 2)",
  targetLawSlug: "housing_lease",
  version: "0.5.0",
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
  slotDeclarations: Object.freeze<ReadonlyArray<PluginSlotDeclaration>>([
    {
      slotId: "HL-SLOT-6_3-1-8-ACTUAL-RESIDENCE",
      sourceTier: "pluginInternal",
      factorAuthority: "judicialHolding",
      aggregationAuthority: "experimentalHeuristic",
      effectiveAuthority: "experimentalHeuristic",
      aggregationMethod: "countScorecard",
      citations: Object.freeze(["대법원 2023. 12. 7. 선고 2022다279795 판결"]),
    },
    {
      slotId: "HL-SLOT-7-1-INAPPROPRIATE-RENT",
      sourceTier: "pluginInternal",
      factorAuthority: "modelingAssumption",
      aggregationAuthority: "experimentalHeuristic",
      effectiveAuthority: "experimentalHeuristic",
      aggregationMethod: "deterministicThreshold",
      citations: Object.freeze(["주택임대차보호법 제7조 제1항"]),
    },
  ]),
  overlays: Object.freeze<ReadonlyArray<InterpretiveOverlay>>([
    {
      overlayId: "OV-HL-6_3-1-ECONTRARIO",
      targetRuleId: "RULE-HL-6_3-1",
      op: "eContrario",
      direction: "advantageous",
      sourceTier: "statute",
      reasoningAuthority: "statutoryText",
      citation: "주택임대차보호법 제6조의3 제1항 단서 각 호 (한정열거 문언 구조)",
      rationale: "한정열거(exhaustive)된 제1~9호 거절사유 외의 사유로는 계약갱신요구를 거절할 수 없음.",
    },
  ]),
});
