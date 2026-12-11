/**
 * Application Service: Deterministic Normative IR -> Lean 4 Codegen Projector (Gate 6/7)
 *
 * Generates `lean/LexKernel/Generated/<LawPascal>.lean` directly from Plane 1 `StatutePackage`
 * (`SourceTextRecord` SHA-256 hashes, `StatutorySlot`s, `BiTemporalTable`s, `ValueExpr` formulas,
 * `StatutoryRule` definitions, and kernel-checked `decide`/`rfl` sanity theorems).
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  canonicalActionKey,
  getPositionAction,
  parseIsoDate,
  type BiTemporalTable,
  type ConditionExpr,
  type HohfeldPosition,
  type IsoDate,
  type LegalValidity,
  type StatutePackage,
  type StatutoryRule,
  type StatutorySlot,
  type TemporalConditionCheck,
  type ValueExpr,
} from "../../domain/index.ts";
import type { GeneratedArtifact } from "../../ports/index.ts";

export interface LeanProjectionOptions {
  /** Override Lean module name (defaults to PascalCase of `pkg.lawSlug`) */
  readonly moduleName?: string;
}

export interface LeanProjectionResult {
  readonly moduleName: string;
  readonly artifact: GeneratedArtifact;
  readonly embeddedHashes: ReadonlyArray<{ readonly sourceRecordId: string; readonly verbatimHash: string }>;
}

export function toPascalCase(slug: string): string {
  return slug
    .split(/[^a-zA-Z0-9]+/)
    .filter((p) => p.length > 0)
    .map((p) => p[0]!.toUpperCase() + p.slice(1))
    .join("");
}

function toLeanIdent(raw: string): string {
  const cleaned = raw.replace(/[^a-zA-Z0-9_]/g, "_");
  return /^[0-9]/.test(cleaned) ? `n_${cleaned}` : cleaned;
}

function escapeLeanString(s: string): string {
  return s
    .replace(/\\/g, "\\\\")
    .replace(/"/g, '\\"')
    .replace(/\r/g, "")
    .replace(/\n/g, "\\n");
}

function leanStr(s: string): string {
  return `"${escapeLeanString(s)}"`;
}

function leanDate(d: IsoDate): string {
  const { year, month, day } = parseIsoDate(d);
  return `{ year := ${year}, month := ${month}, day := ${day} }`;
}

function leanOptDate(d: IsoDate | null): string {
  return d === null ? "none" : `some (${leanDate(d)})`;
}

function leanOptStr(s: string | null): string {
  return s === null ? "none" : `some ${leanStr(s)}`;
}

function leanSlotKind(slot: StatutorySlot): string {
  switch (slot.slotKind.kind) {
    case "empiricalSlot":
      return `.empiricalSlot ${leanStr(slot.slotKind.unit)}`;
    case "normativeSlot":
      return `.normativeSlot ${leanStr(slot.slotKind.burdenBearer)}`;
    case "discretionSlot":
      return `.discretionSlot ${leanStr(slot.slotKind.agency)}`;
    case "generalClauseSlot":
      return `.generalClauseSlot ${leanStr(slot.slotKind.clauseRef)}`;
  }
}

function leanHohfeld(pos: HohfeldPosition): string {
  const actKey = canonicalActionKey(getPositionAction(pos), true);
  switch (pos.kind) {
    case "claim":
      return `.claim ${leanStr(pos.holder)} ${leanStr(pos.counterparty)} ${leanStr(actKey)}`;
    case "duty":
      return `.duty ${leanStr(pos.bearer)} ${leanStr(pos.beneficiary)} ${leanStr(actKey)}`;
    case "privilege":
      return `.privilege ${leanStr(pos.holder)} ${leanStr(pos.counterparty)} ${leanStr(actKey)}`;
    case "noRight":
      return `.noRight ${leanStr(pos.bearer)} ${leanStr(pos.counterparty)} ${leanStr(actKey)}`;
    case "power":
      return `.power ${leanStr(pos.holder)} ${leanStr(pos.subject)} ${leanStr(actKey)}`;
    case "liability":
      return `.liability ${leanStr(pos.bearer)} ${leanStr(pos.actor)} ${leanStr(actKey)}`;
    case "immunity":
      return `.immunity ${leanStr(pos.holder)} ${leanStr(pos.counterparty)} ${leanStr(actKey)}`;
    case "disability":
      return `.disability ${leanStr(pos.bearer)} ${leanStr(pos.counterparty)} ${leanStr(actKey)}`;
  }
}

function leanValidity(v: LegalValidity | null): string {
  if (!v) return "none";
  switch (v.kind) {
    case "valid":
      return "some .valid";
    case "notInvalidated":
      return `some (.notInvalidated ${leanStr(v.byRuleId)})`;
    case "void":
      return "some .void";
    case "voidable":
      return `some (.voidable ${leanStr(v.holder)} none)`;
    case "pendingVoid":
      return `some (.pendingVoid ${leanStr(v.cureCondition)})`;
    case "relativeValid":
      return `some (.relativeValid ${v.opposableToThirdParty ? "true" : "false"})`;
    case "unenforceable":
      return "some .unenforceable";
  }
}

function collectValueExprParams(
  expr: ValueExpr,
  numKeys: Set<string>,
  strKeys: Set<string>,
  boolKeys: Set<string>,
  needsDate: { value: boolean },
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): void {
  switch (expr.op) {
    case "const":
      return;
    case "factNum":
      numKeys.add(expr.key);
      return;
    case "param": {
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      if (bound) {
        collectValueExprParams(bound, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      } else {
        numKeys.add(`param_${expr.key}`);
      }
      return;
    }
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) {
        collectValueExprParams(a, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      }
      return;
    case "sub":
      collectValueExprParams(expr.left, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.right, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "divFloor":
    case "divRatio":
      collectValueExprParams(expr.numerator, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.denominator, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "clamp":
      collectValueExprParams(expr.value, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.minVal, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.maxVal, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "if":
      collectCondParams(expr.condition, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.thenExpr, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.elseExpr, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "tableLookup":
      needsDate.value = true;
      for (const fk of Object.values(expr.matchFactKeys)) {
        strKeys.add(fk);
      }
      return;
  }
}

function collectCondParams(
  expr: ConditionExpr,
  numKeys: Set<string>,
  strKeys: Set<string>,
  boolKeys: Set<string>,
  needsDate: { value: boolean },
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): void {
  switch (expr.op) {
    case "fact":
      boolKeys.add(expr.key);
      return;
    case "slot":
      boolKeys.add(toLeanIdent(expr.slotId));
      return;
    case "ruleEffective": {
      const depSuffix =
        expr.dependency && expr.dependency !== "normAccepted" ? `_${toLeanIdent(expr.dependency)}` : "";
      boolKeys.add(`eff_${toLeanIdent(expr.ruleId)}${depSuffix}`);
      return;
    }
    case "cmp":
      if (typeof expr.value === "number" || expr.value === null) numKeys.add(expr.key);
      else if (typeof expr.value === "string") strKeys.add(expr.key);
      else boolKeys.add(expr.key);
      return;
    case "cmpExpr":
      collectValueExprParams(expr.left, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      collectValueExprParams(expr.right, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "temporal":
      boolKeys.add("temporalCheckPassed");
      return;
    case "not":
      collectCondParams(expr.arg, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectCondParams(a, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
    case "guardedFallback":
      collectCondParams(expr.primary, numKeys, strKeys, boolKeys, needsDate, ruleParameters);
      return;
  }
}

function emitLeanCondition(
  expr: ConditionExpr,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): string {
  switch (expr.op) {
    case "fact":
      return toLeanIdent(expr.key);
    case "slot":
      return toLeanIdent(expr.slotId);
    case "ruleEffective": {
      const depSuffix =
        expr.dependency && expr.dependency !== "normAccepted" ? `_${toLeanIdent(expr.dependency)}` : "";
      return `eff_${toLeanIdent(expr.ruleId)}${depSuffix}`;
    }
    case "cmp": {
      const lhs = toLeanIdent(expr.key);
      if (expr.value === null) {
        // In legacy Int calc projections, `>= 0` encodes present non-negative value (incl. 0 freeze), `< 0` encodes null/absent
        return expr.comparator === "!=" ? `(${lhs} >= (0 : Int))` : `(${lhs} < (0 : Int))`;
      }
      const rhs =
        typeof expr.value === "string"
          ? leanStr(expr.value)
          : typeof expr.value === "boolean"
            ? expr.value ? "true" : "false"
            : `(${expr.value} : Int)`;
      const op = expr.comparator === "==" ? "==" : expr.comparator === "!=" ? "!=" : expr.comparator;
      return `(${lhs} ${op} ${rhs})`;
    }
    case "cmpExpr": {
      const op = expr.comparator === "==" ? "==" : expr.comparator === "!=" ? "!=" : expr.comparator;
      return `(${emitLeanValueExpr(expr.left, ruleParameters)} ${op} ${emitLeanValueExpr(expr.right, ruleParameters)})`;
    }
    case "temporal":
      return "temporalCheckPassed";
    case "not":
      return `(!${emitLeanCondition(expr.arg, ruleParameters)})`;
    case "and":
      return expr.args.length === 0
        ? "true"
        : `(${expr.args.map((a) => emitLeanCondition(a, ruleParameters)).join(" && ")})`;
    case "or":
      return expr.args.length === 0
        ? "false"
        : `(${expr.args.map((a) => emitLeanCondition(a, ruleParameters)).join(" || ")})`;
    case "guardedFallback":
      return emitLeanCondition(expr.primary, ruleParameters);
  }
}

function emitLeanValueExpr(
  expr: ValueExpr,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): string {
  switch (expr.op) {
    case "const":
      return `(${Math.trunc(expr.value)} : Int)`;
    case "factNum":
      return toLeanIdent(expr.key);
    case "param": {
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      return bound ? emitLeanValueExpr(bound, ruleParameters) : `param_${toLeanIdent(expr.key)}`;
    }
    case "add":
      return expr.args.length === 0
        ? "(0 : Int)"
        : `(${expr.args.map((a) => emitLeanValueExpr(a, ruleParameters)).join(" + ")})`;
    case "sub":
      return `(${emitLeanValueExpr(expr.left, ruleParameters)} - ${emitLeanValueExpr(expr.right, ruleParameters)})`;
    case "mul":
      return expr.args.length === 0
        ? "(1 : Int)"
        : `(${expr.args.map((a) => emitLeanValueExpr(a, ruleParameters)).join(" * ")})`;
    case "divFloor":
    case "divRatio":
      return `(intFloorDiv ${emitLeanValueExpr(expr.numerator, ruleParameters)} ${emitLeanValueExpr(expr.denominator, ruleParameters)})`;
    case "min":
      return expr.args.reduce((acc, cur, idx) =>
        idx === 0 ? emitLeanValueExpr(cur, ruleParameters) : `(intMin ${acc} ${emitLeanValueExpr(cur, ruleParameters)})`,
      "(0 : Int)");
    case "max":
      return expr.args.reduce((acc, cur, idx) =>
        idx === 0 ? emitLeanValueExpr(cur, ruleParameters) : `(intMax ${acc} ${emitLeanValueExpr(cur, ruleParameters)})`,
      "(0 : Int)");
    case "clamp":
      return `(intMin ${emitLeanValueExpr(expr.maxVal, ruleParameters)} (intMax ${emitLeanValueExpr(expr.minVal, ruleParameters)} ${emitLeanValueExpr(expr.value, ruleParameters)}))`;
    case "if":
      return `(if ${emitLeanCondition(expr.condition, ruleParameters)} then ${emitLeanValueExpr(expr.thenExpr, ruleParameters)} else ${emitLeanValueExpr(expr.elseExpr, ruleParameters)})`;
    case "tableLookup": {
      const tblIdent = `table_${toLeanIdent(expr.tableId)}`;
      const keysList = Object.entries(expr.matchFactKeys)
        .map(([col, fk]) => `(${leanStr(col)}, ${toLeanIdent(fk)})`)
        .join(", ");
      const fallback = expr.defaultValue !== undefined ? `(${Math.trunc(expr.defaultValue)} : Int)` : "(0 : Int)";
      return `(lookupTableInt ${tblIdent} anchorDate [${keysList}] ${leanStr(expr.valueColumn)} ${fallback})`;
    }
  }
}

type K3FieldKind = "nullableInt" | "optString" | "optBool" | "truth3" | "bool" | "date";

const K3_FIELD_PRIORITY: Readonly<Record<K3FieldKind, number>> = {
  nullableInt: 5,
  optString: 4,
  optBool: 3,
  truth3: 2,
  bool: 1,
  date: 6,
};

function setK3Field(fields: Map<string, K3FieldKind>, name: string, kind: K3FieldKind): void {
  const existing = fields.get(name);
  if (!existing || K3_FIELD_PRIORITY[kind] > K3_FIELD_PRIORITY[existing]) {
    fields.set(name, kind);
  }
}

function temporalFieldName(check: TemporalConditionCheck): string {
  switch (check.kind) {
    case "nextDayZeroHourReached":
      return `temporal_nextDay_${check.requiredEventKeys.map(toLeanIdent).join("_")}`;
    case "periodElapsed":
      return `temporal_periodElapsed_${toLeanIdent(check.fromEventKey)}`;
    case "withinBackwardMonthWindow":
      return `temporal_window_${toLeanIdent(check.referenceExpiryEventKey)}_${toLeanIdent(check.eventKey ?? "asOf")}`;
    case "dateBefore":
    case "dateOnOrBefore":
    case "dateAfter":
    case "dateOnOrAfter":
      return `temporal_${check.kind}_${toLeanIdent(check.leftEventKey)}_${toLeanIdent(check.rightEventKey)}`;
  }
}

function collectK3ValueExprFields(
  expr: ValueExpr,
  fields: Map<string, K3FieldKind>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): void {
  switch (expr.op) {
    case "const":
      return;
    case "factNum":
      setK3Field(fields, toLeanIdent(expr.key), "nullableInt");
      return;
    case "param": {
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      if (bound) {
        collectK3ValueExprFields(bound, fields, ruleParameters);
      } else {
        setK3Field(fields, `param_${toLeanIdent(expr.key)}`, "nullableInt");
      }
      return;
    }
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectK3ValueExprFields(a, fields, ruleParameters);
      return;
    case "sub":
      collectK3ValueExprFields(expr.left, fields, ruleParameters);
      collectK3ValueExprFields(expr.right, fields, ruleParameters);
      return;
    case "divFloor":
    case "divRatio":
      collectK3ValueExprFields(expr.numerator, fields, ruleParameters);
      collectK3ValueExprFields(expr.denominator, fields, ruleParameters);
      return;
    case "clamp":
      collectK3ValueExprFields(expr.value, fields, ruleParameters);
      collectK3ValueExprFields(expr.minVal, fields, ruleParameters);
      collectK3ValueExprFields(expr.maxVal, fields, ruleParameters);
      return;
    case "if":
      collectK3ConditionFields(expr.condition, fields, ruleParameters);
      collectK3ValueExprFields(expr.thenExpr, fields, ruleParameters);
      collectK3ValueExprFields(expr.elseExpr, fields, ruleParameters);
      return;
    case "tableLookup":
      setK3Field(fields, "anchorDate", "date");
      for (const fk of Object.values(expr.matchFactKeys)) {
        setK3Field(fields, toLeanIdent(fk), "optString");
      }
      return;
  }
}

function collectK3ConditionFields(
  expr: ConditionExpr | undefined,
  fields: Map<string, K3FieldKind>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): void {
  if (!expr) return;
  switch (expr.op) {
    case "fact":
      setK3Field(fields, toLeanIdent(expr.key), "optBool");
      return;
    case "slot":
      setK3Field(fields, `slot_${toLeanIdent(expr.slotId)}`, "truth3");
      return;
    case "ruleEffective": {
      const depSuffix =
        expr.dependency && expr.dependency !== "normAccepted" ? `_${toLeanIdent(expr.dependency)}` : "";
      setK3Field(fields, `eff_${toLeanIdent(expr.ruleId)}${depSuffix}`, "truth3");
      return;
    }
    case "cmp":
      if (typeof expr.value === "number" || expr.value === null) {
        setK3Field(fields, toLeanIdent(expr.key), "nullableInt");
      } else if (typeof expr.value === "string") {
        setK3Field(fields, toLeanIdent(expr.key), "optString");
      } else {
        setK3Field(fields, toLeanIdent(expr.key), "optBool");
      }
      return;
    case "cmpExpr":
      collectK3ValueExprFields(expr.left, fields, ruleParameters);
      collectK3ValueExprFields(expr.right, fields, ruleParameters);
      return;
    case "temporal":
      setK3Field(fields, temporalFieldName(expr.check), "optBool");
      return;
    case "guardedFallback":
      collectK3ConditionFields(expr.primary, fields, ruleParameters);
      collectK3ConditionFields(expr.fallback, fields, ruleParameters);
      return;
    case "not":
      collectK3ConditionFields(expr.arg, fields, ruleParameters);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectK3ConditionFields(a, fields, ruleParameters);
      return;
  }
}

function ensureGuardedFallbackEventFlagsInValueExpr(
  expr: ValueExpr | undefined,
  fields: Map<string, K3FieldKind>,
): void {
  if (!expr) return;
  switch (expr.op) {
    case "param":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.defaultExpr, fields);
      return;
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) ensureGuardedFallbackEventFlagsInValueExpr(a, fields);
      return;
    case "sub":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.left, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.right, fields);
      return;
    case "divFloor":
    case "divRatio":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.numerator, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.denominator, fields);
      return;
    case "clamp":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.value, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.minVal, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.maxVal, fields);
      return;
    case "if":
      ensureGuardedFallbackEventFlags(expr.condition, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.thenExpr, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.elseExpr, fields);
      return;
    default:
      return;
  }
}

function ensureGuardedFallbackEventFlags(
  expr: ConditionExpr | undefined,
  fields: Map<string, K3FieldKind>,
): void {
  if (!expr) return;
  switch (expr.op) {
    case "guardedFallback":
      for (const k of expr.canonicalKeys) {
        const ident = toLeanIdent(k);
        if (!fields.has(ident)) {
          setK3Field(fields, `hasEvent_${ident}`, "bool");
        }
      }
      ensureGuardedFallbackEventFlags(expr.primary, fields);
      ensureGuardedFallbackEventFlags(expr.fallback, fields);
      return;
    case "cmpExpr":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.left, fields);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.right, fields);
      return;
    case "not":
      ensureGuardedFallbackEventFlags(expr.arg, fields);
      return;
    case "and":
    case "or":
      for (const a of expr.args) ensureGuardedFallbackEventFlags(a, fields);
      return;
    default:
      return;
  }
}

function emitK3ValueExprLean(
  expr: ValueExpr,
  fields: ReadonlyMap<string, K3FieldKind>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): string {
  switch (expr.op) {
    case "const":
      return `(some (${Math.trunc(expr.value)} : Int))`;
    case "factNum":
      return `inp.${toLeanIdent(expr.key)}.toOptionInt`;
    case "param": {
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      return bound
        ? emitK3ValueExprLean(bound, fields, ruleParameters)
        : `inp.param_${toLeanIdent(expr.key)}.toOptionInt`;
    }
    case "add":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, ruleParameters)
            : `(optAdd ${acc} ${emitK3ValueExprLean(cur, fields, ruleParameters)})`,
        "(some (0 : Int))",
      );
    case "sub":
      return `(optSub ${emitK3ValueExprLean(expr.left, fields, ruleParameters)} ${emitK3ValueExprLean(expr.right, fields, ruleParameters)})`;
    case "mul":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, ruleParameters)
            : `(optMul ${acc} ${emitK3ValueExprLean(cur, fields, ruleParameters)})`,
        "(some (1 : Int))",
      );
    case "divFloor":
    case "divRatio":
      return `(optFloorDiv ${emitK3ValueExprLean(expr.numerator, fields, ruleParameters)} ${emitK3ValueExprLean(expr.denominator, fields, ruleParameters)})`;
    case "min":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, ruleParameters)
            : `(optMin ${acc} ${emitK3ValueExprLean(cur, fields, ruleParameters)})`,
        "none",
      );
    case "max":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, ruleParameters)
            : `(optMax ${acc} ${emitK3ValueExprLean(cur, fields, ruleParameters)})`,
        "none",
      );
    case "clamp":
      return `(optMin ${emitK3ValueExprLean(expr.maxVal, fields, ruleParameters)} (optMax ${emitK3ValueExprLean(expr.minVal, fields, ruleParameters)} ${emitK3ValueExprLean(expr.value, fields, ruleParameters)}))`;
    case "if":
      return `(optIf ${emitK3ConditionLean(expr.condition, fields, ruleParameters)} ${emitK3ValueExprLean(expr.thenExpr, fields, ruleParameters)} ${emitK3ValueExprLean(expr.elseExpr, fields, ruleParameters)})`;
    case "tableLookup": {
      const tblIdent = `table_${toLeanIdent(expr.tableId)}`;
      const keysList = Object.entries(expr.matchFactKeys)
        .map(([col, fk]) => `(${leanStr(col)}, inp.${toLeanIdent(fk)})`)
        .join(", ");
      const fallback =
        expr.defaultValue !== undefined ? `(some (${Math.trunc(expr.defaultValue)} : Int))` : "none";
      return `(lookupTableOptInt ${tblIdent} inp.anchorDate [${keysList}] ${leanStr(expr.valueColumn)} ${fallback})`;
    }
  }
}

function intCmpFn(op: string): string {
  switch (op) {
    case "<=":
      return "optLe";
    case "<":
      return "optLt";
    case ">=":
      return "optGe";
    case ">":
      return "optGt";
    case "==":
      return "optEqInt";
    default:
      return "optNeInt";
  }
}

function emitK3ConditionLean(
  expr: ConditionExpr,
  fields: ReadonlyMap<string, K3FieldKind>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
): string {
  switch (expr.op) {
    case "fact":
      return `(optBoolToTruth3 inp.${toLeanIdent(expr.key)})`;
    case "slot":
      return `inp.slot_${toLeanIdent(expr.slotId)}`;
    case "ruleEffective": {
      const depSuffix =
        expr.dependency && expr.dependency !== "normAccepted" ? `_${toLeanIdent(expr.dependency)}` : "";
      return `inp.eff_${toLeanIdent(expr.ruleId)}${depSuffix}`;
    }
    case "cmp": {
      const field = toLeanIdent(expr.key);
      if (expr.value === null) {
        if (expr.comparator === "!=") return `(evalNullableIntNeNull inp.${field})`;
        if (expr.comparator === "==") return `(evalNullableIntEqNull inp.${field})`;
        return ".tUnknown";
      }
      if (typeof expr.value === "number") {
        return `(${intCmpFn(expr.comparator)} inp.${field}.toOptionInt (some (${Math.trunc(expr.value)} : Int)))`;
      }
      if (typeof expr.value === "string") {
        const fn = expr.comparator === "==" ? "optEqStr" : "optNeStr";
        return `(${fn} inp.${field} (some ${leanStr(expr.value)}))`;
      }
      const fn = expr.comparator === "==" ? "optEqBool" : "optNeBool";
      return `(${fn} inp.${field} (some ${expr.value ? "true" : "false"}))`;
    }
    case "cmpExpr":
      return `(${intCmpFn(expr.comparator)} ${emitK3ValueExprLean(expr.left, fields, ruleParameters)} ${emitK3ValueExprLean(expr.right, fields, ruleParameters)})`;
    case "temporal":
      return `(optBoolToTruth3 inp.${temporalFieldName(expr.check)})`;
    case "guardedFallback": {
      const joiner = expr.disablePolicy === "allPresentDisablesFallback" ? " && " : " || ";
      const checks = expr.canonicalKeys.map((k) => {
        const ident = toLeanIdent(k);
        const kind = fields.get(ident);
        if (kind === "nullableInt") return `inp.${ident}.isPresent`;
        if (kind === "optBool" || kind === "optString") return `inp.${ident}.isSome`;
        return `inp.hasEvent_${ident}`;
      });
      const guardExpr = checks.length === 0 ? "false" : `(${checks.join(joiner)})`;
      return `(evalGuardedFallback ${guardExpr} ${emitK3ConditionLean(expr.primary, fields, ruleParameters)} ${emitK3ConditionLean(expr.fallback, fields, ruleParameters)})`;
    }
    case "not":
      return `(k3Not ${emitK3ConditionLean(expr.arg, fields, ruleParameters)})`;
    case "and":
      return expr.args.length === 0
        ? ".tTrue"
        : `(k3And [${expr.args.map((a) => emitK3ConditionLean(a, fields, ruleParameters)).join(", ")}])`;
    case "or":
      return expr.args.length === 0
        ? ".tFalse"
        : `(k3Or [${expr.args.map((a) => emitK3ConditionLean(a, fields, ruleParameters)).join(", ")}])`;
  }
}

function fieldTypeAndDefault(kind: K3FieldKind): string {
  switch (kind) {
    case "nullableInt":
      return "NullableInt := .missing";
    case "optString":
      return "Option String := none";
    case "optBool":
      return "Option Bool := none";
    case "truth3":
      return "Truth3 := .tUnknown";
    case "bool":
      return "Bool := false";
    case "date":
      return "Date := { year := 1970, month := 1, day := 1 }";
  }
}

function emitRuleK3EvaluatorLean(rule: StatutoryRule): string[] {
  const rIdent = toLeanIdent(rule.id);
  const fields = new Map<string, K3FieldKind>();
  collectK3ConditionFields(rule.preconditions, fields, rule.parameters);
  collectK3ConditionFields(rule.exceptions, fields, rule.parameters);
  ensureGuardedFallbackEventFlags(rule.preconditions, fields);
  ensureGuardedFallbackEventFlags(rule.exceptions, fields);

  const sortedFields = Array.from(fields.entries()).sort(([a], [b]) => a.localeCompare(b));
  const lines: string[] = [
    `/-- ${rule.id} (${rule.source.articlePath}): Projected K3 Rule Input -/`,
    `structure Input_${rIdent} where`,
  ];
  for (const [name, kind] of sortedFields) {
    lines.push(`  ${name} : ${fieldTypeAndDefault(kind)}`);
  }
  lines.push("  deriving Repr, DecidableEq", "");

  lines.push(`def evalPreconditions_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(`  ${emitK3ConditionLean(rule.preconditions, fields, rule.parameters)}`, "");

  lines.push(
    rule.exceptions
      ? `def evalExceptions_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`
      : `def evalExceptions_${rIdent} (_ : Input_${rIdent}) : Truth3 :=`,
  );
  lines.push(
    rule.exceptions ? `  ${emitK3ConditionLean(rule.exceptions, fields, rule.parameters)}` : "  .tFalse",
    "",
  );

  lines.push(`def evalActive_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(`  k3And2 (evalPreconditions_${rIdent} inp) (k3Not (evalExceptions_${rIdent} inp))`, "");

  lines.push(`def evalProceduralActive_${rIdent} (inp : Input_${rIdent}) : Bool :=`);
  lines.push(
    `  (evalPreconditions_${rIdent} inp == .tTrue) && (evalExceptions_${rIdent} inp != .tTrue)`,
    "",
  );

  return lines;
}

function emitBiTemporalTableLean(table: BiTemporalTable): string[] {
  const lines: string[] = [];
  const ident = `table_${toLeanIdent(table.tableId)}`;
  lines.push(`/-- Bi-Temporal Table: ${table.title} (anchor: ${table.temporalAnchorKey}) -/`);
  lines.push(`def ${ident} : List BiTemporalRow := [`);
  for (let i = 0; i < table.rows.length; i++) {
    const row = table.rows[i]!;
    const mk = Object.entries(row.matchKey)
      .map(([k, v]) => `(${leanStr(k)}, ${leanStr(String(v))})`)
      .join(", ");
    const vals = Object.entries(row.values)
      .map(([k, v]) => `(${leanStr(k)}, (${Math.trunc(v)} : Int))`)
      .join(", ");
    const comma = i < table.rows.length - 1 ? "," : "";
    lines.push(
      `  { sourceRecordId := ${leanStr(row.sourceRecordId)}, effectiveFrom := ${leanDate(row.effectiveFrom)}, effectiveTo := ${leanOptDate(row.effectiveTo)}, matchKeys := [${mk}], values := [${vals}] }${comma}`,
    );
  }
  lines.push("]", "");
  return lines;
}

function emitRuleLean(rule: StatutoryRule, sourceIdentById: ReadonlyMap<string, string>): string[] {
  const ident = `rule_${toLeanIdent(rule.id)}`;
  const srcIdent = sourceIdentById.get(rule.source.sourceRecordId) ?? `{ statuteId := ${leanStr(rule.source.statuteId)}, articlePath := ${leanStr(rule.source.articlePath)}, effectiveFrom := ${leanDate(rule.source.effectiveFrom)}, effectiveTo := ${leanOptDate(rule.source.effectiveTo)}, verbatimHash := ${leanStr(rule.source.verbatimHash)} }`;

  const mmStr = rule.mutatisMutandis
    ? `some { targetRuleId := ${leanStr(rule.mutatisMutandis.targetRuleId)}, termSubstitutions := [${rule.mutatisMutandis.termSubstitutions.map((s) => `(${leanStr(s.from)}, ${leanStr(s.to)})`).join(", ")}], excludedClauses := [${rule.mutatisMutandis.excludedClauses.map(leanStr).join(", ")}] }`
    : "none";

  const ovStr = rule.overrides
    .map((o) => `(${leanStr(o.targetRuleId)}, .${o.reason})`)
    .join(", ");

  const slotsStr = rule.slots
    .map((s) => `slot_${toLeanIdent(s.slotId)}`)
    .join(", ");

  return [
    `/-- ${rule.source.articlePath}: ${rule.title} -/`,
    `def ${ident} : StatutoryRule String String := {`,
    `  id              := ${leanStr(rule.id)}`,
    `  title           := ${leanStr(rule.title)}`,
    `  rank            := .${rule.rank}`,
    `  regime          := .${rule.regime}`,
    `  source          := ${srcIdent}`,
    `  delegatedFrom   := ${leanOptStr(rule.delegatedFrom)}`,
    `  mandatory       := ${rule.mandatory ? "true" : "false"}`,
    `  listNature      := ${rule.listNature === null ? "none" : `some .${rule.listNature}`}`,
    `  mutatisMutandis := ${mmStr}`,
    `  overrides       := [${ovStr}]`,
    `  slots           := [${slotsStr}]`,
    `  effect          := ${leanHohfeld(rule.effect)}`,
    `  validityEffect  := ${leanValidity(rule.validityEffect)}`,
    `}`,
    "",
  ];
}

/**
 * Deterministically projects a Plane 1 `StatutePackage` into a compilable Lean 4 module
 * under `lean/LexKernel/Generated/<LawPascal>.lean`.
 */
export function projectToLean4(
  pkg: StatutePackage,
  options: LeanProjectionOptions = {},
): LeanProjectionResult {
  const moduleName = options.moduleName ?? toPascalCase(pkg.lawSlug);
  const relativePath = `lean/LexKernel/Generated/${moduleName}.lean`;
  const lines: string[] = [
    "import LexKernel.Core",
    "",
    "/-!",
    `# LexKernel.Generated.${moduleName} — AUTO-GENERATED FROM PLANE 1 NORMATIVE IR`,
    "",
    `Statute: ${pkg.title} (\`${pkg.statuteId}\`, slug: \`${pkg.lawSlug}\`)`,
    "DO NOT EDIT MANUALLY. Regenerate via LexKernel Codegen Projector (`projectToLean4`).",
    "-/",
    "",
    `namespace LexKernel.Generated.${moduleName}`,
    "",
    "open LexKernel",
    "",
    "structure BiTemporalRow where",
    "  sourceRecordId : String",
    "  effectiveFrom  : Date",
    "  effectiveTo    : Option Date",
    "  matchKeys      : List (String × String)",
    "  values         : List (String × Int)",
    "  deriving Repr, DecidableEq",
    "",
    "private def rowMatchesKeys (row : BiTemporalRow) (keys : List (String × String)) : Bool :=",
    "  keys.all fun (k, v) =>",
    "    match row.matchKeys.find? (fun p => p.1 == k) with",
    "    | some (_, rv) => rv == v",
    "    | none => false",
    "",
    "def lookupTableInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × String)) (col : String) (fallback : Int) : Int :=",
    "  let matched := rows.find? fun r =>",
    "    Date.le r.effectiveFrom asOf &&",
    "    (match r.effectiveTo with | none => true | some endD => Date.lt asOf endD) &&",
    "    rowMatchesKeys r keys",
    "  match matched with",
    "  | none => fallback",
    "  | some r =>",
    "    match r.values.find? (fun p => p.1 == col) with",
    "    | some (_, v) => v",
    "    | none => fallback",
    "",
    "private def extractAllSome : List (String × Option String) -> Option (List (String × String))",
    "  | [] => some []",
    "  | (k, some v) :: rest =>",
    "    match extractAllSome rest with",
    "    | some tail => some ((k, v) :: tail)",
    "    | none => none",
    "  | (_, none) :: _ => none",
    "",
    "def lookupTableOptInt (rows : List BiTemporalRow) (asOf : Date) (keys : List (String × Option String)) (col : String) (fallback : Option Int) : Option Int :=",
    "  match extractAllSome keys with",
    "  | none => none",
    "  | some resolvedKeys =>",
    "    let matched := rows.find? fun r =>",
    "      Date.le r.effectiveFrom asOf &&",
    "      (match r.effectiveTo with | none => true | some endD => Date.lt asOf endD) &&",
    "      rowMatchesKeys r resolvedKeys",
    "    match matched with",
    "    | none => fallback",
    "    | some r =>",
    "      match r.values.find? (fun p => p.1 == col) with",
    "      | some (_, v) => some v",
    "      | none => fallback",
    "",
    "/-! ## 1. Verbatim Source Spans (SHA-256 Locked) -/",
    "",
  ];

  const sourceIdentById = new Map<string, string>();
  const embeddedHashes: Array<{ readonly sourceRecordId: string; readonly verbatimHash: string }> = [];

  for (const src of pkg.sourceTexts) {
    const ident = `src_${toLeanIdent(src.id)}`;
    sourceIdentById.set(src.id, ident);
    embeddedHashes.push({ sourceRecordId: src.id, verbatimHash: src.verbatimHash });
    lines.push(`def ${ident} : SourceSpan := {`);
    lines.push(`  statuteId     := ${leanStr(src.statuteId)}`);
    lines.push(`  articlePath   := ${leanStr(src.articlePath)}`);
    lines.push(`  effectiveFrom := ${leanDate(src.effectiveFrom)}`);
    lines.push(`  effectiveTo   := ${leanOptDate(src.effectiveTo)}`);
    lines.push(`  verbatimHash  := ${leanStr(src.verbatimHash)}`);
    lines.push("}", "");
  }

  lines.push(
    `def allSourceSpans : List SourceSpan := [${pkg.sourceTexts.map((s) => sourceIdentById.get(s.id)!).join(", ")}]`,
    "",
    "/-! ## 2. Plane 1 Empty Statutory Slots -/",
    "",
  );

  const uniqueSlots = new Map<string, StatutorySlot>();
  for (const r of pkg.rules) {
    for (const s of r.slots) {
      if (!uniqueSlots.has(s.slotId)) uniqueSlots.set(s.slotId, s);
    }
  }
  for (const slot of uniqueSlots.values()) {
    const ident = `slot_${toLeanIdent(slot.slotId)}`;
    const srcRef = sourceIdentById.get(slot.sourceRecordId) ?? `{ statuteId := ${leanStr(pkg.statuteId)}, articlePath := "", effectiveFrom := { year := 1970, month := 1, day := 1 }, effectiveTo := none, verbatimHash := "" }`;
    lines.push(`def ${ident} : StatutorySlot := {`);
    lines.push(`  slotId := ${leanStr(slot.slotId)}`);
    lines.push(`  label  := ${leanStr(slot.label)}`);
    lines.push(`  kind   := ${leanSlotKind(slot)}`);
    lines.push(`  source := ${srcRef}`);
    lines.push("}", "");
  }

  if (pkg.tables && pkg.tables.length > 0) {
    lines.push("/-! ## 3. Declarative Bi-Temporal Statutory Tables -/", "");
    for (const t of pkg.tables) {
      lines.push(...emitBiTemporalTableLean(t));
    }
  }

  lines.push("/-! ## 4. Atomic Statutory Rules -/", "");
  for (const rule of pkg.rules) {
    lines.push(...emitRuleLean(rule, sourceIdentById));
  }
  lines.push(
    `def allRules : List (StatutoryRule String String) := [${pkg.rules.map((r) => `rule_${toLeanIdent(r.id)}`).join(", ")}]`,
    "",
  );

  // Quantitative ValueExpr Functions
  const quantLines: string[] = [];
  for (const rule of pkg.rules) {
    if (!rule.quantitativeOutputs) continue;
    for (const [outKey, spec] of Object.entries(rule.quantitativeOutputs)) {
      const numKeys = new Set<string>();
      const strKeys = new Set<string>();
      const boolKeys = new Set<string>();
      const needsDate = { value: false };
      collectValueExprParams(spec.expr, numKeys, strKeys, boolKeys, needsDate, rule.parameters);

      const params: string[] = [];
      if (needsDate.value) params.push("(anchorDate : Date)");
      for (const k of Array.from(numKeys).sort()) params.push(`(${toLeanIdent(k)} : Int)`);
      for (const k of Array.from(strKeys).sort()) params.push(`(${toLeanIdent(k)} : String)`);
      for (const k of Array.from(boolKeys).sort()) params.push(`(${toLeanIdent(k)} : Bool)`);

      const fnName = `calc_${toLeanIdent(rule.id)}_${toLeanIdent(outKey)}`;
      quantLines.push(`/-- ${rule.id} (${rule.source.articlePath}): ${spec.label} [${spec.unit}] -/`);
      quantLines.push(`def ${fnName} ${params.join(" ")} : Int :=`);
      quantLines.push(`  ${emitLeanValueExpr(spec.expr, rule.parameters)}`);
      quantLines.push("");
    }
  }
  if (quantLines.length > 0) {
    lines.push("/-! ## 5. Declarative Quantitative Formulas (ValueExpr) -/", "", ...quantLines);
  }

  // v0.5 (P1): Projected K3 Rule Evaluators (`Input_*`, `evalPreconditions_*`, `evalExceptions_*`, `evalActive_*`)
  lines.push("/-! ## 5b. Projected K3 Rule Evaluators (End-to-End Rule Semantics) -/", "");
  for (const rule of pkg.rules) {
    lines.push(...emitRuleK3EvaluatorLean(rule));
  }

  // Kernel-verified sanity theorems
  lines.push(
    "/-! ## 6. Auto-Generated Kernel Verification Theorems -/",
    "",
    `theorem generated_rules_count : allRules.length = ${pkg.rules.length} := rfl`,
    "",
    `theorem generated_source_spans_count : allSourceSpans.length = ${pkg.sourceTexts.length} := rfl`,
    "",
    "theorem all_rules_hohfeld_correlative_involution :",
    "    allRules.all (fun r => r.effect.correlative.correlative == r.effect) = true := by",
    "  decide",
    "",
    "theorem all_rules_hohfeld_opposite_involution :",
    "    allRules.all (fun r => r.effect.opposite.opposite == r.effect) = true := by",
    "  decide",
    "",
    `end LexKernel.Generated.${moduleName}`,
    "",
  );

  return {
    moduleName,
    artifact: {
      relativePath,
      kind: "lean4",
      content: lines.join("\n"),
    },
    embeddedHashes,
  };
}
