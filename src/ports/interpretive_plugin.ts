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

export type InterpretiveAuthorityLevel =
  | "supremeCourtEnBanc" // 대법원 전원합의체
  | "supremeCourtPanel"  // 대법원 소부
  | "constitutionalCourt"// 헌법재판소
  | "lowerCourt"         // 하급심
  | "agencyRuling"       // 법제처/행정 유권해석
  | "scholarlyDoctrine"; // 학설 (다수설/소수설)

export interface PrecedentFactor {
  readonly name: string;
  readonly polarity: "pro" | "con";
  readonly citation: string;
}

export interface SlotResolution {
  readonly slotId: string;
  readonly resolvedStatus: EpistemicStatus;
  readonly authority: InterpretiveAuthorityLevel;
  readonly citations: ReadonlyArray<string>;
  readonly evaluatedFactors?: ReadonlyArray<PrecedentFactor>;
  readonly rationale: string;
}

export interface InterpretiveOverlay {
  readonly overlayId: string;
  readonly targetRuleId: string;
  readonly op: InterpretiveOp;
  readonly direction: EffectDirection;
  readonly authority: InterpretiveAuthorityLevel;
  readonly citation: string;
  readonly rationale: string;
}

export interface InterpretivePlugin {
  readonly pluginId: string;
  readonly name: string;
  readonly targetLawSlug: string;
  readonly version: string;
  readonly resolveSlot: (slot: StatutorySlot, facts: FactMap) => SlotResolution | null;
  readonly overlays: ReadonlyArray<InterpretiveOverlay>;
}
