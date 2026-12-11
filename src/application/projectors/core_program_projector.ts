/**
 * Application Service: Multi-Rule `CoreProgram` + AFT Judgment-WFS Conformance Projector (v0.7 S6)
 *
 * Compiles any law-agnostic `StatutePackage[]` slice into Lean 4 `LexKernel.Semantics.CoreProgram`
 * and per-vector `LexKernel.Semantics.CaseEnv`, executes TypeScript `evaluatePackageDetailed`
 * across all 3 layers (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`), verifies explicit
 * semantic oracles, and emits Lean 4 `by decide` theorems proving bit-for-bit `TS ≡ Lean 4`
 * agreement across EVERY rule and EVERY judgment in the multi-rule WFS fixed point.
 *
 * Pure Application Layer: ZERO I/O, ZERO concrete law imports (ArchRules 3 & 9).
 */

import {
  NORM_RANK_LEVEL,
  actionTerm,
  canonicalActionKey,
  canonicalJudgmentKey,
  conclusionSpecToKey,
  createEventTimeline,
  createSourceSpan,
  evalConditionExprApprox,
  getEffectiveProofStandard,
  getPositionActors,
  getPositionAction,
  getPositionBeneficiary,
  institutionalFactKey,
  isDateEffectiveOn,
  isEpistemicStatus,
  isGuardedFallbackPrimaryActive,
  judgmentValuePresence,
  juralPositionKey,
  normValidKey,
  resolveAnchorDate,
  resolveCanonicalBurdenBearer,
  resolveEpistemic3Val,
  type ApproxBool,
  type ApproxResult,
  type BiTemporalTable,
  type BurdenPropositionRole,
  type ConditionExpr,
  type FactMap,
  type JudgmentKey,
  type ProofStandard,
  type SourceTextRecord,
  type StatutePackage,
  type StatutoryRule,
  type StatutorySlot,
  type Truth3,
} from "../../domain/index.ts";
import type { CoreProgramConformanceVector, CoreProgramExpectedLayer } from "../../ports/index.ts";
import { evaluatePackageDetailed } from "../evaluator.ts";
import { toLeanIdent } from "./lean_projector.ts";

export interface CoreProgramConformanceBundle {
  readonly bundleId: string;
  readonly description: string;
  readonly packages: ReadonlyArray<StatutePackage>;
  readonly vectors: ReadonlyArray<CoreProgramConformanceVector>;
}

export interface CoreProgramPredicateLeaf {
  readonly leafKey: string;
  readonly kind: "expr" | "guardedFallbackGuard";
  readonly expr: ConditionExpr;
  readonly staticBearer: string | null;
  readonly burdenRole: BurdenPropositionRole | null;
}

export interface CompiledCoreProgramSlice {
  readonly programIdent: string;
  readonly rules: ReadonlyArray<StatutoryRule>;
  readonly judgments: ReadonlyArray<JudgmentKey>;
  readonly ruleIndexById: ReadonlyMap<string, number>;
  readonly judgmentIndexByKey: ReadonlyMap<string, number>;
  readonly predicateLeaves: ReadonlyArray<CoreProgramPredicateLeaf>;
  readonly leanProgramDef: string;
}

export interface CoreProgramProjectionOutput {
  readonly blocks: ReadonlyArray<string>;
  readonly vectorIds: ReadonlyArray<string>;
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

function leanTruth3(t: Truth3): string {
  switch (t) {
    case "true":
      return ".tTrue";
    case "false":
      return ".tFalse";
    case "unknown":
      return ".tUnknown";
  }
}

function leanApproxBoolResult(r: ApproxResult<ApproxBool>): string {
  if (r.val === null) return "ApproxResult.definitelyErr";
  if (r.canErr) return `(ApproxResult.mayErr ${leanTruth3(r.val)})`;
  return `(ApproxResult.ok ${leanTruth3(r.val)})`;
}

function leanBurdenRoleOpt(role: BurdenPropositionRole | undefined | null): string {
  if (!role) return "none";
  switch (role) {
    case "constitutive":
      return "(some .constitutive)";
    case "impeditive":
      return "(some .impeditive)";
    case "extinctive":
      return "(some .extinctive)";
    case "inhibitive":
      return "(some .obstructive)";
  }
}

function leanOptStr(s: string | null | undefined): string {
  if (!s || s.trim().length === 0) return "none";
  return `(some ${leanStr(s)})`;
}

function leanJudgmentKeyIR(key: JudgmentKey): string {
  switch (key.kind) {
    case "normValid":
      return `.normValid ${leanStr(key.normId)}`;
    case "institutionalFact":
      return `.institutionalFact ${leanStr(key.predicateId)} [${key.args.map(leanStr).join(", ")}]`;
    case "juralPosition": {
      const actors = getPositionActors(key.position);
      const actKey = canonicalActionKey(getPositionAction(key.position), true);
      return `.juralPosition ${leanStr(key.position.kind)} ${leanStr(actors.primary)} ${leanStr(actors.counterparty)} ${leanStr(actKey)}`;
    }
    case "actValidity":
      return `.actValidity ${leanStr(key.targetAct)}`;
    case "measure":
      return `.measure ${leanStr(key.measureId)} [${key.args.map(leanStr).join(", ")}]`;
  }
}

function containsDynamicRef(expr: ConditionExpr): boolean {
  switch (expr.op) {
    case "judgment":
    case "ruleEffective":
    case "slot":
      return true;
    case "not":
      return containsDynamicRef(expr.arg);
    case "and":
    case "or":
      return expr.args.some(containsDynamicRef);
    case "guardedFallback":
      return containsDynamicRef(expr.primary) || containsDynamicRef(expr.fallback);
    default:
      return false;
  }
}

function collectJudgmentKeysInExpr(expr: ConditionExpr | undefined, acc: Map<string, JudgmentKey>): void {
  if (!expr) return;
  switch (expr.op) {
    case "judgment":
      if (expr.expectedValidityKind !== undefined) {
        throw new Error(
          `CoreProgram projector does not support expectedValidityKind ('${expr.expectedValidityKind}') on op:"judgment" ('${canonicalJudgmentKey(expr.key)}')`,
        );
      }
      acc.set(canonicalJudgmentKey(expr.key), expr.key);
      return;
    case "ruleEffective":
      throw new Error(
        `CoreProgram projector forbids legacy op:"ruleEffective" ('${expr.ruleId}'); migrate to op:"judgment" first.`,
      );
    case "not":
      collectJudgmentKeysInExpr(expr.arg, acc);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectJudgmentKeysInExpr(a, acc);
      return;
    case "guardedFallback":
      collectJudgmentKeysInExpr(expr.primary, acc);
      collectJudgmentKeysInExpr(expr.fallback, acc);
      return;
    default:
      return;
  }
}

/**
 * Compiles a deterministic, statute-level Lean 4 `CoreProgram` from a selected multi-rule slice.
 * Contains ZERO case-specific data (all case facts/slots/stipulations live in `CaseEnv`).
 */
export function compileCoreProgramSlice(
  programIdent: string,
  allPackages: ReadonlyArray<StatutePackage>,
  ruleIds: ReadonlyArray<string>,
  extraJudgmentKeys: ReadonlyArray<JudgmentKey> = [],
): CompiledCoreProgramSlice {
  const ruleById = new Map<string, StatutoryRule>();
  for (const pkg of allPackages) {
    for (const r of pkg.rules) {
      if (ruleById.has(r.id)) {
        throw new Error(`Duplicate rule ID '${r.id}' across packages in CoreProgram projection`);
      }
      ruleById.set(r.id, r);
    }
  }

  const seenSlice = new Set<string>();
  const sliceRules: StatutoryRule[] = [];
  for (const id of ruleIds) {
    if (seenSlice.has(id)) {
      throw new Error(`Duplicate ruleId '${id}' in CoreProgram slice '${programIdent}'`);
    }
    const r = ruleById.get(id);
    if (!r) {
      throw new Error(`Unknown ruleId '${id}' in CoreProgram slice '${programIdent}'`);
    }
    seenSlice.add(id);
    sliceRules.push(r);
  }

  const ruleIndexById = new Map<string, number>();
  sliceRules.forEach((r, idx) => ruleIndexById.set(r.id, idx));

  // Fail-closed on unsupported in-slice `modify` overrides (prevents silent semantic approximation)
  for (const r of sliceRules) {
    for (const ov of r.overrides) {
      if (ov.kind === "modify" && ruleIndexById.has(ov.targetRuleId)) {
        throw new Error(
          `CoreProgram slice '${programIdent}' contains rule '${r.id}' with in-slice kind:"modify" override targeting '${ov.targetRuleId}', which is outside Lean CoreProgram IR`,
        );
      }
    }
  }

  // Deterministic judgment universe for the slice
  const judgmentByKey = new Map<string, JudgmentKey>();
  const registerKey = (k: JudgmentKey): void => {
    const ck = canonicalJudgmentKey(k);
    if (!judgmentByKey.has(ck)) judgmentByKey.set(ck, k);
  };

  // Detect any juralPosition targeted by rebut so producer rules emit it automatically
  const rebuttedJuralKeys = new Set<string>();
  for (const r of sliceRules) {
    for (const reb of r.rebuts ?? []) {
      registerKey(reb);
      if (reb.kind === "juralPosition") rebuttedJuralKeys.add(canonicalJudgmentKey(reb));
    }
    for (const ov of r.overrides) {
      if (ov.kind === "rebut") {
        if (ov.targetJudgmentKey) {
          registerKey(ov.targetJudgmentKey);
          if (ov.targetJudgmentKey.kind === "juralPosition") {
            rebuttedJuralKeys.add(canonicalJudgmentKey(ov.targetJudgmentKey));
          }
        } else {
          const target = ruleById.get(ov.targetRuleId);
          if (target) {
            const jp = juralPositionKey(target.effect);
            registerKey(jp);
            rebuttedJuralKeys.add(canonicalJudgmentKey(jp));
          }
        }
      }
    }
    for (const concl of r.conclusions ?? []) {
      if (concl.kind === "measure") {
        throw new Error(
          `CoreProgram slice '${programIdent}' rule '${r.id}' declares measure conclusion '${concl.measureId}' (outside boolean CoreProgram IR)`,
        );
      }
      registerKey(conclusionSpecToKey(concl));
    }
    collectJudgmentKeysInExpr(r.preconditions, judgmentByKey);
    collectJudgmentKeysInExpr(r.exceptions, judgmentByKey);
  }
  for (const extra of extraJudgmentKeys) {
    registerKey(extra);
  }

  // Remove `normValid` keys of in-slice rules that are NOT explicitly concluded/rebutted/stipulated,
  // since `CoreAtom.normValid rIdx` directly models rule validity in `RefEvaluator.lean`.
  const extraCanonical = new Set(extraJudgmentKeys.map(canonicalJudgmentKey));
  const sortedJudgmentEntries = [...judgmentByKey.entries()]
    .filter(([ck, k]) => {
      if (k.kind !== "normValid" || !ruleIndexById.has(k.normId)) return true;
      return extraCanonical.has(ck);
    })
    .sort(([a], [b]) => a.localeCompare(b));

  const judgments = sortedJudgmentEntries.map(([, k]) => k);
  const judgmentIndexByKey = new Map<string, number>();
  sortedJudgmentEntries.forEach(([ck], idx) => judgmentIndexByKey.set(ck, idx));

  const predicateLeaves: CoreProgramPredicateLeaf[] = [];
  const leafByKey = new Map<string, CoreProgramPredicateLeaf>();

  const lowerCond = (
    expr: ConditionExpr,
    rule: StatutoryRule,
    slotsById: ReadonlyMap<string, StatutorySlot>,
    pathTag: string,
  ): string => {
    switch (expr.op) {
      case "fact": {
        const bearerOpt = resolveCanonicalBurdenBearer(expr, undefined, null);
        const roleOpt = expr.burdenOfProof?.role ?? null;
        return `(.atom (.fact ${leanStr(expr.key)} ${leanOptStr(bearerOpt)} ${leanBurdenRoleOpt(roleOpt)}))`;
      }
      case "slot": {
        const slot = slotsById.get(expr.slotId);
        if (!slot) {
          throw new Error(`Rule '${rule.id}' references undeclared slot '${expr.slotId}'`);
        }
        const reqStd: ProofStandard = getEffectiveProofStandard(expr, slot) ?? "highProbability";
        const bearer = resolveCanonicalBurdenBearer(expr, slot, null) ?? "$proponent";
        const roleOpt = expr.burdenOfProof?.role ?? null;
        return `(.atom (.slot ${leanStr(expr.slotId)} .${reqStd} ${leanStr(bearer)} ${leanBurdenRoleOpt(roleOpt)}))`;
      }
      case "judgment": {
        if (expr.key.kind === "normValid" && ruleIndexById.has(expr.key.normId)) {
          return `(.atom (.normValid ${ruleIndexById.get(expr.key.normId)!}))`;
        }
        const ck = canonicalJudgmentKey(expr.key);
        const jIdx = judgmentIndexByKey.get(ck);
        if (jIdx === undefined) {
          throw new Error(`Missing judgment index for '${ck}' in CoreProgram '${programIdent}'`);
        }
        return `(.atom (.judgment ${jIdx}))`;
      }
      case "not":
        return `(.cNot ${lowerCond(expr.arg, rule, slotsById, `${pathTag}_not`)})`;
      case "and":
        if (expr.args.length === 0) return "(.cConst (ApproxResult.ok .tTrue))";
        return expr.args
          .map((a, idx) => lowerCond(a, rule, slotsById, `${pathTag}_and${idx}`))
          .reduceRight((acc, cur) => `(.cAnd ${cur} ${acc})`);
      case "or":
        if (expr.args.length === 0) return "(.cConst (ApproxResult.ok .tFalse))";
        return expr.args
          .map((a, idx) => lowerCond(a, rule, slotsById, `${pathTag}_or${idx}`))
          .reduceRight((acc, cur) => `(.cOr ${cur} ${acc})`);
      case "guardedFallback": {
        if (!containsDynamicRef(expr)) {
          const leafKey = `__pred:${rule.id}:${pathTag}`;
          if (!leafByKey.has(leafKey)) {
            const leaf: CoreProgramPredicateLeaf = {
              leafKey,
              kind: "expr",
              expr,
              staticBearer: null,
              burdenRole: null,
            };
            leafByKey.set(leafKey, leaf);
            predicateLeaves.push(leaf);
          }
          return `(.atom (.fact ${leanStr(leafKey)} none none))`;
        }
        // Exact Kleene strict-false encoding over crisp boolean guard `g ∈ {ok .tTrue, ok .tFalse}`:
        // `guardedFallback(g, P, F) ≡ (g ∧ P) ∨ (¬g ∧ F)` (keeps `CoreProgram` 100% statute-level!)
        const guardKey = `__guard:${rule.id}:${pathTag}`;
        if (!leafByKey.has(guardKey)) {
          const leaf: CoreProgramPredicateLeaf = {
            leafKey: guardKey,
            kind: "guardedFallbackGuard",
            expr,
            staticBearer: null,
            burdenRole: null,
          };
          leafByKey.set(guardKey, leaf);
          predicateLeaves.push(leaf);
        }
        const gAtom = `(.atom (.fact ${leanStr(guardKey)} none none))`;
        const pLean = lowerCond(expr.primary, rule, slotsById, `${pathTag}_pri`);
        const fLean = lowerCond(expr.fallback, rule, slotsById, `${pathTag}_fb`);
        return `(.cOr (.cAnd ${gAtom} ${pLean}) (.cAnd (.cNot ${gAtom}) ${fLean}))`;
      }
      case "temporal":
      case "cmp":
      case "cmpExpr": {
        if (containsDynamicRef(expr)) {
          throw new Error(
            `CoreProgram '${programIdent}' rule '${rule.id}' has dynamic judgment/slot inside '${expr.op}' at '${pathTag}'`,
          );
        }
        const leafKey = `__pred:${rule.id}:${pathTag}`;
        const staticBearer =
          expr.op === "cmp" ? resolveCanonicalBurdenBearer(expr, undefined, null) : null;
        const burdenRole = expr.op === "cmp" ? (expr.burdenOfProof?.role ?? null) : null;
        if (!leafByKey.has(leafKey)) {
          const leaf: CoreProgramPredicateLeaf = {
            leafKey,
            kind: "expr",
            expr,
            staticBearer,
            burdenRole,
          };
          leafByKey.set(leafKey, leaf);
          predicateLeaves.push(leaf);
        }
        return `(.atom (.fact ${leanStr(leafKey)} ${leanOptStr(staticBearer)} ${leanBurdenRoleOpt(burdenRole)}))`;
      }
      case "ruleEffective":
        throw new Error(`CoreProgram projector forbids legacy op:"ruleEffective" in '${rule.id}'`);
    }
  };

  const leanRuleDefs = sliceRules.map((rule) => {
    const slotsById = new Map(rule.slots.map((s) => [s.slotId, s]));
    const proponent = rule.proponentParty ?? getPositionBeneficiary(rule.effect);
    const rankLevel = NORM_RANK_LEVEL[rule.rank];

    const preLean = lowerCond(rule.preconditions, rule, slotsById, "pre");
    const excLean = rule.exceptions
      ? `some ${lowerCond(rule.exceptions, rule, slotsById, "exc")}`
      : "none";

    const conclusionIndices = new Set<number>();
    for (const c of rule.conclusions ?? []) {
      const ck = canonicalJudgmentKey(conclusionSpecToKey(c));
      const idx = judgmentIndexByKey.get(ck);
      if (idx !== undefined) conclusionIndices.add(idx);
    }
    const implicitJp = juralPositionKey(rule.effect);
    const implicitJpCk = canonicalJudgmentKey(implicitJp);
    if (rebuttedJuralKeys.has(implicitJpCk) || judgmentIndexByKey.has(implicitJpCk)) {
      const idx = judgmentIndexByKey.get(implicitJpCk);
      if (idx !== undefined) conclusionIndices.add(idx);
    }

    const excludeIndices = new Set<number>();
    const invalidateIndices = new Set<number>();
    const rebutIndices = new Set<number>();

    for (const reb of rule.rebuts ?? []) {
      const idx = judgmentIndexByKey.get(canonicalJudgmentKey(reb));
      if (idx !== undefined) rebutIndices.add(idx);
    }
    for (const ov of rule.overrides) {
      const kind = ov.kind ?? "exclude";
      if (kind === "exclude") {
        const tIdx = ruleIndexById.get(ov.targetRuleId);
        if (tIdx !== undefined) excludeIndices.add(tIdx);
      } else if (kind === "invalidate") {
        const tIdx = ruleIndexById.get(ov.targetRuleId);
        if (tIdx !== undefined) invalidateIndices.add(tIdx);
      } else if (kind === "rebut") {
        const targetKey =
          ov.targetJudgmentKey ??
          (ruleById.get(ov.targetRuleId)
            ? juralPositionKey(ruleById.get(ov.targetRuleId)!.effect)
            : undefined);
        if (targetKey) {
          const jIdx = judgmentIndexByKey.get(canonicalJudgmentKey(targetKey));
          if (jIdx !== undefined) rebutIndices.add(jIdx);
        }
      }
    }

    const sortedList = (s: ReadonlySet<number>): string =>
      `[${[...s].sort((a, b) => a - b).join(", ")}]`;

    return [
      "    {",
      `      id          := ${leanStr(rule.id)}`,
      `      rankLevel   := ${rankLevel}`,
      `      proponent   := ${leanStr(proponent)}`,
      `      pre         := ${preLean}`,
      `      exc         := ${excLean}`,
      `      conclusions := ${sortedList(conclusionIndices)}`,
      `      excludes    := ${sortedList(excludeIndices)}`,
      `      invalidates := ${sortedList(invalidateIndices)}`,
      `      rebuts      := ${sortedList(rebutIndices)}`,
      "    }",
    ].join("\n");
  });

  const leanProgramDef = [
    `def ${programIdent} : CoreProgram := {`,
    "  rules := [",
    leanRuleDefs.join(",\n"),
    "  ]",
    `  judgments := [${judgments.map(leanJudgmentKeyIR).join(", ")}]`,
    "}",
  ].join("\n");

  return {
    programIdent,
    rules: sliceRules,
    judgments,
    ruleIndexById,
    judgmentIndexByKey,
    predicateLeaves,
    leanProgramDef,
  };
}

function collectFactRequirementsInRule(
  expr: ConditionExpr | undefined,
  acc: Map<string, { reqStd?: ProofStandard; hasStaticBurden: boolean }>,
): void {
  if (!expr) return;
  switch (expr.op) {
    case "fact": {
      const prev = acc.get(expr.key);
      const reqStd = getEffectiveProofStandard(expr);
      const hasStaticBurden =
        resolveCanonicalBurdenBearer(expr, undefined, null) !== null || expr.burdenOfProof?.role !== undefined;
      acc.set(expr.key, {
        reqStd: reqStd ?? prev?.reqStd,
        hasStaticBurden: hasStaticBurden || (prev?.hasStaticBurden ?? false),
      });
      return;
    }
    case "not":
      collectFactRequirementsInRule(expr.arg, acc);
      return;
    case "and":
    case "or":
      for (const a of expr.args) collectFactRequirementsInRule(a, acc);
      return;
    case "guardedFallback":
      collectFactRequirementsInRule(expr.primary, acc);
      collectFactRequirementsInRule(expr.fallback, acc);
      return;
    default:
      return;
  }
}

function assertLayerOracle(
  vectorId: string,
  layerName: "epistemic" | "adjudicative" | "pleadingClosure",
  expected: CoreProgramExpectedLayer | undefined,
  actualRules: ReadonlyMap<string, Truth3>,
  actualJudgments: ReadonlyMap<string, Truth3>,
): void {
  if (!expected) return;
  for (const [rId, expTruth] of Object.entries(expected.rules ?? {})) {
    const act = actualRules.get(rId);
    if (act !== expTruth) {
      throw new Error(
        `CoreProgramConformanceVector '${vectorId}' oracle mismatch on ${layerName}.rules['${rId}']: expected=${expTruth}, actual=${String(act)}`,
      );
    }
  }
  for (const [jKey, expTruth] of Object.entries(expected.judgments ?? {})) {
    const act = actualJudgments.get(jKey);
    if (act !== expTruth) {
      throw new Error(
        `CoreProgramConformanceVector '${vectorId}' oracle mismatch on ${layerName}.judgments['${jKey}']: expected=${expTruth}, actual=${String(act)}`,
      );
    }
  }
}

/**
 * Evaluates all `CoreProgramConformanceVector`s in `bundles` with real TS `evaluatePackageDetailed`
 * and emits Lean 4 `CoreProgram`, `CaseEnv`, and `by decide` 3-layer equivalence theorems.
 */
export function projectCoreProgramConformanceBlocks(
  bundles: ReadonlyArray<CoreProgramConformanceBundle>,
  seenVectorIdents: Map<string, string>,
): CoreProgramProjectionOutput {
  const blocks: string[] = [];
  const vectorIds: string[] = [];
  const emittedProgramIdents = new Map<string, CompiledCoreProgramSlice>();

  for (const bundle of bundles) {
    if (bundle.vectors.length === 0) continue;
    const allTables: BiTemporalTable[] = bundle.packages.flatMap((p) => p.tables ?? []);
    const allSources: SourceTextRecord[] = bundle.packages.flatMap((p) => p.sourceTexts);
    const sourceById = new Map(allSources.map((s) => [s.id, s]));

    blocks.push(`/-! ### CoreProgram Bundle: ${bundle.bundleId} — ${bundle.description} -/`, "");

    for (const vec of bundle.vectors) {
      const vIdent = toLeanIdent(vec.vectorId);
      const existing = seenVectorIdents.get(vIdent);
      if (existing !== undefined) {
        throw new Error(
          `Duplicate/colliding CoreProgramConformanceVector identifier: '${vec.vectorId}' collides with '${existing}' (Lean ident '${vIdent}')`,
        );
      }
      seenVectorIdents.set(vIdent, vec.vectorId);

      // Strict integer discipline on numeric facts
      for (const [k, v] of Object.entries(vec.facts)) {
        if (typeof v === "number" && !Number.isSafeInteger(v)) {
          throw new Error(
            `CoreProgramConformanceVector '${vec.vectorId}' has non-safe-integer numeric fact '${k}'=${v}`,
          );
        }
      }

      const extraKeys = (vec.stipulatedJudgments ?? []).map((s) => s.key);
      // Compile judgment table signature canonically so vectors stipulating already-declared judgments share ONE CoreProgram
      const tempCompiled = compileCoreProgramSlice("__probe", bundle.packages, vec.ruleIds, extraKeys);
      const progSignature = JSON.stringify({
        bundleId: bundle.bundleId,
        ruleIds: vec.ruleIds,
        judgments: tempCompiled.judgments.map(canonicalJudgmentKey),
      });

      let compiled = emittedProgramIdents.get(progSignature);
      if (!compiled) {
        const progIdx = emittedProgramIdents.size + 1;
        const programIdent = `coreProg_${toLeanIdent(bundle.bundleId)}_${progIdx}`;
        compiled = compileCoreProgramSlice(programIdent, bundle.packages, vec.ruleIds, extraKeys);
        emittedProgramIdents.set(progSignature, compiled);
        blocks.push(compiled.leanProgramDef, "");
      }

      const timeline = vec.timeline ?? createEventTimeline("2026-06-01");

      // Fail-closed if any rule in slice is NOT temporally effective on `timeline`
      for (const r of compiled.rules) {
        const anchor = resolveAnchorDate(timeline, r.temporalAnchorKey ?? "asOf");
        if (!isDateEffectiveOn(r.source.effectiveFrom, r.source.effectiveTo, anchor)) {
          throw new Error(
            `CoreProgramConformanceVector '${vec.vectorId}' includes rule '${r.id}' which is NOT effective on anchor date ${anchor} (${r.source.effectiveFrom}..${r.source.effectiveTo ?? "∞"})`,
          );
        }
      }

      // Validate declared slots & static burden coverage
      const sliceSlotsById = new Map<string, StatutorySlot>();
      const factReqs = new Map<string, { reqStd?: ProofStandard; hasStaticBurden: boolean }>();
      for (const r of compiled.rules) {
        for (const s of r.slots) sliceSlotsById.set(s.slotId, s);
        collectFactRequirementsInRule(r.preconditions, factReqs);
        collectFactRequirementsInRule(r.exceptions, factReqs);
      }
      for (const slotId of Object.keys(vec.slotInputs ?? {})) {
        if (!sliceSlotsById.has(slotId)) {
          throw new Error(
            `CoreProgramConformanceVector '${vec.vectorId}' references undeclared slot '${slotId}'`,
          );
        }
      }

      // Build unified StatutePackage for real TypeScript `evaluatePackageDetailed`
      const usedSourceRecords: SourceTextRecord[] = [];
      const seenSrc = new Set<string>();
      for (const r of compiled.rules) {
        const sr = sourceById.get(r.source.sourceRecordId);
        if (sr && !seenSrc.has(sr.id)) {
          seenSrc.add(sr.id);
          usedSourceRecords.push(sr);
        }
      }
      const slicePkg: StatutePackage = {
        lawSlug: `core_slice_${toLeanIdent(bundle.bundleId)}`,
        statuteId: `CORE-${bundle.bundleId}`,
        title: bundle.description,
        regime: bundle.packages[0]?.regime ?? "civilFlexible",
        sourceTexts: usedSourceRecords,
        rules: compiled.rules,
        tables: allTables,
      };

      const tsReport = evaluatePackageDetailed(
        slicePkg,
        timeline,
        vec.facts,
        vec.slotInputs ?? {},
        {
          expandMutatisMutandis: false,
          stipulatedJudgments: vec.stipulatedJudgments,
        },
      );

      if (!tsReport.layerRuleTruths || !tsReport.judgments) {
        throw new Error(
          `TypeScript evaluatePackageDetailed did not return layerRuleTruths/judgments for '${vec.vectorId}'`,
        );
      }

      const extractJudgmentLayer = (layer: "epistemic" | "adjudicative" | "pleadingClosure"): Map<string, Truth3> => {
        const out = new Map<string, Truth3>();
        for (const jKey of compiled!.judgments) {
          const ck = canonicalJudgmentKey(jKey);
          const st = tsReport.judgments!.get(ck);
          if (!st) {
            out.set(ck, "false");
            continue;
          }
          const pres = judgmentValuePresence(st[layer]);
          if (pres.canErr || pres.val === null) {
            out.set(ck, "unknown");
          } else {
            out.set(ck, pres.val);
          }
        }
        return out;
      };

      const tsL1Rules = tsReport.layerRuleTruths.epistemic;
      const tsL2Rules = tsReport.layerRuleTruths.adjudicative;
      const tsL3Rules = tsReport.layerRuleTruths.pleadingClosure;
      const tsL1Judgments = extractJudgmentLayer("epistemic");
      const tsL2Judgments = extractJudgmentLayer("adjudicative");
      const tsL3Judgments = extractJudgmentLayer("pleadingClosure");

      assertLayerOracle(vec.vectorId, "epistemic", vec.expected?.epistemic, tsL1Rules, tsL1Judgments);
      assertLayerOracle(vec.vectorId, "adjudicative", vec.expected?.adjudicative, tsL2Rules, tsL2Judgments);
      assertLayerOracle(vec.vectorId, "pleadingClosure", vec.expected?.pleadingClosure, tsL3Rules, tsL3Judgments);

      // Build Lean `CaseEnv` for this vector
      const factValArms: string[] = [];
      const factExplicitUnprovenArms: string[] = [];

      // 1) Direct boolean / epistemic facts
      for (const [k, req] of [...factReqs.entries()].sort(([a], [b]) => a.localeCompare(b))) {
        const raw = vec.facts[k];
        if (raw === undefined) continue;
        if (typeof raw === "boolean") {
          factValArms.push(`    | ${leanStr(k)} => ApproxResult.ok ${raw ? ".tTrue" : ".tFalse"}`);
        } else if (isEpistemicStatus(raw)) {
          const t3 = resolveEpistemic3Val(raw, req.reqStd);
          factValArms.push(`    | ${leanStr(k)} => ApproxResult.ok ${leanTruth3(t3)}`);
          if (t3 === "unknown") {
            if (!req.hasStaticBurden) {
              throw new Error(
                `CoreProgramConformanceVector '${vec.vectorId}' supplies unproven EpistemicStatus on fact '${k}' which has no static burdenOfProof on the rule (cannot align caller-only burden in statute-level CoreProgram)`,
              );
            }
            factExplicitUnprovenArms.push(`    | ${leanStr(k)} => true`);
          }
        } else {
          throw new Error(
            `CoreProgramConformanceVector '${vec.vectorId}' fact '${k}' expects boolean/EpistemicStatus, received ${typeof raw}`,
          );
        }
      }

      // 2) Pre-evaluated pure predicate leaves (`temporal`, `cmp`, `cmpExpr`, `guardedFallback` & crisp guards)
      for (const leaf of compiled.predicateLeaves) {
        if (leaf.kind === "guardedFallbackGuard" && leaf.expr.op === "guardedFallback") {
          const usePrimary = isGuardedFallbackPrimaryActive(leaf.expr, vec.facts, timeline);
          factValArms.push(
            `    | ${leanStr(leaf.leafKey)} => ApproxResult.ok ${usePrimary ? ".tTrue" : ".tFalse"}`,
          );
          continue;
        }
        const approxVal = evalConditionExprApprox(leaf.expr, vec.facts, {}, { timeline, tables: allTables });
        factValArms.push(`    | ${leanStr(leaf.leafKey)} => ${leanApproxBoolResult(approxVal)}`);
        if (leaf.expr.op === "cmp") {
          const raw = vec.facts[leaf.expr.key];
          if (isEpistemicStatus(raw)) {
            const t3 = resolveEpistemic3Val(raw, getEffectiveProofStandard(leaf.expr));
            if (t3 === "unknown") {
              if (!leaf.staticBearer && !leaf.burdenRole) {
                throw new Error(
                  `CoreProgramConformanceVector '${vec.vectorId}' supplies unproven EpistemicStatus on cmp fact '${leaf.expr.key}' without static burdenOfProof`,
                );
              }
              factExplicitUnprovenArms.push(`    | ${leanStr(leaf.leafKey)} => true`);
            }
          }
        }
      }

      // 3) Slots
      const slotValArms: string[] = [];
      const slotExplicitUnprovenArms: string[] = [];
      for (const [slotId, slot] of [...sliceSlotsById.entries()].sort(([a], [b]) => a.localeCompare(b))) {
        const inp = vec.slotInputs?.[slotId];
        if (!inp || inp === "undecided") continue;
        const t3 = resolveEpistemic3Val(inp, slot.proofStandard);
        slotValArms.push(`    | ${leanStr(slotId)} => ApproxResult.ok ${leanTruth3(t3)}`);
        if (t3 === "unknown") {
          slotExplicitUnprovenArms.push(`    | ${leanStr(slotId)} => true`);
        }
      }

      // 4) Stipulated judgments
      const stipArms: string[] = [];
      for (const stip of vec.stipulatedJudgments ?? []) {
        const ck = canonicalJudgmentKey(stip.key);
        const jIdx = compiled.judgmentIndexByKey.get(ck);
        if (jIdx === undefined) {
          throw new Error(
            `CoreProgramConformanceVector '${vec.vectorId}' stipulates unregistered judgment '${ck}'`,
          );
        }
        stipArms.push(`    | ${jIdx} => some (ApproxResult.ok ${leanTruth3(stip.value)})`);
      }

      const envDefName = `coreEnv_${vIdent}`;
      const emitFn = (arms: string[], fallback: string): string =>
        arms.length === 0 ? `fun _ => ${fallback}` : `fun\n${arms.join("\n")}\n    | _ => ${fallback}`;

      const ruleIndices = compiled.rules.map((_, idx) => idx);
      const judgmentIndices = compiled.judgments.map((_, idx) => idx);
      const fmtRuleTruthList = (m: ReadonlyMap<string, Truth3>): string =>
        `[${compiled!.rules.map((r) => leanTruth3(m.get(r.id) ?? "false")).join(", ")}]`;
      const fmtJudgmentTruthList = (m: ReadonlyMap<string, Truth3>): string =>
        `[${compiled!.judgments.map((j) => leanTruth3(m.get(canonicalJudgmentKey(j)) ?? "false")).join(", ")}]`;
      const fmtRuleQueries = (resVar: string): string =>
        `[${ruleIndices.map((i) => `${resVar}.ruleTruth ${i}`).join(", ")}]`;
      const fmtJudgmentQueries = (resVar: string): string =>
        `[${judgmentIndices.map((j) => `${resVar}.judgmentTruth ${compiled!.programIdent} ${j}`).join(", ")}]`;

      blocks.push(
        `/-- ${vec.vectorId}: ${vec.description} -/`,
        `def ${envDefName} : CaseEnv := {`,
        `  factVal := ${emitFn(factValArms, "ApproxResult.ok .tUnknown")}`,
        `  factExplicitUnproven := ${emitFn(factExplicitUnprovenArms, "false")}`,
        `  slotVal := ${emitFn(slotValArms, "ApproxResult.ok .tUnknown")}`,
        `  slotExplicitUnproven := ${emitFn(slotExplicitUnprovenArms, "false")}`,
        `  stipulated := ${emitFn(stipArms, "none")}`,
        "}",
        "",
        `theorem core_conformance_${vIdent} :`,
        `    let resL1 := refEvalProgram ${compiled.programIdent} ${envDefName} .epistemic`,
        `    let resL2 := refEvalProgram ${compiled.programIdent} ${envDefName} .adjudicative`,
        `    let resL3 := refEvalProgram ${compiled.programIdent} ${envDefName} .pleadingClosure`,
        `    (${fmtRuleQueries("resL1")} = ${fmtRuleTruthList(tsL1Rules)} ∧`,
        `     ${fmtJudgmentQueries("resL1")} = ${fmtJudgmentTruthList(tsL1Judgments)} ∧`,
        `     ${fmtRuleQueries("resL2")} = ${fmtRuleTruthList(tsL2Rules)} ∧`,
        `     ${fmtJudgmentQueries("resL2")} = ${fmtJudgmentTruthList(tsL2Judgments)} ∧`,
        `     ${fmtRuleQueries("resL3")} = ${fmtRuleTruthList(tsL3Rules)} ∧`,
        `     ${fmtJudgmentQueries("resL3")} = ${fmtJudgmentTruthList(tsL3Judgments)}) := by`,
        "  decide",
        "",
      );
      vectorIds.push(vec.vectorId);
    }
  }

  return { blocks, vectorIds };
}

/**
 * Pure, law-agnostic non-lease Cross-Domain Fixture (Administrative Business Licensing Act):
 * Proves ZERO kernel edits are needed outside Housing Lease across multi-path Judgment preservation,
 * rank-guarded `rebut`, `invalidate` + `normValid`, L1/L2/L3 burden separation, and stipulations.
 */
export function buildCrossDomainLicensingBundle(): CoreProgramConformanceBundle {
  const mkSrc = (id: string, path: string, text: string): SourceTextRecord => ({
    id,
    statuteId: "SYN-ADMIN-LICENSING",
    statuteTitle: "가상 영업허가법 (비임대차 교차 도메인 픽스처)",
    articlePath: path,
    rank: "statute",
    effectiveFrom: "2020-01-01",
    effectiveTo: null,
    verbatimText: text,
    verbatimHash: "0000000000000000000000000000000000000000000000000000000000000000",
  });

  const sources: ReadonlyArray<SourceTextRecord> = [
    mkSrc("LIC-ART-1", "제1조", "시험에 합격한 신청인은 영업허가 자격을 취득한다."),
    mkSrc("LIC-ART-2", "제2조", "공인 인증기관의 인정을 받은 신청인은 영업허가 자격을 취득한다."),
    mkSrc("LIC-ART-3", "제3조", "시험 유효기간이 도과한 경우 제1조의 시험 경로는 적용하지 아니한다."),
    mkSrc("LIC-ART-4", "제4조", "법정 결격사유에 해당하는 자는 영업허가 자격을 취득하지 못한다."),
    mkSrc("LIC-ART-5", "제5조", "영업허가 자격을 보유하고 안전결함 사유가 없으면 영업할 수 있다."),
    mkSrc("LIC-ART-6", "제6조", "허가 근거 규범이 무효화된 경우 제1조 시험 허가 규범의 효력은 상실된다."),
    mkSrc("LIC-ART-7", "제7조", "제1조 시험 허가 규범이 유효한 경우 정기 감사를 실시한다."),
  ];
  const span = (id: string) => createSourceSpan(sources.find((s) => s.id === id)!);

  const LICENSED_KEY = institutionalFactKey("licensed_operator", ["applicant", "facility"]);
  const SAFETY_DEFECT_SLOT: StatutorySlot = {
    slotId: "LIC-SLOT-5-SAFETY-DEFECT",
    label: "중대한 안전결함 존재",
    sourceRecordId: "LIC-ART-5",
    proofStandard: "highProbability",
    slotKind: { kind: "normativeSlot", burdenBearer: "agency" },
  };

  const rules: ReadonlyArray<StatutoryRule> = [
    {
      id: "RULE-LIC-GRANT-EXAM",
      title: "시험 합격에 의한 영업허가 자격 취득",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-1"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      slots: [],
      preconditions: { op: "fact", key: "passedQualificationExam", label: "자격시험 합격" },
      conclusions: [LICENSED_KEY],
      effect: {
        kind: "privilege",
        holder: "applicant",
        counterparty: "agency",
        action: actionTerm("hold_business_license", "do", { label: "영업허가 자격 보유" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "시험에 합격하면 영업허가 자격을 취득한다.",
    },
    {
      id: "RULE-LIC-GRANT-ACCREDITED",
      title: "공인 인증기관 인정에 의한 영업허가 자격 취득 (독립 대체 경로)",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      slots: [],
      preconditions: { op: "fact", key: "accreditedByBoard", label: "공인 인증기관 인정" },
      conclusions: [LICENSED_KEY],
      effect: {
        kind: "privilege",
        holder: "applicant",
        counterparty: "agency",
        action: actionTerm("hold_business_license", "do", { label: "영업허가 자격 보유" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "공인 인증기관의 인정을 받으면 영업허가 자격을 취득한다.",
    },
    {
      id: "RULE-LIC-EXAM-EXPIRED",
      title: "시험 유효기간 도과 시 시험 경로 적용 배제 (exclude)",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-3"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-LIC-GRANT-EXAM", reason: "lexSpecialis", kind: "exclude" }],
      references: ["RULE-LIC-GRANT-EXAM"],
      slots: [],
      preconditions: { op: "fact", key: "examValidityExpired", label: "시험 유효기간 도과" },
      effect: {
        kind: "disability",
        holder: "applicant",
        counterparty: "agency",
        disabledPower: actionTerm("rely_on_expired_exam", "do", { label: "만료 시험 원용 불가" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "시험 유효기간이 도과하면 제1조 시험 경로를 배제한다.",
    },
    {
      id: "RULE-LIC-DISQUALIFY",
      title: "법정 결격사유에 의한 영업허가 자격 결론 반박 (rebut)",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-4"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      rebuts: [LICENSED_KEY],
      slots: [],
      preconditions: { op: "fact", key: "hasStatutoryDisqualification", label: "법정 결격사유 존재" },
      effect: {
        kind: "noRight",
        bearer: "applicant",
        counterparty: "agency",
        action: actionTerm("hold_business_license", "do", { label: "영업허가 자격 불가" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "법정 결격사유가 있으면 모든 경로의 영업허가 자격을 반박한다.",
    },
    {
      id: "RULE-LIC-OPERATE",
      title: "적법 영업 수행 권한 (영업허가 명제 소비 + 안전결함 예외 슬롯)",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-5"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      slots: [SAFETY_DEFECT_SLOT],
      preconditions: { op: "judgment", key: LICENSED_KEY, label: "영업허가 자격 성립" },
      exceptions: { op: "slot", slotId: SAFETY_DEFECT_SLOT.slotId, label: SAFETY_DEFECT_SLOT.label },
      effect: {
        kind: "privilege",
        holder: "applicant",
        counterparty: "agency",
        action: actionTerm("operate_licensed_facility", "do", { label: "시설 적법 영업" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "영업허가 자격이 있고 안전결함이 없으면 적법하게 영업할 수 있다.",
    },
    {
      id: "RULE-LIC-REVOKE-NORM",
      title: "헌법재판소 위헌·규범 무효화에 따른 시험 규범 효력 상실 (invalidate)",
      rank: "statute",
      normCategory: "competence",
      regime: "civilFlexible",
      source: span("LIC-ART-6"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [
        {
          targetRuleId: "RULE-LIC-GRANT-EXAM",
          reason: "lexPosterior",
          kind: "invalidate",
          invalidationScope: "abInitio",
        },
      ],
      references: ["RULE-LIC-GRANT-EXAM"],
      slots: [],
      preconditions: { op: "fact", key: "examStatuteInvalidated", label: "시험 허가 규범 위헌 무효 결정" },
      effect: {
        kind: "power",
        holder: "court",
        subject: "agency",
        legalChange: actionTerm("invalidate_exam_grant_norm", "do", { label: "시험 허가 규범 무효화" }),
      },
      validityEffect: { kind: "void", reason: "위헌 결정에 따른 규범 무효" },
      koreanSummaryTemplate: "시험 허가 규범에 위헌 무효 결정이 있으면 해당 규범의 효력을 상실시킨다.",
    },
    {
      id: "RULE-LIC-AUDIT-VALID",
      title: "시험 허가 규범 유효성(normValid) 전제 정기 감사 의무",
      rank: "statute",
      regime: "civilFlexible",
      source: span("LIC-ART-7"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-LIC-GRANT-EXAM"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          {
            op: "judgment",
            key: normValidKey("RULE-LIC-GRANT-EXAM"),
            label: "시험 허가 규범 유효(normValid)",
          },
          { op: "fact", key: "annualAuditWindowOpen", label: "정기 감사 기간 도래" },
        ],
      },
      effect: {
        kind: "duty",
        bearer: "agency",
        beneficiary: "applicant",
        action: actionTerm("conduct_annual_license_audit", "do", { label: "정기 감사 실시" }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "시험 허가 규범이 유효하고 감사 기간이 도래하면 정기 감사를 실시한다.",
    },
  ];

  const pkg: StatutePackage = {
    lawSlug: "cross_domain_licensing",
    statuteId: "SYN-ADMIN-LICENSING",
    title: "가상 영업허가법 (비임대차 교차 도메인 픽스처)",
    regime: "civilFlexible",
    sourceTexts: sources,
    rules,
  };

  const ALL_LIC_IDS = rules.map((r) => r.id);
  const licKeyStr = canonicalJudgmentKey(LICENSED_KEY);

  const vectors: ReadonlyArray<CoreProgramConformanceVector> = [
    {
      vectorId: "XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION",
      description:
        "시험 경로가 exclude되더라도 공인 인증 대체 경로가 licensed_operator를 보존하며, 행정청 안전결함 unproven 시 L1 unknown / L2 true / L3 true 분리",
      ruleIds: ALL_LIC_IDS,
      facts: {
        passedQualificationExam: true,
        examValidityExpired: true,
        accreditedByBoard: true,
        hasStatutoryDisqualification: false,
        examStatuteInvalidated: false,
        annualAuditWindowOpen: true,
      },
      slotInputs: {
        "LIC-SLOT-5-SAFETY-DEFECT": { kind: "unproven", burdenBearer: "agency", std: "highProbability" },
      },
      expected: {
        epistemic: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-GRANT-ACCREDITED": "true",
            "RULE-LIC-OPERATE": "unknown",
            "RULE-LIC-AUDIT-VALID": "true",
          },
          judgments: { [licKeyStr]: "true" },
        },
        adjudicative: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-GRANT-ACCREDITED": "true",
            "RULE-LIC-OPERATE": "true",
            "RULE-LIC-AUDIT-VALID": "true",
          },
          judgments: { [licKeyStr]: "true" },
        },
        pleadingClosure: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-GRANT-ACCREDITED": "true",
            "RULE-LIC-OPERATE": "true",
            "RULE-LIC-AUDIT-VALID": "true",
          },
          judgments: { [licKeyStr]: "true" },
        },
      },
    },
    {
      vectorId: "XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE",
      description:
        "안전결함 슬롯 미제출(undecided) 시 L1/L2 모두 unknown을 보존하되 L3 변론주의 종결에서만 RULE-LIC-OPERATE true",
      ruleIds: ALL_LIC_IDS,
      facts: {
        passedQualificationExam: true,
        examValidityExpired: false,
        accreditedByBoard: false,
        hasStatutoryDisqualification: false,
        examStatuteInvalidated: false,
        annualAuditWindowOpen: false,
      },
      expected: {
        epistemic: {
          rules: { "RULE-LIC-OPERATE": "unknown" },
          judgments: { [licKeyStr]: "true" },
        },
        adjudicative: {
          rules: { "RULE-LIC-OPERATE": "unknown" },
          judgments: { [licKeyStr]: "true" },
        },
        pleadingClosure: {
          rules: { "RULE-LIC-OPERATE": "true" },
          judgments: { [licKeyStr]: "true" },
        },
      },
    },
    {
      vectorId: "XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION",
      description:
        "법정 결격사유(rebut)가 시험·공인인증 양 경로 및 직접 전제(stipulated true)의 licensed_operator를 모두 반박",
      ruleIds: ALL_LIC_IDS,
      facts: {
        passedQualificationExam: true,
        examValidityExpired: false,
        accreditedByBoard: true,
        hasStatutoryDisqualification: true,
        examStatuteInvalidated: false,
        annualAuditWindowOpen: false,
      },
      stipulatedJudgments: [{ key: LICENSED_KEY, value: "true" }],
      expected: {
        epistemic: {
          rules: { "RULE-LIC-DISQUALIFY": "true", "RULE-LIC-OPERATE": "false" },
          judgments: { [licKeyStr]: "false" },
        },
        adjudicative: {
          rules: { "RULE-LIC-DISQUALIFY": "true", "RULE-LIC-OPERATE": "false" },
          judgments: { [licKeyStr]: "false" },
        },
        pleadingClosure: {
          rules: { "RULE-LIC-DISQUALIFY": "true", "RULE-LIC-OPERATE": "false" },
          judgments: { [licKeyStr]: "false" },
        },
      },
    },
    {
      vectorId: "XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER",
      description:
        "시험 허가 규범 무효화(invalidate) 시 RULE-LIC-GRANT-EXAM과 normValid 소비 규범 RULE-LIC-AUDIT-VALID 모두 전 계층 false",
      ruleIds: ALL_LIC_IDS,
      facts: {
        passedQualificationExam: true,
        examValidityExpired: false,
        accreditedByBoard: false,
        hasStatutoryDisqualification: false,
        examStatuteInvalidated: true,
        annualAuditWindowOpen: true,
      },
      expected: {
        epistemic: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-REVOKE-NORM": "true",
            "RULE-LIC-AUDIT-VALID": "false",
            "RULE-LIC-OPERATE": "false",
          },
          judgments: { [licKeyStr]: "false" },
        },
        adjudicative: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-REVOKE-NORM": "true",
            "RULE-LIC-AUDIT-VALID": "false",
            "RULE-LIC-OPERATE": "false",
          },
          judgments: { [licKeyStr]: "false" },
        },
        pleadingClosure: {
          rules: {
            "RULE-LIC-GRANT-EXAM": "false",
            "RULE-LIC-REVOKE-NORM": "true",
            "RULE-LIC-AUDIT-VALID": "false",
            "RULE-LIC-OPERATE": "false",
          },
          judgments: { [licKeyStr]: "false" },
        },
      },
    },
  ];

  return {
    bundleId: "cross_domain_licensing",
    description: "Non-Lease Administrative Licensing Cross-Domain CoreProgram Fixture (Zero Kernel Edits)",
    packages: [pkg],
    vectors,
  };
}
