/**
 * Domain Condition Expression AST & Pure Evaluators.
 * v0.3: Supports `cmpExpr` (ValueExpr comparison), `temporal` (Civil Code Art. 157–161 & statutory windows),
 * and optional `clauseId` tagging for `MutatisMutandis.excludedClauses`.
 */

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

export type FactMap = Readonly<Record<string, boolean | number | string>>;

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
  | { readonly op: "fact"; readonly key: string; readonly label: string; readonly clauseId?: string }
  | { readonly op: "slot"; readonly slotId: string; readonly label: string; readonly clauseId?: string }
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
      return acc;
  }
}

/** Collects all matchable clause identifiers (explicit `clauseId`, `fact.key`, `slot.slotId`, `cmp.key`) */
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

function evalTemporalCheck(
  check: TemporalConditionCheck,
  facts: FactMap,
  options: EvalConditionOptions,
): boolean {
  const timeline = options.timeline ?? createEventTimeline("1970-01-01");
  switch (check.kind) {
    case "nextDayZeroHourReached": {
      const dates: IsoDate[] = [];
      for (const k of check.requiredEventKeys) {
        const dt = resolveEventDateFromContext(k, facts, timeline);
        if (!dt) return false;
        dates.push(dt);
      }
      const refDate = check.asOfEventKey
        ? resolveEventDateFromContext(check.asOfEventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!refDate) return false;
      return isNextDayZeroHourReached(dates, refDate);
    }

    case "periodElapsed": {
      const fromDate = resolveEventDateFromContext(check.fromEventKey, facts, timeline);
      if (!fromDate) return false;
      const asOfDate = check.asOfEventKey
        ? resolveEventDateFromContext(check.asOfEventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!asOfDate) return false;
      return isPeriodElapsedCivilCode({
        startDate: fromDate,
        amount: check.amount,
        unit: check.unit,
        excludeStartDay: check.excludeStartDay ?? true,
        adjustHoliday: check.adjustHoliday ?? false,
        isHoliday: options.isHoliday,
        asOf: asOfDate,
        inclusiveOfExpiryDay: check.inclusiveOfExpiryDay ?? false,
      });
    }

    case "withinBackwardMonthWindow": {
      const refExpiry = resolveEventDateFromContext(check.referenceExpiryEventKey, facts, timeline);
      if (!refExpiry) return false;
      const evDate = check.eventKey
        ? resolveEventDateFromContext(check.eventKey, facts, timeline)
        : resolveAnchorDate(timeline, "asOf");
      if (!evDate) return false;
      return isWithinBackwardMonthWindow(
        evDate,
        refExpiry,
        check.startMonthsBefore,
        check.endMonthsBefore,
      );
    }

    case "dateBefore":
    case "dateOnOrBefore":
    case "dateAfter":
    case "dateOnOrAfter": {
      const l = resolveEventDateFromContext(check.leftEventKey, facts, timeline);
      const r = resolveEventDateFromContext(check.rightEventKey, facts, timeline);
      if (!l || !r) return false;
      switch (check.kind) {
        case "dateBefore":
          return l < r;
        case "dateOnOrBefore":
          return l <= r;
        case "dateAfter":
          return l > r;
        case "dateOnOrAfter":
          return l >= r;
      }
    }
  }
}

export function evalConditionExpr(
  expr: ConditionExpr,
  facts: FactMap,
  slotAssignment: Readonly<Record<string, boolean>>,
  options: EvalConditionOptions = {},
): boolean {
  switch (expr.op) {
    case "fact":
      return Boolean(facts[expr.key]);
    case "slot":
      return Boolean(slotAssignment[expr.slotId]);
    case "cmp": {
      const actual = facts[expr.key];
      if (actual === undefined) return false;
      return compareValues(actual, expr.comparator, expr.value);
    }
    case "cmpExpr": {
      const evalCtx = {
        facts,
        timeline: options.timeline,
        tables: options.tables,
        slotAssignment,
        isHoliday: options.isHoliday,
      };
      const leftRes = evalValueExpr(expr.left, evalCtx);
      const rightRes = evalValueExpr(expr.right, evalCtx);
      if (!leftRes.ok || leftRes.value === null || !rightRes.ok || rightRes.value === null) {
        return false;
      }
      return compareValues(leftRes.value, expr.comparator, rightRes.value);
    }
    case "temporal":
      return evalTemporalCheck(expr.check, facts, options);
    case "not":
      return !evalConditionExpr(expr.arg, facts, slotAssignment, options);
    case "and":
      return expr.args.every((a) => evalConditionExpr(a, facts, slotAssignment, options));
    case "or":
      return expr.args.some((a) => evalConditionExpr(a, facts, slotAssignment, options));
  }
}
