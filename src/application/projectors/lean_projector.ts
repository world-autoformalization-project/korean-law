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
  canonicalJudgmentKey,
  getEffectiveProofStandard,
  getPositionAction,
  getPositionBeneficiary,
  parseIsoDate,
  resolveBurdenRoleFromProposition,
  resolveCanonicalBurdenBearer,
  type BiTemporalTable,
  type ConditionExpr,
  type HohfeldPosition,
  type IsoDate,
  type LegalValidity,
  type NormDependency,
  type ProofStandard,
  type StatutePackage,
  type StatutoryRule,
  type StatutorySlot,
  type TemporalAnchorKey,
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

export function toLeanIdent(raw: string): string {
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
  visitedParams: ReadonlySet<string> = new Set(),
): void {
  switch (expr.op) {
    case "const":
      return;
    case "factNum":
      numKeys.add(expr.key);
      return;
    case "param": {
      if (visitedParams.has(expr.key)) {
        throw new Error(`Cyclic ValueExpr.param reference detected: '${expr.key}'`);
      }
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      if (bound) {
        const nextVisited = new Set(visitedParams);
        nextVisited.add(expr.key);
        collectValueExprParams(bound, numKeys, strKeys, boolKeys, needsDate, ruleParameters, nextVisited);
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
        collectValueExprParams(a, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      }
      return;
    case "sub":
      collectValueExprParams(expr.left, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.right, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "divFloor":
    case "divRatio":
      collectValueExprParams(expr.numerator, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.denominator, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "clamp":
      collectValueExprParams(expr.value, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.minVal, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.maxVal, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "if":
      collectCondParams(expr.condition, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.thenExpr, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.elseExpr, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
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
  visitedParams: ReadonlySet<string> = new Set(),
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
    case "judgment":
      boolKeys.add(`j_${toLeanIdent(canonicalJudgmentKey(expr.key))}`);
      return;
    case "cmp":
      if (typeof expr.value === "number" || expr.value === null) numKeys.add(expr.key);
      else if (typeof expr.value === "string") strKeys.add(expr.key);
      else boolKeys.add(expr.key);
      return;
    case "cmpExpr":
      collectValueExprParams(expr.left, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      collectValueExprParams(expr.right, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "temporal":
      boolKeys.add("temporalCheckPassed");
      return;
    case "not":
      collectCondParams(expr.arg, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectCondParams(a, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
      return;
    case "guardedFallback":
      collectCondParams(expr.primary, numKeys, strKeys, boolKeys, needsDate, ruleParameters, visitedParams);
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
    case "judgment":
      return `j_${toLeanIdent(canonicalJudgmentKey(expr.key))}`;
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
            : `(${assertLeanSafeInt(expr.value, `cmp(${expr.key})`)} : Int)`;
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

function assertLeanSafeInt(value: number, context: string): number {
  if (!Number.isSafeInteger(value)) {
    throw new Error(
      `Lean 4 projection requires exact safe integers (${context} received ${String(value)})`,
    );
  }
  return value;
}

function emitLeanValueExpr(
  expr: ValueExpr,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
  visitedParams: ReadonlySet<string> = new Set(),
): string {
  switch (expr.op) {
    case "const":
      return `(${assertLeanSafeInt(expr.value, "ValueExpr.const")} : Int)`;
    case "factNum":
      return toLeanIdent(expr.key);
    case "param": {
      if (visitedParams.has(expr.key)) {
        throw new Error(`Cyclic ValueExpr.param reference detected: '${expr.key}'`);
      }
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      if (!bound) return `param_${toLeanIdent(expr.key)}`;
      const nextVisited = new Set(visitedParams);
      nextVisited.add(expr.key);
      return emitLeanValueExpr(bound, ruleParameters, nextVisited);
    }
    case "add":
      return expr.args.length === 0
        ? "(0 : Int)"
        : `(${expr.args.map((a) => emitLeanValueExpr(a, ruleParameters, visitedParams)).join(" + ")})`;
    case "sub":
      return `(${emitLeanValueExpr(expr.left, ruleParameters, visitedParams)} - ${emitLeanValueExpr(expr.right, ruleParameters, visitedParams)})`;
    case "mul":
      return expr.args.length === 0
        ? "(1 : Int)"
        : `(${expr.args.map((a) => emitLeanValueExpr(a, ruleParameters, visitedParams)).join(" * ")})`;
    case "divFloor":
      return `(intFloorDiv ${emitLeanValueExpr(expr.numerator, ruleParameters, visitedParams)} ${emitLeanValueExpr(expr.denominator, ruleParameters, visitedParams)})`;
    case "divRatio":
      throw new Error(
        `Lean 4 integer projection does not support floating-point ValueExpr.divRatio (${expr.label ?? "unnamed"}); use scaled integer divFloor instead.`,
      );
    case "min":
      return expr.args.reduce((acc, cur, idx) =>
        idx === 0
          ? emitLeanValueExpr(cur, ruleParameters, visitedParams)
          : `(intMin ${acc} ${emitLeanValueExpr(cur, ruleParameters, visitedParams)})`,
      "(0 : Int)");
    case "max":
      return expr.args.reduce((acc, cur, idx) =>
        idx === 0
          ? emitLeanValueExpr(cur, ruleParameters, visitedParams)
          : `(intMax ${acc} ${emitLeanValueExpr(cur, ruleParameters, visitedParams)})`,
      "(0 : Int)");
    case "clamp":
      return `(intMin ${emitLeanValueExpr(expr.maxVal, ruleParameters, visitedParams)} (intMax ${emitLeanValueExpr(expr.minVal, ruleParameters, visitedParams)} ${emitLeanValueExpr(expr.value, ruleParameters, visitedParams)}))`;
    case "if":
      return `(if ${emitLeanCondition(expr.condition, ruleParameters)} then ${emitLeanValueExpr(expr.thenExpr, ruleParameters, visitedParams)} else ${emitLeanValueExpr(expr.elseExpr, ruleParameters, visitedParams)})`;
    case "tableLookup": {
      const tblIdent = `table_${toLeanIdent(expr.tableId)}`;
      const keysList = Object.entries(expr.matchFactKeys)
        .map(([col, fk]) => `(${leanStr(col)}, ${toLeanIdent(fk)})`)
        .join(", ");
      const fallback =
        expr.defaultValue !== undefined
          ? `(${assertLeanSafeInt(expr.defaultValue, `tableLookup(${expr.tableId}).defaultValue`)} : Int)`
          : "(0 : Int)";
      return `(lookupTableInt ${tblIdent} anchorDate [${keysList}] ${leanStr(expr.valueColumn)} ${fallback})`;
    }
  }
}

export type LeanRuleFieldKind =
  | "date"
  | "nullableInt"
  | "stringFact"
  | "epistemicInput"
  | "slotInput"
  | "optBool"
  | "truth3"
  | "bool";

export interface RuleLeanInputField {
  readonly fieldName: string;
  readonly kind: LeanRuleFieldKind;
  readonly sourceKind:
    | "fact"
    | "slot"
    | "ruleEffective"
    | "judgment"
    | "temporal"
    | "hasEvent"
    | "anchorDate"
    | "param";
  readonly rawKey: string;
  readonly temporalCheck?: TemporalConditionCheck;
  readonly dependency?: NormDependency;
  readonly tableId?: string;
  readonly temporalAnchorKey?: TemporalAnchorKey;
}

function setRuleField(
  fields: Map<string, RuleLeanInputField>,
  entry: RuleLeanInputField,
): void {
  const existing = fields.get(entry.fieldName);
  if (!existing) {
    fields.set(entry.fieldName, entry);
    return;
  }
  if (
    existing.kind !== entry.kind ||
    existing.sourceKind !== entry.sourceKind ||
    existing.rawKey !== entry.rawKey
  ) {
    throw new Error(
      `Lean 4 Input schema conflict on field '${entry.fieldName}': ` +
        `existing=(${existing.sourceKind}:${existing.kind}, rawKey='${existing.rawKey}') vs ` +
        `incoming=(${entry.sourceKind}:${entry.kind}, rawKey='${entry.rawKey}'). ` +
        `Fact keys on a rule must have a single consistent primitive type and unique Lean identifier.`,
    );
  }
}

export function temporalFieldName(check: TemporalConditionCheck): string {
  switch (check.kind) {
    case "nextDayZeroHourReached":
      return `temporal_nextDay_${check.requiredEventKeys.map(toLeanIdent).join("_")}_asOf_${toLeanIdent(check.asOfEventKey ?? "asOf")}`;
    case "periodElapsed": {
      const flags = [
        check.excludeStartDay === false ? "incStart" : "excStart",
        check.adjustHoliday ? "adjHol" : "noHol",
        check.inclusiveOfExpiryDay ? "incExp" : "excExp",
      ].join("_");
      return `temporal_periodElapsed_${toLeanIdent(check.fromEventKey)}_${toLeanIdent(String(check.amount))}_${toLeanIdent(check.unit)}_${flags}_asOf_${toLeanIdent(check.asOfEventKey ?? "asOf")}`;
    }
    case "withinBackwardMonthWindow":
      return `temporal_window_${toLeanIdent(check.referenceExpiryEventKey)}_${toLeanIdent(check.eventKey ?? "asOf")}_${toLeanIdent(String(check.startMonthsBefore))}_${toLeanIdent(String(check.endMonthsBefore))}`;
    case "dateBefore":
    case "dateOnOrBefore":
    case "dateAfter":
    case "dateOnOrAfter":
      return `temporal_${check.kind}_${toLeanIdent(check.leftEventKey)}_${toLeanIdent(check.rightEventKey)}`;
  }
}

function resolveTableLookupAnchorKey(
  expr: Extract<ValueExpr, { readonly op: "tableLookup" }>,
  rule: StatutoryRule,
  tables?: ReadonlyArray<BiTemporalTable>,
): TemporalAnchorKey {
  const table = tables?.find((t) => t.tableId === expr.tableId);
  return expr.temporalAnchorKey ?? table?.temporalAnchorKey ?? rule.temporalAnchorKey ?? "asOf";
}

function anchorDateFieldName(anchorKey: TemporalAnchorKey): string {
  return `anchorDate_${toLeanIdent(anchorKey)}`;
}

function collectK3ValueExprFields(
  expr: ValueExpr,
  fields: Map<string, RuleLeanInputField>,
  rule: StatutoryRule,
  tables?: ReadonlyArray<BiTemporalTable>,
  visitedParams: ReadonlySet<string> = new Set(),
): void {
  switch (expr.op) {
    case "const":
      assertLeanSafeInt(expr.value, `rule ${rule.id} ValueExpr.const`);
      return;
    case "factNum":
      setRuleField(fields, {
        fieldName: toLeanIdent(expr.key),
        kind: "nullableInt",
        sourceKind: "fact",
        rawKey: expr.key,
      });
      return;
    case "param": {
      if (visitedParams.has(expr.key)) {
        throw new Error(`Cyclic ValueExpr.param reference '${expr.key}' in rule '${rule.id}'`);
      }
      const bound = rule.parameters?.[expr.key] ?? expr.defaultExpr;
      if (bound) {
        const nextVisited = new Set(visitedParams);
        nextVisited.add(expr.key);
        collectK3ValueExprFields(bound, fields, rule, tables, nextVisited);
      } else {
        setRuleField(fields, {
          fieldName: `param_${toLeanIdent(expr.key)}`,
          kind: "nullableInt",
          sourceKind: "param",
          rawKey: expr.key,
        });
      }
      return;
    }
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) collectK3ValueExprFields(a, fields, rule, tables, visitedParams);
      return;
    case "sub":
      collectK3ValueExprFields(expr.left, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.right, fields, rule, tables, visitedParams);
      return;
    case "divFloor":
      collectK3ValueExprFields(expr.numerator, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.denominator, fields, rule, tables, visitedParams);
      return;
    case "divRatio":
      throw new Error(
        `Lean 4 integer projection does not support floating-point ValueExpr.divRatio in rule '${rule.id}'; use scaled integer divFloor instead.`,
      );
    case "clamp":
      collectK3ValueExprFields(expr.value, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.minVal, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.maxVal, fields, rule, tables, visitedParams);
      return;
    case "if":
      collectK3ConditionFields(expr.condition, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.thenExpr, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.elseExpr, fields, rule, tables, visitedParams);
      return;
    case "tableLookup": {
      if (expr.defaultValue !== undefined) {
        assertLeanSafeInt(expr.defaultValue, `rule ${rule.id} tableLookup(${expr.tableId}).defaultValue`);
      }
      const resolvedAnchor = resolveTableLookupAnchorKey(expr, rule, tables);
      setRuleField(fields, {
        fieldName: anchorDateFieldName(resolvedAnchor),
        kind: "date",
        sourceKind: "anchorDate",
        rawKey: resolvedAnchor,
        tableId: expr.tableId,
        temporalAnchorKey: resolvedAnchor,
      });
      for (const fk of Object.values(expr.matchFactKeys)) {
        setRuleField(fields, {
          fieldName: toLeanIdent(fk),
          kind: "stringFact",
          sourceKind: "fact",
          rawKey: fk,
        });
      }
      return;
    }
  }
}

function collectK3ConditionFields(
  expr: ConditionExpr | undefined,
  fields: Map<string, RuleLeanInputField>,
  rule: StatutoryRule,
  tables?: ReadonlyArray<BiTemporalTable>,
  visitedParams: ReadonlySet<string> = new Set(),
): void {
  if (!expr) return;
  switch (expr.op) {
    case "fact":
      setRuleField(fields, {
        fieldName: toLeanIdent(expr.key),
        kind: "epistemicInput",
        sourceKind: "fact",
        rawKey: expr.key,
      });
      return;
    case "slot":
      setRuleField(fields, {
        fieldName: `slot_${toLeanIdent(expr.slotId)}`,
        kind: "slotInput",
        sourceKind: "slot",
        rawKey: expr.slotId,
      });
      return;
    case "ruleEffective": {
      const dep: NormDependency = expr.dependency ?? "normAccepted";
      const depSuffix = dep !== "normAccepted" ? `_${toLeanIdent(dep)}` : "";
      setRuleField(fields, {
        fieldName: `eff_${toLeanIdent(expr.ruleId)}${depSuffix}`,
        kind: "truth3",
        sourceKind: "ruleEffective",
        rawKey: expr.ruleId,
        dependency: dep,
      });
      return;
    }
    case "judgment": {
      const ck = canonicalJudgmentKey(expr.key);
      setRuleField(fields, {
        fieldName: `j_${toLeanIdent(ck)}`,
        kind: "truth3",
        sourceKind: "judgment",
        rawKey: ck,
      });
      return;
    }
    case "cmp":
      if (typeof expr.value === "number" || expr.value === null) {
        if (typeof expr.value === "number") {
          assertLeanSafeInt(expr.value, `rule ${rule.id} cmp(${expr.key})`);
        }
        setRuleField(fields, {
          fieldName: toLeanIdent(expr.key),
          kind: "nullableInt",
          sourceKind: "fact",
          rawKey: expr.key,
        });
      } else if (typeof expr.value === "string") {
        setRuleField(fields, {
          fieldName: toLeanIdent(expr.key),
          kind: "stringFact",
          sourceKind: "fact",
          rawKey: expr.key,
        });
      } else {
        setRuleField(fields, {
          fieldName: toLeanIdent(expr.key),
          kind: "epistemicInput",
          sourceKind: "fact",
          rawKey: expr.key,
        });
      }
      return;
    case "cmpExpr":
      collectK3ValueExprFields(expr.left, fields, rule, tables, visitedParams);
      collectK3ValueExprFields(expr.right, fields, rule, tables, visitedParams);
      return;
    case "temporal":
      setRuleField(fields, {
        fieldName: temporalFieldName(expr.check),
        kind: "optBool",
        sourceKind: "temporal",
        rawKey: JSON.stringify(expr.check),
        temporalCheck: expr.check,
      });
      return;
    case "guardedFallback":
      collectK3ConditionFields(expr.primary, fields, rule, tables, visitedParams);
      collectK3ConditionFields(expr.fallback, fields, rule, tables, visitedParams);
      return;
    case "not":
      collectK3ConditionFields(expr.arg, fields, rule, tables, visitedParams);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectK3ConditionFields(a, fields, rule, tables, visitedParams);
      return;
  }
}

function ensureGuardedFallbackEventFlagsInValueExpr(
  expr: ValueExpr | undefined,
  fields: Map<string, RuleLeanInputField>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
  visitedParams: ReadonlySet<string> = new Set(),
): void {
  if (!expr) return;
  switch (expr.op) {
    case "param": {
      if (visitedParams.has(expr.key)) return;
      const bound = ruleParameters?.[expr.key] ?? expr.defaultExpr;
      if (!bound) return;
      const nextVisited = new Set(visitedParams);
      nextVisited.add(expr.key);
      ensureGuardedFallbackEventFlagsInValueExpr(bound, fields, ruleParameters, nextVisited);
      return;
    }
    case "add":
    case "mul":
    case "min":
    case "max":
      for (const a of expr.args) {
        ensureGuardedFallbackEventFlagsInValueExpr(a, fields, ruleParameters, visitedParams);
      }
      return;
    case "sub":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.left, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.right, fields, ruleParameters, visitedParams);
      return;
    case "divFloor":
    case "divRatio":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.numerator, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.denominator, fields, ruleParameters, visitedParams);
      return;
    case "clamp":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.value, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.minVal, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.maxVal, fields, ruleParameters, visitedParams);
      return;
    case "if":
      ensureGuardedFallbackEventFlags(expr.condition, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.thenExpr, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.elseExpr, fields, ruleParameters, visitedParams);
      return;
    default:
      return;
  }
}

function ensureGuardedFallbackEventFlags(
  expr: ConditionExpr | undefined,
  fields: Map<string, RuleLeanInputField>,
  ruleParameters?: Readonly<Record<string, ValueExpr>>,
  visitedParams: ReadonlySet<string> = new Set(),
): void {
  if (!expr) return;
  switch (expr.op) {
    case "guardedFallback":
      for (const k of expr.canonicalKeys) {
        const ident = toLeanIdent(k);
        // Always register `hasEvent_<ident> : Bool` so timeline.events[k] OR non-fact canonical keys
        // mirror TS `isCanonicalInputPresent(k, facts, timeline)` bit-for-bit without collisions.
        setRuleField(fields, {
          fieldName: `hasEvent_${ident}`,
          kind: "bool",
          sourceKind: "hasEvent",
          rawKey: k,
        });
      }
      ensureGuardedFallbackEventFlags(expr.primary, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlags(expr.fallback, fields, ruleParameters, visitedParams);
      return;
    case "cmpExpr":
      ensureGuardedFallbackEventFlagsInValueExpr(expr.left, fields, ruleParameters, visitedParams);
      ensureGuardedFallbackEventFlagsInValueExpr(expr.right, fields, ruleParameters, visitedParams);
      return;
    case "not":
      ensureGuardedFallbackEventFlags(expr.arg, fields, ruleParameters, visitedParams);
      return;
    case "and":
    case "or":
      for (const a of expr.args) {
        ensureGuardedFallbackEventFlags(a, fields, ruleParameters, visitedParams);
      }
      return;
    default:
      return;
  }
}

/**
 * Single Source of Truth for a rule's projected Lean 4 `Input_<R>` field schema.
 * Shared by `projectToLean4` and `projectConformanceToLean4` (zero schema drift).
 */
export function collectRuleLeanInputSpec(
  rule: StatutoryRule,
  tables?: ReadonlyArray<BiTemporalTable>,
): ReadonlyArray<RuleLeanInputField> {
  const fields = new Map<string, RuleLeanInputField>();
  collectK3ConditionFields(rule.preconditions, fields, rule, tables);
  collectK3ConditionFields(rule.exceptions, fields, rule, tables);
  ensureGuardedFallbackEventFlags(rule.preconditions, fields, rule.parameters);
  ensureGuardedFallbackEventFlags(rule.exceptions, fields, rule.parameters);
  return Object.freeze(
    Array.from(fields.values()).sort((a, b) => a.fieldName.localeCompare(b.fieldName)),
  );
}

function leanOptProofStd(std: ProofStandard | undefined): string {
  return std ? `(some .${std})` : "none";
}

function leanOptStringArg(s: string | null | undefined): string {
  return s ? `(some ${leanStr(s)})` : "none";
}

function leanCmpOp(op: string): string {
  switch (op) {
    case "<":
      return ".lt";
    case "<=":
      return ".le";
    case ">":
      return ".gt";
    case ">=":
      return ".ge";
    case "==":
      return ".eq";
    default:
      return ".ne";
  }
}

function intCmpFnApprox(op: string): string {
  switch (op) {
    case "<=":
      return "aiLe";
    case "<":
      return "aiLt";
    case ">=":
      return "aiGe";
    case ">":
      return "aiGt";
    case "==":
      return "aiEq";
    default:
      return "aiNe";
  }
}

function emitGuardedFallbackGuardLean(
  expr: Extract<ConditionExpr, { readonly op: "guardedFallback" }>,
  fields: ReadonlyMap<string, RuleLeanInputField>,
): string {
  const joiner = expr.disablePolicy === "allPresentDisablesFallback" ? " && " : " || ";
  const checks = expr.canonicalKeys.map((k) => {
    const ident = toLeanIdent(k);
    const fieldDef = fields.get(ident);
    if (
      fieldDef &&
      (fieldDef.kind === "nullableInt" ||
        fieldDef.kind === "epistemicInput" ||
        fieldDef.kind === "stringFact")
    ) {
      return `(inp.${ident}.isPresent || inp.hasEvent_${ident})`;
    }
    return `inp.hasEvent_${ident}`;
  });
  return checks.length === 0 ? "false" : `(${checks.join(joiner)})`;
}

/**
 * Unified AFT `ApproxResult ApproxBool` emitter used inside `ValueExpr.if.condition`
 * (retires legacy `CondEval`), mirroring TypeScript `evalConditionExprApprox` 1:1.
 */
function emitIfConditionLean(
  expr: ConditionExpr,
  fields: ReadonlyMap<string, RuleLeanInputField>,
  rule: StatutoryRule,
  proponentActor: string,
  slotsById: ReadonlyMap<string, StatutorySlot>,
  tables?: ReadonlyArray<BiTemporalTable>,
  visitedParams: ReadonlySet<string> = new Set(),
): string {
  switch (expr.op) {
    case "cmp": {
      const field = `inp.${toLeanIdent(expr.key)}`;
      const reqStd = leanOptProofStd(getEffectiveProofStandard(expr));
      const op = leanCmpOp(expr.comparator);
      if (expr.value === null) {
        return `(${field}.evalNullCmpEpistemicApprox ${reqStd} ${op})`;
      }
      if (typeof expr.value === "number") {
        const rhs = `(${assertLeanSafeInt(expr.value, `rule ${rule.id} cmp(${expr.key})`)} : Int)`;
        return `(${field}.evalIntCmpEpistemicApprox ${reqStd} ${op} ${rhs})`;
      }
      if (typeof expr.value === "string") {
        return `(${field}.evalCmpStrEpistemicApprox ${reqStd} ${op} ${leanStr(expr.value)})`;
      }
      return `(ApproxResult.ok ${emitRuleConditionLean(expr, fields, "epistemic", "preconditions", false, rule, proponentActor, slotsById, tables, visitedParams)})`;
    }
    case "cmpExpr":
      return `(${intCmpFnApprox(expr.comparator)} ${emitK3ValueExprLean(expr.left, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.right, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "guardedFallback": {
      const guardExpr = emitGuardedFallbackGuardLean(expr, fields);
      return `(abGuardedFallback ${guardExpr} ${emitIfConditionLean(expr.primary, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitIfConditionLean(expr.fallback, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    }
    case "not":
      return `(abNot ${emitIfConditionLean(expr.arg, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "and":
      return expr.args.length === 0
        ? "(ApproxResult.ok .tTrue)"
        : `(abAndList [${expr.args.map((a) => emitIfConditionLean(a, fields, rule, proponentActor, slotsById, tables, visitedParams)).join(", ")}])`;
    case "or":
      return expr.args.length === 0
        ? "(ApproxResult.ok .tFalse)"
        : `(abOrList [${expr.args.map((a) => emitIfConditionLean(a, fields, rule, proponentActor, slotsById, tables, visitedParams)).join(", ")}])`;
    default:
      return `(ApproxResult.ok ${emitRuleConditionLean(expr, fields, "epistemic", "preconditions", false, rule, proponentActor, slotsById, tables, visitedParams)})`;
  }
}

/**
 * Unified AFT `ApproxResult ApproxInt` emitter for `ValueExpr` trees
 * (retires legacy `EvalInt`), 1:1 isomorphic to TypeScript `evalValueExprApprox`.
 */
function emitK3ValueExprLean(
  expr: ValueExpr,
  fields: ReadonlyMap<string, RuleLeanInputField>,
  rule: StatutoryRule,
  proponentActor: string,
  slotsById: ReadonlyMap<string, StatutorySlot>,
  tables?: ReadonlyArray<BiTemporalTable>,
  visitedParams: ReadonlySet<string> = new Set(),
): string {
  switch (expr.op) {
    case "const":
      return `(ApproxResult.ok (ApproxInt.exact (${assertLeanSafeInt(expr.value, `rule ${rule.id} ValueExpr.const`)} : Int)))`;
    case "factNum":
      return `inp.${toLeanIdent(expr.key)}.toApproxInt`;
    case "param": {
      if (visitedParams.has(expr.key)) {
        throw new Error(`Cyclic ValueExpr.param reference '${expr.key}' in rule '${rule.id}'`);
      }
      const bound = rule.parameters?.[expr.key] ?? expr.defaultExpr;
      if (!bound) return `inp.param_${toLeanIdent(expr.key)}.toApproxInt`;
      const nextVisited = new Set(visitedParams);
      nextVisited.add(expr.key);
      return emitK3ValueExprLean(bound, fields, rule, proponentActor, slotsById, tables, nextVisited);
    }
    case "add":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)
            : `(aiAdd ${acc} ${emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)})`,
        "(ApproxResult.ok (ApproxInt.exact (0 : Int)))",
      );
    case "sub":
      return `(aiSub ${emitK3ValueExprLean(expr.left, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.right, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "mul":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)
            : `(aiMul ${acc} ${emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)})`,
        "(ApproxResult.ok (ApproxInt.exact (1 : Int)))",
      );
    case "divFloor":
      return `(aiFdiv ${emitK3ValueExprLean(expr.numerator, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.denominator, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "divRatio":
      throw new Error(
        `Lean 4 integer projection does not support floating-point ValueExpr.divRatio in rule '${rule.id}'; use scaled integer divFloor instead.`,
      );
    case "min":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)
            : `(aiMin ${acc} ${emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)})`,
        "ApproxResult.definitelyErr",
      );
    case "max":
      return expr.args.reduce(
        (acc, cur, idx) =>
          idx === 0
            ? emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)
            : `(aiMax ${acc} ${emitK3ValueExprLean(cur, fields, rule, proponentActor, slotsById, tables, visitedParams)})`,
        "ApproxResult.definitelyErr",
      );
    case "clamp":
      return `(aiMin ${emitK3ValueExprLean(expr.maxVal, fields, rule, proponentActor, slotsById, tables, visitedParams)} (aiMax ${emitK3ValueExprLean(expr.minVal, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.value, fields, rule, proponentActor, slotsById, tables, visitedParams)}))`;
    case "if":
      // Mirrors TS `evalValueExprApprox`: `ValueExpr.if` evaluates its condition in pure Epistemic (L1) mode
      // with unified `ApproxResult ApproxBool` error propagation and interval hull join.
      return `(aiIf ${emitIfConditionLean(expr.condition, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.thenExpr, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.elseExpr, fields, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "tableLookup": {
      const tblIdent = `table_${toLeanIdent(expr.tableId)}`;
      const resolvedAnchor = resolveTableLookupAnchorKey(expr, rule, tables);
      const dateField = anchorDateFieldName(resolvedAnchor);
      const keysList = Object.entries(expr.matchFactKeys)
        .map(([col, fk]) => `(${leanStr(col)}, inp.${toLeanIdent(fk)}.toLookupKey)`)
        .join(", ");
      const fallback =
        expr.defaultValue !== undefined
          ? `(some (${assertLeanSafeInt(expr.defaultValue, `rule ${rule.id} tableLookup(${expr.tableId}).defaultValue`)} : Int))`
          : "none";
      return `(lookupTableApproxInt ${tblIdent} inp.${dateField} [${keysList}] ${leanStr(expr.valueColumn)} ${fallback})`;
    }
  }
}

/**
 * Unified 1:1 Lean 4 ConditionExpr emitter mirroring TypeScript `evalConditionCore`
 * across both Layer 1 (`"epistemic"`) and Layer 2 (`"adjudicative"`) with exact
 * per-occurrence polarity (`branch`, `negatedInBranch`) and canonical 3-tier burden precedence.
 */
function emitRuleConditionLean(
  expr: ConditionExpr,
  fields: ReadonlyMap<string, RuleLeanInputField>,
  mode: "epistemic" | "adjudicative",
  branch: "preconditions" | "exceptions",
  negatedInBranch: boolean,
  rule: StatutoryRule,
  proponentActor: string,
  slotsById: ReadonlyMap<string, StatutorySlot>,
  tables?: ReadonlyArray<BiTemporalTable>,
  visitedParams: ReadonlySet<string> = new Set(),
): string {
  const leanBranch = `.${branch}`;
  const leanNeg = negatedInBranch ? "true" : "false";
  const leanProp = leanStr(proponentActor);

  switch (expr.op) {
    case "fact": {
      const reqStd = leanOptProofStd(getEffectiveProofStandard(expr));
      const field = `inp.${toLeanIdent(expr.key)}`;
      if (mode === "epistemic") {
        return `(${field}.evalEpistemic ${reqStd})`;
      }
      const staticBearer = leanOptStringArg(resolveCanonicalBurdenBearer(expr, undefined, null));
      const explicitRole = expr.burdenOfProof
        ? `(some .${resolveBurdenRoleFromProposition(expr.burdenOfProof.role)})`
        : "none";
      return `(${field}.evalAdjudicative ${reqStd} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
    }
    case "slot": {
      const slot = slotsById.get(expr.slotId);
      const reqStd = leanOptProofStd(getEffectiveProofStandard(expr, slot));
      const field = `inp.slot_${toLeanIdent(expr.slotId)}`;
      if (mode === "epistemic") {
        return `(${field}.evalEpistemic ${reqStd})`;
      }
      const staticBearer = leanOptStringArg(resolveCanonicalBurdenBearer(expr, slot, null));
      const explicitRole = expr.burdenOfProof
        ? `(some .${resolveBurdenRoleFromProposition(expr.burdenOfProof.role)})`
        : "none";
      return `(${field}.evalAdjudicative ${reqStd} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
    }
    case "ruleEffective": {
      const dep: NormDependency = expr.dependency ?? "normAccepted";
      const depSuffix = dep !== "normAccepted" ? `_${toLeanIdent(dep)}` : "";
      return `inp.eff_${toLeanIdent(expr.ruleId)}${depSuffix}`;
    }
    case "judgment":
      return `inp.j_${toLeanIdent(canonicalJudgmentKey(expr.key))}`;
    case "cmp": {
      const field = `inp.${toLeanIdent(expr.key)}`;
      const reqStd = leanOptProofStd(getEffectiveProofStandard(expr));
      const staticBearer = leanOptStringArg(resolveCanonicalBurdenBearer(expr, undefined, null));
      const explicitRole = expr.burdenOfProof
        ? `(some .${resolveBurdenRoleFromProposition(expr.burdenOfProof.role)})`
        : "none";
      const op = leanCmpOp(expr.comparator);

      if (expr.value === null) {
        return mode === "epistemic"
          ? `(${field}.evalNullCmpEpistemic ${reqStd} ${op})`
          : `(${field}.evalNullCmpAdjudicative ${reqStd} ${op} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
      }
      if (typeof expr.value === "number") {
        const rhs = `(${assertLeanSafeInt(expr.value, `rule ${rule.id} cmp(${expr.key})`)} : Int)`;
        return mode === "epistemic"
          ? `(${field}.evalIntCmpEpistemic ${reqStd} ${op} ${rhs})`
          : `(${field}.evalIntCmpAdjudicative ${reqStd} ${op} ${rhs} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
      }
      if (typeof expr.value === "string") {
        const rhs = leanStr(expr.value);
        return mode === "epistemic"
          ? `(${field}.evalCmpStrEpistemic ${reqStd} ${op} ${rhs})`
          : `(${field}.evalCmpStrAdjudicative ${reqStd} ${op} ${rhs} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
      }
      const rhs = expr.value ? "true" : "false";
      return mode === "epistemic"
        ? `(${field}.evalCmpBoolEpistemic ${reqStd} ${op} ${rhs})`
        : `(${field}.evalCmpBoolAdjudicative ${reqStd} ${op} ${rhs} ${staticBearer} ${leanProp} ${leanBranch} ${leanNeg} ${explicitRole})`;
    }
    case "cmpExpr":
      return `(approxBoolToTruth3 (${intCmpFnApprox(expr.comparator)} ${emitK3ValueExprLean(expr.left, fields, rule, proponentActor, slotsById, tables, visitedParams)} ${emitK3ValueExprLean(expr.right, fields, rule, proponentActor, slotsById, tables, visitedParams)}))`;
    case "temporal":
      return `(optBoolToTruth3 inp.${temporalFieldName(expr.check)})`;
    case "guardedFallback": {
      const guardExpr = emitGuardedFallbackGuardLean(expr, fields);
      return `(evalGuardedFallback ${guardExpr} ${emitRuleConditionLean(expr.primary, fields, mode, branch, negatedInBranch, rule, proponentActor, slotsById, tables, visitedParams)} ${emitRuleConditionLean(expr.fallback, fields, mode, branch, negatedInBranch, rule, proponentActor, slotsById, tables, visitedParams)})`;
    }
    case "not":
      return `(k3Not ${emitRuleConditionLean(expr.arg, fields, mode, branch, !negatedInBranch, rule, proponentActor, slotsById, tables, visitedParams)})`;
    case "and":
      return expr.args.length === 0
        ? ".tTrue"
        : `(k3And [${expr.args.map((a) => emitRuleConditionLean(a, fields, mode, branch, negatedInBranch, rule, proponentActor, slotsById, tables, visitedParams)).join(", ")}])`;
    case "or":
      return expr.args.length === 0
        ? ".tFalse"
        : `(k3Or [${expr.args.map((a) => emitRuleConditionLean(a, fields, mode, branch, negatedInBranch, rule, proponentActor, slotsById, tables, visitedParams)).join(", ")}])`;
  }
}

function fieldTypeAndDefault(kind: LeanRuleFieldKind): string {
  switch (kind) {
    case "date":
      return "Date := { year := 1970, month := 1, day := 1 }";
    case "nullableInt":
      return "NullableInt := .missing";
    case "stringFact":
      return "StringFactInput := .omitted";
    case "epistemicInput":
      return "EpistemicInput := .omitted";
    case "slotInput":
      return "SlotInput := .undecided";
    case "optBool":
      return "Option Bool := none";
    case "truth3":
      return "Truth3 := .tUnknown";
    case "bool":
      return "Bool := false";
  }
}

function emitRuleK3EvaluatorLean(
  rule: StatutoryRule,
  tables?: ReadonlyArray<BiTemporalTable>,
): string[] {
  const rIdent = toLeanIdent(rule.id);
  const specList = collectRuleLeanInputSpec(rule, tables);
  const fields = new Map(specList.map((f) => [f.fieldName, f]));
  const proponentActor = rule.proponentParty ?? getPositionBeneficiary(rule.effect);
  const slotsById = new Map(rule.slots.map((s) => [s.slotId, s]));

  const lines: string[] = [
    `/-- ${rule.id} (${rule.source.articlePath}): Projected 4-Layer Rule Input (proponent: ${proponentActor}) -/`,
    `structure Input_${rIdent} where`,
  ];
  for (const f of specList) {
    lines.push(`  ${f.fieldName} : ${fieldTypeAndDefault(f.kind)}`);
  }
  lines.push("  deriving Repr, DecidableEq", "");

  // Layer 1: Pure Kleene K3 Epistemic
  lines.push(`def evalPreconditionsEpistemic_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(
    `  ${emitRuleConditionLean(rule.preconditions, fields, "epistemic", "preconditions", false, rule, proponentActor, slotsById, tables)}`,
    "",
  );
  lines.push(
    rule.exceptions
      ? `def evalExceptionsEpistemic_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`
      : `def evalExceptionsEpistemic_${rIdent} (_ : Input_${rIdent}) : Truth3 :=`,
  );
  lines.push(
    rule.exceptions
      ? `  ${emitRuleConditionLean(rule.exceptions, fields, "epistemic", "exceptions", false, rule, proponentActor, slotsById, tables)}`
      : "  .tFalse",
    "",
  );
  lines.push(`def evalEpistemic_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(
    `  k3And2 (evalPreconditionsEpistemic_${rIdent} inp) (k3Not (evalExceptionsEpistemic_${rIdent} inp))`,
    "",
  );

  // Layer 2: Per-Occurrence Rosenberg Adjudicative K3
  lines.push(`def evalPreconditionsAdjudicative_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(
    `  ${emitRuleConditionLean(rule.preconditions, fields, "adjudicative", "preconditions", false, rule, proponentActor, slotsById, tables)}`,
    "",
  );
  lines.push(
    rule.exceptions
      ? `def evalExceptionsAdjudicative_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`
      : `def evalExceptionsAdjudicative_${rIdent} (_ : Input_${rIdent}) : Truth3 :=`,
  );
  lines.push(
    rule.exceptions
      ? `  ${emitRuleConditionLean(rule.exceptions, fields, "adjudicative", "exceptions", false, rule, proponentActor, slotsById, tables)}`
      : "  .tFalse",
    "",
  );
  lines.push(`def evalAdjudicative_${rIdent} (inp : Input_${rIdent}) : Truth3 :=`);
  lines.push(
    `  k3And2 (evalPreconditionsAdjudicative_${rIdent} inp) (k3Not (evalExceptionsAdjudicative_${rIdent} inp))`,
    "",
  );

  // Layer 3: Civil Pleading Closure
  lines.push(`def evalBurdenActive_${rIdent} (inp : Input_${rIdent}) : Bool :=`);
  lines.push(
    `  isBurdenActive (evalPreconditionsAdjudicative_${rIdent} inp) (evalExceptionsAdjudicative_${rIdent} inp)`,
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
      .map(([k, v]) => {
        if (typeof v !== "string") {
          throw new Error(
            `Lean 4 projection requires string BiTemporalTableRow.matchKey values (${table.tableId}.${k}=${String(v)})`,
          );
        }
        return `(${leanStr(k)}, ${leanStr(v)})`;
      })
      .join(", ");
    const vals = Object.entries(row.values)
      .map(([k, v]) => `(${leanStr(k)}, (${assertLeanSafeInt(v, `table ${table.tableId}.${k}`)} : Int))`)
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
    "import LexKernel.Semantics.Approx",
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
    "open LexKernel.Semantics",
    "",
    "/-! ## 1. Verbatim Source Spans (SHA-256 Locked) -/",
    "",
  ];

  const moduleDeclOwners = new Map<string, string>();
  const registerModuleIdent = (ident: string, owner: string): void => {
    const existing = moduleDeclOwners.get(ident);
    if (existing !== undefined && existing !== owner) {
      throw new Error(
        `Lean 4 module identifier collision in '${pkg.lawSlug}': '${ident}' claimed by both ${existing} and ${owner}`,
      );
    }
    moduleDeclOwners.set(ident, owner);
  };

  const sourceIdentById = new Map<string, string>();
  const embeddedHashes: Array<{ readonly sourceRecordId: string; readonly verbatimHash: string }> = [];

  for (const src of pkg.sourceTexts) {
    const ident = `src_${toLeanIdent(src.id)}`;
    registerModuleIdent(ident, `sourceText(${src.id})`);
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
    registerModuleIdent(ident, `slot(${slot.slotId})`);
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
      registerModuleIdent(`table_${toLeanIdent(t.tableId)}`, `table(${t.tableId})`);
      lines.push(...emitBiTemporalTableLean(t));
    }
  }

  lines.push("/-! ## 4. Atomic Statutory Rules -/", "");
  for (const rule of pkg.rules) {
    registerModuleIdent(`rule_${toLeanIdent(rule.id)}`, `rule(${rule.id})`);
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
      registerModuleIdent(fnName, `quantitativeOutput(${rule.id}.${outKey})`);
      quantLines.push(`/-- ${rule.id} (${rule.source.articlePath}): ${spec.label} [${spec.unit}] -/`);
      quantLines.push(`def ${fnName} ${params.join(" ")} : Int :=`);
      quantLines.push(`  ${emitLeanValueExpr(spec.expr, rule.parameters)}`);
      quantLines.push("");
    }
  }
  if (quantLines.length > 0) {
    lines.push("/-! ## 5. Declarative Quantitative Formulas (ValueExpr) -/", "", ...quantLines);
  }

  // v0.6: Projected 4-Layer Rule Evaluators (`Input_*`, `evalEpistemic_*`, `evalAdjudicative_*`, `evalBurdenActive_*`)
  lines.push("/-! ## 5b. Projected 4-Layer Rule Evaluators (End-to-End Rule Semantics) -/", "");
  for (const rule of pkg.rules) {
    lines.push(...emitRuleK3EvaluatorLean(rule, pkg.tables));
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
