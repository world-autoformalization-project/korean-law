/**
 * Domain Quantitative Value Expression AST (`ValueExpr`) & Bi-Temporal Lookup Table IR.
 * Pure module: ZERO I/O, ZERO external side effects, deterministic evaluation (never throws on missing facts).
 */

import {
  collectConditionLabels,
  collectConditionTableRefs,
  collectSlotIds,
  evalConditionExpr,
  type ConditionExpr,
  type FactMap,
} from "./condition.ts";
import type { HolidayPredicate } from "./temporal_calc.ts";
import {
  createEventTimeline,
  isDateEffectiveOn,
  resolveAnchorDate,
  type EventTimeline,
  type IsoDate,
  type TemporalAnchorKey,
} from "./value_objects.ts";

export type ValueUnit =
  | "KRW"
  | "MONTHS"
  | "DAYS"
  | "YEARS"
  | "RATIO_BPS"
  | "PERCENT"
  | "COUNT"
  | "SCALAR";

export interface BiTemporalTableRow {
  readonly sourceRecordId: string;
  readonly effectiveFrom: IsoDate;
  readonly effectiveTo: IsoDate | null;
  readonly matchKey: Readonly<Record<string, string | number | boolean>>;
  readonly values: Readonly<Record<string, number>>;
}

export interface BiTemporalTable {
  readonly tableId: string;
  readonly title: string;
  /** Default event anchor key in EventTimeline (e.g., "earliestMortgageDate") */
  readonly temporalAnchorKey: TemporalAnchorKey;
  readonly rows: ReadonlyArray<BiTemporalTableRow>;
}

export type ValueExpr =
  | {
      readonly op: "const";
      readonly value: number;
      readonly unit?: ValueUnit;
      readonly label?: string;
    }
  | {
      readonly op: "factNum";
      readonly key: string;
      readonly unit?: ValueUnit;
      readonly label: string;
    }
  | { readonly op: "add"; readonly args: ReadonlyArray<ValueExpr>; readonly label?: string }
  | { readonly op: "sub"; readonly left: ValueExpr; readonly right: ValueExpr; readonly label?: string }
  | { readonly op: "mul"; readonly args: ReadonlyArray<ValueExpr>; readonly label?: string }
  | {
      /** Integer floor division (matches Lean `Nat.div` and Korean statutory KRW truncation) */
      readonly op: "divFloor";
      readonly numerator: ValueExpr;
      readonly denominator: ValueExpr;
      readonly label?: string;
    }
  | {
      readonly op: "divRatio";
      readonly numerator: ValueExpr;
      readonly denominator: ValueExpr;
      readonly label?: string;
    }
  | { readonly op: "min"; readonly args: ReadonlyArray<ValueExpr>; readonly label?: string }
  | { readonly op: "max"; readonly args: ReadonlyArray<ValueExpr>; readonly label?: string }
  | {
      readonly op: "clamp";
      readonly value: ValueExpr;
      readonly minVal: ValueExpr;
      readonly maxVal: ValueExpr;
      readonly label?: string;
    }
  | {
      readonly op: "if";
      readonly condition: ConditionExpr;
      readonly thenExpr: ValueExpr;
      readonly elseExpr: ValueExpr;
      readonly label?: string;
    }
  | {
      readonly op: "tableLookup";
      readonly tableId: string;
      /** Maps table row `matchKey` column name -> `FactMap` key (e.g., `{ region: "region" }`) */
      readonly matchFactKeys: Readonly<Record<string, string>>;
      readonly valueColumn: string;
      /** Overrides table's default `temporalAnchorKey` if provided */
      readonly temporalAnchorKey?: TemporalAnchorKey;
      readonly defaultValue?: number;
      readonly label: string;
    };

export interface ValueEvalContext {
  readonly facts: FactMap;
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly slotAssignment?: Readonly<Record<string, boolean>>;
  readonly isHoliday?: HolidayPredicate;
}

export interface ValueEvalResult {
  readonly ok: boolean;
  readonly value: number | null;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  readonly error?: string;
}

export function lookupBiTemporalTableRow(
  table: BiTemporalTable,
  facts: FactMap,
  matchFactKeys: Readonly<Record<string, string>>,
  timeline: EventTimeline,
  overrideAnchorKey?: TemporalAnchorKey,
): BiTemporalTableRow | null {
  const anchorKey = overrideAnchorKey ?? table.temporalAnchorKey;
  const anchorDate = resolveAnchorDate(timeline, anchorKey);
  for (const row of table.rows) {
    if (!isDateEffectiveOn(row.effectiveFrom, row.effectiveTo, anchorDate)) continue;
    let matched = true;
    for (const [col, factKey] of Object.entries(matchFactKeys)) {
      if (row.matchKey[col] !== facts[factKey]) {
        matched = false;
        break;
      }
    }
    if (matched) return row;
  }
  return null;
}

function isValueEvalContext(input: ValueEvalContext | FactMap): input is ValueEvalContext {
  return (
    typeof input === "object" &&
    input !== null &&
    "facts" in input &&
    typeof (input as ValueEvalContext).facts === "object" &&
    (input as ValueEvalContext).facts !== null
  );
}

export function evalValueExpr(
  expr: ValueExpr,
  ctxOrFacts: ValueEvalContext | FactMap,
): ValueEvalResult {
  const ctx: ValueEvalContext = isValueEvalContext(ctxOrFacts)
    ? ctxOrFacts
    : { facts: ctxOrFacts };
  const timeline = ctx.timeline ?? createEventTimeline("1970-01-01");
  const tables = ctx.tables ?? [];
  const slotAssignment = ctx.slotAssignment ?? {};

  const evalChild = (child: ValueExpr): ValueEvalResult => evalValueExpr(child, ctx);

  switch (expr.op) {
    case "const":
      return { ok: true, value: expr.value, matchedTableRecordIds: [] };

    case "factNum": {
      const raw = ctx.facts[expr.key];
      if (typeof raw !== "number" || !Number.isFinite(raw)) {
        return {
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          error: `MISSING_NUMERIC_FACT:${expr.key}`,
        };
      }
      return { ok: true, value: raw, matchedTableRecordIds: [] };
    }

    case "add": {
      let sum = 0;
      const recs: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (!r.ok || r.value === null) return r;
        sum += r.value;
        recs.push(...r.matchedTableRecordIds);
      }
      return { ok: true, value: sum, matchedTableRecordIds: recs };
    }

    case "sub": {
      const l = evalChild(expr.left);
      if (!l.ok || l.value === null) return l;
      const r = evalChild(expr.right);
      if (!r.ok || r.value === null) return r;
      return {
        ok: true,
        value: l.value - r.value,
        matchedTableRecordIds: [...l.matchedTableRecordIds, ...r.matchedTableRecordIds],
      };
    }

    case "mul": {
      let prod = 1;
      const recs: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (!r.ok || r.value === null) return r;
        prod *= r.value;
        recs.push(...r.matchedTableRecordIds);
      }
      return { ok: true, value: prod, matchedTableRecordIds: recs };
    }

    case "divFloor":
    case "divRatio": {
      const num = evalChild(expr.numerator);
      if (!num.ok || num.value === null) return num;
      const den = evalChild(expr.denominator);
      if (!den.ok || den.value === null) return den;
      if (den.value === 0) {
        return { ok: false, value: null, matchedTableRecordIds: [], error: "DIVISION_BY_ZERO" };
      }
      const val =
        expr.op === "divFloor" ? Math.floor(num.value / den.value) : num.value / den.value;
      return {
        ok: true,
        value: val,
        matchedTableRecordIds: [...num.matchedTableRecordIds, ...den.matchedTableRecordIds],
      };
    }

    case "min":
    case "max": {
      if (expr.args.length === 0) {
        return { ok: false, value: null, matchedTableRecordIds: [], error: `EMPTY_${expr.op.toUpperCase()}` };
      }
      const vals: number[] = [];
      const recs: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (!r.ok || r.value === null) return r;
        vals.push(r.value);
        recs.push(...r.matchedTableRecordIds);
      }
      return {
        ok: true,
        value: expr.op === "min" ? Math.min(...vals) : Math.max(...vals),
        matchedTableRecordIds: recs,
      };
    }

    case "clamp": {
      const v = evalChild(expr.value);
      if (!v.ok || v.value === null) return v;
      const lo = evalChild(expr.minVal);
      if (!lo.ok || lo.value === null) return lo;
      const hi = evalChild(expr.maxVal);
      if (!hi.ok || hi.value === null) return hi;
      return {
        ok: true,
        value: Math.min(hi.value, Math.max(lo.value, v.value)),
        matchedTableRecordIds: [
          ...v.matchedTableRecordIds,
          ...lo.matchedTableRecordIds,
          ...hi.matchedTableRecordIds,
        ],
      };
    }

    case "if": {
      const condVal = evalConditionExpr(expr.condition, ctx.facts, slotAssignment, {
        timeline,
        tables,
        isHoliday: ctx.isHoliday,
      });
      return condVal ? evalChild(expr.thenExpr) : evalChild(expr.elseExpr);
    }

    case "tableLookup": {
      const table = tables.find((t) => t.tableId === expr.tableId);
      if (!table) {
        if (expr.defaultValue !== undefined) {
          return { ok: true, value: expr.defaultValue, matchedTableRecordIds: [] };
        }
        return {
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          error: `UNKNOWN_TABLE:${expr.tableId}`,
        };
      }
      const row = lookupBiTemporalTableRow(
        table,
        ctx.facts,
        expr.matchFactKeys,
        timeline,
        expr.temporalAnchorKey,
      );
      if (!row) {
        if (expr.defaultValue !== undefined) {
          return { ok: true, value: expr.defaultValue, matchedTableRecordIds: [] };
        }
        return {
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          error: `TABLE_ROW_NOT_FOUND:${expr.tableId}`,
        };
      }
      const val = row.values[expr.valueColumn];
      if (typeof val !== "number") {
        return {
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          error: `UNKNOWN_TABLE_COLUMN:${expr.tableId}.${expr.valueColumn}`,
        };
      }
      return { ok: true, value: val, matchedTableRecordIds: [row.sourceRecordId] };
    }
  }
}

export interface TableReferenceUsage {
  readonly tableId: string;
  readonly valueColumn: string;
}

export function collectValueExprTableRefs(
  expr: ValueExpr | undefined,
  acc: TableReferenceUsage[] = [],
): TableReferenceUsage[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
      return acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprTableRefs(a, acc);
      return acc;
    case "sub":
      collectValueExprTableRefs(expr.left, acc);
      collectValueExprTableRefs(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprTableRefs(expr.numerator, acc);
      collectValueExprTableRefs(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprTableRefs(expr.value, acc);
      collectValueExprTableRefs(expr.minVal, acc);
      collectValueExprTableRefs(expr.maxVal, acc);
      return acc;
    case "if":
      collectConditionTableRefs(expr.condition, acc);
      collectValueExprTableRefs(expr.thenExpr, acc);
      collectValueExprTableRefs(expr.elseExpr, acc);
      return acc;
    case "tableLookup":
      acc.push({ tableId: expr.tableId, valueColumn: expr.valueColumn });
      return acc;
  }
}

export function collectValueExprSlotIds(
  expr: ValueExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprSlotIds(a, acc);
      return acc;
    case "sub":
      collectValueExprSlotIds(expr.left, acc);
      collectValueExprSlotIds(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprSlotIds(expr.numerator, acc);
      collectValueExprSlotIds(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprSlotIds(expr.value, acc);
      collectValueExprSlotIds(expr.minVal, acc);
      collectValueExprSlotIds(expr.maxVal, acc);
      return acc;
    case "if":
      collectSlotIds(expr.condition, acc);
      collectValueExprSlotIds(expr.thenExpr, acc);
      collectValueExprSlotIds(expr.elseExpr, acc);
      return acc;
  }
}

export function collectValueExprLabels(
  expr: ValueExpr | undefined,
  acc: string[] = [],
): string[] {
  if (!expr) return acc;
  if ("label" in expr && expr.label) acc.push(expr.label);
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprLabels(a, acc);
      return acc;
    case "sub":
      collectValueExprLabels(expr.left, acc);
      collectValueExprLabels(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprLabels(expr.numerator, acc);
      collectValueExprLabels(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprLabels(expr.value, acc);
      collectValueExprLabels(expr.minVal, acc);
      collectValueExprLabels(expr.maxVal, acc);
      return acc;
    case "if":
      collectConditionLabels(expr.condition, acc);
      collectValueExprLabels(expr.thenExpr, acc);
      collectValueExprLabels(expr.elseExpr, acc);
      return acc;
  }
}

export function formatValueExprKo(expr: ValueExpr): string {
  switch (expr.op) {
    case "const":
      return expr.label ? `${expr.label}(${expr.value})` : String(expr.value);
    case "factNum":
      return `${expr.label}(${expr.key})`;
    case "add":
      return `(${expr.args.map(formatValueExprKo).join(" + ")})`;
    case "sub":
      return `(${formatValueExprKo(expr.left)} - ${formatValueExprKo(expr.right)})`;
    case "mul":
      return `(${expr.args.map(formatValueExprKo).join(" × ")})`;
    case "divFloor":
      return `⌊${formatValueExprKo(expr.numerator)} / ${formatValueExprKo(expr.denominator)}⌋`;
    case "divRatio":
      return `(${formatValueExprKo(expr.numerator)} / ${formatValueExprKo(expr.denominator)})`;
    case "min":
      return `min(${expr.args.map(formatValueExprKo).join(", ")})`;
    case "max":
      return `max(${expr.args.map(formatValueExprKo).join(", ")})`;
    case "clamp":
      return `clamp(${formatValueExprKo(expr.value)}, ${formatValueExprKo(expr.minVal)}..${formatValueExprKo(expr.maxVal)})`;
    case "if":
      return `(조건 충족 시 ${formatValueExprKo(expr.thenExpr)}, 아니면 ${formatValueExprKo(expr.elseExpr)})`;
    case "tableLookup":
      return `표조회[${expr.tableId}.${expr.valueColumn}: ${expr.label}]`;
  }
}
