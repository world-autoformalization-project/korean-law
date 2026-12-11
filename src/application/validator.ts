/**
 * Application Service: Static, Schema, Provenance, Lean-Sync, and Jurisprudential Validator (Gates 1 & 2)
 * v0.3: Adds UNUSED_DECLARED_SLOT, MULTI_PARAGRAPH_AGGREGATION, UNTYPED_ACTION_TERM,
 * IMPLICIT_HOHFELD_CONFLICT, MUTATIS_MUTANDIS_CYCLE, BROKEN_EXCLUDED_CLAUSE,
 * BROKEN_TABLE_REFERENCE/COLUMN, epistemic/asymmetric consistency, and full-field Plane 1 purity checks.
 *
 * Pure Application Layer: ZERO node:fs, ZERO node:child_process, ZERO concrete laws.
 */

import {
  NORM_RANK_LEVEL,
  areHohfeldPositionsEquivalent,
  canonicalActionKey,
  canonicalJudgmentKey,
  checkHohfeldContradiction,
  collectConditionLabels,
  collectFactKeys,
  collectJudgmentOccurrences,
  collectRuleAstReferences,
  collectValueExprJudgmentRefs,
  collectValueExprLabels,
  collectValueExprRuleEffectiveRefs,
  collectValueExprSlotIds,
  collectValueExprTableRefs,
  conclusionSpecToKey,
  getPositionAction,
  getPositionActors,
  getPositionBeneficiary,
  hohfeldCorrelative,
  hohfeldOpposite,
  isActionTerm,
  judgmentKeyMatchesRebut,
  juralPositionKey,
  type BiTemporalTable,
  type ConditionExpr,
  type NormRank,
  type SourceTextRecord,
  type StatutePackage,
  type StatutoryRule,
  type TableReferenceUsage,
  type ValueExpr,
} from "../domain/index.ts";
import type { LeanHashBinding, SourceRepositoryPort } from "../ports/index.ts";
import { describeValidityIncompatibility, detectImplicitConflicts } from "./conflict_detector.ts";
import { detectMutatisMutandisCycles, findUnmatchedExcludedClauses } from "./expander.ts";

export interface Diagnostic {
  readonly gate: "GATE_1_PROVENANCE" | "GATE_2_LINTER";
  readonly severity: "error" | "warning";
  readonly code: string;
  readonly ruleId?: string;
  readonly message: string;
  readonly fixHint?: string;
}

export interface LintOptions {
  readonly externalTables?: ReadonlyArray<BiTemporalTable>;
  /** Require structured ActionTerm instead of raw strings on HohfeldPosition (default: true) */
  readonly requireTypedActionTerms?: boolean;
}

const ISO_DATE_RE = /^\d{4}-\d{2}-\d{2}$/;
const SHA256_HEX_RE = /^[a-f0-9]{64}$/;
const VALID_RANKS = new Set<NormRank>([
  "constitution",
  "statute",
  "presidentialDecree",
  "ministerialRule",
  "localOrdinance",
  "contract",
]);

const PLANE2_LEAKAGE_PATTERNS: ReadonlyArray<RegExp> = [
  /대법원/,
  /전원합의체/,
  /판례/,
  /다수설/,
  /소수설/,
  /통설/,
  /학설/,
  /헌재/,
  /헌법재판소/,
  /\d{2,4}[다두도마바사카타]\d+/,
];

const MULTI_PARAGRAPH_PATTERNS: ReadonlyArray<RegExp> = [
  /제\d+항\s*[·,~-]\s*제?\d+항/,
  /제\d+~\d+항/,
  /제\d+항\s*및\s*제\d+항/,
  /제\d+조(?:의\d+)?\s*[·,~-]\s*제?\d+조/,
];

export function isMultiParagraphArticlePath(articlePath: string): boolean {
  return MULTI_PARAGRAPH_PATTERNS.some((re) => re.test(articlePath));
}

function collectRulePlane1Texts(rule: StatutoryRule): ReadonlyArray<{ readonly field: string; readonly text: string }> {
  const texts: Array<{ readonly field: string; readonly text: string }> = [
    { field: "title", text: rule.title },
    { field: "koreanSummaryTemplate", text: rule.koreanSummaryTemplate },
  ];
  for (const slot of rule.slots) {
    texts.push({ field: `slot(${slot.slotId}).label`, text: slot.label });
  }
  for (const label of collectConditionLabels(rule.preconditions)) {
    texts.push({ field: "preconditions.label", text: label });
  }
  for (const label of collectConditionLabels(rule.exceptions)) {
    texts.push({ field: "exceptions.label", text: label });
  }
  if (rule.epistemicDevice) {
    texts.push({ field: "epistemicDevice.statement", text: rule.epistemicDevice.statement });
  }
  if (rule.validityEffect) {
    if (rule.validityEffect.kind === "void" || rule.validityEffect.kind === "unenforceable") {
      texts.push({ field: "validityEffect.reason", text: rule.validityEffect.reason });
    } else if (rule.validityEffect.kind === "pendingVoid") {
      texts.push({ field: "validityEffect.cureCondition", text: rule.validityEffect.cureCondition });
    }
  }
  const act = getPositionAction(rule.effect);
  if (isActionTerm(act) && act.label) {
    texts.push({ field: "effect.action.label", text: act.label });
  }
  if (rule.quantitativeOutputs) {
    for (const [k, spec] of Object.entries(rule.quantitativeOutputs)) {
      texts.push({ field: `quantitativeOutputs.${k}.label`, text: spec.label });
      for (const vl of collectValueExprLabels(spec.expr)) {
        texts.push({ field: `quantitativeOutputs.${k}.expr`, text: vl });
      }
    }
  }
  if (rule.parameters) {
    for (const [k, expr] of Object.entries(rule.parameters)) {
      for (const vl of collectValueExprLabels(expr)) {
        texts.push({ field: `parameters.${k}`, text: vl });
      }
    }
  }
  for (const ov of rule.overrides) {
    const mod = ov.modification;
    if (!mod) continue;
    if (mod.note) texts.push({ field: `overrides(${ov.targetRuleId}).modification.note`, text: mod.note });
    if (mod.preActivation?.additionalPreconditions) {
      for (const l of collectConditionLabels(mod.preActivation.additionalPreconditions)) {
        texts.push({ field: `overrides(${ov.targetRuleId}).preActivation.additionalPreconditions`, text: l });
      }
    }
    if (mod.preActivation?.additionalExceptions) {
      for (const l of collectConditionLabels(mod.preActivation.additionalExceptions)) {
        texts.push({ field: `overrides(${ov.targetRuleId}).preActivation.additionalExceptions`, text: l });
      }
    }
    for (const pm of mod.preActivation?.parameterMods ?? []) {
      if (pm.rationale) texts.push({ field: `overrides(${ov.targetRuleId}).parameterMods.${pm.outputKey}.rationale`, text: pm.rationale });
      for (const vl of collectValueExprLabels(pm.expr)) {
        texts.push({ field: `overrides(${ov.targetRuleId}).parameterMods.${pm.outputKey}.expr`, text: vl });
      }
    }
    const postPatch = mod.postActivation?.actionPatch ?? mod.actionPatch;
    if (postPatch?.label) {
      texts.push({ field: `overrides(${ov.targetRuleId}).actionPatch.label`, text: postPatch.label });
    }
    for (const qm of [...(mod.postActivation?.quantitativeMods ?? []), ...(mod.quantitativeMods ?? [])]) {
      if (qm.rationale) texts.push({ field: `overrides(${ov.targetRuleId}).quantitativeMods.${qm.outputKey}.rationale`, text: qm.rationale });
      for (const vl of collectValueExprLabels(qm.expr)) {
        texts.push({ field: `overrides(${ov.targetRuleId}).quantitativeMods.${qm.outputKey}.expr`, text: vl });
      }
    }
  }
  if (rule.conclusions) {
    for (let idx = 0; idx < rule.conclusions.length; idx++) {
      const concl = rule.conclusions[idx]!;
      if (concl.kind === "measure") {
        if (concl.label) {
          texts.push({ field: `conclusions[${idx}].label`, text: concl.label });
        }
        for (const vl of collectValueExprLabels(concl.expr)) {
          texts.push({ field: `conclusions[${idx}].expr`, text: vl });
        }
      } else if (concl.kind === "actValidity") {
        if (concl.validity.kind === "void" || concl.validity.kind === "unenforceable") {
          texts.push({ field: `conclusions[${idx}].validity.reason`, text: concl.validity.reason });
        } else if (concl.validity.kind === "pendingVoid") {
          texts.push({ field: `conclusions[${idx}].validity.cureCondition`, text: concl.validity.cureCondition });
        }
      } else if (concl.kind === "juralPosition") {
        const cAct = getPositionAction(concl.position);
        if (isActionTerm(cAct) && cAct.label) {
          texts.push({ field: `conclusions[${idx}].position.action.label`, text: cAct.label });
        }
      }
    }
  }
  if (rule.interpretiveCommitments) {
    for (const c of rule.interpretiveCommitments) {
      texts.push({ field: `interpretiveCommitments.${c.id}.statutoryPhrase`, text: c.statutoryPhrase });
      texts.push({ field: `interpretiveCommitments.${c.id}.formalizationChoice`, text: c.formalizationChoice });
      texts.push({ field: `interpretiveCommitments.${c.id}.rationale`, text: c.rationale });
    }
  }
  return texts;
}

/** Validates source_texts.json records against the exact rules of schemas/source_texts.schema.json */
export function validateSourceTextSchema(records: ReadonlyArray<SourceTextRecord>): Diagnostic[] {
  const diagnostics: Diagnostic[] = [];
  const seenIds = new Set<string>();

  for (const rec of records) {
    if (!rec.id || rec.id.trim().length === 0) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_MISSING_ID",
        message: "source_texts.json 레코드에 빈 id가 있습니다.",
        fixHint: "schemas/source_texts.schema.json 규격에 맞는 고유 id를 지정하세요.",
      });
    } else if (seenIds.has(rec.id)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_DUPLICATE_SOURCE_ID",
        message: `중복된 source_texts.json 레코드 ID: ${rec.id}`,
        fixHint: "각 조항 레코드는 law 패키지 내에서 고유한 id를 가져야 합니다.",
      });
    }
    seenIds.add(rec.id);

    if (!VALID_RANKS.has(rec.rank)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_INVALID_RANK",
        message: `레코드 ${rec.id}의 rank("${String(rec.rank)}")가 유효하지 않습니다.`,
      });
    }
    if (!ISO_DATE_RE.test(rec.effectiveFrom)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_INVALID_DATE",
        message: `레코드 ${rec.id}의 effectiveFrom("${rec.effectiveFrom}")이 YYYY-MM-DD 형식이 아닙니다.`,
      });
    }
    if (rec.effectiveTo !== null && !ISO_DATE_RE.test(rec.effectiveTo)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_INVALID_DATE",
        message: `레코드 ${rec.id}의 effectiveTo("${rec.effectiveTo}")가 YYYY-MM-DD 형식이 아닙니다.`,
      });
    }
    if (!rec.verbatimText || rec.verbatimText.trim().length === 0) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "SCHEMA_EMPTY_VERBATIM",
        message: `레코드 ${rec.id}의 verbatimText가 비어 있습니다.`,
      });
    }
  }

  return diagnostics;
}

/** Gate 1: Schema + Verbatim SHA-256 Hash Lock + Table Source Provenance + Lean Hash Synchronization */
export function verifySourceProvenance(
  pkg: StatutePackage,
  repo: SourceRepositoryPort,
  leanHashBindings: ReadonlyArray<LeanHashBinding> = [],
): Diagnostic[] {
  const diagnostics: Diagnostic[] = [...validateSourceTextSchema(pkg.sourceTexts)];
  const sourceById = new Map(pkg.sourceTexts.map((s) => [s.id, s]));

  for (const rec of pkg.sourceTexts) {
    const expectedHash = repo.computeHash(rec.verbatimText);
    if (!SHA256_HEX_RE.test(rec.verbatimHash) || rec.verbatimHash !== expectedHash) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "HASH_MISMATCH",
        message: `원문 해시 불일치 (${rec.id} ${rec.articlePath}): stored=${rec.verbatimHash.slice(0, 12)}..., expected=${expectedHash.slice(0, 12)}...`,
        fixHint: `실행: npm run port-law -- --lock-hashes ${pkg.lawSlug}`,
      });
    }
  }

  for (const rule of pkg.rules) {
    const rec = sourceById.get(rule.source.sourceRecordId);
    if (!rec) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "MISSING_SOURCE_RECORD",
        ruleId: rule.id,
        message: `규칙 ${rule.id}가 존재하지 않는 sourceRecordId(${rule.source.sourceRecordId})를 참조합니다.`,
        fixHint: `src/laws/${pkg.lawSlug}/source_texts.json에 해당 조항 레코드를 추가하세요.`,
      });
      continue;
    }
    if (rule.source.verbatimHash !== rec.verbatimHash) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "RULE_SOURCE_DRIFT",
        ruleId: rule.id,
        message: `규칙 ${rule.id}의 SourceSpan 해시가 원문 레코드(${rec.id})와 다릅니다.`,
      });
    }
    for (const slot of rule.slots) {
      if (!sourceById.has(slot.sourceRecordId)) {
        diagnostics.push({
          gate: "GATE_1_PROVENANCE",
          severity: "error",
          code: "MISSING_SLOT_SOURCE",
          ruleId: rule.id,
          message: `슬롯 ${slot.slotId}가 존재하지 않는 원문(${slot.sourceRecordId})을 참조합니다.`,
        });
      }
    }
  }

  // Verify Bi-Temporal table rows link to real source_texts.json records
  for (const table of pkg.tables ?? []) {
    for (const row of table.rows) {
      if (!sourceById.has(row.sourceRecordId)) {
        diagnostics.push({
          gate: "GATE_1_PROVENANCE",
          severity: "error",
          code: "MISSING_TABLE_ROW_SOURCE",
          message: `Bi-Temporal 표 ${table.tableId}의 행이 존재하지 않는 원문(${row.sourceRecordId})을 참조합니다.`,
        });
      }
    }
  }

  // Verify GlobalConstraintSpec sourceRecordId provenance when declared
  for (const gc of pkg.globalConstraints ?? []) {
    if (gc.sourceRecordId && !sourceById.has(gc.sourceRecordId)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "MISSING_GLOBAL_CONSTRAINT_SOURCE",
        message: `전역 제약조건 ${gc.constraintId}가 존재하지 않는 원문(${gc.sourceRecordId})을 참조합니다.`,
      });
    }
  }

  // Verify Lean 4 files stay hash-synchronized with source_texts.json
  for (const binding of leanHashBindings) {
    const rec = sourceById.get(binding.sourceRecordId);
    const leanContent = repo.readLeanSource(binding.leanFile);
    if (!rec) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "LEAN_BINDING_MISSING_SOURCE",
        message: `Lean 해시 바인딩(${binding.leanFile})이 존재하지 않는 sourceRecordId(${binding.sourceRecordId})를 가리킵니다.`,
      });
      continue;
    }
    if (leanContent === null) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "LEAN_FILE_NOT_FOUND",
        message: `Lean 파일(${binding.leanFile})을 찾을 수 없습니다.`,
      });
      continue;
    }
    if (!leanContent.includes(rec.verbatimHash)) {
      diagnostics.push({
        gate: "GATE_1_PROVENANCE",
        severity: "error",
        code: "LEAN_HASH_DRIFT",
        message: `Lean 파일(${binding.leanFile})의 verbatimHash가 ${rec.id}의 최신 SHA-256 해시(${rec.verbatimHash.slice(0, 12)}...)와 동기화되지 않았습니다.`,
        fixHint: `lean/${binding.leanFile}의 verbatimHash를 "${rec.verbatimHash}"로 갱신하거나 LeanProjector로 재생성하세요.`,
      });
    }
  }

  return diagnostics;
}

/**
 * Gate 2: Static & Jurisprudential Linter.
 */
export function lintStatutePackage(
  pkg: StatutePackage,
  externalRules: ReadonlyArray<StatutoryRule> = [],
  options: LintOptions = {},
): Diagnostic[] {
  const diagnostics: Diagnostic[] = [];
  const localRuleIds = new Set<string>();
  const ruleById = new Map<string, StatutoryRule>();
  const requireTypedActionTerms = options.requireTypedActionTerms ?? true;

  const tableById = new Map<string, BiTemporalTable>();
  for (const t of options.externalTables ?? []) tableById.set(t.tableId, t);
  for (const t of pkg.tables ?? []) tableById.set(t.tableId, t);

  for (const ext of externalRules) {
    ruleById.set(ext.id, ext);
  }

  for (const rule of pkg.rules) {
    if (localRuleIds.has(rule.id)) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "DUPLICATE_RULE_ID",
        ruleId: rule.id,
        message: `중복된 규칙 ID: ${rule.id}`,
      });
    }
    localRuleIds.add(rule.id);
    ruleById.set(rule.id, rule);
  }

  // Detect Mutatis Mutandis cycles across the combined rule set
  const allRules = [...externalRules, ...pkg.rules];
  const mmCycles = detectMutatisMutandisCycles(allRules);
  for (const cyc of mmCycles) {
    if (cyc.some((id) => localRuleIds.has(id))) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "MUTATIS_MUTANDIS_CYCLE",
        ruleId: cyc[0],
        message: `준용 순환(Mutatis Mutandis Cycle) 감지: ${cyc.join(" → ")}`,
        fixHint: "준용 체인이 비순환 DAG가 되도록 순환 참조를 제거하세요.",
      });
    }
  }

  // Reusable structural AST validator shared across ALL rule expressions, modification payloads,
  // and package-level `globalConstraints[*].capExpr` (Single Source of Truth — zero duplicated walkers).
  type FactKeyPrimitiveKind = "numeric" | "string" | "boolean";

  interface ExprValidationContext {
    readonly ownerLabel: string;
    readonly ruleId?: string;
    readonly activeParams: ReadonlySet<string>;
    readonly activeProponent?: string;
    readonly activeSlotMap: ReadonlyMap<string, StatutoryRule["slots"][number]>;
    readonly checkBurdenAndStandard: boolean;
    /** When true (inside `rule.parameters` definitions), forbids inter-parameter `op: "param"` refs */
    readonly disallowParamRef?: boolean;
    /** Per-rule fact key primitive-type consistency map (prevents TS↔Lean schema conflicts) */
    readonly factKeyTypes?: Map<string, FactKeyPrimitiveKind>;
    readonly reportedFactKeyConflicts?: Set<string>;
  }

  const recordFactKeyKind = (
    key: string,
    kind: FactKeyPrimitiveKind,
    ctx: ExprValidationContext,
  ): void => {
    if (!ctx.factKeyTypes) return;
    const prev = ctx.factKeyTypes.get(key);
    if (!prev) {
      ctx.factKeyTypes.set(key, kind);
      return;
    }
    if (prev !== kind && !ctx.reportedFactKeyConflicts?.has(key)) {
      ctx.reportedFactKeyConflicts?.add(key);
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INCOMPATIBLE_FACT_KEY_TYPES",
        ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
        message: `${ctx.ownerLabel}에서 사실 키('${key}')가 서로 호환되지 않는 원시 타입(${prev} vs ${kind})으로 혼용되었습니다.`,
        fixHint: "동일 규칙 내에서 하나의 사실 키는 숫자(numeric), 문자열(string), 불리언(boolean) 중 단일 타입으로만 사용하세요.",
      });
    }
  };

  // Validate Bi-Temporal table matchKeys are string-typed (matches Lean 4 `BiTemporalRow`)
  for (const table of pkg.tables ?? []) {
    for (const row of table.rows) {
      for (const [col, val] of Object.entries(row.matchKey)) {
        if (typeof val !== "string") {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INVALID_TABLE_MATCH_KEY",
            message: `Bi-Temporal 표 ${table.tableId}의 행(${row.sourceRecordId}) matchKey['${col}'] 값이 문자열이 아닙니다(${typeof val}).`,
            fixHint: "Lean 4 투영 호환을 위해 BiTemporalTableRow.matchKey 값은 문자열로 선언하세요.",
          });
        }
      }
    }
  }

  const validateTableRefs = (
    refs: ReadonlyArray<TableReferenceUsage>,
    ownerLabel: string,
    ruleId?: string,
  ): void => {
    for (const ref of refs) {
      const table = tableById.get(ref.tableId);
      if (!table) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_TABLE_REFERENCE",
          ...(ruleId ? { ruleId } : {}),
          message: `${ownerLabel}의 ValueExpr이 존재하지 않는 Bi-Temporal 표(${ref.tableId})를 참조합니다.`,
          fixHint: `StatutePackage.tables에 tableId="${ref.tableId}" 표를 정의하세요.`,
        });
      } else if (!table.rows.some((row) => typeof row.values[ref.valueColumn] === "number")) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_TABLE_COLUMN",
          ...(ruleId ? { ruleId } : {}),
          message: `${ownerLabel}의 tableLookup이 표 ${ref.tableId}에 존재하지 않는 컬럼(${ref.valueColumn})을 참조합니다.`,
        });
      }
    }
  };

  const validateValueExprAst = (expr: ValueExpr | undefined, ctx: ExprValidationContext): void => {
    if (!expr) return;
    switch (expr.op) {
      case "factNum":
        recordFactKeyKind(expr.key, "numeric", ctx);
        return;
      case "tableLookup":
        for (const fk of Object.values(expr.matchFactKeys)) {
          recordFactKeyKind(fk, "string", ctx);
        }
        return;
      case "param":
        if (ctx.disallowParamRef) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "PARAM_CROSS_REFERENCE",
            ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
            message: `${ctx.ownerLabel}의 rule.parameters 정의 내부에서 다른 파라미터('${expr.key}')를 참조할 수 없습니다.`,
            fixHint: "파라미터 정의는 다른 파라미터를 참조하지 않는 독립 ValueExpr로 작성하세요.",
          });
        } else if (!ctx.activeParams.has(expr.key) && !expr.defaultExpr) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "UNDECLARED_PARAM_REFERENCE",
            ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
            message: `${ctx.ownerLabel}의 ValueExpr이 미선언 파라미터('${expr.key}')를 기본값 없이 참조합니다.`,
            fixHint: `rule.parameters.${expr.key}를 선언하거나 defaultExpr을 지정하세요.`,
          });
        }
        if (expr.defaultExpr) validateValueExprAst(expr.defaultExpr, ctx);
        return;
      case "add":
      case "mul":
      case "min":
      case "max":
        for (const a of expr.args) validateValueExprAst(a, ctx);
        return;
      case "sub":
        validateValueExprAst(expr.left, ctx);
        validateValueExprAst(expr.right, ctx);
        return;
      case "divFloor":
      case "divRatio":
        validateValueExprAst(expr.numerator, ctx);
        validateValueExprAst(expr.denominator, ctx);
        return;
      case "clamp":
        validateValueExprAst(expr.value, ctx);
        validateValueExprAst(expr.minVal, ctx);
        validateValueExprAst(expr.maxVal, ctx);
        return;
      case "if":
        validateConditionExprAst(expr.condition, ctx);
        validateValueExprAst(expr.thenExpr, ctx);
        validateValueExprAst(expr.elseExpr, ctx);
        return;
      default:
        return;
    }
  };

  const validateConditionExprAst = (
    expr: ConditionExpr | undefined,
    ctx: ExprValidationContext,
    inGuardedFallbackBranch: boolean = false,
  ): void => {
    if (!expr) return;
    if (expr.op === "guardedFallback") {
      if (expr.canonicalKeys.length === 0) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_GUARDED_FALLBACK",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 guardedFallback에 canonicalKeys가 비어 있습니다.`,
        });
      } else {
        const fallbackKeys = collectFactKeys(expr.fallback);
        const overlap = expr.canonicalKeys.filter((k) => fallbackKeys.has(k));
        if (overlap.length > 0) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INVALID_GUARDED_FALLBACK",
            ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
            message: `${ctx.ownerLabel}의 guardedFallback canonicalKeys(${overlap.join(", ")})가 fallback 키와 중복됩니다.`,
          });
        }
      }
      validateConditionExprAst(expr.primary, ctx, false);
      validateConditionExprAst(expr.fallback, ctx, true);
      return;
    }
    if (expr.op === "or") {
      const hasPrecise = expr.args.some((a) => a.op === "temporal" || a.op === "cmpExpr");
      const hasCoarseCmp = expr.args.some(
        (a) => a.op === "cmp" || (a.op === "and" && a.args.every((c) => c.op === "cmp")),
      );
      if (hasPrecise && hasCoarseCmp) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "UNSAFE_FALLBACK_OR",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 OR 조건에 정밀 식(temporal/cmpExpr)과 거친 폴백(cmp)이 혼재되어 우회 가능성이 있습니다.`,
          fixHint: `op: "or" 대신 op: "guardedFallback"으로 교체하여 정밀 입력 존재 시 폴백을 차단하세요.`,
        });
      }
      const hasJudgment = expr.args.some((a) => a.op === "judgment");
      const hasCoarseFact = expr.args.some((a) => a.op === "fact");
      if (!inGuardedFallbackBranch && hasJudgment && hasCoarseFact) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "UNSAFE_FALLBACK_OR",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 OR 조건에 상위 명제(judgment)와 거친 폴백 사실(fact)이 guardedFallback 없이 혼재되어 우회 가능성이 있습니다.`,
          fixHint: `op: "or" 대신 op: "guardedFallback"으로 교체하여 정규 입력 존재 시 거친 사실 폴백을 차단하세요.`,
        });
      }
      for (const a of expr.args) validateConditionExprAst(a, ctx, inGuardedFallbackBranch);
      return;
    }
    if (expr.op === "and") {
      for (const a of expr.args) validateConditionExprAst(a, ctx, inGuardedFallbackBranch);
      return;
    }
    if (expr.op === "not") {
      validateConditionExprAst(expr.arg, ctx, inGuardedFallbackBranch);
      return;
    }
    if (expr.op === "cmpExpr") {
      validateValueExprAst(expr.left, ctx);
      validateValueExprAst(expr.right, ctx);
      return;
    }
    if (expr.op === "fact") {
      recordFactKeyKind(expr.key, "boolean", ctx);
    } else if (expr.op === "cmp") {
      if (expr.value === null && expr.comparator !== "==" && expr.comparator !== "!=") {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_NULL_RELATIONAL_CMP",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 cmp('${expr.key}' ${expr.comparator} null)에서 null에 대한 순서 비교는 허용되지 않습니다.`,
          fixHint: "null 비교에는 '==' 또는 '!=' 연산자만 사용하세요.",
        });
      }
      const kind: FactKeyPrimitiveKind =
        typeof expr.value === "number" || expr.value === null
          ? "numeric"
          : typeof expr.value === "string"
            ? "string"
            : "boolean";
      recordFactKeyKind(expr.key, kind, ctx);
    }
    if (!ctx.checkBurdenAndStandard) return;

    if (expr.op === "fact") {
      if (
        expr.requiredProofStandard &&
        expr.burdenOfProof?.standard &&
        expr.requiredProofStandard !== expr.burdenOfProof.standard
      ) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "CONFLICTING_PROOF_STANDARD",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 fact('${expr.key}')에서 requiredProofStandard('${expr.requiredProofStandard}')와 burdenOfProof.standard('${expr.burdenOfProof.standard}')가 충돌합니다.`,
          fixHint: "두 증명도 선언을 일치시키거나 burdenOfProof.standard 하나로 통합하세요.",
        });
      }
    }
    if (expr.op === "slot") {
      const slot = ctx.activeSlotMap.get(expr.slotId);
      if (
        slot?.proofStandard &&
        expr.burdenOfProof?.standard &&
        slot.proofStandard !== expr.burdenOfProof.standard
      ) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "CONFLICTING_PROOF_STANDARD",
          ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
          message: `${ctx.ownerLabel}의 slot('${expr.slotId}')에서 slot.proofStandard('${slot.proofStandard}')와 burdenOfProof.standard('${expr.burdenOfProof.standard}')가 충돌합니다.`,
        });
      }
    }
    if ((expr.op === "fact" || expr.op === "cmp" || expr.op === "slot") && ctx.activeProponent) {
      const bop = expr.burdenOfProof;
      if (bop && bop.bearer && bop.bearer !== "unknown" && bop.role) {
        const roleIsProponent = bop.role === "constitutive";
        const bearerIsProponent =
          bop.bearer === "$proponent"
            ? true
            : bop.bearer === "$opponent"
              ? false
              : bop.bearer === ctx.activeProponent;
        if (roleIsProponent !== bearerIsProponent) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INCONSISTENT_BURDEN_OF_PROOF_SPEC",
            ...(ctx.ruleId ? { ruleId: ctx.ruleId } : {}),
            message: `${ctx.ownerLabel}(proponent=${ctx.activeProponent})의 burdenOfProof에서 bearer('${bop.bearer}')와 role('${bop.role}')가 모순됩니다.`,
            fixHint:
              "constitutive 사실은 proponentActor가, impeditive/extinctive/inhibitive 사실은 상대방이 부담하도록 일치시키세요.",
          });
        }
      }
    }
  };

  for (const rule of pkg.rules) {
    for (const refId of rule.references) {
      if (!ruleById.has(refId)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_REFERENCE",
          ruleId: rule.id,
          message: `규칙 ${rule.id}가 존재하지 않는 규칙(${refId})을 참조합니다.`,
          fixHint: `references 배열에서 ${refId}를 수정하거나 대상 규칙을 정의하세요.`,
        });
      }
    }

    // Single canonical AST reference inventory (shared with runtime taint propagation)
    const astRefs = collectRuleAstReferences(rule);
    const allRuleEffRefs = new Set<string>(astRefs.ownRuleRefs);
    for (const refs of astRefs.modRuleRefsByTarget.values()) {
      for (const rId of refs) allRuleEffRefs.add(rId);
    }
    for (const depRuleId of allRuleEffRefs) {
      if (!ruleById.has(depRuleId)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_RULE_EFFECTIVE_REF",
          ruleId: rule.id,
          message: `규칙 ${rule.id}의 ruleEffective 조건이 존재하지 않는 규칙(${depRuleId})을 참조합니다.`,
        });
      } else {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "warning",
          code: "LEGACY_RULE_EFFECTIVE_DEPENDENCY",
          ruleId: rule.id,
          message: `규칙 ${rule.id}가 레거시 op:"ruleEffective"(${depRuleId})를 사용합니다.`,
          fixHint:
            'v0.7 (S2)에서는 규범 ID 직접 결합 대신 op:"judgment"(institutionalFact/juralPosition/actValidity/normValid)로 전환하세요.',
        });
      }
    }

    // Disallow non-monotonic `ruleEffective` or `judgment` inside `cmpExpr` / `ValueExpr.if`
    const checkValueExprNoRuleEffective = (expr: ValueExpr | undefined, contextLabel: string): void => {
      if (!expr) return;
      const innerRefs = new Set<string>();
      collectValueExprRuleEffectiveRefs(expr, innerRefs);
      if (innerRefs.size > 0) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "NON_MONOTONIC_RULE_EFFECTIVE_IN_VALUE_EXPR",
          ruleId: rule.id,
          message: `규칙 ${rule.id}의 ${contextLabel} 내 ValueExpr에 ruleEffective(${[...innerRefs].join(", ")})가 사용되었습니다.`,
          fixHint: "WFS 극성 단조성을 보장하려면 ruleEffective를 최상위 ConditionExpr로 올리세요.",
        });
      }
      const innerJudgmentRefs = new Set<string>();
      collectValueExprJudgmentRefs(expr, innerJudgmentRefs);
      if (innerJudgmentRefs.size > 0) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR",
          ruleId: rule.id,
          message: `규칙 ${rule.id}의 ${contextLabel} 내 ValueExpr에 op:"judgment"(${[...innerJudgmentRefs].join(", ")})가 사용되었습니다.`,
          fixHint: "WFS 단조성을 보장하려면 op:\"judgment\"를 ValueExpr.if 내부가 아닌 최상위 ConditionExpr로 올리세요.",
        });
      }
    };
    const checkCmpExprRuleEffective = (expr: StatutoryRule["preconditions"] | undefined, ctxLabel = "preconditions/exceptions"): void => {
      if (!expr) return;
      if (expr.op === "cmpExpr") {
        checkValueExprNoRuleEffective(expr.left, `${ctxLabel} cmpExpr`);
        checkValueExprNoRuleEffective(expr.right, `${ctxLabel} cmpExpr`);
      } else if (expr.op === "not") {
        checkCmpExprRuleEffective(expr.arg, ctxLabel);
      } else if (expr.op === "and" || expr.op === "or") {
        for (const a of expr.args) checkCmpExprRuleEffective(a, ctxLabel);
      } else if (expr.op === "guardedFallback") {
        checkCmpExprRuleEffective(expr.primary, ctxLabel);
        checkCmpExprRuleEffective(expr.fallback, ctxLabel);
      }
    };
    checkCmpExprRuleEffective(rule.preconditions);
    checkCmpExprRuleEffective(rule.exceptions);
    if (rule.parameters) {
      for (const [k, pExpr] of Object.entries(rule.parameters)) {
        checkValueExprNoRuleEffective(pExpr, `parameters.${k}`);
      }
    }
    if (rule.quantitativeOutputs) {
      for (const [k, spec] of Object.entries(rule.quantitativeOutputs)) {
        const innerJ = collectValueExprJudgmentRefs(spec.expr);
        if (innerJ.size > 0) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR",
            ruleId: rule.id,
            message: `규칙 ${rule.id}의 quantitativeOutputs.${k} 내 ValueExpr에 op:"judgment"(${[...innerJ].join(", ")})가 사용되었습니다.`,
            fixHint: "op:\"judgment\"는 ValueExpr 내부가 아닌 최상위 ConditionExpr에서만 참조하세요.",
          });
        }
      }
    }
    if (rule.conclusions) {
      for (const concl of rule.conclusions) {
        if (concl.kind === "measure") {
          const innerJ = collectValueExprJudgmentRefs(concl.expr);
          if (innerJ.size > 0) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 conclusions.measure(${concl.measureId}) 내 ValueExpr에 op:"judgment"(${[...innerJ].join(", ")})가 사용되었습니다.`,
              fixHint: "measure conclusion ValueExpr 내부에서 op:\"judgment\"를 참조하지 마세요.",
            });
          }
        }
      }
    }

    // Gate 2 (v0.7 S2): Forbid direct self-rebutting stratification cycle across preconditions, exceptions, and preActivation guards
    const ruleRebutTargets = [
      ...(rule.rebuts ?? []),
      ...rule.overrides
        .filter((ov) => ov.kind === "rebut" && ov.targetJudgmentKey !== undefined)
        .map((ov) => ov.targetJudgmentKey!),
    ];
    if (ruleRebutTargets.length > 0) {
      const posPremiseJudgments = [
        ...collectJudgmentOccurrences(rule.preconditions, false).filter((o) => !o.negated),
        ...collectJudgmentOccurrences(rule.exceptions, true).filter((o) => !o.negated),
      ];
      for (const ov of rule.overrides) {
        if (ov.targetRuleId !== rule.id) continue;
        const preMod = ov.modification?.preActivation;
        if (preMod?.additionalPreconditions) {
          posPremiseJudgments.push(
            ...collectJudgmentOccurrences(preMod.additionalPreconditions, false).filter((o) => !o.negated),
          );
        }
        if (preMod?.additionalExceptions) {
          posPremiseJudgments.push(
            ...collectJudgmentOccurrences(preMod.additionalExceptions, true).filter((o) => !o.negated),
          );
        }
      }
      for (const occ of posPremiseJudgments) {
        if (ruleRebutTargets.some((t) => judgmentKeyMatchesRebut(occ.key, t))) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "SELF_REBUTTING_JUDGMENT_CYCLE",
            ruleId: rule.id,
            message: `규칙 ${rule.id}가 스스로 반박(rebut)하는 명제(${canonicalJudgmentKey(occ.key)})를 전제조건/예외에서 긍정 참조합니다.`,
            fixHint: "자신이 반박하는 명제를 전제로 삼는 비층화 순환을 제거하세요.",
          });
        }
      }
    }

    // Gate 2 (v0.7 S2): Validate `normValid` JudgmentKey references exist in package/external rules
    const allJudgmentOccsForRule = [
      ...collectJudgmentOccurrences(rule.preconditions, false),
      ...collectJudgmentOccurrences(rule.exceptions, false),
      ...rule.overrides.flatMap((ov) => [
        ...collectJudgmentOccurrences(ov.modification?.preActivation?.additionalPreconditions, false),
        ...collectJudgmentOccurrences(ov.modification?.preActivation?.additionalExceptions, false),
      ]),
    ];
    for (const jOcc of allJudgmentOccsForRule) {
      if (jOcc.key.kind === "normValid" && !ruleById.has(jOcc.key.normId)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_JUDGMENT_NORM_REF",
          ruleId: rule.id,
          message: `규칙 ${rule.id}의 op:"judgment"(normValid:${jOcc.key.normId})가 존재하지 않는 규칙을 참조합니다.`,
          fixHint: `normId('${jOcc.key.normId}')를 유효한 규칙 ID로 수정하거나 대상 규칙을 포함하세요.`,
        });
      }
    }

    // Unified structural AST validation: fallback safety, ProofStandard/BurdenOfProof consistency, & param declarations
    const slotById = new Map(rule.slots.map((s) => [s.slotId, s]));
    const proponentActor = rule.proponentParty ?? getPositionBeneficiary(rule.effect);
    const declaredParams = new Set(Object.keys(rule.parameters ?? {}));
    const factKeyTypes = new Map<string, FactKeyPrimitiveKind>();
    const reportedFactKeyConflicts = new Set<string>();
    const ruleExprCtx: ExprValidationContext = {
      ownerLabel: `규칙 ${rule.id}`,
      ruleId: rule.id,
      activeParams: declaredParams,
      activeProponent: proponentActor,
      activeSlotMap: slotById,
      checkBurdenAndStandard: true,
      factKeyTypes,
      reportedFactKeyConflicts,
    };

    validateConditionExprAst(rule.preconditions, ruleExprCtx);
    validateConditionExprAst(rule.exceptions, ruleExprCtx);
    if (rule.parameters) {
      const paramDefCtx: ExprValidationContext = {
        ...ruleExprCtx,
        disallowParamRef: true,
      };
      for (const pExpr of Object.values(rule.parameters)) validateValueExprAst(pExpr, paramDefCtx);
    }
    if (rule.quantitativeOutputs) {
      for (const spec of Object.values(rule.quantitativeOutputs)) validateValueExprAst(spec.expr, ruleExprCtx);
    }
    if (rule.conclusions) {
      for (const concl of rule.conclusions) {
        if (concl.kind === "measure") validateValueExprAst(concl.expr, ruleExprCtx);
      }
    }

    // Inspect override modification ASTs (preActivation & postActivation) against target's parameters/proponent/slots
    for (const ov of rule.overrides) {
      const mod = ov.modification;
      if (!mod) continue;
      const target = ruleById.get(ov.targetRuleId);
      const mergedSlotMap = new Map(slotById);
      if (target) {
        for (const ts of target.slots) {
          if (!mergedSlotMap.has(ts.slotId)) mergedSlotMap.set(ts.slotId, ts);
        }
      }
      const modCtx: ExprValidationContext = {
        ownerLabel: `규칙 ${rule.id}`,
        ruleId: rule.id,
        activeParams: new Set(Object.keys(target?.parameters ?? {})),
        activeProponent: target ? (target.proponentParty ?? getPositionBeneficiary(target.effect)) : proponentActor,
        activeSlotMap: mergedSlotMap,
        checkBurdenAndStandard: true,
      };
      if (mod.preActivation?.additionalPreconditions) {
        checkCmpExprRuleEffective(mod.preActivation.additionalPreconditions, `overrides(${ov.targetRuleId}).preActivation.additionalPreconditions`);
        validateConditionExprAst(mod.preActivation.additionalPreconditions, modCtx);
      }
      if (mod.preActivation?.additionalExceptions) {
        checkCmpExprRuleEffective(mod.preActivation.additionalExceptions, `overrides(${ov.targetRuleId}).preActivation.additionalExceptions`);
        validateConditionExprAst(mod.preActivation.additionalExceptions, modCtx);
      }
      for (const pm of mod.preActivation?.parameterMods ?? []) {
        checkValueExprNoRuleEffective(pm.expr, `overrides(${ov.targetRuleId}).preActivation.parameterMods.${pm.outputKey}`);
        validateValueExprAst(pm.expr, modCtx);
      }
      for (const qm of [...(mod.postActivation?.quantitativeMods ?? []), ...(mod.quantitativeMods ?? [])]) {
        const innerJ = collectValueExprJudgmentRefs(qm.expr);
        if (innerJ.size > 0) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR",
            ruleId: rule.id,
            message: `규칙 ${rule.id}의 overrides(${ov.targetRuleId}).postActivation.quantitativeMods.${qm.outputKey} 내 ValueExpr에 op:"judgment"(${[...innerJ].join(", ")})가 사용되었습니다.`,
            fixHint: "postActivation.quantitativeMods ValueExpr 내부에서 op:\"judgment\"를 참조하지 마세요.",
          });
        }
        validateValueExprAst(qm.expr, modCtx);
      }
    }

    // Disallow a rule from both defeating (exclude/rebut/invalidate) and modifying the same targetRuleId
    const overrideKindsByTarget = new Map<string, { defeating: boolean; modify: boolean }>();
    for (const ov of rule.overrides) {
      const entry = overrideKindsByTarget.get(ov.targetRuleId) ?? { defeating: false, modify: false };
      if (ov.kind === "modify") entry.modify = true;
      else entry.defeating = true;
      overrideKindsByTarget.set(ov.targetRuleId, entry);
    }
    for (const [targetId, flags] of overrideKindsByTarget.entries()) {
      if (flags.defeating && flags.modify) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "CONFLICTING_OVERRIDE_KINDS",
          ruleId: rule.id,
          message: `규칙 ${rule.id}가 동일 대상(${targetId})에 배제/무효화(exclude/rebut/invalidate)와 수정(modify)을 동시에 선언했습니다.`,
          fixHint: "배제·무효화와 파라미터/효과 수정 중 하나의 의미론만 선택하세요.",
        });
      }
    }

    for (const ov of rule.overrides) {
      const target = ruleById.get(ov.targetRuleId);
      if (!target) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_OVERRIDE_TARGET",
          ruleId: rule.id,
          message: `규칙 ${rule.id}의 override 대상(${ov.targetRuleId})이 존재하지 않습니다.`,
        });
        continue;
      }

      if (
        ov.reason === "lexSuperior" &&
        NORM_RANK_LEVEL[rule.rank] <= NORM_RANK_LEVEL[target.rank]
      ) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "KELSEN_RANK_INVERSION",
          ruleId: rule.id,
          message: `lexSuperior 위계 오류: ${rule.id}(${rule.rank})가 동급/상위 규칙 ${target.id}(${target.rank})를 상위법 우선으로 덮어쓸 수 없습니다.`,
        });
      }

      if (
        ov.kind === "invalidate" &&
        NORM_RANK_LEVEL[rule.rank] < NORM_RANK_LEVEL[target.rank] &&
        rule.normCategory !== "competence"
      ) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_RANK_FOR_INVALIDATION",
          ruleId: rule.id,
          message: `무효화 위계 오류: 하위 규범 ${rule.id}(${rule.rank})가 위헌심사·무효화 권능(competence) 없이 상위 규범 ${target.id}(${target.rank})를 invalidate할 수 없습니다.`,
        });
      }

      if (ov.kind === "rebut") {
        const hasHohfeldConflict = Boolean(checkHohfeldContradiction(rule.effect, target.effect));
        const actorsA = getPositionActors(rule.effect);
        const actorsB = getPositionActors(target.effect);
        const sameActorPair =
          (actorsA.primary === actorsB.primary && actorsA.counterparty === actorsB.counterparty) ||
          (actorsA.primary === actorsB.counterparty && actorsA.counterparty === actorsB.primary);
        const sameBaseAction =
          canonicalActionKey(getPositionAction(rule.effect), false) ===
          canonicalActionKey(getPositionAction(target.effect), false);
        const hasValidityConflict =
          sameActorPair &&
          sameBaseAction &&
          describeValidityIncompatibility(rule.validityEffect, target.validityEffect) !== null;
        const hasTargetedConclusionMatch =
          ov.targetJudgmentKey !== undefined &&
          [
            ...(target.conclusions ?? []).map((c) => conclusionSpecToKey(c)),
            juralPositionKey(target.effect),
          ].some((ck) => judgmentKeyMatchesRebut(ck, ov.targetJudgmentKey!));
        if (!hasHohfeldConflict && !hasValidityConflict && !hasTargetedConclusionMatch) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "warning",
            code: "REBUT_WITHOUT_CONFLICT_USE_EXCLUDE",
            ruleId: rule.id,
            message: `규칙 ${rule.id}가 ${target.id}에 kind="rebut"을 지정했으나 양 규범의 호펠드 효과·효력 격자 또는 targetJudgmentKey 대상 결론 간 직접 충돌이 없습니다. 적용 배제라면 kind="exclude"를 사용하세요.`,
          });
        }
      }

      if (ov.kind === "modify" && ov.modification) {
        for (const pm of ov.modification.preActivation?.parameterMods ?? []) {
          if (!target.parameters || !(pm.outputKey in target.parameters)) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "INVALID_MODIFICATION_TARGET",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 preActivation modify payload가 대상 규칙 ${target.id}에 존재하지 않는 parameters 키('${pm.outputKey}')를 수정하려 합니다.`,
            });
          }
          if (pm.constantValue === undefined && pm.expr === undefined) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "INVALID_MODIFICATION_TARGET",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 preActivation modify payload('${pm.outputKey}')에 constantValue 또는 expr이 모두 누락되었습니다.`,
            });
          }
        }

        const postQuantMods = [
          ...(ov.modification.postActivation?.quantitativeMods ?? []),
          ...(ov.modification.quantitativeMods ?? []),
        ];
        for (const qm of postQuantMods) {
          if (!target.quantitativeOutputs || !(qm.outputKey in target.quantitativeOutputs)) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "INVALID_MODIFICATION_TARGET",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 modify payload가 대상 규칙 ${target.id}에 존재하지 않는 quantitativeOutputs 키('${qm.outputKey}')를 수정하려 합니다.`,
            });
          }
          if (qm.constantValue === undefined && qm.expr === undefined) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "INVALID_MODIFICATION_TARGET",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 modify payload('${qm.outputKey}')에 constantValue 또는 expr이 모두 누락되었습니다.`,
            });
          }
        }
      }
    }

    if (
      rule.rank === "presidentialDecree" ||
      rule.rank === "ministerialRule" ||
      rule.rank === "localOrdinance"
    ) {
      if (!rule.delegatedFrom) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "MISSING_STATUTORY_DELEGATION",
          ruleId: rule.id,
          message: `법률유보/위임 검증 실패: 하위법령 ${rule.id}(${rule.rank})에 상위법 위임 근거(delegatedFrom)가 없습니다.`,
          fixHint: `모법의 위임 근거 조항 규칙 ID를 delegatedFrom에 지정하세요.`,
        });
      } else {
        const parent = ruleById.get(rule.delegatedFrom);
        if (!parent) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "BROKEN_DELEGATION_TARGET",
            ruleId: rule.id,
            message: `위임 근거 규칙(${rule.delegatedFrom})이 존재하지 않습니다.`,
          });
        } else if (NORM_RANK_LEVEL[parent.rank] <= NORM_RANK_LEVEL[rule.rank]) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INVALID_DELEGATION_HIERARCHY",
            ruleId: rule.id,
            message: `위임 위계 오류: ${rule.id}(${rule.rank})가 동급/하위 규칙 ${parent.id}(${parent.rank})로부터 위임받을 수 없습니다.`,
          });
        }
      }
    }

    if (rule.mutatisMutandis) {
      const mmTarget = ruleById.get(rule.mutatisMutandis.targetRuleId);
      if (!mmTarget) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_MUTATIS_MUTANDIS_TARGET",
          ruleId: rule.id,
          message: `준용 대상 규칙(${rule.mutatisMutandis.targetRuleId})이 존재하지 않습니다.`,
        });
      } else {
        const unmatched = findUnmatchedExcludedClauses(mmTarget, rule.mutatisMutandis);
        for (const clause of unmatched) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "BROKEN_EXCLUDED_CLAUSE",
            ruleId: rule.id,
            message: `규칙 ${rule.id}의 mutatisMutandis.excludedClauses에 대상 규칙(${mmTarget.id})에 존재하지 않는 조항 식별자("${clause}")가 있습니다.`,
          });
        }
        for (const ovSub of rule.mutatisMutandis.overrideTargetSubstitutions ?? []) {
          if (!ruleById.has(ovSub.to)) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "BROKEN_OVERRIDE_TARGET",
              ruleId: rule.id,
              message: `규칙 ${rule.id}의 mutatisMutandis.overrideTargetSubstitutions 대상 규칙(${ovSub.to})이 존재하지 않습니다.`,
            });
          }
        }
      }
    }

    // Typed ActionTerm check (v0.3)
    const actionSpec = getPositionAction(rule.effect);
    if (requireTypedActionTerms && !isActionTerm(actionSpec)) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "UNTYPED_ACTION_TERM",
        ruleId: rule.id,
        message: `규칙 ${rule.id}의 호펠드 효과에 비구조화 문자열("${actionSpec}")이 사용되었습니다. 구조화된 ActionTerm을 사용하세요.`,
        fixHint: `actionTerm("canonical_action_id", "do" | "refrain", { label: "..." })로 교체하세요.`,
      });
    }

    // Hohfeld involution & Jural Square commutativity check
    const corrInv = hohfeldCorrelative(hohfeldCorrelative(rule.effect));
    const oppInv = hohfeldOpposite(hohfeldOpposite(rule.effect));
    const corrThenOpp = hohfeldOpposite(hohfeldCorrelative(rule.effect));
    const oppThenCorr = hohfeldCorrelative(hohfeldOpposite(rule.effect));
    if (
      !areHohfeldPositionsEquivalent(corrInv, rule.effect) ||
      !areHohfeldPositionsEquivalent(oppInv, rule.effect) ||
      !areHohfeldPositionsEquivalent(corrThenOpp, oppThenCorr)
    ) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "HOHFELD_INVOLUTION_FAILED",
        ruleId: rule.id,
        message: `호펠드 대합/가환 불변식 실패: ${rule.id}`,
      });
    }

    // Declared vs Used StatutorySlots (both UNDECLARED and UNUSED_DECLARED_SLOT) via canonical `astRefs`
    const declaredSlots = new Set(rule.slots.map((s) => s.slotId));
    const usedSlots = new Set<string>(astRefs.ownSlots);
    for (const modSlots of astRefs.modSlotsByTarget.values()) {
      for (const id of modSlots) usedSlots.add(id);
    }

    for (const used of usedSlots) {
      if (!declaredSlots.has(used)) {
        // Also allow slots declared on the override's target rule if used strictly inside that target's modification
        let declaredOnTarget = false;
        for (const [targetId, s] of astRefs.modSlotsByTarget.entries()) {
          if (s.has(used) && ruleById.get(targetId)?.slots.some((ts) => ts.slotId === used)) {
            declaredOnTarget = true;
            break;
          }
        }
        if (!declaredOnTarget) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "UNDECLARED_SLOT_REFERENCE",
            ruleId: rule.id,
            message: `규칙 ${rule.id}의 조건식이 미선언 슬롯(${used})을 참조합니다.`,
            fixHint: `rule.slots 배열에 ${used}를 선언하세요.`,
          });
        }
      }
    }

    for (const declared of declaredSlots) {
      if (!usedSlots.has(declared)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "UNUSED_DECLARED_SLOT",
          ruleId: rule.id,
          message: `규칙 ${rule.id}에 선언된 슬롯(${declared})이 preconditions/exceptions/quantitativeOutputs 어디에서도 사용되지 않습니다.`,
          fixHint: `유령 슬롯 ${declared}를 rule.slots에서 제거하거나 조건식에 실제로 연결하세요.`,
        });
      }
    }

    // 1항 = 1원자규범 정합성 검사
    if (isMultiParagraphArticlePath(rule.source.articlePath)) {
      const hasJustification =
        typeof rule.coupledArticleJustification === "string" &&
        rule.coupledArticleJustification.trim().length > 0;
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: hasJustification ? "warning" : "error",
        code: "MULTI_PARAGRAPH_AGGREGATION",
        ruleId: rule.id,
        message: hasJustification
          ? `복수 항/조 결합 감사 경고(${rule.source.articlePath}): ${rule.coupledArticleJustification}`
          : `1항=1원자규범 위반: 규칙 ${rule.id}의 articlePath("${rule.source.articlePath}")에 복수의 항/조가 병합되어 있습니다.`,
        fixHint:
          "서로 다른 주체·효과·기한의 항은 개별 원자규범으로 분리하세요. 불가분 단일 규범(예: 시행령 정량 표)인 경우 coupledArticleJustification을 명시하세요.",
      });
    }

    // Bi-Temporal Table Reference & Column Validation via canonical `astRefs` + `validateTableRefs`
    validateTableRefs(astRefs.tableRefs, `규칙 ${rule.id}`, rule.id);

    // Epistemic Device Consistency Invariants
    if (rule.epistemicDevice) {
      if (rule.epistemicDevice.kind === "legalFiction" && rule.epistemicDevice.rebuttalBearer) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "LEGAL_FICTION_WITH_REBUTTAL_BEARER",
          ruleId: rule.id,
          message: `간주(legalFiction) 규칙 ${rule.id}에는 반증 주체(rebuttalBearer)를 지정할 수 없습니다.`,
        });
      }
      if (
        rule.epistemicDevice.kind === "presumed" &&
        (!rule.epistemicDevice.rebuttalBearer || rule.epistemicDevice.rebuttalBearer.trim().length === 0)
      ) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "PRESUMPTION_MISSING_REBUTTAL_BEARER",
          ruleId: rule.id,
          message: `추정(presumed) 규칙 ${rule.id}에는 반증 부담 주체(rebuttalBearer)가 필수입니다.`,
        });
      }
    }

    // Asymmetric Protection requires mandatory === true
    if (rule.asymmetricProtection && !rule.mandatory) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "ASYMMETRIC_PROTECTION_NOT_MANDATORY",
        ruleId: rule.id,
        message: `편면적 강행보호(asymmetricProtection)가 선언된 규칙 ${rule.id}은 반드시 mandatory: true여야 합니다.`,
      });
    }

    // Full-field Plane 1 Purity Check (Zero Interpretive Leakage)
    for (const item of collectRulePlane1Texts(rule)) {
      for (const pat of PLANE2_LEAKAGE_PATTERNS) {
        if (pat.test(item.text)) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "PLANE_2_INTERPRETIVE_LEAKAGE",
            ruleId: rule.id,
            message: `Plane 1 순수성 위반: ${rule.id}의 ${item.field}("${item.text}")에 판례·학설·사건번호 표현(${pat})이 혼입되었습니다.`,
            fixHint: `Plane 1에는 성문법 원문 표현만 사용하고, 판례/학설은 Plane 2(InterpretivePlugin)로 분리하세요.`,
          });
        }
      }
    }

    if (rule.source.effectiveTo !== null && rule.source.effectiveTo <= rule.source.effectiveFrom) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INVALID_EFFECTIVE_RANGE",
        ruleId: rule.id,
        message: `시행 기간 오류: ${rule.id} (${rule.source.effectiveFrom} ~ ${rule.source.effectiveTo})`,
      });
    }
  }

  // v0.6 (P1-5): GlobalConstraintSpec structural, target, capExpr, & purity validation (Gate 2)
  const seenConstraintIds = new Set<string>();
  const allPackageSlotMap = new Map<string, StatutoryRule["slots"][number]>();
  for (const r of allRules) {
    for (const s of r.slots) {
      if (!allPackageSlotMap.has(s.slotId)) allPackageSlotMap.set(s.slotId, s);
    }
  }
  const emptyParams = new Set<string>();

  for (const gc of pkg.globalConstraints ?? []) {
    if (!gc.constraintId || gc.constraintId.trim().length === 0) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INVALID_GLOBAL_CONSTRAINT",
        message: "전역 제약조건의 constraintId가 비어 있습니다.",
      });
    } else if (seenConstraintIds.has(gc.constraintId)) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "DUPLICATE_GLOBAL_CONSTRAINT_ID",
        message: `중복된 전역 제약조건 ID: ${gc.constraintId}`,
      });
    } else {
      seenConstraintIds.add(gc.constraintId);
    }

    if (!gc.scopeObjectRole || gc.scopeObjectRole.trim().length === 0) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INVALID_GLOBAL_CONSTRAINT",
        message: `전역 제약조건 ${gc.constraintId}의 scopeObjectRole이 비어 있습니다.`,
      });
    }
    if (gc.targetRuleIds.length === 0) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INVALID_GLOBAL_CONSTRAINT",
        message: `전역 제약조건 ${gc.constraintId}의 targetRuleIds가 비어 있습니다.`,
      });
    }
    for (const tid of gc.targetRuleIds) {
      const targetRule = ruleById.get(tid);
      if (!targetRule) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "BROKEN_GLOBAL_CONSTRAINT_TARGET",
          message: `전역 제약조건 ${gc.constraintId}가 존재하지 않는 대상 규칙(${tid})을 참조합니다.`,
        });
      } else if (gc.kind === "proRataAggregateCap") {
        if (!targetRule.quantitativeOutputs || !(gc.amountOutputKey in targetRule.quantitativeOutputs)) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INVALID_GLOBAL_CONSTRAINT",
            message: `전역 제약조건 ${gc.constraintId}의 amountOutputKey('${gc.amountOutputKey}')가 대상 규칙 ${tid}의 quantitativeOutputs에 존재하지 않습니다.`,
          });
        }
        if (
          gc.capOutputKey !== undefined &&
          (!targetRule.quantitativeOutputs || !(gc.capOutputKey in targetRule.quantitativeOutputs))
        ) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "INVALID_GLOBAL_CONSTRAINT",
            message: `전역 제약조건 ${gc.constraintId}의 capOutputKey('${gc.capOutputKey}')가 대상 규칙 ${tid}의 quantitativeOutputs에 존재하지 않습니다.`,
          });
        }
      }
    }
    if (gc.kind === "proRataAggregateCap") {
      if (!gc.amountOutputKey || gc.amountOutputKey.trim().length === 0) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_GLOBAL_CONSTRAINT",
          message: `proRataAggregateCap 제약조건 ${gc.constraintId}의 amountOutputKey가 비어 있습니다.`,
        });
      }
      const capSourceCount =
        (gc.capOutputKey !== undefined ? 1 : 0) +
        (gc.capExpr !== undefined ? 1 : 0) +
        (gc.capConstant !== undefined ? 1 : 0);
      if (capSourceCount !== 1) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_GLOBAL_CONSTRAINT",
          message: `proRataAggregateCap 제약조건 ${gc.constraintId}는 capOutputKey/capExpr/capConstant 중 정확히 하나만 지정해야 합니다(현재 ${capSourceCount}개).`,
        });
      }
      if (gc.capConstant !== undefined && (!Number.isSafeInteger(gc.capConstant) || gc.capConstant < 0)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "INVALID_GLOBAL_CONSTRAINT",
          message: `proRataAggregateCap 제약조건 ${gc.constraintId}의 capConstant(${gc.capConstant})는 0 이상의 안전한 정수여야 합니다.`,
        });
      }
      if (gc.capExpr) {
        const gcOwner = `전역 제약조건 ${gc.constraintId}.capExpr`;
        validateTableRefs(collectValueExprTableRefs(gc.capExpr), gcOwner);
        const capRuleRefs = new Set<string>();
        collectValueExprRuleEffectiveRefs(gc.capExpr, capRuleRefs);
        for (const depRuleId of capRuleRefs) {
          if (!ruleById.has(depRuleId)) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "BROKEN_RULE_EFFECTIVE_REF",
              message: `${gcOwner}이 존재하지 않는 규칙(${depRuleId})을 ruleEffective로 참조합니다.`,
            });
          }
        }
        const capJudgmentRefs = collectValueExprJudgmentRefs(gc.capExpr);
        if (capJudgmentRefs.size > 0) {
          diagnostics.push({
            gate: "GATE_2_LINTER",
            severity: "error",
            code: "NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR",
            message: `${gcOwner} 내부에 op:"judgment"(${[...capJudgmentRefs].join(", ")})가 사용되었습니다.`,
            fixHint: "globalConstraints[*].capExpr 내부에서 op:\"judgment\"를 참조하지 마세요.",
          });
        }
        const capSlotRefs = new Set<string>();
        collectValueExprSlotIds(gc.capExpr, capSlotRefs);
        for (const sid of capSlotRefs) {
          if (!allPackageSlotMap.has(sid)) {
            diagnostics.push({
              gate: "GATE_2_LINTER",
              severity: "error",
              code: "UNDECLARED_SLOT_REFERENCE",
              message: `${gcOwner}이 미선언 슬롯(${sid})을 참조합니다.`,
            });
          }
        }
        validateValueExprAst(gc.capExpr, {
          ownerLabel: gcOwner,
          activeParams: emptyParams,
          activeSlotMap: allPackageSlotMap,
          checkBurdenAndStandard: false,
        });
        for (const vl of collectValueExprLabels(gc.capExpr)) {
          for (const pat of PLANE2_LEAKAGE_PATTERNS) {
            if (pat.test(vl)) {
              diagnostics.push({
                gate: "GATE_2_LINTER",
                severity: "error",
                code: "PLANE_2_INTERPRETIVE_LEAKAGE",
                message: `Plane 1 순수성 위반: ${gcOwner}("${vl}")에 판례·학설 표현(${pat})이 혼입되었습니다.`,
              });
            }
          }
        }
      }
    } else if (gc.kind === "exclusivityMutex" && (!Number.isSafeInteger(gc.maxActive) || gc.maxActive < 1)) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INVALID_GLOBAL_CONSTRAINT",
        message: `exclusivityMutex 제약조건 ${gc.constraintId}의 maxActive(${gc.maxActive})는 1 이상의 안전한 정수여야 합니다.`,
      });
    }
    for (const pat of PLANE2_LEAKAGE_PATTERNS) {
      if (pat.test(gc.label)) {
        diagnostics.push({
          gate: "GATE_2_LINTER",
          severity: "error",
          code: "PLANE_2_INTERPRETIVE_LEAKAGE",
          message: `Plane 1 순수성 위반: 전역 제약조건 ${gc.constraintId}.label("${gc.label}")에 판례·학설 표현(${pat})이 혼입되었습니다.`,
        });
      }
    }
  }

  // Gate 2 (v0.7 S2): Detect incompatible `measure` unit/aggregation specs sharing the same `(measureId, args)`
  const measureSpecRegistry = new Map<
    string,
    { readonly unit: string; readonly aggregation: string; readonly ruleId: string }
  >();
  const registerMeasureKey = (
    ruleId: string,
    measureId: string,
    args: ReadonlyArray<string>,
    unit: string,
    aggregation: string,
  ): void => {
    const baseKey = `${measureId}(${args.join(",")})`;
    const prev = measureSpecRegistry.get(baseKey);
    if (!prev) {
      measureSpecRegistry.set(baseKey, { unit, aggregation, ruleId });
      return;
    }
    if (prev.unit !== unit || prev.aggregation !== aggregation) {
      diagnostics.push({
        gate: "GATE_2_LINTER",
        severity: "error",
        code: "INCOMPATIBLE_MEASURE_SPEC",
        ruleId: localRuleIds.has(ruleId) ? ruleId : prev.ruleId,
        message:
          `정량 명제 '${baseKey}'의 단위/집계 정책이 불일치합니다: ` +
          `${prev.ruleId}[${prev.unit}:${prev.aggregation}] vs ${ruleId}[${unit}:${aggregation}].`,
        fixHint: "동일한 (measureId, args)를 공유하는 모든 규칙은 동일한 unit과 aggregation을 선언해야 합니다.",
      });
    }
  };
  for (const r of allRules) {
    for (const c of r.conclusions ?? []) {
      if (c.kind === "measure") {
        registerMeasureKey(r.id, c.measureId, c.args, c.unit, c.aggregation);
      }
    }
    for (const reb of r.rebuts ?? []) {
      if (reb.kind === "measure") {
        registerMeasureKey(r.id, reb.measureId, reb.args, reb.unit, reb.aggregation);
      }
    }
    for (const ov of r.overrides) {
      if (ov.targetJudgmentKey?.kind === "measure") {
        const mk = ov.targetJudgmentKey;
        registerMeasureKey(r.id, mk.measureId, mk.args, mk.unit, mk.aggregation);
      }
      for (const jOcc of [
        ...collectJudgmentOccurrences(ov.modification?.preActivation?.additionalPreconditions, false),
        ...collectJudgmentOccurrences(ov.modification?.preActivation?.additionalExceptions, false),
      ]) {
        if (jOcc.key.kind === "measure") {
          registerMeasureKey(r.id, jOcc.key.measureId, jOcc.key.args, jOcc.key.unit, jOcc.key.aggregation);
        }
      }
    }
    for (const jOcc of [
      ...collectJudgmentOccurrences(r.preconditions, false),
      ...collectJudgmentOccurrences(r.exceptions, false),
    ]) {
      if (jOcc.key.kind === "measure") {
        registerMeasureKey(r.id, jOcc.key.measureId, jOcc.key.args, jOcc.key.unit, jOcc.key.aggregation);
      }
    }
  }

  // Implicit Hohfeldian & LegalValidity Conflict Detection (Gate 2)
  const conflicts = detectImplicitConflicts(allRules);
  for (const c of conflicts) {
    if (c.status !== "UNRESOLVED") continue;
    if (!localRuleIds.has(c.ruleAId) && !localRuleIds.has(c.ruleBId)) continue;
    diagnostics.push({
      gate: "GATE_2_LINTER",
      severity: "error",
      code: "IMPLICIT_HOHFELD_CONFLICT",
      ruleId: localRuleIds.has(c.ruleAId) ? c.ruleAId : c.ruleBId,
      message: `명시적 Override 없는 숨은 규범 충돌(${c.conflictType}): ${c.detail}`,
      fixHint: `규범 간 우선순위(overrides: lexSuperior | lexSpecialis | lexPosterior | mandatoryProvision | notwithstandingClause)를 명시하세요.`,
    });
  }

  return diagnostics;
}
