/**
 * Port: Plane 2 Interpretive Plugin Contract (Pluggable Jurisprudence Layer)
 *
 * Plane 1 (Core & Laws) NEVER imports Plane 2 (`src/interpretive/**`).
 * Instead, Plane 2 modules implement this Port to bind Supreme Court precedents,
 * factor lists, empirical ranges, or scholarly theories to Plane 1's empty `StatutorySlot`s
 * without modifying a single line of Plane 1 statutory code.
 *
 * v0.6 Overlap Pruning:
 *   Separates institutional provenance (`SourceTier`, WHO authored the citation) from
 *   epistemic justification (`ReasoningAuthority`, HOW the reasoning step is grounded)
 *   with ZERO overlapping tags, and enforces `ExecutionMode` (`strict` | `interpretive` | `exploratory`).
 */

import type {
  EffectDirection,
  EpistemicStatus,
  FactMap,
  InterpretiveOp,
  StatutorySlot,
} from "../domain/index.ts";

/**
 * Institutional provenance (WHO authored the source — strictly orthogonal to `ReasoningAuthority`).
 */
export type SourceTier =
  | "statute"              // 국회 제정 법률·명령 원문
  | "supremeCourtEnBanc"   // 대법원 전원합의체
  | "constitutionalCourt"  // 헌법재판소
  | "supremeCourtPanel"    // 대법원 소부
  | "lowerCourt"           // 하급심 법원
  | "agencyRuling"         // 법제처·행정 유권해석
  | "scholarlyCommentary"  // 학술 문헌·주석서
  | "pluginInternal";      // 플러그인 내부 모델링/휴리스틱 규칙

/**
 * Epistemic justification rank (HOW the reasoning step is grounded — strictly orthogonal to `SourceTier`).
 */
export type ReasoningAuthority =
  | "statutoryText"         // 법률 문언 자체의 논리적 귀결 (예: 한정열거 반대해석)
  | "judicialHolding"       // 판결의 직접 판시 사항 (ratio decidendi)
  | "judicialReasoning"     // 판결 이유 중 방론·보충적 판단 기준 (obiter dicta)
  | "scholarlyDoctrine"     // 출처가 명시된 학설·통설
  | "modelingAssumption"    // 형식화·모델링 과정의 명시적 전제
  | "experimentalHeuristic";// 실험적·임의적 점수화/임계값 휴리스틱

export const REASONING_AUTHORITY_RANK: Readonly<Record<ReasoningAuthority, number>> = Object.freeze({
  experimentalHeuristic: 1,
  modelingAssumption: 2,
  scholarlyDoctrine: 3,
  judicialReasoning: 4,
  judicialHolding: 5,
  statutoryText: 6,
});

export function minReasoningAuthority(
  a: ReasoningAuthority,
  b: ReasoningAuthority,
): ReasoningAuthority {
  return REASONING_AUTHORITY_RANK[a] <= REASONING_AUTHORITY_RANK[b] ? a : b;
}

/**
 * Canonical cross-axis compatibility matrix binding institutional provenance (`SourceTier`, WHO)
 * to admissible epistemic justification (`ReasoningAuthority`, HOW).
 * Single Source of Truth enforced uniformly across `SlotResolution`, `PluginSlotDeclaration`,
 * and `InterpretiveOverlay` to make cross-axis authority laundering structurally impossible.
 */
export const ALLOWED_AUTHORITIES_BY_SOURCE_TIER: Readonly<Record<SourceTier, ReadonlySet<ReasoningAuthority>>> =
  Object.freeze({
    statute: new Set<ReasoningAuthority>(["statutoryText"]),
    supremeCourtEnBanc: new Set<ReasoningAuthority>(["judicialHolding", "judicialReasoning"]),
    constitutionalCourt: new Set<ReasoningAuthority>(["judicialHolding", "judicialReasoning"]),
    supremeCourtPanel: new Set<ReasoningAuthority>(["judicialHolding", "judicialReasoning"]),
    lowerCourt: new Set<ReasoningAuthority>(["judicialHolding", "judicialReasoning"]),
    agencyRuling: new Set<ReasoningAuthority>(["scholarlyDoctrine", "modelingAssumption", "experimentalHeuristic"]),
    scholarlyCommentary: new Set<ReasoningAuthority>([
      "scholarlyDoctrine",
      "modelingAssumption",
      "experimentalHeuristic",
    ]),
    pluginInternal: new Set<ReasoningAuthority>(["modelingAssumption", "experimentalHeuristic"]),
  });

export function isSourceTierAuthorityCompatible(
  sourceTier: SourceTier,
  authority: ReasoningAuthority,
): boolean {
  return ALLOWED_AUTHORITIES_BY_SOURCE_TIER[sourceTier].has(authority);
}

export type AggregationMethod =
  | "directRule"            // 판례·법령이 직접 명시한 결정 규칙
  | "countScorecard"        // 긍정/부정 요소 개수 기반 휴리스틱 집계
  | "weightedThreshold"     // 가중치 합산 임계값 집계
  | "deterministicThreshold"// 임의 수치 임계값 비교 (예: CPI >= 3%)
  | "manualAdjudication";   // 법관/사용자 직접 판단 위임

/**
 * v0.6 (P1-6): Execution policy governing which Plane 2 `SlotResolution`s may affect inference.
 * Defaults to `"strict"` (fail-closed): inadmissible resolutions are downgraded to `"undecided"`.
 */
export type ExecutionMode = "strict" | "interpretive" | "exploratory";

export interface PrecedentFactor {
  readonly name: string;
  readonly polarity: "pro" | "con";
  readonly citation: string;
  /** Epistemic authority of this individual factor */
  readonly factorAuthority: ReasoningAuthority;
}

export interface SlotResolution {
  readonly slotId: string;
  readonly resolvedStatus: EpistemicStatus;
  /** Institutional provenance of the final aggregation/decision rule (orthogonal to `effectiveAuthority`) */
  readonly sourceTier: SourceTier;
  /** Epistemic authority of the underlying factors considered */
  readonly factorAuthority: ReasoningAuthority;
  /** Epistemic authority of the aggregation/threshold rule producing `resolvedStatus` */
  readonly aggregationAuthority: ReasoningAuthority;
  /** Effective reasoning authority ceiling (`<= min(factorAuthority, aggregationAuthority)`) */
  readonly effectiveAuthority: ReasoningAuthority;
  /** How factors/metrics were combined into `resolvedStatus` */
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
  readonly sourceTier: SourceTier;
  readonly reasoningAuthority: ReasoningAuthority;
  readonly citation: string;
  readonly rationale: string;
}

export interface PluginSlotDeclaration {
  readonly slotId: string;
  readonly sourceTier: SourceTier;
  readonly factorAuthority: ReasoningAuthority;
  readonly aggregationAuthority: ReasoningAuthority;
  readonly effectiveAuthority: ReasoningAuthority;
  readonly aggregationMethod: AggregationMethod;
  readonly citations: ReadonlyArray<string>;
}

export interface InterpretivePlugin {
  readonly pluginId: string;
  readonly name: string;
  readonly targetLawSlug: string;
  readonly version: string;
  readonly resolveSlot: (slot: StatutorySlot, facts: FactMap) => SlotResolution | null;
  readonly overlays: ReadonlyArray<InterpretiveOverlay>;
  /** Static metadata declarations for upfront authority-laundering audit */
  readonly slotDeclarations?: ReadonlyArray<PluginSlotDeclaration>;
}
