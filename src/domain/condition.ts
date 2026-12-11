/**
 * Domain Condition Expression AST & Pure Evaluators.
 * v0.3: Supports `cmpExpr` (ValueExpr comparison), `temporal` (Civil Code Art. 157–161 & statutory windows),
 * and optional `clauseId` tagging for `MutatisMutandis.excludedClauses`.
 */

import {
  isEpistemicStatus,
  resolveEpistemic3Val,
  type EpistemicStatus,
  type ProofStandard,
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
  collectValueExprLabels,
  collectValueExprSlotIds,
  collectValueExprTableRefs,
  evalValueExpr,
  type BiTemporalTable,
  type TableReferenceUsage,
  type ValueExpr,
} from "./value_expr.ts";
import {
  createEventTimeline,
  resolveAnchorDate,
  type EventTimeline,
  type IsoDate,
} from "./value_objects.ts";

export type FactValue = boolean | number | string | EpistemicStatus;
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

export type ConditionExpr =
  | {
      readonly op: "fact";
      readonly key: string;
      readonly label: string;
      /** v0.4: Minimum statutory ProofStandard required when fact is supplied as `EpistemicStatus` */
      readonly requiredProofStandard?: ProofStandard;
      readonly clauseId?: string;
    }
  | { readonly op: "slot"; readonly slotId: string; readonly label: string; readonly clauseId?: string }
  | {
      readonly op: "ruleEffective";
      readonly ruleId: string;
      readonly label: string;
      readonly clauseId?: string;
    }
  | {
      readonly op: "cmp";
      readonly key: string;
      readonly comparator: Comparator;
      readonly value: number | string | boolean;
      readonly label: string;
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
  | { readonly op: "not"; readonly arg: ConditionExpr; readonly clauseId?: string }
  | { readonly op: "and"; readonly args: ReadonlyArray<ConditionExpr>; readonly clauseId?: string }
  | { readonly op: "or"; readonly args: ReadonlyArray<ConditionExpr>; readonly clauseId?: string };

export interface EvalConditionOptions {
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly isHoliday?: HolidayPredicate;
  /** v0.4: Set of upstream rule IDs currently `finalEffective` for generalized rule chaining (`op: "ruleEffective"`) */
  readonly effectiveRuleIds?: ReadonlySet<string>;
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
    case "cmp":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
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
    case "fact":
    case "slot":
    case "cmp":
    case "cmpExpr":
    case "temporal":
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
    case "slot":
    case "cmpExpr":
    case "temporal":
    case "ruleEffective":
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
    case "cmpExpr":
      collectValueExprSlotIds(expr.left, acc);
      collectValueExprSlotIds(expr.right, acc);
      return acc;
    case "fact":
    case "cmp":
    case "temporal":
    case "ruleEffective":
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
    case "cmpExpr":
      collectValueExprLabels(expr.left, acc);
      collectValueExprLabels(expr.right, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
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
    case "cmpExpr":
      collectValueExprTableRefs(expr.left, acc);
      collectValueExprTableRefs(expr.right, acc);
      return acc;
    case "fact":
    case "slot":
    case "cmp":
    case "temporal":
    case "ruleEffective":
      return acc;
  }
}

/** Collects all matchable clause identifiers (explicit `clauseId`, `fact.key`, `slot.slotId`, `cmp.key`, `ruleEffective.ruleId`) */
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
    case "cmp":
      acc.add(expr.key);
      return acc;
    case "not":
      return collectConditionClauseTokens(expr.arg, acc);
    case "and":
    case "or":
      for (const a of expr.args) collectConditionClauseTokens(a, acc);
      return acc;
    case "cmpExpr":
    case "temporal":
      return acc;
  }
}

function compareValues(
  left: number | string | boolean,
  comparator: Comparator,
  right: number | string | boolean,
): boolean {
  switch (comparator) {
    case "<":
      return left < right;
    case "<=":
      return left <= right;
    case ">":
      return left > right;
    case ">=":
      return left >= right;
    case "==":
      return left === right;
    case "!=":
      return left !== right;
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

function toSlotAssignmentBool(slotAssignment: SlotAssignment3): Readonly<Record<string, boolean>> {
  const out: Record<string, boolean> = {};
  for (const [k, v] of Object.entries(slotAssignment)) {
    out[k] = v === true || v === "true";
  }
  return out;
}

/**
 * Kleene 3-valued (K3) Condition Expression Evaluator.
 * - Missing facts (`facts[key] === undefined`) evaluate to `"unknown"` (never silently `false`).
 * - `EpistemicStatus` facts with `kind: "unproven"` evaluate to `"unknown"`.
 * - `NOT("unknown") === "unknown"` (prevents spurious rule activation on omitted facts).
 */
export function evalConditionExpr3Val(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): Truth3 {
  switch (expr.op) {
    case "fact": {
      const raw = facts[expr.key];
      if (raw === undefined) return "unknown";
      if (isEpistemicStatus(raw)) return resolveEpistemic3Val(raw, expr.requiredProofStandard);
      return Boolean(raw) ? "true" : "false";
    }
    case "slot": {
      const s = slotAssignment[expr.slotId];
      if (s === undefined) return "unknown";
      if (typeof s === "boolean") return s ? "true" : "false";
      return s;
    }
    case "ruleEffective": {
      if (!options.effectiveRuleIds) return "unknown";
      return options.effectiveRuleIds.has(expr.ruleId) ? "true" : "false";
    }
    case "cmp": {
      const actual = facts[expr.key];
      if (actual === undefined) return "unknown";
      if (isEpistemicStatus(actual)) {
        const t3 = resolveEpistemic3Val(actual);
        if (t3 === "unknown") return "unknown";
        return compareValues(t3 === "true", expr.comparator, expr.value) ? "true" : "false";
      }
      return compareValues(actual, expr.comparator, expr.value) ? "true" : "false";
    }
    case "cmpExpr": {
      const evalCtx = {
        facts,
        timeline: options.timeline,
        tables: options.tables,
        slotAssignment: toSlotAssignmentBool(slotAssignment),
        isHoliday: options.isHoliday,
      };
      const leftRes = evalValueExpr(expr.left, evalCtx);
      const rightRes = evalValueExpr(expr.right, evalCtx);
      if (!leftRes.ok || leftRes.value === null || !rightRes.ok || rightRes.value === null) {
        return "unknown";
      }
      return compareValues(leftRes.value, expr.comparator, rightRes.value) ? "true" : "false";
    }
    case "temporal":
      return evalTemporalCheck3Val(expr.check, facts, options);
    case "not":
      return k3Not(evalConditionExpr3Val(expr.arg, facts, slotAssignment, options));
    case "and":
      return k3And(expr.args.map((a) => evalConditionExpr3Val(a, facts, slotAssignment, options)));
    case "or":
      return k3Or(expr.args.map((a) => evalConditionExpr3Val(a, facts, slotAssignment, options)));
  }
}

export function evalConditionExpr(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvalConditionOptions = {},
): boolean {
  return evalConditionExpr3Val(expr, facts, slotAssignment, options) === "true";
}
