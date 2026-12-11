/**
 * Domain Typed Judgment Algebra (v0.7 Pillar S2 — JudgmentKey / JudgmentSpec / JudgmentValue).
 *
 * Separates legal propositions (Judgments) from the statutory rules that derive them:
 *   1. `JudgmentKey`            — 5 orthogonal canonical identity keys (ZERO `ruleApplied` backdoor).
 *   2. `JudgmentConclusionSpec` — Static rule conclusion templates declared on `StatutoryRule.conclusions`.
 *   3. `JudgmentValue`          — AFT partial-information lattice values per `EvalLayer`.
 *   4. `DerivationRef`          — Lossless provenance chain preserving non-tainted statutory paths for ASPIC+.
 *
 * Pure Domain Module: ZERO I/O, ZERO `ports/` or `application/` imports (ArchRule 2).
 */

import type { ApproxBool, ApproxDate, ApproxInt, ApproxResult } from "./approx.ts";
import {
  canonicalActionKey,
  checkHohfeldContradiction,
  formatActionSpecText,
  getPositionAction,
  getPositionActors,
  type HohfeldPosition,
} from "./hohfeld.ts";
import type { LegalValidity } from "./non_boolean.ts";
import type { ValueExpr, ValueUnit } from "./value_expr.ts";

/** Epistemic justification rank (structurally identical to `ports/ReasoningAuthority`). */
export type JudgmentAuthority =
  | "statutoryText"
  | "judicialHolding"
  | "judicialReasoning"
  | "scholarlyDoctrine"
  | "modelingAssumption"
  | "experimentalHeuristic";

/** Parametric evaluation layer enforcing `epistemic ⊑_p adjudicative ⊑_p pleadingClosure`. */
export type EvalLayer = "epistemic" | "adjudicative" | "pleadingClosure";

/** Quantitative aggregation policy when multiple active rules derive the same `measure` JudgmentKey. */
export type MeasureAggregation = "uniqueOrPriority" | "capMin" | "floorMax" | "sum";

/**
 * 1) Canonical runtime Judgment identity key (5 orthogonal constructors, 1:1 with Lean `JudgmentKeyIR`).
 *    - `normValid`: Kelsenian validity of a norm (`normId`).
 *    - `institutionalFact`: Searle constitutive institutional fact ("X counts as Y", n-ary `args`).
 *    - `juralPosition`: Hohfeldian bilateral legal relation (Claim/Duty/Power/Immunity/etc.).
 *    - `actValidity`: Legal validity of a specific legal act/clause (`targetAct` — status lives in `JudgmentValue`).
 *    - `measure`: Quantitative statutory measure with explicit unit & aggregation policy.
 */
export type JudgmentKey =
  | { readonly kind: "normValid"; readonly normId: string }
  | {
      readonly kind: "institutionalFact";
      readonly predicateId: string;
      readonly args: ReadonlyArray<string>;
    }
  | {
      readonly kind: "juralPosition";
      readonly position: HohfeldPosition;
    }
  | {
      readonly kind: "actValidity";
      readonly targetAct: string;
    }
  | {
      readonly kind: "measure";
      readonly measureId: string;
      readonly args: ReadonlyArray<string>;
      readonly unit: ValueUnit;
      readonly aggregation: MeasureAggregation;
    };

/**
 * 2) Static rule conclusion template declared on `StatutoryRule.conclusions`.
 */
export type JudgmentConclusionSpec =
  | { readonly kind: "normValid"; readonly normId: string }
  | {
      readonly kind: "institutionalFact";
      readonly predicateId: string;
      readonly args: ReadonlyArray<string>;
    }
  | {
      readonly kind: "juralPosition";
      readonly position: HohfeldPosition;
    }
  | {
      readonly kind: "actValidity";
      readonly targetAct: string;
      readonly validity: LegalValidity;
    }
  | {
      readonly kind: "measure";
      readonly measureId: string;
      readonly args: ReadonlyArray<string>;
      readonly unit: ValueUnit;
      readonly aggregation: MeasureAggregation;
      readonly expr: ValueExpr;
      readonly label?: string;
    };

/**
 * 3) Runtime AFT lattice value of a Judgment at a given `EvalLayer`.
 */
export type JudgmentValue =
  | {
      readonly kind: "proposition";
      readonly value: ApproxResult<ApproxBool>;
    }
  | {
      readonly kind: "actValidity";
      readonly present: ApproxResult<ApproxBool>;
      readonly validities: ReadonlyArray<LegalValidity>;
      readonly conflicted: boolean;
      /** Possible validities contributed by `may \ must` (UNDECIDED) producers */
      readonly mayValidities?: ReadonlyArray<LegalValidity>;
      /** True when a `may` producer could introduce an incompatible validity alongside `must` or other `may` producers */
      readonly mayConflicted?: boolean;
    }
  | {
      readonly kind: "measure";
      readonly present: ApproxResult<ApproxBool>;
      readonly amount: ApproxResult<ApproxInt>;
      /** True when equal-priority active producers yield disjoint intervals under `uniqueOrPriority` */
      readonly conflicted?: boolean;
      /** True when a realizable equal-priority `may` producer could cause a disjoint conflict under `uniqueOrPriority` */
      readonly mayConflicted?: boolean;
    };

export const ALL_LEGAL_VALIDITY_KINDS: ReadonlyArray<LegalValidity["kind"]> = Object.freeze([
  "valid",
  "notInvalidated",
  "void",
  "voidable",
  "pendingVoid",
  "relativeValid",
  "unenforceable",
]);

export type DerivationDefeatStatus =
  | "active"
  | "undecided"
  | "excluded"
  | "rebutted"
  | "invalidated";

/**
 * 4) Lossless derivation provenance record (preserves alternative un-tainted statutory paths).
 */
export interface DerivationRef {
  readonly derivingRuleId: string;
  readonly premiseKeys: ReadonlyArray<string>;
  readonly assumptionIds: ReadonlyArray<string>;
  readonly authorityCeiling: JudgmentAuthority;
  readonly defeatStatus: DerivationDefeatStatus;
  /** Layer-stratified defeat status (`epistemic`, `adjudicative`, `pleadingClosure`) */
  readonly defeatStatusByLayer?: Readonly<Record<EvalLayer, DerivationDefeatStatus>>;
}

/**
 * Converged 3-layer state for a single `JudgmentKey`.
 */
export interface JudgmentState {
  readonly key: JudgmentKey;
  readonly canonicalKey: string;
  readonly epistemic: JudgmentValue;
  readonly adjudicative: JudgmentValue;
  readonly pleadingClosure: JudgmentValue;
  /** Optional AFT date interval from which this judgment takes effect (e.g., opposing power next-day 00:00) */
  readonly effectiveFrom?: ApproxDate;
  readonly derivations: ReadonlyArray<DerivationRef>;
  readonly rebuttedBy: ReadonlyArray<string>;
  readonly stipulated?: boolean;
}

/**
 * Caller-supplied stipulated Judgment (used when upstream raw facts are unavailable).
 * Subject to `canonicalVsCoarse` guard: if canonical upstream inputs exist, stipulation cannot bypass them.
 */
export interface StipulatedJudgmentInput {
  readonly key: JudgmentKey;
  readonly value: ApproxBool;
  readonly effectiveFrom?: ApproxDate;
  /** Canonical fact/event keys whose presence disables this coarse stipulation */
  readonly canonicalGuardKeys?: ReadonlyArray<string>;
  readonly rationale?: string;
}

export function normValidKey(normId: string): Extract<JudgmentKey, { readonly kind: "normValid" }> {
  return { kind: "normValid", normId };
}

export function institutionalFactKey(
  predicateId: string,
  args: ReadonlyArray<string> = [],
): Extract<JudgmentKey, { readonly kind: "institutionalFact" }> {
  return { kind: "institutionalFact", predicateId, args };
}

export function juralPositionKey(
  position: HohfeldPosition,
): Extract<JudgmentKey, { readonly kind: "juralPosition" }> {
  return { kind: "juralPosition", position };
}

export function actValidityKey(
  targetAct: string,
): Extract<JudgmentKey, { readonly kind: "actValidity" }> {
  return { kind: "actValidity", targetAct };
}

export function measureKey(
  measureId: string,
  args: ReadonlyArray<string>,
  unit: ValueUnit,
  aggregation: MeasureAggregation = "uniqueOrPriority",
): Extract<JudgmentKey, { readonly kind: "measure" }> {
  return { kind: "measure", measureId, args, unit, aggregation };
}

/** Extracts the canonical identity `JudgmentKey` from a static `JudgmentConclusionSpec`. */
export function conclusionSpecToKey(spec: JudgmentConclusionSpec): JudgmentKey {
  switch (spec.kind) {
    case "normValid":
      return { kind: "normValid", normId: spec.normId };
    case "institutionalFact":
      return { kind: "institutionalFact", predicateId: spec.predicateId, args: spec.args };
    case "juralPosition":
      return { kind: "juralPosition", position: spec.position };
    case "actValidity":
      return { kind: "actValidity", targetAct: spec.targetAct };
    case "measure":
      return {
        kind: "measure",
        measureId: spec.measureId,
        args: spec.args,
        unit: spec.unit,
        aggregation: spec.aggregation,
      };
  }
}

/** Deterministic canonical string identity for any `JudgmentKey` (map/set lookup key). */
export function canonicalJudgmentKey(key: JudgmentKey): string {
  switch (key.kind) {
    case "normValid":
      return `normValid:${key.normId}`;
    case "institutionalFact":
      return `institutionalFact:${key.predicateId}(${key.args.join(",")})`;
    case "juralPosition": {
      const actors = getPositionActors(key.position);
      const actKey = canonicalActionKey(getPositionAction(key.position), true);
      return `juralPosition:${key.position.kind}:${actors.primary}:${actors.counterparty}:${actKey}`;
    }
    case "actValidity":
      return `actValidity:${key.targetAct}`;
    case "measure":
      return `measure:${key.measureId}(${key.args.join(",")})[${key.unit}:${key.aggregation}]`;
  }
}

/**
 * Checks whether a `rebutTarget` defeats `conclusionKey`:
 *   - Exact canonical key match, OR
 *   - For `juralPosition`, Hohfeldian direct/correlative/deontic contradiction (`hohfeldOpposite`).
 */
export function judgmentKeyMatchesRebut(
  conclusionKey: JudgmentKey,
  rebutTarget: JudgmentKey,
): boolean {
  if (canonicalJudgmentKey(conclusionKey) === canonicalJudgmentKey(rebutTarget)) {
    return true;
  }
  if (conclusionKey.kind === "juralPosition" && rebutTarget.kind === "juralPosition") {
    return checkHohfeldContradiction(conclusionKey.position, rebutTarget.position) !== null;
  }
  return false;
}

/** Extracts the boolean presence projection (`ApproxResult<ApproxBool>`) from any `JudgmentValue`. */
export function judgmentValuePresence(val: JudgmentValue): ApproxResult<ApproxBool> {
  return val.kind === "proposition" ? val.value : val.present;
}

/** Human-readable Korean rendering of a `JudgmentKey` for back-translation & diagnostics. */
export function formatJudgmentKeyKo(key: JudgmentKey): string {
  switch (key.kind) {
    case "normValid":
      return `규범효력(${key.normId})`;
    case "institutionalFact":
      return `제도사실(${key.predicateId}${key.args.length > 0 ? `[${key.args.join(", ")}]` : ""})`;
    case "juralPosition": {
      const actors = getPositionActors(key.position);
      const actText = formatActionSpecText(getPositionAction(key.position));
      return `법률관계(${key.position.kind}: ${actors.primary}↔${actors.counterparty}, ${actText})`;
    }
    case "actValidity":
      return `행위효력(${key.targetAct})`;
    case "measure":
      return `정량지표(${key.measureId}[${key.args.join(", ")}], ${key.unit}, ${key.aggregation})`;
  }
}
