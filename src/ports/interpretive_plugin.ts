/**
 * Port: Plane 2 Interpretive Plugin Contract (Pluggable Jurisprudence Layer)
 *
 * Plane 1 (Core & Laws) NEVER imports Plane 2 (`src/interpretive/**`).
 * Instead, Plane 2 modules implement this Port to bind Supreme Court precedents,
 * Factor lists, empirical ranges, or scholarly theories to Plane 1's empty `StatutorySlot`s
 * without modifying a single line of Plane 1 statutory code.
 */

import type {
  EffectDirection,
  EpistemicStatus,
  FactMap,
  InterpretiveOp,
  StatutorySlot,
} from "../domain/index.ts";

/**
 * v0.5 (P0-3): Fine-grained epistemic provenance for Plane 2 reasoning steps.
 * Explicitly separates authoritative judicial holdings from modeling assumptions
 * and experimental aggregation heuristics (preventing authority laundering).
 */
export type ReasoningAuthority =
  | "statutoryText"         // 법률 문언 자체의 논리적 귀결 (예: 한정열거 반대해석)
  | "judicialHolding"       // 판결의 직접 판시 사항 (ratio decidendi)
  | "judicialReasoning"     // 판결 이유 중 방론·보충적 판단 기준 (obiter dicta)
  | "scholarlyDoctrine"     // 출처가 명시된 학설·통설
  | "modelingAssumption"    // 형식화·모델링 과정의 명시적 전제
  | "experimentalHeuristic";// 실험적·임의적 점수화/임계값 휴리스틱

export type AggregationMethod =
  | "directRule"            // 판례·법령이 직접 명시한 결정 규칙
  | "countScorecard"        // 긍정/부정 요소 개수 기반 휴리스틱 집계
  | "weightedThreshold"     // 가중치 합산 임계값 집계
  | "deterministicThreshold"// 임의 수치 임계값 비교 (예: CPI >= 3%)
  | "manualAdjudication";   // 법관/사용자 직접 판단 위임

export type InterpretiveAuthorityLevel =
  | "statutoryText"        // 법률 문언 구조
  | "supremeCourtEnBanc"   // 대법원 전원합의체
  | "supremeCourtPanel"    // 대법원 소부
  | "constitutionalCourt"  // 헌법재판소
  | "lowerCourt"           // 하급심
  | "agencyRuling"         // 법제처/행정 유권해석
  | "scholarlyDoctrine"    // 학설 (다수설/소수설)
  | "modelingAssumption"   // 모델링 전제
  | "experimentalHeuristic";// 실험적 휴리스틱

export interface PrecedentFactor {
  readonly name: string;
  readonly polarity: "pro" | "con";
  readonly citation: string;
  /** v0.5 (P0-3): Epistemic authority of this individual factor */
  readonly factorAuthority: ReasoningAuthority;
}

export interface SlotResolution {
  readonly slotId: string;
  readonly resolvedStatus: EpistemicStatus;
  /** Effective top-level authority of the final decision (cannot exceed `aggregationAuthority`) */
  readonly authority: InterpretiveAuthorityLevel;
  /** v0.5 (P0-3): Authority of the underlying factors considered */
  readonly factorAuthority: ReasoningAuthority;
  /** v0.5 (P0-3): Authority of the aggregation/threshold rule producing `resolvedStatus` */
  readonly aggregationAuthority: ReasoningAuthority;
  /** v0.5 (P0-3): How factors/metrics were combined into `resolvedStatus` */
  readonly aggregationMethod: AggregationMethod;
  readonly citations: ReadonlyArray<string>;
  readonly evaluatedFactors?: ReadonlyArray<PrecedentFactor>;
  readonly rationale: string;
  readonly heuristicWarning?: string;
}

export interface InterpretiveOverlay {
  readonly overlayId: string;
  readonly targetRuleId: string;
  readonly op: InterpretiveOp;
  readonly direction: EffectDirection;
  readonly authority: InterpretiveAuthorityLevel;
  readonly reasoningAuthority?: ReasoningAuthority;
  readonly citation: string;
  readonly rationale: string;
}

export interface PluginSlotDeclaration {
  readonly slotId: string;
  readonly factorAuthority: ReasoningAuthority;
  readonly aggregationAuthority: ReasoningAuthority;
  readonly aggregationMethod: AggregationMethod;
  readonly authority: InterpretiveAuthorityLevel;
  readonly citations: ReadonlyArray<string>;
}

export interface InterpretivePlugin {
  readonly pluginId: string;
  readonly name: string;
  readonly targetLawSlug: string;
  readonly version: string;
  readonly resolveSlot: (slot: StatutorySlot, facts: FactMap) => SlotResolution | null;
  readonly overlays: ReadonlyArray<InterpretiveOverlay>;
  /** v0.5 (P0-3): Optional static metadata declarations for upfront authority-laundering audit */
  readonly slotDeclarations?: ReadonlyArray<PluginSlotDeclaration>;
}
