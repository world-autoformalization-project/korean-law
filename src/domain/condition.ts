/**
 * Domain Condition Expression AST & Pure Evaluators.
 * v0.3: Supports `cmpExpr` (ValueExpr comparison), `temporal` (Civil Code Art. 157–161 & statutory windows),
 * and optional `clauseId` tagging for `MutatisMutandis.excludedClauses`.
 */

import {
  approxBoolAnd,
  approxBoolNot,
  approxBoolOr,
  approxDefinitelyErr,
  approxIntEq,
  approxIntGe,
  approxIntGt,
  approxIntLe,
  approxIntLt,
  approxIntNe,
  approxOk,
  type ApproxBool,
  type ApproxResult,
} from "./approx.ts";
import {
  canonicalJudgmentKey,
  type JudgmentKey,
} from "./judgment.ts";
import {
  getSlotBurdenBearer,
  isEpistemicStatus,
  resolveBurdenRoleFromProposition,
  resolveEpistemic3Val,
  resolveUnprovenUnderBurden,
  type BurdenOfProofSpec,
  type BurdenResolutionStep,
  type EpistemicStatus,
  type LegalValidity,
  type ProofStandard,
  type SlotInputMap,
  type StatutorySlot,
  type Truth3,
} from "./non_boolean.ts";
import {
  isNextDayZeroHourReached,
  isPeriodElapsedCivilCode,
  isWithinBackwardMonthWindow,
  type HolidayPredicate,
  type PeriodUnit,
} from "./temporal_calc.ts";
import {
  collectValueExprJudgmentRefs,
  collectValueExprLabels,
  collectValueExprParamKeys,
  collectValueExprRuleEffectiveRefs,
  collectValueExprSlotIds,
  collectValueExprTableRefs,
  evalValueExpr,
  evalValueExprApprox,
  type BiTemporalTable,
  type TableReferenceUsage,
  type ValueEvalResult,
  type ValueExpr,
} from "./value_expr.ts";
import {
  createEventTimeline,
  resolveAnchorDate,
  type EventTimeline,
  type IsoDate,
} from "./value_objects.ts";

export type FactValue = boolean | number | string | null | EpistemicStatus;
export type FactMap = Readonly<Record<string, FactValue>>;

export function k3Not(v: Truth3): Truth3 {
  if (v === "true") return "false";
  if (v === "false") return "true";
  return "unknown";
}

export function k3And(values: ReadonlyArray<Truth3>): Truth3 {
  let hasUnknown = false;
  for (const v of values) {
    if (v === "false") return "false";
    if (v === "unknown") hasUnknown = true;
  }
  return hasUnknown ? "unknown" : "true";
}

export function k3Or(values: ReadonlyArray<Truth3>): Truth3 {
  let hasUnknown = false;
  for (const v of values) {
    if (v === "true") return "true";
    if (v === "unknown") hasUnknown = true;
  }
  return hasUnknown ? "unknown" : "false";
}

export type Comparator = "<" | "<=" | ">" | ">=" | "==" | "!=";

export type TemporalConditionCheck =
  | {
      readonly kind: "nextDayZeroHourReached";
      readonly requiredEventKeys: ReadonlyArray<string>;
      /** Comparison reference event key (defaults to `timeline.asOf`) */
      readonly asOfEventKey?: string;
    }
  | {
      readonly kind: "periodElapsed";
      readonly fromEventKey: string;
      readonly amount: number;
      readonly unit: PeriodUnit;
      /** 민법 제157조: default true (초일 불산입) */
      readonly excludeStartDay?: boolean;
      /** 민법 제161조: default false */
      readonly adjustHoliday?: boolean;
      /** true이면 만료일 당일부터 경과로 인정, false(기본값)이면 만료일 종료(익일 0시) 이후 경과 */
      readonly inclusiveOfExpiryDay?: boolean;
      readonly asOfEventKey?: string;
    }
  | {
      readonly kind: "withinBackwardMonthWindow";
      readonly referenceExpiryEventKey: string;
      /** Event date being checked against the window (defaults to `timeline.asOf`) */
      readonly eventKey?: string;
      readonly startMonthsBefore: number;
      readonly endMonthsBefore: number;
    }
  | {
      readonly kind: "dateBefore" | "dateOnOrBefore" | "dateAfter" | "dateOnOrAfter";
      readonly leftEventKey: string;
      readonly rightEventKey: string;
    };

/**
 * v0.6 (P0-2) / v0.7 (S2): Explicit semantic dimension queried by legacy `op: "ruleEffective"`.
 *
 * @deprecated Prefer `op: "judgment"` with orthogonal `JudgmentKey` constructors:
 * - `"normValid"` -> `normValidKey(ruleId)`
 * - `"conditionsSatisfied"` -> Layer 1 (`epistemic`) judgment evaluation
 * - `"normAccepted"` / `"legalEffectObtained"` -> `institutionalFactKey`, `juralPositionKey`, `actValidityKey`, `measureKey`
 * Retained for backward-compatible legacy adapters and regression tests.
 */
export type NormDependency =
  | "normValid"
  | "conditionsSatisfied"
  | "procedurallyEstablished"
  | "normAccepted"
  | "legalEffectObtained";

export type ConditionExpr =
  | {
      readonly op: "fact";
      readonly key: string;
      readonly label: string;
      /** v0.4: Minimum statutory ProofStandard required when fact is supplied as `EpistemicStatus` */
      readonly requiredProofStandard?: ProofStandard;
      /** v0.5 (P1): Explicit per-occurrence burden-of-proof specification */
      readonly burdenOfProof?: BurdenOfProofSpec;
      readonly clauseId?: string;
    }
  | {
      readonly op: "slot";
      readonly slotId: string;
      readonly label: string;
      /** v0.5 (P1): Explicit per-occurrence burden-of-proof specification */
      readonly burdenOfProof?: BurdenOfProofSpec;
      readonly clauseId?: string;
    }
  | {
      /** @deprecated v0.7 (S2): Prefer `op: "judgment"` referencing a decoupled `JudgmentKey`. */
      readonly op: "ruleEffective";
      readonly ruleId: string;
      /** v0.6 (P0-2): Explicit semantic dependency dimension (defaults to `"normAccepted"`) */
      readonly dependency?: NormDependency;
      readonly label: string;
      readonly clauseId?: string;
    }
  | {
      /** v0.7 (S2): Typed Judgment premise decoupled from concrete producer rule IDs */
      readonly op: "judgment";
      readonly key: JudgmentKey;
      /**
       * Optional validity discriminator when querying an `actValidity` JudgmentKey
       * (e.g., `"valid"` vs `"void"`), preventing conflation of opposite validity statuses.
       */
      readonly expectedValidityKind?: LegalValidity["kind"];
      readonly label: string;
      readonly clauseId?: string;
    }
  | {
      readonly op: "cmp";
      readonly key: string;
      readonly comparator: Comparator;
      readonly value: number | string | boolean | null;
      readonly label: string;
      /** v0.5 (P1): Explicit per-occurrence burden-of-proof specification */
      readonly burdenOfProof?: BurdenOfProofSpec;
      readonly clauseId?: string;
    }
  | {
      readonly op: "cmpExpr";
      readonly left: ValueExpr;
      readonly comparator: Comparator;
      readonly right: ValueExpr;
      readonly label: string;
      readonly clauseId?: string;
    }
  | {
      readonly op: "temporal";
      readonly check: TemporalConditionCheck;
      readonly label: string;
      readonly clauseId?: string;
    }
  | {
      readonly op: "guardedFallback";
      /** Canonical precise condition (e.g., `temporal` calendar check or `cmpExpr` arithmetic check) */
      readonly primary: ConditionExpr;
      /** Canonical input keys (checked in both `FactMap` and `EventTimeline.events`); presence disables `fallback` */
      readonly canonicalKeys: ReadonlyArray<string>;
      /** Default `"anyPresentDisablesFallback"`: any canonical key present completely blocks `fallback` */
      readonly disablePolicy?: "anyPresentDisablesFallback" | "allPresentDisablesFallback";
      /** Coarse fallback condition evaluated ONLY when canonical inputs are absent */
      readonly fallback: ConditionExpr;
      readonly label: string;
      readonly clauseId?: string;
    }
  | { readonly op: "not"; readonly arg: ConditionExpr; readonly clauseId?: string }
  | { readonly op: "and"; readonly args: ReadonlyArray<ConditionExpr>; readonly clauseId?: string }
  | { readonly op: "or"; readonly args: ReadonlyArray<ConditionExpr>; readonly clauseId?: string };

export interface EvalConditionOptions {
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly isHoliday?: HolidayPredicate;
  /** v0.4: Set of upstream rule IDs currently `finalEffective` (WFS `IN`) for `op: "ruleEffective"` */
  readonly effectiveRuleIds?: ReadonlySet<string>;
  /** v0.5: Set of upstream rule IDs in WFS `UNDECIDED` (evaluate `ruleEffective` to `"unknown"`) */
  readonly undecidedRuleIds?: ReadonlySet<string>;
  /** v0.6 (P0-2): Per-rule 5-dimension `NormDependency` truths from converged WFS */
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.7 (S2): Per-JudgmentKey canonical truth map from converged Judgment-WFS */
  readonly judgmentTruths?: ReadonlyMap<string, Truth3>;
  /** v0.7 (S2): Per-`actValidity` canonical key truth map split by `LegalValidity["kind"]` */
  readonly actValidityTruths?: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
  /** v0.6 (P0-3): Pre-resolved rule parameters (including `preActivation.parameterMods`) */
  readonly resolvedParameters?: Readonly<Record<string, ValueEvalResult>>;
  /** v0.6: Optional raw slot inputs & slot declarations so epistemic `op: "slot"` enforces per-occurrence `burdenOfProof.standard` */
  readonly rawSlotInputs?: SlotInputMap;
  readonly slotsById?: ReadonlyMap<string, StatutorySlot>;
}

export interface LiteralOccurrence {
  readonly kind: "fact" | "slot";
  readonly id: string;
  readonly negated: boolean;
}

export function collectLiteralOccurrences(
  expr: ConditionExpr | undefined,
  negated: boolean = false,
  acc: LiteralOccurrence[] = [],
): LiteralOccurrence[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "fact":
      acc.push({ kind: "fact", id: expr.key, negated });
      return acc;
    case "slot":
      acc.push({ kind: "slot", id: expr.slotId, negated });
      return acc;
    case "not":
      return collectLiteralOccurrences(expr.arg, !negated, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectLiteralOccurrences(a, negated, acc);
      return acc;
    case "guardedFallback":
      collectLiteralOccurrences(expr.primary, negated, acc);
      collectLiteralOccurrences(expr.fallback, negated, acc);
      return acc;
    case "cmp":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export interface JudgmentOccurrence {
  readonly key: JudgmentKey;
  readonly canonicalKey: string;
  readonly negated: boolean;
  readonly expectedValidityKind?: LegalValidity["kind"];
}

export function collectJudgmentOccurrences(
  expr: ConditionExpr | undefined,
  negated: boolean = false,
  acc: JudgmentOccurrence[] = [],
): JudgmentOccurrence[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "judgment":
      acc.push({
        key: expr.key,
        canonicalKey: canonicalJudgmentKey(expr.key),
        negated,
        ...(expr.expectedValidityKind !== undefined
          ? { expectedValidityKind: expr.expectedValidityKind }
          : {}),
      });
      return acc;
    case "not":
      return collectJudgmentOccurrences(expr.arg, !negated, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectJudgmentOccurrences(a, negated, acc);
      return acc;
    case "guardedFallback":
      collectJudgmentOccurrences(expr.primary, negated, acc);
      collectJudgmentOccurrences(expr.fallback, negated, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
      return acc;
  }
}

export function collectJudgmentRefs(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "judgment":
      acc.add(canonicalJudgmentKey(expr.key));
      return acc;
    case "not":
      return collectJudgmentRefs(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectJudgmentRefs(a, acc);
      return acc;
    case "guardedFallback":
      collectJudgmentRefs(expr.primary, acc);
      collectJudgmentRefs(expr.fallback, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
      return acc;
  }
}

/** Collects `op: "judgment"` references nested inside any `cmpExpr` (`ValueExpr.if`). */
export function collectConditionValueExprJudgmentRefs(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "cmpExpr":
      collectValueExprJudgmentRefs(expr.left, acc);
      collectValueExprJudgmentRefs(expr.right, acc);
      return acc;
    case "not":
      return collectConditionValueExprJudgmentRefs(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionValueExprJudgmentRefs(a, acc);
      return acc;
    case "guardedFallback":
      collectConditionValueExprJudgmentRefs(expr.primary, acc);
      collectConditionValueExprJudgmentRefs(expr.fallback, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export interface RuleEffectiveOccurrence {
  readonly ruleId: string;
  readonly dependency: NormDependency;
  readonly negated: boolean;
}

export function collectRuleEffectiveOccurrences(
  expr: ConditionExpr | undefined,
  negated: boolean = false,
  acc: RuleEffectiveOccurrence[] = [],
): RuleEffectiveOccurrence[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "ruleEffective":
      acc.push({ ruleId: expr.ruleId, dependency: expr.dependency ?? "normAccepted", negated });
      return acc;
    case "not":
      return collectRuleEffectiveOccurrences(expr.arg, !negated, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectRuleEffectiveOccurrences(a, negated, acc);
      return acc;
    case "guardedFallback":
      collectRuleEffectiveOccurrences(expr.primary, negated, acc);
      collectRuleEffectiveOccurrences(expr.fallback, negated, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "cmpExpr":
    case "temporal":
    case "judgment":
      return acc;
  }
}

export function collectConditionParamKeys(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "cmpExpr":
      collectValueExprParamKeys(expr.left, acc);
      collectValueExprParamKeys(expr.right, acc);
      return acc;
    case "not":
      return collectConditionParamKeys(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionParamKeys(a, acc);
      return acc;
    case "guardedFallback":
      collectConditionParamKeys(expr.primary, acc);
      collectConditionParamKeys(expr.fallback, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export function collectRuleEffectiveRefs(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "ruleEffective":
      acc.add(expr.ruleId);
      return acc;
    case "not":
      return collectRuleEffectiveRefs(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectRuleEffectiveRefs(a, acc);
      return acc;
    case "guardedFallback":
      collectRuleEffectiveRefs(expr.primary, acc);
      collectRuleEffectiveRefs(expr.fallback, acc);
      return acc;
    case "cmpExpr":
      collectValueExprRuleEffectiveRefs(expr.left, acc);
      collectValueExprRuleEffectiveRefs(expr.right, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "judgment":
      return acc;
  }
}

export function isCanonicalInputPresent(
  key: string,
  facts: FactMap,
  timeline?: EventTimeline,
): boolean {
  return facts[key] !== undefined || timeline?.events[key] !== undefined;
}

export function isGuardedFallbackPrimaryActive(
  expr: Extract<ConditionExpr, { readonly op: "guardedFallback" }>,
  facts: FactMap,
  timeline?: EventTimeline,
): boolean {
  const policy = expr.disablePolicy ?? "anyPresentDisablesFallback";
  return policy === "allPresentDisablesFallback"
    ? expr.canonicalKeys.every((k) => isCanonicalInputPresent(k, facts, timeline))
    : expr.canonicalKeys.some((k) => isCanonicalInputPresent(k, facts, timeline));
}

export function collectMissingFactKeys(
  expr: ConditionExpr | undefined,
  facts: FactMap,
  timeline?: EventTimeline,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "fact":
    case "cmp":
      if (facts[expr.key] === undefined) acc.add(expr.key);
      return acc;
    case "not":
      return collectMissingFactKeys(expr.arg, facts, timeline, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectMissingFactKeys(a, facts, timeline, acc);
      return acc;
    case "guardedFallback": {
      const usePrimary = isGuardedFallbackPrimaryActive(expr, facts, timeline);
      return collectMissingFactKeys(usePrimary ? expr.primary : expr.fallback, facts, timeline, acc);
    }
    case "slot":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export function collectFactKeys(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "fact":
    case "cmp":
      acc.add(expr.key);
      return acc;
    case "not":
      return collectFactKeys(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectFactKeys(a, acc);
      return acc;
    case "guardedFallback":
      collectFactKeys(expr.primary, acc);
      collectFactKeys(expr.fallback, acc);
      return acc;
    case "slot":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export function collectSlotIds(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "slot":
      acc.add(expr.slotId);
      return acc;
    case "not":
      return collectSlotIds(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectSlotIds(a, acc);
      return acc;
    case "guardedFallback":
      collectSlotIds(expr.primary, acc);
      collectSlotIds(expr.fallback, acc);
      return acc;
    case "cmpExpr":
      collectValueExprSlotIds(expr.left, acc);
      collectValueExprSlotIds(expr.right, acc);
      return acc;
    case "fact":
    case "cmp":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export function collectConditionLabels(
  expr: ConditionExpr | undefined,
  acc: string[] = [],
): string[] {
  if (!expr) return acc;
  if ("label" in expr && expr.label) acc.push(expr.label);
  switch (expr.op) {
    case "not":
      return collectConditionLabels(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionLabels(a, acc);
      return acc;
    case "guardedFallback":
      collectConditionLabels(expr.primary, acc);
      collectConditionLabels(expr.fallback, acc);
      return acc;
    case "cmpExpr":
      collectValueExprLabels(expr.left, acc);
      collectValueExprLabels(expr.right, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

export function collectConditionTableRefs(
  expr: ConditionExpr | undefined,
  acc: TableReferenceUsage[] = [],
): TableReferenceUsage[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "not":
      return collectConditionTableRefs(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionTableRefs(a, acc);
      return acc;
    case "guardedFallback":
      collectConditionTableRefs(expr.primary, acc);
      collectConditionTableRefs(expr.fallback, acc);
      return acc;
    case "cmpExpr":
      collectValueExprTableRefs(expr.left, acc);
      collectValueExprTableRefs(expr.right, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
    case "judgment":
      return acc;
  }
}

/** Collects all matchable clause identifiers (explicit `clauseId`, `fact.key`, `slot.slotId`, `cmp.key`, `ruleEffective.ruleId`, `judgment` canonicalKey) */
export function collectConditionClauseTokens(
  expr: ConditionExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  if (expr.clauseId) acc.add(expr.clauseId);
  switch (expr.op) {
    case "fact":
      acc.add(expr.key);
      return acc;
    case "slot":
      acc.add(expr.slotId);
      return acc;
    case "ruleEffective":
      acc.add(expr.ruleId);
      return acc;
    case "judgment":
      acc.add(canonicalJudgmentKey(expr.key));
      return acc;
    case "cmp":
      acc.add(expr.key);
      return acc;
    case "not":
      return collectConditionClauseTokens(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionClauseTokens(a, acc);
      return acc;
    case "guardedFallback":
      collectConditionClauseTokens(expr.primary, acc);
      collectConditionClauseTokens(expr.fallback, acc);
      return acc;
    case "cmpExpr":
    case "temporal":
      return acc;
  }
}

function compareValues(
  left: number | string | boolean | null,
  comparator: Comparator,
  right: number | string | boolean | null,
): boolean | null {
  if (comparator === "==") return left === right;
  if (comparator === "!=") return left !== right;
  // Prevent JavaScript's implicit `null -> 0` coercion in relational comparisons
  if (left === null || right === null) return null;
  if (typeof left !== typeof right) return null;
  switch (comparator) {
    case "<":
      return left < right;
    case "<=":
      return left <= right;
    case ">":
      return left > right;
    case ">=":
      return left >= right;
  }
}

function resolveEventDateFromContext(
  key: string,
  facts: FactMap,
  timeline: EventTimeline,
): IsoDate | null {
  if (key === "asOf") return timeline.asOf;
  const fromTimeline = timeline.events[key];
  if (fromTimeline) return fromTimeline;
  const fromFacts = facts[key];
  if (typeof fromFacts === "string" && /^\d{4}-\d{2}-\d{2}$/.test(fromFacts)) {
    return fromFacts as IsoDate;
  }
  return null;
}

function evalTemporalCheck3Val(
  check: TemporalConditionCheck,
  facts: FactMap,
  options: EvalConditionOptions,
): Truth3 {
  const timeline = options.timeline ?? createEventTimeline("1970-01-01");
  switch (check.kind) {
    case "nextDayZeroHourReached": {
      const dates: IsoDate[] = [];
      for (const k of check.requiredEventKeys) {
        const dt = resolveEventDateFromContext(k, facts, timeline);
        if (!dt) return "unknown";
        dates.push(dt);
      }
      const refDate = check.asOfEventKey
        ? resolveEventDateFromContext(check.asOfEventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!refDate) return "unknown";
      return isNextDayZeroHourReached(dates, refDate) ? "true" : "false";
    }

    case "periodElapsed": {
      const fromDate = resolveEventDateFromContext(check.fromEventKey, facts, timeline);
      if (!fromDate) return "unknown";
      const asOfDate = check.asOfEventKey
        ? resolveEventDateFromContext(check.asOfEventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!asOfDate) return "unknown";
      return isPeriodElapsedCivilCode({
        startDate: fromDate,
        amount: check.amount,
        unit: check.unit,
        excludeStartDay: check.excludeStartDay ?? true,
        adjustHoliday: check.adjustHoliday ?? false,
        isHoliday: options.isHoliday,
        asOf: asOfDate,
        inclusiveOfExpiryDay: check.inclusiveOfExpiryDay ?? false,
      })
        ? "true"
        : "false";
    }

    case "withinBackwardMonthWindow": {
      const refExpiry = resolveEventDateFromContext(check.referenceExpiryEventKey, facts, timeline);
      if (!refExpiry) return "unknown";
      const evDate = check.eventKey
        ? resolveEventDateFromContext(check.eventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!evDate) return "unknown";
      return isWithinBackwardMonthWindow(
        evDate,
        refExpiry,
        check.startMonthsBefore,
        check.endMonthsBefore,
      )
        ? "true"
        : "false";
    }

    case "dateBefore":
    case "dateOnOrBefore":
    case "dateAfter":
    case "dateOnOrAfter": {
      const l = resolveEventDateFromContext(check.leftEventKey, facts, timeline);
      const r = resolveEventDateFromContext(check.rightEventKey, facts, timeline);
      if (!l || !r) return "unknown";
      switch (check.kind) {
        case "dateBefore":
          return l < r ? "true" : "false";
        case "dateOnOrBefore":
          return l <= r ? "true" : "false";
        case "dateAfter":
          return l > r ? "true" : "false";
        case "dateOnOrAfter":
          return l >= r ? "true" : "false";
      }
    }
  }
}

export type SlotAssignment3 = Readonly<Record<string, Truth3 | boolean>>;

export interface ConditionEvalDetailedResult {
  readonly truth: Truth3;
  /** Exact AFT orthogonal product value `P(Bool ⊎ {⊥_err})`, 1:1 with Lean `Approx.lean` (`abNot`/`abAnd`/`abOr`) */
  readonly approx?: ApproxResult<ApproxBool>;
  readonly unknownDependencies: ReadonlyArray<string>;
  readonly error?: string;
}

export function getConditionEvalApprox(res: ConditionEvalDetailedResult): ApproxResult<ApproxBool> {
  if (res.approx) return res.approx;
  if (res.error !== undefined) return approxDefinitelyErr([res.error]);
  return approxOk(res.truth);
}

function dedupeStrings(items: ReadonlyArray<string>): ReadonlyArray<string> {
  return items.length <= 1 ? items : [...new Set(items)];
}

/**
 * v0.6: Single canonical ProofStandard precedence across Epistemic K3, Adjudicative K3, and Lean 4.
 * Guarantees `evalEpistemic ⊑_info evalAdjudicative` unconditionally.
 */
export function getEffectiveProofStandard(
  expr: Extract<ConditionExpr, { readonly op: "fact" | "slot" | "cmp" }>,
  slot?: StatutorySlot,
): ProofStandard | undefined {
  if (expr.op === "fact") {
    return expr.burdenOfProof?.standard ?? expr.requiredProofStandard;
  }
  if (expr.op === "cmp") {
    return expr.burdenOfProof?.standard;
  }
  return expr.burdenOfProof?.standard ?? slot?.proofStandard;
}

function normalizeBearer(b: string | null | undefined): string | null {
  return b && b.trim().length > 0 ? b : null;
}

/**
 * v0.6: Canonical Non-Overlapping Burden Bearer Precedence (Static Statute > Caller Input):
 *   Tier 1 (Occurrence Spec): `expr.burdenOfProof.bearer`
 *   Tier 2 (Statutory Slot Definition): `slot.slotKind.burdenBearer` (for `normativeSlot`)
 *   Tier 3 (Caller Input Fallback): `inputBearer` ONLY when Tiers 1 & 2 are unspecified
 */
export function resolveCanonicalBurdenBearer(
  expr: Extract<ConditionExpr, { readonly op: "fact" | "slot" | "cmp" }>,
  slot: StatutorySlot | undefined,
  inputBearer?: string | null,
): string | null {
  const tier1 = normalizeBearer(expr.burdenOfProof?.bearer);
  if (tier1) return tier1;
  if (expr.op === "slot" && slot) {
    const tier2 = normalizeBearer(getSlotBurdenBearer(slot));
    if (tier2) return tier2;
  }
  return normalizeBearer(inputBearer);
}

/**
 * v0.5/v0.6: Non-mutating per-occurrence procedural burden-of-proof context.
 * Resolves explicit `unproven` facts/comparisons and `unproven`/under-proved slots
 * at the exact AST occurrence (`negatedInBranch`, `occurrencePath`) without mutating `FactMap`.
 * Omitted facts (`undefined`) and `"undecided"` slots ALWAYS stay `"unknown"` in Layer 1 & Layer 2.
 */
export interface ProceduralBurdenContext {
  readonly branch: "preconditions" | "exceptions";
  readonly proponentActor: string;
  readonly slotsById: ReadonlyMap<string, StatutorySlot>;
  readonly rawSlotInputs: SlotInputMap;
  /** Optional explicit boolean overrides for Cut-Set sensitivity sweeps */
  readonly slotOverride?: Readonly<Record<string, boolean>>;
  /** Optional audit trace collector */
  readonly trace?: BurdenResolutionStep[];
}

export type RuleEffectiveResolver = (
  ruleId: string,
  dependency: NormDependency,
  negContext: boolean,
) => ConditionEvalDetailedResult;

export type JudgmentResolver = (
  key: JudgmentKey,
  canonicalKey: string,
  negContext: boolean,
  expectedValidityKind?: LegalValidity["kind"],
) => ConditionEvalDetailedResult;

interface UnifiedEvalConfig {
  readonly mode: "epistemic" | "procedural";
  readonly proceduralCtx?: ProceduralBurdenContext;
  readonly resolveRuleEffective?: RuleEffectiveResolver;
  readonly resolveJudgment?: JudgmentResolver;
  readonly shortCircuit: boolean;
}

function defaultJudgmentResolver(
  key: JudgmentKey,
  canonicalKey: string,
  options: EvalConditionOptions,
  expectedValidityKind?: LegalValidity["kind"],
): ConditionEvalDetailedResult {
  if (key.kind === "actValidity" && expectedValidityKind !== undefined) {
    const byKindMap = options.actValidityTruths?.get(canonicalKey);
    const byKind = byKindMap?.[expectedValidityKind];
    if (byKind !== undefined) {
      return byKind === "unknown"
        ? { truth: "unknown", approx: approxOk("unknown"), unknownDependencies: [`judgment:${canonicalKey}:${expectedValidityKind}`] }
        : { truth: byKind, approx: approxOk(byKind), unknownDependencies: [] };
    }
    // If converged WFS evaluated this `actValidity` key and emitted no producer for `expectedValidityKind`, it is definitively `"false"`.
    if (byKindMap !== undefined || options.judgmentTruths?.has(canonicalKey)) {
      return { truth: "false", approx: approxOk("false"), unknownDependencies: [] };
    }
    return {
      truth: "unknown",
      approx: approxOk("unknown"),
      unknownDependencies: [`judgment:${canonicalKey}:${expectedValidityKind}`],
    };
  }
  const mapped = options.judgmentTruths?.get(canonicalKey);
  if (mapped !== undefined) {
    return mapped === "unknown"
      ? { truth: "unknown", approx: approxOk("unknown"), unknownDependencies: [`judgment:${canonicalKey}`] }
      : { truth: mapped, approx: approxOk(mapped), unknownDependencies: [] };
  }
  if (key.kind === "normValid") {
    const dep = options.ruleDependencyTruths?.get(key.normId)?.normValid;
    if (dep !== undefined) {
      return dep === "unknown"
        ? { truth: "unknown", approx: approxOk("unknown"), unknownDependencies: [`judgment:${canonicalKey}`] }
        : { truth: dep, approx: approxOk(dep), unknownDependencies: [] };
    }
  }
  return { truth: "unknown", approx: approxOk("unknown"), unknownDependencies: [`judgment:${canonicalKey}`] };
}

function defaultRuleEffectiveResolver(
  ruleId: string,
  dependency: NormDependency,
  options: EvalConditionOptions,
): ConditionEvalDetailedResult {
  const mapped = options.ruleDependencyTruths?.get(ruleId)?.[dependency];
  if (mapped !== undefined) {
    return mapped === "unknown"
      ? { truth: "unknown", unknownDependencies: [`rule:${ruleId}:${dependency}`] }
      : { truth: mapped, unknownDependencies: [] };
  }
  if (dependency === "normAccepted" || dependency === "legalEffectObtained") {
    if (options.undecidedRuleIds?.has(ruleId)) {
      return { truth: "unknown", unknownDependencies: [`rule:${ruleId}`] };
    }
    if (!options.effectiveRuleIds) {
      return { truth: "unknown", unknownDependencies: [`rule:${ruleId}`] };
    }
    return {
      truth: options.effectiveRuleIds.has(ruleId) ? "true" : "false",
      unknownDependencies: [],
    };
  }
  if (options.effectiveRuleIds?.has(ruleId)) {
    return { truth: "true", unknownDependencies: [] };
  }
  return { truth: "unknown", unknownDependencies: [`rule:${ruleId}:${dependency}`] };
}

function evalLeafUnified(
  expr: Extract<ConditionExpr, { readonly op: "fact" | "slot" | "cmp" }>,
  negatedInBranch: boolean,
  path: string,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  config: UnifiedEvalConfig,
  options: EvalConditionOptions,
): ConditionEvalDetailedResult {
  const pCtx = config.mode === "procedural" ? config.proceduralCtx : undefined;

  if (expr.op === "fact") {
    const raw = facts[expr.key];
    if (raw === undefined) {
      return { truth: "unknown", unknownDependencies: [expr.key] };
    }
    if (isEpistemicStatus(raw)) {
      const reqStd = getEffectiveProofStandard(expr);
      const t3 = resolveEpistemic3Val(raw, reqStd);
      if (t3 !== "unknown") {
        return { truth: t3, unknownDependencies: [] };
      }
      if (!pCtx) {
        return { truth: "unknown", unknownDependencies: [expr.key] };
      }
      const effectiveBearer = resolveCanonicalBurdenBearer(
        expr,
        undefined,
        raw.kind === "unproven" ? raw.burdenBearer : null,
      );
      const explicitRole = expr.burdenOfProof
        ? resolveBurdenRoleFromProposition(expr.burdenOfProof.role)
        : undefined;
      const resolvedTo = resolveUnprovenUnderBurden(
        effectiveBearer,
        pCtx.proponentActor,
        pCtx.branch,
        negatedInBranch,
        explicitRole,
      );
      if (pCtx.trace) {
        pCtx.trace.push(
          Object.freeze({
            targetId: expr.key,
            targetKind: "fact",
            burdenBearer: effectiveBearer,
            beneficiaryActor: pCtx.proponentActor,
            branch: pCtx.branch,
            negatedInBranch,
            resolvedTo,
            ...(expr.burdenOfProof ? { propositionRole: expr.burdenOfProof.role } : {}),
            occurrencePath: path,
            rationale:
              `Non Liquet on fact '${expr.key}'@${path}: burdenBearer='${effectiveBearer ?? "default"}' ` +
              `vs proponent='${pCtx.proponentActor}' (${pCtx.branch}, negated=${negatedInBranch}) -> ${resolvedTo}`,
          }),
        );
      }
      return { truth: resolvedTo ? "true" : "false", unknownDependencies: [] };
    }
    return { truth: Boolean(raw) ? "true" : "false", unknownDependencies: [] };
  }

  if (expr.op === "cmp") {
    const actual = facts[expr.key];
    if (actual === undefined) {
      return { truth: "unknown", unknownDependencies: [expr.key] };
    }
    if (isEpistemicStatus(actual)) {
      const reqStd = getEffectiveProofStandard(expr);
      const t3 = resolveEpistemic3Val(actual, reqStd);
      if (t3 === "unknown") {
        if (!pCtx) {
          return { truth: "unknown", unknownDependencies: [expr.key] };
        }
        const effectiveBearer = resolveCanonicalBurdenBearer(
          expr,
          undefined,
          actual.kind === "unproven" ? actual.burdenBearer : null,
        );
        const explicitRole = expr.burdenOfProof
          ? resolveBurdenRoleFromProposition(expr.burdenOfProof.role)
          : undefined;
        const resolvedTo = resolveUnprovenUnderBurden(
          effectiveBearer,
          pCtx.proponentActor,
          pCtx.branch,
          negatedInBranch,
          explicitRole,
        );
        if (pCtx.trace) {
          pCtx.trace.push(
            Object.freeze({
              targetId: expr.key,
              targetKind: "cmp",
              burdenBearer: effectiveBearer,
              beneficiaryActor: pCtx.proponentActor,
              branch: pCtx.branch,
              negatedInBranch,
              resolvedTo,
              ...(expr.burdenOfProof ? { propositionRole: expr.burdenOfProof.role } : {}),
              occurrencePath: path,
              rationale:
                `Non Liquet on cmp '${expr.key}'@${path}: burdenBearer='${effectiveBearer ?? "default"}' ` +
                `vs proponent='${pCtx.proponentActor}' (${pCtx.branch}, negated=${negatedInBranch}) -> ${resolvedTo}`,
            }),
          );
        }
        return { truth: resolvedTo ? "true" : "false", unknownDependencies: [] };
      }
      const cmpBool = compareValues(t3 === "true", expr.comparator, expr.value);
      if (cmpBool === null) {
        return {
          truth: "unknown",
          unknownDependencies: [expr.key],
          error: `INCOMPATIBLE_COMPARISON:${expr.key}`,
        };
      }
      return { truth: cmpBool ? "true" : "false", unknownDependencies: [] };
    }
    const cmpBool = compareValues(actual, expr.comparator, expr.value);
    if (cmpBool === null) {
      return {
        truth: "unknown",
        unknownDependencies: [expr.key],
        error: `INCOMPATIBLE_COMPARISON:${expr.key}`,
      };
    }
    return { truth: cmpBool ? "true" : "false", unknownDependencies: [] };
  }

  // expr.op === "slot"
  if (pCtx) {
    if (pCtx.slotOverride && pCtx.slotOverride[expr.slotId] !== undefined) {
      return { truth: pCtx.slotOverride[expr.slotId] ? "true" : "false", unknownDependencies: [] };
    }
    const slot = pCtx.slotsById.get(expr.slotId);
    const inp = pCtx.rawSlotInputs[expr.slotId] ?? "undecided";
    // v0.6: `"undecided"` slots ALWAYS remain `"unknown"` in both Epistemic (L1) and Adjudicative (L2),
    // matching omitted facts and ensuring ExecutionMode downgrades cannot silently resolve via burdenBearer!
    if (inp === "undecided") {
      return { truth: "unknown", unknownDependencies: [expr.slotId] };
    }
    const reqStd = getEffectiveProofStandard(expr, slot);
    const explicitRole = expr.burdenOfProof
      ? resolveBurdenRoleFromProposition(expr.burdenOfProof.role)
      : undefined;

    if (inp.kind === "unproven") {
      const effectiveBearer = resolveCanonicalBurdenBearer(expr, slot, inp.burdenBearer);
      const resolvedTo = resolveUnprovenUnderBurden(
        effectiveBearer,
        pCtx.proponentActor,
        pCtx.branch,
        negatedInBranch,
        explicitRole,
      );
      if (pCtx.trace) {
        pCtx.trace.push(
          Object.freeze({
            targetId: expr.slotId,
            targetKind: "slot",
            burdenBearer: effectiveBearer,
            beneficiaryActor: pCtx.proponentActor,
            branch: pCtx.branch,
            negatedInBranch,
            resolvedTo,
            ...(expr.burdenOfProof ? { propositionRole: expr.burdenOfProof.role } : {}),
            occurrencePath: path,
            rationale:
              `Non Liquet on slot '${expr.slotId}'@${path}: burdenBearer='${effectiveBearer ?? "default"}' ` +
              `vs proponent='${pCtx.proponentActor}' (${pCtx.branch}, negated=${negatedInBranch}) -> ${resolvedTo}`,
          }),
        );
      }
      return { truth: resolvedTo ? "true" : "false", unknownDependencies: [] };
    }

    const k3Val = resolveEpistemic3Val(inp, reqStd);
    if (k3Val === "unknown") {
      const effectiveBearer = resolveCanonicalBurdenBearer(expr, slot, null);
      const resolvedTo = resolveUnprovenUnderBurden(
        effectiveBearer,
        pCtx.proponentActor,
        pCtx.branch,
        negatedInBranch,
        explicitRole,
      );
      if (pCtx.trace) {
        pCtx.trace.push(
          Object.freeze({
            targetId: expr.slotId,
            targetKind: "slot",
            burdenBearer: effectiveBearer,
            beneficiaryActor: pCtx.proponentActor,
            branch: pCtx.branch,
            negatedInBranch,
            resolvedTo,
            ...(expr.burdenOfProof ? { propositionRole: expr.burdenOfProof.role } : {}),
            occurrencePath: path,
            rationale:
              `Insufficient ProofStandard on slot '${expr.slotId}'@${path} (required=${reqStd}) -> Non Liquet (${resolvedTo})`,
          }),
        );
      }
      return { truth: resolvedTo ? "true" : "false", unknownDependencies: [] };
    }
    return { truth: k3Val, unknownDependencies: [] };
  }

  // Epistemic mode slot lookup: consult rawSlotInputs + getEffectiveProofStandard(expr, slot) when provided
  // so per-occurrence `burdenOfProof.standard` aligns Layer 1 (Epistemic) with Layer 2 (Adjudicative) (`evalEpistemic ⊑_info evalAdjudicative`).
  if (options.rawSlotInputs && expr.slotId in options.rawSlotInputs) {
    const rawInp = options.rawSlotInputs[expr.slotId] ?? "undecided";
    if (rawInp === "undecided") {
      return { truth: "unknown", unknownDependencies: [expr.slotId] };
    }
    const slot = options.slotsById?.get(expr.slotId);
    const reqStd = getEffectiveProofStandard(expr, slot);
    const k3Val = resolveEpistemic3Val(rawInp, reqStd);
    return k3Val === "unknown"
      ? { truth: "unknown", unknownDependencies: [expr.slotId] }
      : { truth: k3Val, unknownDependencies: [] };
  }
  const s = slotAssignment[expr.slotId];
  if (s === undefined || s === "unknown") {
    return { truth: "unknown", unknownDependencies: [expr.slotId] };
  }
  const truth: Truth3 = typeof s === "boolean" ? (s ? "true" : "false") : s;
  return { truth, unknownDependencies: [] };
}

/**
 * v0.6: Single unified AST evaluator driving Epistemic (L1), Adjudicative (L2),
 * and Split-Polarity WFS (L3) evaluation with zero semantic drift across code paths.
 */
export function evalConditionCore(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions,
  config: UnifiedEvalConfig,
  negContext: boolean = false,
  path: string = "$",
): ConditionEvalDetailedResult {
  switch (expr.op) {
    case "fact":
    case "cmp":
    case "slot": {
      const negatedInBranch =
        config.proceduralCtx?.branch === "exceptions" ? !negContext : negContext;
      return evalLeafUnified(expr, negatedInBranch, path, facts, slotAssignment, config, options);
    }
    case "ruleEffective": {
      const dep = expr.dependency ?? "normAccepted";
      if (config.resolveRuleEffective) {
        return config.resolveRuleEffective(expr.ruleId, dep, negContext);
      }
      return defaultRuleEffectiveResolver(expr.ruleId, dep, options);
    }
    case "judgment": {
      const canonicalKey = canonicalJudgmentKey(expr.key);
      if (config.resolveJudgment) {
        return config.resolveJudgment(expr.key, canonicalKey, negContext, expr.expectedValidityKind);
      }
      return defaultJudgmentResolver(expr.key, canonicalKey, options, expr.expectedValidityKind);
    }
    case "cmpExpr": {
      const evalCtx = {
        facts,
        timeline: options.timeline,
        tables: options.tables,
        slotAssignment,
        isHoliday: options.isHoliday,
        effectiveRuleIds: options.effectiveRuleIds,
        undecidedRuleIds: options.undecidedRuleIds,
        ruleDependencyTruths: options.ruleDependencyTruths,
        judgmentTruths: options.judgmentTruths,
        actValidityTruths: options.actValidityTruths,
        resolvedParameters: options.resolvedParameters,
      };
      const leftApprox = evalValueExprApprox(expr.left, evalCtx);
      const rightApprox = evalValueExprApprox(expr.right, evalCtx);
      if (!leftApprox.hasFloat && !rightApprox.hasFloat) {
        let cmpApprox: ApproxResult<ApproxBool>;
        switch (expr.comparator) {
          case "<=":
            cmpApprox = approxIntLe(leftApprox.approx, rightApprox.approx);
            break;
          case "<":
            cmpApprox = approxIntLt(leftApprox.approx, rightApprox.approx);
            break;
          case ">=":
            cmpApprox = approxIntGe(leftApprox.approx, rightApprox.approx);
            break;
          case ">":
            cmpApprox = approxIntGt(leftApprox.approx, rightApprox.approx);
            break;
          case "==":
            cmpApprox = approxIntEq(leftApprox.approx, rightApprox.approx);
            break;
          case "!=":
            cmpApprox = approxIntNe(leftApprox.approx, rightApprox.approx);
            break;
        }
        const unknownDependencies = dedupeStrings([
          ...leftApprox.unknownDependencies,
          ...rightApprox.unknownDependencies,
        ]);
        if (cmpApprox.canErr) {
          const err = cmpApprox.errReasons?.[0] ?? leftApprox.error ?? rightApprox.error ?? "VALUE_EXPR_ERROR";
          return {
            truth: "unknown",
            approx: cmpApprox,
            unknownDependencies,
            error: err,
          };
        }
        const t: Truth3 = cmpApprox.val ?? "unknown";
        return {
          truth: t,
          approx: cmpApprox,
          unknownDependencies: t === "unknown" ? unknownDependencies : [],
        };
      }
      const leftRes = evalValueExpr(expr.left, evalCtx);
      const rightRes = evalValueExpr(expr.right, evalCtx);
      if (leftRes.status === "error" || rightRes.status === "error") {
        const err = leftRes.error ?? rightRes.error ?? "VALUE_EXPR_ERROR";
        return {
          truth: "unknown",
          approx: approxDefinitelyErr([err]),
          unknownDependencies: dedupeStrings([
            ...leftRes.unknownDependencies,
            ...rightRes.unknownDependencies,
          ]),
          error: err,
        };
      }
      if (
        leftRes.status !== "known" ||
        leftRes.value === null ||
        rightRes.status !== "known" ||
        rightRes.value === null
      ) {
        return {
          truth: "unknown",
          approx: approxOk("unknown"),
          unknownDependencies: dedupeStrings([
            ...leftRes.unknownDependencies,
            ...rightRes.unknownDependencies,
          ]),
        };
      }
      const cmpBool = compareValues(leftRes.value, expr.comparator, rightRes.value);
      if (cmpBool === null) {
        return {
          truth: "unknown",
          approx: approxDefinitelyErr(["INCOMPATIBLE_EXPR_COMPARISON"]),
          unknownDependencies: [],
          error: "INCOMPATIBLE_EXPR_COMPARISON",
        };
      }
      const t: Truth3 = cmpBool ? "true" : "false";
      return { truth: t, approx: approxOk(t), unknownDependencies: [] };
    }
    case "temporal": {
      const t3 = evalTemporalCheck3Val(expr.check, facts, options);
      return {
        truth: t3,
        approx: approxOk(t3),
        unknownDependencies: t3 === "unknown" ? [`temporal:${expr.check.kind}`] : [],
      };
    }
    case "guardedFallback": {
      const usePrimary = isGuardedFallbackPrimaryActive(expr, facts, options.timeline);
      return evalConditionCore(
        usePrimary ? expr.primary : expr.fallback,
        facts,
        slotAssignment,
        options,
        config,
        negContext,
        `${path}.${usePrimary ? "primary" : "fallback"}`,
      );
    }
    case "not": {
      const inner = evalConditionCore(
        expr.arg,
        facts,
        slotAssignment,
        options,
        config,
        !negContext,
        `${path}.not`,
      );
      const approx = approxBoolNot(getConditionEvalApprox(inner));
      return {
        truth: k3Not(inner.truth),
        approx,
        unknownDependencies: inner.unknownDependencies,
        ...(inner.error ? { error: inner.error } : {}),
      };
    }
    case "and": {
      const deps: string[] = [];
      let hasFalse = false;
      let hasUnknown = false;
      let firstErr: string | undefined;
      let accApprox: ApproxResult<ApproxBool> = approxOk("true");
      for (let idx = 0; idx < expr.args.length; idx++) {
        const res = evalConditionCore(
          expr.args[idx]!,
          facts,
          slotAssignment,
          options,
          config,
          negContext,
          `${path}.and[${idx}]`,
        );
        const childApprox = getConditionEvalApprox(res);
        accApprox = approxBoolAnd(accApprox, childApprox);
        if (res.truth === "false") {
          if (config.shortCircuit) {
            return { truth: "false", approx: approxOk("false"), unknownDependencies: [] };
          }
          hasFalse = true;
        } else if (res.truth === "unknown") {
          hasUnknown = true;
          deps.push(...res.unknownDependencies);
          if (!firstErr && res.error) firstErr = res.error;
        }
      }
      if (hasFalse) return { truth: "false", approx: accApprox, unknownDependencies: [] };
      return {
        truth: hasUnknown ? "unknown" : "true",
        approx: accApprox,
        unknownDependencies: hasUnknown ? dedupeStrings(deps) : [],
        ...(hasUnknown && firstErr ? { error: firstErr } : {}),
      };
    }
    case "or": {
      const deps: string[] = [];
      let hasTrue = false;
      let hasUnknown = false;
      let firstErr: string | undefined;
      let accApprox: ApproxResult<ApproxBool> = approxOk("false");
      for (let idx = 0; idx < expr.args.length; idx++) {
        const res = evalConditionCore(
          expr.args[idx]!,
          facts,
          slotAssignment,
          options,
          config,
          negContext,
          `${path}.or[${idx}]`,
        );
        const childApprox = getConditionEvalApprox(res);
        accApprox = approxBoolOr(accApprox, childApprox);
        if (res.truth === "true") {
          if (config.shortCircuit) {
            return { truth: "true", approx: approxOk("true"), unknownDependencies: [] };
          }
          hasTrue = true;
        } else if (res.truth === "unknown") {
          hasUnknown = true;
          deps.push(...res.unknownDependencies);
          if (!firstErr && res.error) firstErr = res.error;
        }
      }
      if (hasTrue) return { truth: "true", approx: accApprox, unknownDependencies: [] };
      return {
        truth: hasUnknown ? "unknown" : "false",
        approx: accApprox,
        unknownDependencies: hasUnknown ? dedupeStrings(deps) : [],
        ...(hasUnknown && firstErr ? { error: firstErr } : {}),
      };
    }
  }
}

/**
 * Detailed Kleene 3-valued (K3) Epistemic Condition Expression Evaluator (Layer 1).
 */
export function evalConditionExpr3ValDetailed(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): ConditionEvalDetailedResult {
  return evalConditionCore(expr, facts, slotAssignment, options, {
    mode: "epistemic",
    shortCircuit: true,
  });
}

/**
 * Exact AFT `ApproxResult<ApproxBool>` Epistemic Condition Expression Evaluator (Layer 1),
 * preserving `canErr` across Kleene strict-false conjunction & strict-true disjunction
 * 1:1 with `lean/LexKernel/Semantics/Approx.lean` (`abNot`/`abAnd`/`abOr`).
 */
export function evalConditionExprApprox(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): ApproxResult<ApproxBool> {
  const res = evalConditionCore(expr, facts, slotAssignment, options, {
    mode: "epistemic",
    shortCircuit: false,
  });
  return getConditionEvalApprox(res);
}

/**
 * Evaluates a `ConditionExpr` with per-occurrence non-mutating procedural burden resolution (Layer 2 Adjudicative).
 * Never mutates `facts`, preserves omitted (`undefined`) facts & `"undecided"` slots as `"unknown"`,
 * and resolves each `unproven` occurrence against its exact negation polarity.
 */
export function evalConditionExprProcedural(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignmentForValueExpr: SlotAssignment3,
  proceduralCtx: ProceduralBurdenContext,
  options: EvalConditionOptions = {},
  negatedInBranch: boolean = false,
  path: string = "$",
): Truth3 {
  const initialNegContext =
    proceduralCtx.branch === "exceptions" ? !negatedInBranch : negatedInBranch;
  return evalConditionCore(
    expr,
    facts,
    slotAssignmentForValueExpr,
    options,
    {
      mode: "procedural",
      proceduralCtx,
      shortCircuit: false,
    },
    initialNegContext,
    path,
  ).truth;
}

/**
 * Detailed split-polarity K3 evaluator for Van Gelder Alternating Fixed-Point (Well-Founded Semantics),
 * preserving `error` diagnostics (e.g., `DIVISION_BY_ZERO`) for 1:1 parity with Lean `RefEvaluator.lean`.
 */
export function evalConditionExprSplitPolarityDetailed(
  expr: ConditionExpr,
  negContext: boolean,
  posSet: ReadonlySet<string>,
  negSet: ReadonlySet<string>,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
  proceduralCtx?: ProceduralBurdenContext,
  path: string = "$",
  customRuleResolver?: RuleEffectiveResolver,
  customJudgmentResolver?: JudgmentResolver,
): ConditionEvalDetailedResult {
  const resolveRuleEffective: RuleEffectiveResolver =
    customRuleResolver ??
    ((ruleId, _dep, isNeg) => ({
      truth: (isNeg ? negSet.has(ruleId) : posSet.has(ruleId)) ? "true" : "false",
      unknownDependencies: [],
    }));
  const resolveJudgment: JudgmentResolver | undefined = customJudgmentResolver;
  return evalConditionCore(
    expr,
    facts,
    slotAssignment,
    options,
    {
      mode: proceduralCtx ? "procedural" : "epistemic",
      proceduralCtx,
      resolveRuleEffective,
      resolveJudgment,
      shortCircuit: false,
    },
    negContext,
    path,
  );
}

/**
 * Split-polarity K3 evaluator for Van Gelder Alternating Fixed-Point (Well-Founded Semantics).
 * Positive `ruleEffective` occurrences read from `posSet` (monotonic in `posSet`),
 * negative `ruleEffective` occurrences read from `negSet` (anti-monotonic in `negSet`).
 */
export function evalConditionExprSplitPolarity(
  expr: ConditionExpr,
  negContext: boolean,
  posSet: ReadonlySet<string>,
  negSet: ReadonlySet<string>,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
  proceduralCtx?: ProceduralBurdenContext,
  path: string = "$",
  customRuleResolver?: RuleEffectiveResolver,
  customJudgmentResolver?: JudgmentResolver,
): Truth3 {
  return evalConditionExprSplitPolarityDetailed(
    expr,
    negContext,
    posSet,
    negSet,
    facts,
    slotAssignment,
    options,
    proceduralCtx,
    path,
    customRuleResolver,
    customJudgmentResolver,
  ).truth;
}

/**
 * Kleene 3-valued (K3) Condition Expression Evaluator.
 */
export function evalConditionExpr3Val(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): Truth3 {
  return evalConditionExpr3ValDetailed(expr, facts, slotAssignment, options).truth;
}

export function evalConditionExpr(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): boolean {
  return evalConditionExpr3Val(expr, facts, slotAssignment, options) === "true";
}
