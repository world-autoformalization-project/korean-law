/**
 * Domain Quantitative Value Expression AST (`ValueExpr`) & Bi-Temporal Lookup Table IR.
 * Pure module: ZERO I/O, ZERO external side effects, deterministic evaluation (never throws on missing facts).
 */

import {
  APPROX_INT_TOP,
  approxDefinitelyErr,
  approxIntAdd,
  approxIntExact,
  approxIntFdiv,
  approxIntIf,
  approxIntMax,
  approxIntMin,
  approxIntMul,
  approxIntSub,
  approxMayErr,
  approxOk,
  type ApproxInt,
  type ApproxResult,
} from "./approx.ts";
import {
  collectConditionLabels,
  collectConditionParamKeys,
  collectConditionTableRefs,
  collectJudgmentRefs,
  collectRuleEffectiveOccurrences,
  collectRuleEffectiveRefs,
  collectSlotIds,
  evalConditionExpr3ValDetailed,
  evalConditionExprApprox,
  type ConditionExpr,
  type FactMap,
  type NormDependency,
  type RuleEffectiveOccurrence,
  type SlotAssignment3,
} from "./condition.ts";
import { isEpistemicStatus, resolveEpistemic3Val, type LegalValidity, type Truth3 } from "./non_boolean.ts";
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
  | {
      /** v0.6 (P0-3): Named rule parameter modifiable by `preActivation.parameterMods` before WFS activation */
      readonly op: "param";
      readonly key: string;
      readonly unit?: ValueUnit;
      readonly label: string;
      readonly defaultExpr?: ValueExpr;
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

export type ValueEvalStatus = "known" | "unknown" | "error";

export interface ValueEvalContext {
  readonly facts: FactMap;
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly slotAssignment?: SlotAssignment3;
  readonly isHoliday?: HolidayPredicate;
  readonly effectiveRuleIds?: ReadonlySet<string>;
  readonly undecidedRuleIds?: ReadonlySet<string>;
  /** v0.6 (P0-2): Per-rule 5-dimension `NormDependency` truths from converged WFS */
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.7 (S2): Per-JudgmentKey canonical truth map */
  readonly judgmentTruths?: ReadonlyMap<string, Truth3>;
  /** v0.7 (S2): Per-`actValidity` canonical key truth map split by `LegalValidity["kind"]` */
  readonly actValidityTruths?: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
  /** v0.6 (P0-3): Pre-resolved rule parameters (including `preActivation.parameterMods`) */
  readonly resolvedParameters?: Readonly<Record<string, ValueEvalResult>>;
}

export interface ValueEvalResult {
  /** v0.5: Exact 3-state K3 value status (`known` vs `unknown` missing/unproven deps vs `error`) */
  readonly status: ValueEvalStatus;
  /** Backward-compatible flag (`status === "known"`) */
  readonly ok: boolean;
  readonly value: number | null;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  /** v0.5: All missing/unproven facts, slots, or undecided rules blocking determination */
  readonly unknownDependencies: ReadonlyArray<string>;
  readonly error?: string;
  /** v0.7 (S1): Exact AFT `ApproxResult<ApproxInt>` interval for integer-safe trees (1:1 with Lean `Approx.lean`) */
  readonly approx?: ApproxResult<ApproxInt>;
}

function knownVal(value: number, recs: ReadonlyArray<string> = []): ValueEvalResult {
  return {
    status: "known",
    ok: true,
    value,
    matchedTableRecordIds: recs,
    unknownDependencies: [],
  };
}

function unknownVal(deps: ReadonlyArray<string>): ValueEvalResult {
  const unique = deps.length <= 1 ? deps : [...new Set(deps)];
  return {
    status: "unknown",
    ok: false,
    value: null,
    matchedTableRecordIds: [],
    unknownDependencies: unique,
  };
}

function errorVal(error: string): ValueEvalResult {
  return {
    status: "error",
    ok: false,
    value: null,
    matchedTableRecordIds: [],
    unknownDependencies: [],
    error,
  };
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

const MIN_SAFE_BIGINT = BigInt(Number.MIN_SAFE_INTEGER);
const MAX_SAFE_BIGINT = BigInt(Number.MAX_SAFE_INTEGER);

/**
 * Projects an integer-safe `ValueApproxEvalResult` into a backward-compatible `ValueEvalResult`
 * while preserving the exact unbounded `BigInt` AFT interval in `.approx` and guarding against
 * IEEE-754 float64 silent rounding beyond `Number.MAX_SAFE_INTEGER`.
 */
export function projectApproxToValueEvalResult(ar: ValueApproxEvalResult): ValueEvalResult {
  const { approx, matchedTableRecordIds, unknownDependencies, error } = ar;
  if (approx.val === null) {
    return {
      status: "error",
      ok: false,
      value: null,
      matchedTableRecordIds,
      unknownDependencies,
      error: error ?? approx.errReasons?.[0] ?? "VALUE_EXPR_ERROR",
      approx,
    };
  }
  if (!approx.canErr && approx.val.lo !== null && approx.val.hi !== null && approx.val.lo === approx.val.hi) {
    if (approx.val.lo < MIN_SAFE_BIGINT || approx.val.lo > MAX_SAFE_BIGINT) {
      return {
        status: "error",
        ok: false,
        value: null,
        matchedTableRecordIds,
        unknownDependencies: [],
        error: "SAFE_INT_OVERFLOW",
        approx,
      };
    }
    return {
      status: "known",
      ok: true,
      value: Number(approx.val.lo),
      matchedTableRecordIds,
      unknownDependencies: [],
      approx,
    };
  }
  return {
    status: "unknown",
    ok: false,
    value: null,
    matchedTableRecordIds,
    unknownDependencies:
      unknownDependencies.length > 0
        ? unknownDependencies
        : approx.errReasons && approx.errReasons.length > 0
          ? [...approx.errReasons]
          : ["APPROX_INTERVAL_UNKNOWN"],
    approx,
  };
}

export function evalValueExpr(
  expr: ValueExpr,
  ctxOrFacts: ValueEvalContext | FactMap,
): ValueEvalResult {
  const ctx: ValueEvalContext = isValueEvalContext(ctxOrFacts)
    ? ctxOrFacts
    : { facts: ctxOrFacts };
  const approxRes = evalValueExprApprox(expr, ctx);
  if (!approxRes.hasFloat) {
    return projectApproxToValueEvalResult(approxRes);
  }
  return evalValueExprFloatFallback(expr, ctx);
}

function evalValueExprFloatFallback(
  expr: ValueExpr,
  ctx: ValueEvalContext,
): ValueEvalResult {
  const timeline = ctx.timeline ?? createEventTimeline("1970-01-01");
  const tables = ctx.tables ?? [];
  const slotAssignment = ctx.slotAssignment ?? {};

  const evalChild = (child: ValueExpr): ValueEvalResult => evalValueExpr(child, ctx);

  switch (expr.op) {
    case "const":
      return knownVal(expr.value);

    case "factNum": {
      const raw = ctx.facts[expr.key];
      if (raw === undefined) {
        return unknownVal([expr.key]);
      }
      if (isEpistemicStatus(raw)) {
        if (resolveEpistemic3Val(raw) === "unknown") return unknownVal([expr.key]);
        return errorVal(`NON_NUMERIC_EPISTEMIC_FACT:${expr.key}`);
      }
      if (typeof raw !== "number" || !Number.isFinite(raw)) {
        return errorVal(`INVALID_NUMERIC_FACT:${expr.key}`);
      }
      return knownVal(raw);
    }

    case "param": {
      const resolved = ctx.resolvedParameters?.[expr.key];
      if (resolved) return resolved;
      if (expr.defaultExpr) return evalChild(expr.defaultExpr);
      return unknownVal([`param:${expr.key}`]);
    }

    case "add": {
      let sum = 0;
      const recs: string[] = [];
      const deps: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (r.status === "error") return r;
        if (r.status === "unknown" || r.value === null) {
          deps.push(...r.unknownDependencies);
        } else {
          sum += r.value;
          recs.push(...r.matchedTableRecordIds);
        }
      }
      return deps.length > 0 ? unknownVal(deps) : knownVal(sum, recs);
    }

    case "sub": {
      const l = evalChild(expr.left);
      const r = evalChild(expr.right);
      if (l.status === "error") return l;
      if (r.status === "error") return r;
      if (l.status === "unknown" || r.status === "unknown" || l.value === null || r.value === null) {
        return unknownVal([...l.unknownDependencies, ...r.unknownDependencies]);
      }
      return knownVal(l.value - r.value, [...l.matchedTableRecordIds, ...r.matchedTableRecordIds]);
    }

    case "mul": {
      let prod = 1;
      const recs: string[] = [];
      const deps: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (r.status === "error") return r;
        if (r.status === "unknown" || r.value === null) {
          deps.push(...r.unknownDependencies);
        } else {
          prod *= r.value;
          recs.push(...r.matchedTableRecordIds);
        }
      }
      return deps.length > 0 ? unknownVal(deps) : knownVal(prod, recs);
    }

    case "divFloor":
    case "divRatio": {
      const num = evalChild(expr.numerator);
      const den = evalChild(expr.denominator);
      if (num.status === "error") return num;
      if (den.status === "error") return den;
      if (den.status === "known" && den.value === 0) {
        return errorVal("DIVISION_BY_ZERO");
      }
      if (num.status === "unknown" || den.status === "unknown" || num.value === null || den.value === null) {
        return unknownVal([...num.unknownDependencies, ...den.unknownDependencies]);
      }
      const val =
        expr.op === "divFloor" ? Math.floor(num.value / den.value) : num.value / den.value;
      return knownVal(val, [...num.matchedTableRecordIds, ...den.matchedTableRecordIds]);
    }

    case "min":
    case "max": {
      if (expr.args.length === 0) {
        return errorVal(`EMPTY_${expr.op.toUpperCase()}`);
      }
      const vals: number[] = [];
      const recs: string[] = [];
      const deps: string[] = [];
      for (const a of expr.args) {
        const r = evalChild(a);
        if (r.status === "error") return r;
        if (r.status === "unknown" || r.value === null) {
          deps.push(...r.unknownDependencies);
        } else {
          vals.push(r.value);
          recs.push(...r.matchedTableRecordIds);
        }
      }
      if (deps.length > 0) return unknownVal(deps);
      return knownVal(expr.op === "min" ? Math.min(...vals) : Math.max(...vals), recs);
    }

    case "clamp": {
      const v = evalChild(expr.value);
      const lo = evalChild(expr.minVal);
      const hi = evalChild(expr.maxVal);
      if (v.status === "error") return v;
      if (lo.status === "error") return lo;
      if (hi.status === "error") return hi;
      if (
        v.status === "unknown" ||
        lo.status === "unknown" ||
        hi.status === "unknown" ||
        v.value === null ||
        lo.value === null ||
        hi.value === null
      ) {
        return unknownVal([...v.unknownDependencies, ...lo.unknownDependencies, ...hi.unknownDependencies]);
      }
      return knownVal(Math.min(hi.value, Math.max(lo.value, v.value)), [
        ...v.matchedTableRecordIds,
        ...lo.matchedTableRecordIds,
        ...hi.matchedTableRecordIds,
      ]);
    }

    case "if": {
      const condRes = evalConditionExpr3ValDetailed(expr.condition, ctx.facts, slotAssignment, {
        timeline,
        tables,
        isHoliday: ctx.isHoliday,
        effectiveRuleIds: ctx.effectiveRuleIds,
        undecidedRuleIds: ctx.undecidedRuleIds,
        ruleDependencyTruths: ctx.ruleDependencyTruths,
        judgmentTruths: ctx.judgmentTruths,
        actValidityTruths: ctx.actValidityTruths,
        resolvedParameters: ctx.resolvedParameters,
      });
      if (condRes.approx?.val === null || (condRes.error && !condRes.approx)) {
        return errorVal(condRes.error ?? condRes.approx?.errReasons?.[0] ?? "IF_COND_ERROR");
      }
      if (condRes.approx?.canErr) {
        return unknownVal(
          condRes.unknownDependencies.length > 0
            ? condRes.unknownDependencies
            : condRes.approx.errReasons ?? ["IF_COND_MAY_ERR"],
        );
      }
      if (condRes.truth === "true") {
        return evalChild(expr.thenExpr);
      }
      if (condRes.truth === "false") {
        return evalChild(expr.elseExpr);
      }
      // Kleene K3 conservative partial evaluation with identical-branch collapse (NOT full supervaluation):
      // if BOTH branches are known and yield the exact same value, the expression collapses to that value.
      const thenRes = evalChild(expr.thenExpr);
      const elseRes = evalChild(expr.elseExpr);
      if (thenRes.status === "error") return thenRes;
      if (elseRes.status === "error") return elseRes;
      if (
        thenRes.status === "known" &&
        elseRes.status === "known" &&
        thenRes.value !== null &&
        thenRes.value === elseRes.value
      ) {
        return knownVal(thenRes.value, [
          ...new Set([...thenRes.matchedTableRecordIds, ...elseRes.matchedTableRecordIds]),
        ]);
      }
      return unknownVal([
        ...condRes.unknownDependencies,
        ...thenRes.unknownDependencies,
        ...elseRes.unknownDependencies,
      ]);
    }

    case "tableLookup": {
      const table = tables.find((t) => t.tableId === expr.tableId);
      if (!table) {
        if (expr.defaultValue !== undefined) {
          return knownVal(expr.defaultValue);
        }
        return errorVal(`UNKNOWN_TABLE:${expr.tableId}`);
      }
      // Distinguish missing/unproven match keys (`unknown`) from invalid key values (`error`)
      const missingKeys: string[] = [];
      for (const factKey of Object.values(expr.matchFactKeys)) {
        const fv = ctx.facts[factKey];
        if (fv === undefined || (isEpistemicStatus(fv) && resolveEpistemic3Val(fv) === "unknown")) {
          missingKeys.push(factKey);
        }
      }
      if (missingKeys.length > 0) {
        return unknownVal(missingKeys);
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
          return knownVal(expr.defaultValue);
        }
        return errorVal(`TABLE_ROW_NOT_FOUND:${expr.tableId}`);
      }
      const val = row.values[expr.valueColumn];
      if (typeof val !== "number") {
        return errorVal(`UNKNOWN_TABLE_COLUMN:${expr.tableId}.${expr.valueColumn}`);
      }
      return knownVal(val, [row.sourceRecordId]);
    }
  }
}

export interface ValueApproxEvalResult {
  readonly approx: ApproxResult<ApproxInt>;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  readonly unknownDependencies: ReadonlyArray<string>;
  readonly error?: string;
  /** True when the AST encounters floating-point `divRatio` or non-integer numeric inputs. */
  readonly hasFloat: boolean;
}

/**
 * Unified AFT `ApproxResult<ApproxInt>` evaluator for integer-safe `ValueExpr` trees,
 * 1:1 isomorphic to `lean/LexKernel/Semantics/Approx.lean` (`aiAdd`/`aiSub`/`aiMul`/`aiFdiv`/`aiMin`/`aiMax`/`aiIf`).
 */
export function evalValueExprApprox(
  expr: ValueExpr,
  ctxOrFacts: ValueEvalContext | FactMap,
): ValueApproxEvalResult {
  const ctx: ValueEvalContext = isValueEvalContext(ctxOrFacts)
    ? ctxOrFacts
    : { facts: ctxOrFacts };
  const timeline = ctx.timeline ?? createEventTimeline("1970-01-01");
  const tables = ctx.tables ?? [];
  const slotAssignment = ctx.slotAssignment ?? {};

  const okExact = (n: number, recs: ReadonlyArray<string> = []): ValueApproxEvalResult => {
    if (!Number.isSafeInteger(n)) {
      return {
        approx: approxOk(APPROX_INT_TOP),
        matchedTableRecordIds: recs,
        unknownDependencies: [],
        hasFloat: true,
      };
    }
    return {
      approx: approxOk(approxIntExact(n)),
      matchedTableRecordIds: recs,
      unknownDependencies: [],
      hasFloat: false,
    };
  };
  const unkTop = (deps: ReadonlyArray<string>): ValueApproxEvalResult => ({
    approx: approxOk(APPROX_INT_TOP),
    matchedTableRecordIds: [],
    unknownDependencies: deps.length <= 1 ? deps : [...new Set(deps)],
    hasFloat: false,
  });
  const defErr = (reason: string): ValueApproxEvalResult => ({
    approx: approxDefinitelyErr([reason]),
    matchedTableRecordIds: [],
    unknownDependencies: [],
    error: reason,
    hasFloat: false,
  });

  const evalChild = (child: ValueExpr): ValueApproxEvalResult => evalValueExprApprox(child, ctx);

  switch (expr.op) {
    case "const":
      return okExact(expr.value);

    case "factNum": {
      const raw = ctx.facts[expr.key];
      if (raw === undefined) return unkTop([expr.key]);
      if (isEpistemicStatus(raw)) {
        if (resolveEpistemic3Val(raw) === "unknown") return unkTop([expr.key]);
        return defErr(`NON_NUMERIC_EPISTEMIC_FACT:${expr.key}`);
      }
      if (typeof raw !== "number" || !Number.isFinite(raw)) {
        return defErr(`INVALID_NUMERIC_FACT:${expr.key}`);
      }
      return okExact(raw);
    }

    case "param": {
      const resolved = ctx.resolvedParameters?.[expr.key];
      if (resolved) {
        if (resolved.approx) {
          return {
            approx: resolved.approx,
            matchedTableRecordIds: resolved.matchedTableRecordIds,
            unknownDependencies: resolved.unknownDependencies,
            ...(resolved.error && resolved.approx.val === null ? { error: resolved.error } : {}),
            hasFloat: false,
          };
        }
        if (resolved.status === "error") return defErr(resolved.error ?? `PARAM_ERROR:${expr.key}`);
        if (resolved.status === "unknown" || resolved.value === null) {
          const deps =
            resolved.unknownDependencies.length > 0
              ? resolved.unknownDependencies
              : [`param:${expr.key}`];
          return {
            approx: approxMayErr(APPROX_INT_TOP, deps),
            matchedTableRecordIds: [],
            unknownDependencies: deps,
            hasFloat: false,
          };
        }
        return okExact(resolved.value, resolved.matchedTableRecordIds);
      }
      if (expr.defaultExpr) return evalChild(expr.defaultExpr);
      return unkTop([`param:${expr.key}`]);
    }

    case "add": {
      let acc: ApproxResult<ApproxInt> = approxOk(approxIntExact(0));
      const recs: string[] = [];
      const deps: string[] = [];
      let hasFloat = false;
      for (const a of expr.args) {
        const r = evalChild(a);
        if (r.hasFloat) hasFloat = true;
        acc = approxIntAdd(acc, r.approx);
        recs.push(...r.matchedTableRecordIds);
        deps.push(...r.unknownDependencies);
      }
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set(recs)],
        unknownDependencies: [...new Set(deps)],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat,
      };
    }

    case "sub": {
      const l = evalChild(expr.left);
      const r = evalChild(expr.right);
      const acc = approxIntSub(l.approx, r.approx);
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set([...l.matchedTableRecordIds, ...r.matchedTableRecordIds])],
        unknownDependencies: [...new Set([...l.unknownDependencies, ...r.unknownDependencies])],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat: l.hasFloat || r.hasFloat,
      };
    }

    case "mul": {
      let acc: ApproxResult<ApproxInt> = approxOk(approxIntExact(1));
      const recs: string[] = [];
      const deps: string[] = [];
      let hasFloat = false;
      for (const a of expr.args) {
        const r = evalChild(a);
        if (r.hasFloat) hasFloat = true;
        acc = approxIntMul(acc, r.approx);
        recs.push(...r.matchedTableRecordIds);
        deps.push(...r.unknownDependencies);
      }
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set(recs)],
        unknownDependencies: [...new Set(deps)],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat,
      };
    }

    case "divFloor": {
      const num = evalChild(expr.numerator);
      const den = evalChild(expr.denominator);
      const acc = approxIntFdiv(num.approx, den.approx);
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set([...num.matchedTableRecordIds, ...den.matchedTableRecordIds])],
        unknownDependencies: [...new Set([...num.unknownDependencies, ...den.unknownDependencies])],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat: num.hasFloat || den.hasFloat,
      };
    }

    case "divRatio":
      return {
        approx: approxOk(APPROX_INT_TOP),
        matchedTableRecordIds: [],
        unknownDependencies: [],
        hasFloat: true,
      };

    case "min":
    case "max": {
      if (expr.args.length === 0) return defErr(`EMPTY_${expr.op.toUpperCase()}`);
      const first = evalChild(expr.args[0]!);
      let acc = first.approx;
      const recs: string[] = [...first.matchedTableRecordIds];
      const deps: string[] = [...first.unknownDependencies];
      let hasFloat = first.hasFloat;
      const opFn = expr.op === "min" ? approxIntMin : approxIntMax;
      for (let i = 1; i < expr.args.length; i++) {
        const r = evalChild(expr.args[i]!);
        if (r.hasFloat) hasFloat = true;
        acc = opFn(acc, r.approx);
        recs.push(...r.matchedTableRecordIds);
        deps.push(...r.unknownDependencies);
      }
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set(recs)],
        unknownDependencies: [...new Set(deps)],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat,
      };
    }

    case "clamp": {
      const v = evalChild(expr.value);
      const lo = evalChild(expr.minVal);
      const hi = evalChild(expr.maxVal);
      const acc = approxIntMin(hi.approx, approxIntMax(lo.approx, v.approx));
      return {
        approx: acc,
        matchedTableRecordIds: [
          ...new Set([
            ...v.matchedTableRecordIds,
            ...lo.matchedTableRecordIds,
            ...hi.matchedTableRecordIds,
          ]),
        ],
        unknownDependencies: [
          ...new Set([...v.unknownDependencies, ...lo.unknownDependencies, ...hi.unknownDependencies]),
        ],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat: v.hasFloat || lo.hasFloat || hi.hasFloat,
      };
    }

    case "if": {
      const condOpts = {
        timeline,
        tables,
        isHoliday: ctx.isHoliday,
        effectiveRuleIds: ctx.effectiveRuleIds,
        undecidedRuleIds: ctx.undecidedRuleIds,
        ruleDependencyTruths: ctx.ruleDependencyTruths,
        judgmentTruths: ctx.judgmentTruths,
        actValidityTruths: ctx.actValidityTruths,
        resolvedParameters: ctx.resolvedParameters,
      };
      const condApprox = evalConditionExprApprox(expr.condition, ctx.facts, slotAssignment, condOpts);
      const condDet = evalConditionExpr3ValDetailed(expr.condition, ctx.facts, slotAssignment, condOpts);
      if (condApprox.val === null) {
        return {
          approx: approxDefinitelyErr(condApprox.errReasons ?? (condDet.error ? [condDet.error] : ["IF_COND_ERROR"])),
          matchedTableRecordIds: [],
          unknownDependencies: condDet.unknownDependencies,
          error: condDet.error ?? condApprox.errReasons?.[0] ?? "IF_COND_ERROR",
          hasFloat: false,
        };
      }
      if (condApprox.val === "true") {
        const t = evalChild(expr.thenExpr);
        const acc = approxIntIf(condApprox, t.approx, approxOk(APPROX_INT_TOP));
        return {
          approx: acc,
          matchedTableRecordIds: t.matchedTableRecordIds,
          unknownDependencies: [...new Set([...condDet.unknownDependencies, ...t.unknownDependencies])],
          ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
          hasFloat: t.hasFloat,
        };
      }
      if (condApprox.val === "false") {
        const e = evalChild(expr.elseExpr);
        const acc = approxIntIf(condApprox, approxOk(APPROX_INT_TOP), e.approx);
        return {
          approx: acc,
          matchedTableRecordIds: e.matchedTableRecordIds,
          unknownDependencies: [...new Set([...condDet.unknownDependencies, ...e.unknownDependencies])],
          ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
          hasFloat: e.hasFloat,
        };
      }
      const t = evalChild(expr.thenExpr);
      const e = evalChild(expr.elseExpr);
      const acc = approxIntIf(condApprox, t.approx, e.approx);
      return {
        approx: acc,
        matchedTableRecordIds: [...new Set([...t.matchedTableRecordIds, ...e.matchedTableRecordIds])],
        unknownDependencies: [
          ...new Set([
            ...condDet.unknownDependencies,
            ...t.unknownDependencies,
            ...e.unknownDependencies,
          ]),
        ],
        ...(acc.canErr && acc.errReasons?.[0] ? { error: acc.errReasons[0] } : {}),
        hasFloat: t.hasFloat || e.hasFloat,
      };
    }

    case "tableLookup": {
      const table = tables.find((t) => t.tableId === expr.tableId);
      if (!table) {
        if (expr.defaultValue !== undefined) return okExact(expr.defaultValue);
        return defErr(`UNKNOWN_TABLE:${expr.tableId}`);
      }
      const missingKeys: string[] = [];
      for (const factKey of Object.values(expr.matchFactKeys)) {
        const fv = ctx.facts[factKey];
        if (fv === undefined || (isEpistemicStatus(fv) && resolveEpistemic3Val(fv) === "unknown")) {
          missingKeys.push(factKey);
        }
      }
      if (missingKeys.length > 0) return unkTop(missingKeys);
      const row = lookupBiTemporalTableRow(
        table,
        ctx.facts,
        expr.matchFactKeys,
        timeline,
        expr.temporalAnchorKey,
      );
      if (!row) {
        if (expr.defaultValue !== undefined) return okExact(expr.defaultValue);
        return defErr(`TABLE_ROW_NOT_FOUND:${expr.tableId}`);
      }
      const val = row.values[expr.valueColumn];
      if (typeof val !== "number") {
        return defErr(`UNKNOWN_TABLE_COLUMN:${expr.tableId}.${expr.valueColumn}`);
      }
      return okExact(val, [row.sourceRecordId]);
    }
  }
}

/**
 * Evaluates a rule's `parameters` map in dependency order (cycle-safe DFS, matching Lean
 * `emitK3ValueExprLean`'s recursive parameter inlining 1:1), preserving exact AFT `.approx` intervals.
 */
export function evaluateRuleBaseParameters(
  parameters: Readonly<Record<string, ValueExpr>>,
  baseCtx: ValueEvalContext,
): Readonly<Record<string, ValueEvalResult>> {
  const resolved: Record<string, ValueEvalResult> = {};
  const visiting = new Set<string>();

  const evalParam = (key: string): void => {
    if (key in resolved || visiting.has(key)) return;
    const expr = parameters[key];
    if (!expr) return;
    visiting.add(key);
    for (const dep of collectValueExprParamKeys(expr)) {
      if (dep !== key && dep in parameters && !visiting.has(dep) && !(dep in resolved)) {
        evalParam(dep);
      }
    }
    resolved[key] = evalValueExpr(expr, {
      ...baseCtx,
      resolvedParameters: resolved,
    });
    visiting.delete(key);
  };

  for (const key of Object.keys(parameters)) {
    evalParam(key);
  }
  return Object.freeze(resolved);
}

export interface TableReferenceUsage {
  readonly tableId: string;
  readonly valueColumn: string;
}

export function collectValueExprParamKeys(
  expr: ValueExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "param":
      acc.add(expr.key);
      if (expr.defaultExpr) collectValueExprParamKeys(expr.defaultExpr, acc);
      return acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprParamKeys(a, acc);
      return acc;
    case "sub":
      collectValueExprParamKeys(expr.left, acc);
      collectValueExprParamKeys(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprParamKeys(expr.numerator, acc);
      collectValueExprParamKeys(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprParamKeys(expr.value, acc);
      collectValueExprParamKeys(expr.minVal, acc);
      collectValueExprParamKeys(expr.maxVal, acc);
      return acc;
    case "if":
      collectConditionParamKeys(expr.condition, acc);
      collectValueExprParamKeys(expr.thenExpr, acc);
      collectValueExprParamKeys(expr.elseExpr, acc);
      return acc;
  }
}

export function collectValueExprRuleEffectiveRefs(
  expr: ValueExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "param":
      return expr.defaultExpr ? collectValueExprRuleEffectiveRefs(expr.defaultExpr, acc) : acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprRuleEffectiveRefs(a, acc);
      return acc;
    case "sub":
      collectValueExprRuleEffectiveRefs(expr.left, acc);
      collectValueExprRuleEffectiveRefs(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprRuleEffectiveRefs(expr.numerator, acc);
      collectValueExprRuleEffectiveRefs(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprRuleEffectiveRefs(expr.value, acc);
      collectValueExprRuleEffectiveRefs(expr.minVal, acc);
      collectValueExprRuleEffectiveRefs(expr.maxVal, acc);
      return acc;
    case "if":
      collectRuleEffectiveRefs(expr.condition, acc);
      collectValueExprRuleEffectiveRefs(expr.thenExpr, acc);
      collectValueExprRuleEffectiveRefs(expr.elseExpr, acc);
      return acc;
  }
}

export function collectValueExprRuleEffectiveOccurrences(
  expr: ValueExpr | undefined,
  acc: RuleEffectiveOccurrence[] = [],
): RuleEffectiveOccurrence[] {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "param":
      return expr.defaultExpr ? collectValueExprRuleEffectiveOccurrences(expr.defaultExpr, acc) : acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprRuleEffectiveOccurrences(a, acc);
      return acc;
    case "sub":
      collectValueExprRuleEffectiveOccurrences(expr.left, acc);
      collectValueExprRuleEffectiveOccurrences(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprRuleEffectiveOccurrences(expr.numerator, acc);
      collectValueExprRuleEffectiveOccurrences(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprRuleEffectiveOccurrences(expr.value, acc);
      collectValueExprRuleEffectiveOccurrences(expr.minVal, acc);
      collectValueExprRuleEffectiveOccurrences(expr.maxVal, acc);
      return acc;
    case "if":
      collectRuleEffectiveOccurrences(expr.condition, false, acc);
      collectValueExprRuleEffectiveOccurrences(expr.thenExpr, acc);
      collectValueExprRuleEffectiveOccurrences(expr.elseExpr, acc);
      return acc;
  }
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
    case "param":
      return expr.defaultExpr ? collectValueExprTableRefs(expr.defaultExpr, acc) : acc;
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

export function collectValueExprJudgmentRefs(
  expr: ValueExpr | undefined,
  acc: Set<string> = new Set(),
): Set<string> {
  if (!expr) return acc;
  switch (expr.op) {
    case "const":
    case "factNum":
    case "tableLookup":
      return acc;
    case "param":
      return expr.defaultExpr ? collectValueExprJudgmentRefs(expr.defaultExpr, acc) : acc;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectValueExprJudgmentRefs(a, acc);
      return acc;
    case "sub":
      collectValueExprJudgmentRefs(expr.left, acc);
      collectValueExprJudgmentRefs(expr.right, acc);
      return acc;
    case "divFloor":
    case "divRatio":
      collectValueExprJudgmentRefs(expr.numerator, acc);
      collectValueExprJudgmentRefs(expr.denominator, acc);
      return acc;
    case "clamp":
      collectValueExprJudgmentRefs(expr.value, acc);
      collectValueExprJudgmentRefs(expr.minVal, acc);
      collectValueExprJudgmentRefs(expr.maxVal, acc);
      return acc;
    case "if":
      collectJudgmentRefs(expr.condition, acc);
      collectValueExprJudgmentRefs(expr.thenExpr, acc);
      collectValueExprJudgmentRefs(expr.elseExpr, acc);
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
    case "param":
      return expr.defaultExpr ? collectValueExprSlotIds(expr.defaultExpr, acc) : acc;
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
    case "param":
      return expr.defaultExpr ? collectValueExprLabels(expr.defaultExpr, acc) : acc;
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
    case "param":
      return `매개변수[${expr.label}(${expr.key})]`;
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
