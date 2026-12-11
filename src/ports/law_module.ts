/**
 * Port: LawModule Contract (Open-Closed Principle)
 *
 * Every ported Korean law under `src/laws/<tier>/<law_slug>/index.ts` MUST export
 * a factory returning a `LawModule`. The Harness iterates over all registered
 * `LawModule`s without ANY law-specific hardcoding.
 */

import type {
  EventTimeline,
  FactMap,
  ProtocolModel,
  SlotInputMap,
  StatutePackage,
  StipulatedJudgmentInput,
  TemporalProtocolIR,
  Truth3,
} from "../domain/index.ts";

/**
 * v0.6 (P0-1): Declarative cross-backend conformance test vector verified simultaneously by
 * TypeScript (`evaluateRule`) and Lean 4 kernel (`LexKernel.Generated.Conformance`, `by decide`).
 */
export interface ConformanceExpectedOutcome {
  readonly epistemicTruth?: Truth3;
  readonly adjudicativeTruth?: Truth3;
  readonly burdenResolvedActive?: boolean;
}

export interface ConformanceTestVector {
  readonly vectorId: string;
  readonly ruleId: string;
  readonly description: string;
  readonly facts: FactMap;
  readonly slotInputs?: SlotInputMap;
  readonly timeline?: EventTimeline;
  readonly effectiveRuleIds?: ReadonlyArray<string>;
  readonly undecidedRuleIds?: ReadonlyArray<string>;
  /** v0.7 (S2): Canonical JudgmentKey truth assignments for single-rule conformance vectors */
  readonly judgmentTruths?: Readonly<Record<string, Truth3>>;
  /** Explicit semantic oracle asserted against TS `evaluateRule` before emitting Lean `by decide` proofs */
  readonly expected?: ConformanceExpectedOutcome;
}

/**
 * v0.7 (S6): Expected per-layer multi-rule & judgment truth oracle for `CoreProgram` conformance.
 */
export interface CoreProgramExpectedLayer {
  readonly rules?: Readonly<Record<string, Truth3>>;
  readonly judgments?: Readonly<Record<string, Truth3>>;
}

/**
 * v0.7 (S6): Multi-rule `CoreProgram` + AFT Judgment-WFS cross-backend conformance vector verified
 * simultaneously by TypeScript (`evaluatePackageDetailed` / `solveJudgmentWFS`) and Lean 4 kernel
 * (`LexKernel.Semantics.refEvalProgram`, `by decide`) across all 3 layers (L1/L2/L3).
 */
export interface CoreProgramConformanceVector {
  readonly vectorId: string;
  readonly description: string;
  /** Ordered subset of rule IDs from registered statutes forming the multi-rule `CoreProgram` slice */
  readonly ruleIds: ReadonlyArray<string>;
  readonly facts: FactMap;
  readonly slotInputs?: SlotInputMap;
  readonly timeline?: EventTimeline;
  readonly stipulatedJudgments?: ReadonlyArray<StipulatedJudgmentInput>;
  /** Explicit semantic oracles asserted against TS BEFORE emitting Lean `by decide` proofs */
  readonly expected?: {
    readonly epistemic?: CoreProgramExpectedLayer;
    readonly adjudicative?: CoreProgramExpectedLayer;
    readonly pleadingClosure?: CoreProgramExpectedLayer;
  };
}

export interface ScenarioCheckResult {
  readonly scenarioId: string;
  readonly description: string;
  readonly passed: boolean;
  readonly details?: unknown;
}

export interface ScenarioRunContext {
  readonly allPackages: ReadonlyArray<StatutePackage>;
}

export interface SemanticVerificationScenario {
  readonly id: string;
  readonly description: string;
  readonly run: (pkg: StatutePackage, ctx?: ScenarioRunContext) => ScenarioCheckResult;
}

export interface LeanHashBinding {
  /** Relative path under `lean/`, e.g. `LexKernel/HousingLease.lean` */
  readonly leanFile: string;
  /** Source text record ID whose SHA-256 hash MUST appear in the Lean file */
  readonly sourceRecordId: string;
}

export type LegalHierarchyTier =
  | "constitution"
  | "statutes"
  | "decrees"
  | "ministerial_rules"
  | "local_ordinances";

export interface LawModule {
  /** Hierarchical path under `src/laws/`, e.g. `statutes/housing_lease` or `decrees/housing_lease_decree` */
  readonly lawPath: `${LegalHierarchyTier}/${string}`;
  readonly tier: LegalHierarchyTier;
  readonly lawSlug: string;
  readonly pkg: StatutePackage;
  readonly protocols: ReadonlyArray<ProtocolModel<any>>;
  /** v0.3: Declarative TemporalProtocolIRs for zero-drift TS BFS + TLA+ codegen */
  readonly declarativeProtocols?: ReadonlyArray<TemporalProtocolIR>;
  readonly semanticScenarios: ReadonlyArray<SemanticVerificationScenario>;
  readonly leanHashBindings: ReadonlyArray<LeanHashBinding>;
  /** v0.6 (P0-1): Cross-backend conformance vectors verified by TS and Lean 4 kernel (`by decide`) */
  readonly conformanceVectors?: ReadonlyArray<ConformanceTestVector>;
  /** v0.7 (S6): Multi-rule `CoreProgram` + AFT Judgment-WFS conformance vectors (`TS ≡ Lean 4`) */
  readonly coreProgramConformanceVectors?: ReadonlyArray<CoreProgramConformanceVector>;
}
