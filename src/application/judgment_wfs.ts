/**
 * Application Service: Parametric 3-Layer Typed Judgment-WFS Engine (v0.7 Pillar S2).
 *
 * 1:1 TypeScript mirror of `lean/LexKernel/Semantics/RefEvaluator.lean`:
 *   - Runs the same AFT Alternating Fixed-Point solver across three independent layers:
 *       `L1 (epistemic) ⊑_p L2 (adjudicative) ⊑_p L3 (pleadingClosure)`
 *     including per-layer Knaster–Tarski interval duality over `preActivation` guard &
 *     parameter modifiers, eliminating Epistemic Laundering by construction.
 *   - Decouples legal propositions (`JudgmentKey`) from concrete statutory producer rule IDs.
 *   - Enforces the 4-way defeat semantics:
 *       `exclude`    → defeats specific rule only (preserves alternative producers of the same Judgment)
 *       `rebut`      → defeats target Judgment conclusion for all equal/lower NormRank producers
 *       `invalidate` → negates `normValid(normId)` and defeats the target rule
 *       `modify`     → handled orthogonally via per-layer Knaster–Tarski interval duality
 *   - Records lossless layer-stratified `DerivationRef[]` provenance (Stage 4 ASPIC+ ready).
 *   - Guards `stipulatedJudgments` with `canonicalVsCoarse` override protection and statutory `rebut` dominance.
 *
 * Pure Application Layer: ZERO I/O, ZERO concrete law imports (ArchRule 3).
 */

import {
  ALL_LEGAL_VALIDITY_KINDS,
  APPROX_INT_TOP,
  NORM_RANK_LEVEL,
  approxBoolCanBeFalse,
  approxBoolCanBeTrue,
  approxBoolIsDefFalse,
  approxBoolIsDefTrue,
  approxDefinitelyErr,
  approxIntAdd,
  approxIntExact,
  approxIntMax,
  approxIntMin,
  approxMayErr,
  approxOk,
  canonicalJudgmentKey,
  collectFactKeys,
  collectJudgmentRefs,
  collectSlotIds,
  conclusionSpecToKey,
  evalConditionExprSplitPolarityDetailed,
  evalValueExpr,
  evaluateTemporalEffect,
  getConditionEvalApprox,
  intersectApproxInt,
  isCanonicalInputPresent,
  joinApproxInt,
  judgmentKeyMatchesRebut,
  juralPositionKey,
  normValidKey,
  type ApproxBool,
  type ApproxDate,
  type ApproxInt,
  type ApproxResult,
  type ConditionExpr,
  type DerivationDefeatStatus,
  type DerivationRef,
  type EvalConditionOptions,
  type EvalLayer,
  type FactMap,
  type InputContradiction,
  type IsoDate,
  type JudgmentAuthority,
  type JudgmentConclusionSpec,
  type JudgmentKey,
  type JudgmentResolver,
  type JudgmentState,
  type JudgmentValue,
  type LegalValidity,
  type NormDependency,
  type ProceduralBurdenContext,
  type RuleEffectiveResolver,
  type StatutoryRule,
  type StipulatedJudgmentInput,
  type Truth3,
  type ValueEvalResult,
} from "../domain/index.ts";
import { describeValidityIncompatibility } from "./conflict_detector.ts";
import {
  applyQuantitativeModificationsToMap,
  assertNoNonMonotonicValueExprRefs,
  compareAttachmentPriority,
  type ActiveModifierAttachment,
  type PreparedRuleContext,
} from "./wfs_solver.ts";

export interface JudgmentWfsOptions {
  readonly stipulatedJudgments?: ReadonlyArray<StipulatedJudgmentInput>;
  /** Explicit raw case facts used for `canonicalGuardKeys` even when `contexts` is empty */
  readonly rawFacts?: FactMap;
  readonly ruleAuthorityCeilingById?: ReadonlyMap<string, JudgmentAuthority>;
  /** Optional converged L3 `ruleDependencyTruths` from `wfs_solver` for `legalEffectObtained` (E) parity */
  readonly externalRuleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
}

export interface LayerWfsResult {
  readonly layer: EvalLayer;
  readonly lowerRules: ReadonlySet<string>;
  readonly upperRules: ReadonlySet<string>;
  readonly lowerBodies: ReadonlySet<string>;
  readonly upperBodies: ReadonlySet<string>;
  readonly lowerJudgments: ReadonlySet<string>;
  readonly upperJudgments: ReadonlySet<string>;
  readonly ruleTruths: ReadonlyMap<string, Truth3>;
  /** Per-rule body satisfaction (`pre ∧ ¬exc` with this layer's own `preActivation` interval duality) BEFORE `exclude`/`invalidate` defeat */
  readonly bodyRuleTruths: ReadonlyMap<string, Truth3>;
  readonly judgmentTruths: ReadonlyMap<string, Truth3>;
  /** Per-`actValidity` canonicalKey truth map discriminated by `LegalValidity["kind"]` */
  readonly actValidityTruths: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
  /** Per-rule resolved parameters computed strictly within this layer (widening params touched by undecided modifiers to `unknown`) */
  readonly resolvedParametersByRule: ReadonlyMap<string, Readonly<Record<string, ValueEvalResult>>>;
  readonly iterations: number;
}

export interface JudgmentWfsResolution {
  readonly epistemic: LayerWfsResult;
  readonly adjudicative: LayerWfsResult;
  readonly pleadingClosure: LayerWfsResult;
  /** Map keyed by `canonicalJudgmentKey(key)` */
  readonly judgments: ReadonlyMap<string, JudgmentState>;
  /** Deterministically sorted list of all tracked `JudgmentState`s */
  readonly judgmentList: ReadonlyArray<JudgmentState>;
  /** Warnings emitted when a `stipulatedJudgments` entry was blocked by `canonicalGuardKeys` */
  readonly stipulationWarnings: ReadonlyArray<InputContradiction>;
}

interface BitState {
  readonly rules: ReadonlySet<string>;
  readonly bodies: ReadonlySet<string>;
  /** Raw body satisfaction WITHOUT `preActivation` guards/parameterMods (1:1 with `wfs_solver` component `P`) */
  readonly rawBodies: ReadonlySet<string>;
  readonly judgments: ReadonlySet<string>;
}

interface ProducerEntry {
  readonly rule: StatutoryRule;
  readonly ctx: PreparedRuleContext;
  readonly spec: JudgmentConclusionSpec;
  readonly canonicalKey: string;
  readonly key: JudgmentKey;
}

interface BuiltJudgmentGraph {
  readonly allRuleIds: ReadonlySet<string>;
  readonly keyByCanonical: ReadonlyMap<string, JudgmentKey>;
  readonly producersByCanonical: ReadonlyMap<string, ReadonlyArray<ProducerEntry>>;
  readonly rebuttersByCanonical: ReadonlyMap<string, ReadonlyArray<StatutoryRule>>;
  readonly ruleDefeatersByTarget: ReadonlyMap<string, ReadonlySet<string>>;
  readonly ruleInvalidatorsByTarget: ReadonlyMap<string, ReadonlySet<string>>;
  readonly preGuardModifiersOf: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  readonly preParamModifiersOf: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  readonly stipulatedByCanonical: ReadonlyMap<string, ApproxBool>;
  readonly stipulatedInputByCanonical: ReadonlyMap<string, StipulatedJudgmentInput>;
  readonly stipulationWarnings: ReadonlyArray<InputContradiction>;
}

function setsEqual(a: ReadonlySet<string>, b: ReadonlySet<string>): boolean {
  if (a.size !== b.size) return false;
  for (const x of a) {
    if (!b.has(x)) return false;
  }
  return true;
}

function bitStatesEqual(a: BitState, b: BitState): boolean {
  return (
    setsEqual(a.rules, b.rules) &&
    setsEqual(a.bodies, b.bodies) &&
    setsEqual(a.rawBodies, b.rawBodies) &&
    setsEqual(a.judgments, b.judgments)
  );
}

function emptyBitState(): BitState {
  return { rules: new Set(), bodies: new Set(), rawBodies: new Set(), judgments: new Set() };
}

function intersectSets(a: ReadonlySet<string>, b: ReadonlySet<string>): ReadonlySet<string> {
  const out = new Set<string>();
  for (const x of a) {
    if (b.has(x)) out.add(x);
  }
  return out;
}

function unionSets(a: ReadonlySet<string>, b: ReadonlySet<string>): ReadonlySet<string> {
  const out = new Set<string>(a);
  for (const x of b) out.add(x);
  return out;
}

function intersectBitStates(a: BitState, b: BitState): BitState {
  return {
    rules: intersectSets(a.rules, b.rules),
    bodies: intersectSets(a.bodies, b.bodies),
    rawBodies: intersectSets(a.rawBodies, b.rawBodies),
    judgments: intersectSets(a.judgments, b.judgments),
  };
}

function unionBitStates(a: BitState, b: BitState): BitState {
  return {
    rules: unionSets(a.rules, b.rules),
    bodies: unionSets(a.bodies, b.bodies),
    rawBodies: unionSets(a.rawBodies, b.rawBodies),
    judgments: unionSets(a.judgments, b.judgments),
  };
}

function boundsToTruth3(inLower: boolean, inUpper: boolean): Truth3 {
  if (inLower && inUpper) return "true";
  if (!inLower && !inUpper) return "false";
  return "unknown";
}

function getSubsets<T>(items: ReadonlyArray<T>): ReadonlyArray<ReadonlyArray<T>> {
  const result: T[][] = [[]];
  for (const item of items) {
    const len = result.length;
    for (let i = 0; i < len; i++) {
      result.push([...result[i]!, item]);
    }
  }
  return result;
}

function getEffectiveConclusionsForRule(rule: StatutoryRule): ReadonlyArray<JudgmentConclusionSpec> {
  const specs: JudgmentConclusionSpec[] = [...(rule.conclusions ?? [])];
  const implicitPosKey = juralPositionKey(rule.effect);
  const implicitCk = canonicalJudgmentKey(implicitPosKey);
  if (!specs.some((s) => canonicalJudgmentKey(conclusionSpecToKey(s)) === implicitCk)) {
    specs.push({ kind: "juralPosition", position: rule.effect });
  }
  return specs;
}

function collectRulePremiseKeys(rule: StatutoryRule): ReadonlyArray<string> {
  const keys = new Set<string>();
  for (const f of collectFactKeys(rule.preconditions)) keys.add(`fact:${f}`);
  for (const f of collectFactKeys(rule.exceptions)) keys.add(`fact:${f}`);
  for (const s of collectSlotIds(rule.preconditions)) keys.add(`slot:${s}`);
  for (const s of collectSlotIds(rule.exceptions)) keys.add(`slot:${s}`);
  for (const j of collectJudgmentRefs(rule.preconditions)) keys.add(`judgment:${j}`);
  for (const j of collectJudgmentRefs(rule.exceptions)) keys.add(`judgment:${j}`);
  return Object.freeze([...keys].sort());
}

function joinApproxResultsInt(
  a: ApproxResult<ApproxInt>,
  b: ApproxResult<ApproxInt>,
): ApproxResult<ApproxInt> {
  const val = joinApproxInt(a.val, b.val);
  const reasons = [...new Set([...(a.errReasons ?? []), ...(b.errReasons ?? [])])].sort();
  return Object.freeze({
    val,
    canErr: a.canErr || b.canErr,
    ...(reasons.length > 0 ? { errReasons: Object.freeze(reasons) } : {}),
  });
}

function valueEvalToApproxInt(res: ValueEvalResult): ApproxResult<ApproxInt> {
  if (res.approx) return res.approx;
  if (res.status === "error") {
    return approxDefinitelyErr([res.error ?? "VALUE_EXPR_ERROR"]);
  }
  if (res.status === "known" && res.value !== null && Number.isSafeInteger(res.value)) {
    return approxOk(approxIntExact(BigInt(res.value)));
  }
  // AFT γ-soundness: an unknown ValueExpr can refine to a concrete error (e.g., DIVISION_BY_ZERO when a missing divisor refines to 0)
  const reasons =
    res.unknownDependencies.length > 0
      ? res.unknownDependencies.map((d) => `UNKNOWN_DEPENDENCY:${d}`)
      : ["UNKNOWN_VALUE_EXPR"];
  return approxMayErr(APPROX_INT_TOP, reasons);
}

function resolveLayerParameters(
  ctx: PreparedRuleContext,
  activeParamAttachments: ReadonlyArray<ActiveModifierAttachment>,
  evalOpts: EvalConditionOptions,
): Readonly<Record<string, ValueEvalResult>> {
  const baseParams = ctx.rule.parameters;
  if (!baseParams) return Object.freeze({});

  const baseMap: Record<string, ValueEvalResult> = {};
  for (const [k, expr] of Object.entries(baseParams)) {
    baseMap[k] = evalValueExpr(expr, {
      facts: ctx.rawFacts,
      timeline: evalOpts.timeline,
      tables: evalOpts.tables,
      slotAssignment: ctx.burdenAssignment,
      isHoliday: evalOpts.isHoliday,
      effectiveRuleIds: evalOpts.effectiveRuleIds,
      undecidedRuleIds: evalOpts.undecidedRuleIds,
      ruleDependencyTruths: evalOpts.ruleDependencyTruths,
      judgmentTruths: evalOpts.judgmentTruths,
      actValidityTruths: evalOpts.actValidityTruths,
    });
  }

  if (activeParamAttachments.length === 0) {
    return Object.freeze(baseMap);
  }

  const sorted = [...activeParamAttachments].sort(compareAttachmentPriority);
  const { values } = applyQuantitativeModificationsToMap(
    ctx.rule.id,
    baseMap,
    sorted,
    (att) => att.edge.modification?.preActivation?.parameterMods ?? [],
    ctx.rawFacts,
    ctx.burdenAssignment,
    evalOpts,
    "paramConflict",
  );
  return values;
}

/**
 * Knaster–Tarski interval duality for non-monotonic `preActivation.parameterMods`:
 *   - `lower` (in Γ_L(U)): `∀ M ∈ [pos ∩ neg, neg]: predicate(M)`
 *   - `upper` (in Γ_U(L)): `∃ M ∈ [neg, neg ∪ pos]: predicate(M)`
 * Strictly monotone in `posRules` and anti-monotone in `negRules`.
 */
function evalParamModifierInterval(
  relevantMods: ReadonlyArray<ActiveModifierAttachment>,
  posRules: ReadonlySet<string>,
  negRules: ReadonlySet<string>,
  isUpper: boolean,
  predicate: (chosen: ReadonlyArray<ActiveModifierAttachment>) => boolean,
): boolean {
  if (relevantMods.length === 0) return predicate([]);
  if (!isUpper) {
    const must = relevantMods.filter(
      (m) => posRules.has(m.modifierRule.id) && negRules.has(m.modifierRule.id),
    );
    const maybe = relevantMods.filter(
      (m) => negRules.has(m.modifierRule.id) && !posRules.has(m.modifierRule.id),
    );
    if (maybe.length > 4) return false;
    return getSubsets(maybe).every((sub) => predicate([...must, ...sub]));
  }
  const must = relevantMods.filter((m) => negRules.has(m.modifierRule.id));
  const maybe = relevantMods.filter(
    (m) => posRules.has(m.modifierRule.id) && !negRules.has(m.modifierRule.id),
  );
  if (maybe.length > 4) return true;
  return getSubsets(maybe).some((sub) => predicate([...must, ...sub]));
}

function buildJudgmentGraph(
  contexts: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions,
  options: JudgmentWfsOptions,
): BuiltJudgmentGraph {
  assertNoNonMonotonicValueExprRefs(contexts.map((c) => c.rule));
  const allRuleIds = new Set(contexts.map((c) => c.rule.id));
  const keyByCanonical = new Map<string, JudgmentKey>();
  const producersByCanonical = new Map<string, ProducerEntry[]>();
  const ruleDefeatersByTarget = new Map<string, Set<string>>();
  const ruleInvalidatorsByTarget = new Map<string, Set<string>>();
  const preGuardModifiersOf = new Map<string, ActiveModifierAttachment[]>();
  const preParamModifiersOf = new Map<string, ActiveModifierAttachment[]>();

  const registerKey = (key: JudgmentKey): string => {
    const ck = canonicalJudgmentKey(key);
    if (!keyByCanonical.has(ck)) keyByCanonical.set(ck, key);
    return ck;
  };

  const addSetEdge = (map: Map<string, Set<string>>, target: string, attacker: string): void => {
    let bucket = map.get(target);
    if (!bucket) {
      bucket = new Set<string>();
      map.set(target, bucket);
    }
    bucket.add(attacker);
  };

  const addModAttachment = (
    map: Map<string, ActiveModifierAttachment[]>,
    targetId: string,
    att: ActiveModifierAttachment,
  ): void => {
    let bucket = map.get(targetId);
    if (!bucket) {
      bucket = [];
      map.set(targetId, bucket);
    }
    bucket.push(att);
  };

  const scanCondForKeys = (expr: ConditionExpr | undefined): void => {
    if (!expr) return;
    switch (expr.op) {
      case "judgment":
        registerKey(expr.key);
        return;
      case "not":
        scanCondForKeys(expr.arg);
        return;
      case "and":
      case "or":
        for (const a of expr.args) scanCondForKeys(a);
        return;
      case "guardedFallback":
        scanCondForKeys(expr.primary);
        scanCondForKeys(expr.fallback);
        return;
      default:
        return;
    }
  };

  // 1. Collect all JudgmentKeys from conclusions, implicit effects, rebuts, premises, overrides, preActivation guards, and stipulations
  for (const ctx of contexts) {
    const rule = ctx.rule;
    for (const spec of getEffectiveConclusionsForRule(rule)) {
      const key = conclusionSpecToKey(spec);
      const ck = registerKey(key);
      let list = producersByCanonical.get(ck);
      if (!list) {
        list = [];
        producersByCanonical.set(ck, list);
      }
      list.push({ rule, ctx, spec, canonicalKey: ck, key });
    }

    for (const rebTarget of rule.rebuts ?? []) {
      registerKey(rebTarget);
    }

    for (const ov of rule.overrides) {
      const kind = ov.kind ?? "exclude";
      if (kind === "exclude") {
        addSetEdge(ruleDefeatersByTarget, ov.targetRuleId, rule.id);
      } else if (kind === "invalidate") {
        addSetEdge(ruleDefeatersByTarget, ov.targetRuleId, rule.id);
        addSetEdge(ruleInvalidatorsByTarget, ov.targetRuleId, rule.id);
        registerKey(normValidKey(ov.targetRuleId));
      } else if (kind === "rebut") {
        if (ov.targetJudgmentKey) {
          registerKey(ov.targetJudgmentKey);
        } else {
          // Legacy rule-targeted `rebut` without `targetJudgmentKey`: acts as rule defeat for backward compatibility
          addSetEdge(ruleDefeatersByTarget, ov.targetRuleId, rule.id);
        }
      } else if (kind === "modify" && ov.modification?.preActivation) {
        const pre = ov.modification.preActivation;
        const att: ActiveModifierAttachment = {
          modifierRule: rule,
          edge: ov,
          label: `${rule.id}(${ov.reason}:modify)`,
        };
        if (pre.additionalPreconditions || pre.additionalExceptions) {
          addModAttachment(preGuardModifiersOf, ov.targetRuleId, att);
          scanCondForKeys(pre.additionalPreconditions);
          scanCondForKeys(pre.additionalExceptions);
        }
        if (pre.parameterMods && pre.parameterMods.length > 0) {
          addModAttachment(preParamModifiersOf, ov.targetRuleId, att);
        }
      }
    }

    scanCondForKeys(rule.preconditions);
    scanCondForKeys(rule.exceptions);
  }

  // 2. Register stipulations with `canonicalVsCoarse` bypass guard (using explicit `options.rawFacts` fallback when `contexts` is empty)
  const stipulatedByCanonical = new Map<string, ApproxBool>();
  const stipulatedInputByCanonical = new Map<string, StipulatedJudgmentInput>();
  const stipulationWarnings: InputContradiction[] = [];
  const sampleFacts: FactMap = options.rawFacts ?? contexts[0]?.rawFacts ?? {};

  for (const stip of options.stipulatedJudgments ?? []) {
    const ck = registerKey(stip.key);
    const blockedByCanonical = (stip.canonicalGuardKeys ?? []).some((k) =>
      isCanonicalInputPresent(k, sampleFacts, evalOpts.timeline),
    );
    if (blockedByCanonical) {
      stipulationWarnings.push(
        Object.freeze({
          constraintId: `STIPULATION_CANONICAL_GUARD:${ck}`,
          severity: "warning",
          keys: Object.freeze([...(stip.canonicalGuardKeys ?? [])]),
          message:
            `직접 지정 명제('${ck}')가 정규 상위 입력(${(stip.canonicalGuardKeys ?? []).join(", ")}) 존재로 인해 ` +
            `canonicalVsCoarse 정책에 따라 무시되었습니다.`,
        }),
      );
      continue;
    }
    stipulatedByCanonical.set(ck, stip.value);
    stipulatedInputByCanonical.set(ck, stip);
  }

  // 3. Build rebut index: map each tracked JudgmentKey to all rules whose `rebuts` or `overrides(rebut, targetJudgmentKey)` match it
  const rebuttersByCanonical = new Map<string, StatutoryRule[]>();
  for (const [ck, key] of keyByCanonical.entries()) {
    const matching: StatutoryRule[] = [];
    const seenIds = new Set<string>();
    for (const ctx of contexts) {
      const rule = ctx.rule;
      const targets: JudgmentKey[] = [...(rule.rebuts ?? [])];
      for (const ov of rule.overrides) {
        if (ov.kind === "rebut" && ov.targetJudgmentKey) {
          targets.push(ov.targetJudgmentKey);
        }
      }
      if (targets.some((t) => judgmentKeyMatchesRebut(key, t)) && !seenIds.has(rule.id)) {
        seenIds.add(rule.id);
        matching.push(rule);
      }
    }
    if (matching.length > 0) {
      rebuttersByCanonical.set(ck, matching);
    }
  }

  return {
    allRuleIds,
    keyByCanonical,
    producersByCanonical,
    rebuttersByCanonical,
    ruleDefeatersByTarget,
    ruleInvalidatorsByTarget,
    preGuardModifiersOf,
    preParamModifiersOf,
    stipulatedByCanonical,
    stipulatedInputByCanonical,
    stipulationWarnings,
  };
}

/**
 * Evaluates a single `EvalLayer` (`epistemic` | `adjudicative` | `pleadingClosure`)
 * via the exact AFT Alternating Fixed-Point algorithm mirroring `RefEvaluator.lean`,
 * with per-layer Knaster–Tarski interval duality over `preActivation` modifiers.
 */
export function solveJudgmentWFSForLayer(
  contexts: ReadonlyArray<PreparedRuleContext>,
  layer: EvalLayer,
  evalOpts: EvalConditionOptions,
  options: JudgmentWfsOptions = {},
  prebuiltGraph?: BuiltJudgmentGraph,
  epistemicLayerRef?: LayerWfsResult,
): LayerWfsResult {
  const graph = prebuiltGraph ?? buildJudgmentGraph(contexts, evalOpts, options);
  const {
    allRuleIds,
    keyByCanonical,
    producersByCanonical,
    rebuttersByCanonical,
    ruleDefeatersByTarget,
    ruleInvalidatorsByTarget,
    preGuardModifiersOf,
    preParamModifiersOf,
    stipulatedByCanonical,
  } = graph;

  const allJudgmentKeys = new Set(keyByCanonical.keys());

  const isRuleInvalidated = (ruleId: string, activeSet: ReadonlySet<string>): boolean => {
    const attackers = ruleInvalidatorsByTarget.get(ruleId);
    if (!attackers) return false;
    for (const k of attackers) {
      if (activeSet.has(k)) return true;
    }
    return false;
  };

  const isRuleDefeated = (ruleId: string, activeSet: ReadonlySet<string>): boolean => {
    const attackers = ruleDefeatersByTarget.get(ruleId);
    if (!attackers) return false;
    for (const k of attackers) {
      if (activeSet.has(k)) return true;
    }
    return false;
  };

  const isJudgmentRebuttedAtRank = (
    canonicalKey: string,
    producerRankLevel: number,
    activeSet: ReadonlySet<string>,
  ): boolean => {
    const rebutters = rebuttersByCanonical.get(canonicalKey);
    if (!rebutters) return false;
    for (const rk of rebutters) {
      if (activeSet.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= producerRankLevel) {
        return true;
      }
    }
    return false;
  };

  const isJudgmentDerivedFromRules = (
    ck: string,
    producerRuleSet: ReadonlySet<string>,
    rebutterRuleSet: ReadonlySet<string>,
    expectedValidityKind?: LegalValidity["kind"],
  ): boolean => {
    const producers = producersByCanonical.get(ck);
    if (!producers) return false;
    for (const prod of producers) {
      if (
        expectedValidityKind !== undefined &&
        (prod.spec.kind !== "actValidity" || prod.spec.validity.kind !== expectedValidityKind)
      ) {
        continue;
      }
      if (
        producerRuleSet.has(prod.rule.id) &&
        !isJudgmentRebuttedAtRank(ck, NORM_RANK_LEVEL[prod.rule.rank], rebutterRuleSet)
      ) {
        return true;
      }
    }
    return false;
  };

  const evalRuleBodyOnce = (
    ctx: PreparedRuleContext,
    isUpper: boolean,
    posState: BitState,
    negState: BitState,
    activeGuards: ReadonlyArray<ActiveModifierAttachment>,
    chosenParamMods: ReadonlyArray<ActiveModifierAttachment>,
  ): boolean => {
    const rule = ctx.rule;
    const extraPres: ConditionExpr[] = [];
    const extraExcs: ConditionExpr[] = [];
    for (const att of activeGuards) {
      const pre = att.edge.modification?.preActivation;
      if (pre?.additionalPreconditions) extraPres.push(pre.additionalPreconditions);
      if (pre?.additionalExceptions) extraExcs.push(pre.additionalExceptions);
    }

    const effectivePre: ConditionExpr =
      extraPres.length > 0 ? { op: "and", args: [rule.preconditions, ...extraPres] } : rule.preconditions;

    const excList: ConditionExpr[] = [];
    if (rule.exceptions) excList.push(rule.exceptions);
    excList.push(...extraExcs);
    const effectiveExc: ConditionExpr | undefined =
      excList.length === 0 ? undefined : excList.length === 1 ? excList[0]! : { op: "or", args: excList };

    // Enforce `stepL ⊆ stepU` monotonically at every inner LFP iteration (Knaster–Tarski interval invariant):
    //   - lower (`!isUpper`): `stepL = posState ∩ negState`, `stepU = negState`
    //   - upper (`isUpper`):  `stepL = negState`,            `stepU = negState ∪ posState`
    const stepL = isUpper ? negState : intersectBitStates(posState, negState);
    const stepU = isUpper ? unionBitStates(negState, posState) : negState;
    const stepJudgmentTruths = new Map<string, Truth3>();
    for (const ck of allJudgmentKeys) {
      stepJudgmentTruths.set(ck, boundsToTruth3(stepL.judgments.has(ck), stepU.judgments.has(ck)));
    }
    const stepActValidityTruths = new Map<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>();
    for (const [ck, key] of keyByCanonical.entries()) {
      if (key.kind !== "actValidity") continue;
      const stipVal = stipulatedByCanonical.get(ck);
      const mapForKey: Partial<Record<LegalValidity["kind"], Truth3>> = {};
      for (const vk of ALL_LEGAL_VALIDITY_KINDS) {
        if (stipVal === "false") {
          mapForKey[vk] = "false";
        } else if (stipVal === "unknown" || stipVal === "true") {
          const inL = stipVal === "true" && isJudgmentDerivedFromRules(ck, stepL.rules, stepU.rules, vk);
          const inU =
            isJudgmentDerivedFromRules(ck, stepU.rules, stepL.rules, vk) ||
            !isJudgmentRebuttedAtRank(ck, 0, stepL.rules);
          mapForKey[vk] = boundsToTruth3(inL, inU);
        } else {
          const inL = isJudgmentDerivedFromRules(ck, stepL.rules, stepU.rules, vk);
          const inU = isJudgmentDerivedFromRules(ck, stepU.rules, stepL.rules, vk);
          mapForKey[vk] = boundsToTruth3(inL, inU);
        }
      }
      stepActValidityTruths.set(ck, Object.freeze(mapForKey));
    }
    const buildStepDepTruths = (
      lSt: BitState,
      uSt: BitState,
    ): ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>> => {
      const map = new Map<string, Readonly<Record<NormDependency, Truth3>>>();
      for (const rId of allRuleIds) {
        const normValid: Truth3 = isRuleInvalidated(rId, lSt.rules)
          ? "false"
          : isRuleInvalidated(rId, uSt.rules)
            ? "unknown"
            : "true";
        const conditionsSatisfied: Truth3 = epistemicLayerRef
          ? (epistemicLayerRef.bodyRuleTruths.get(rId) ?? "false")
          : boundsToTruth3(lSt.bodies.has(rId), uSt.bodies.has(rId));
        const procedurallyEstablished = boundsToTruth3(lSt.rawBodies.has(rId), uSt.rawBodies.has(rId));
        const normAccepted = boundsToTruth3(lSt.rules.has(rId), uSt.rules.has(rId));
        const extE = options.externalRuleDependencyTruths?.get(rId)?.legalEffectObtained;
        const legalEffectObtained: Truth3 =
          extE !== undefined
            ? layer === "pleadingClosure"
              ? extE
              : boundsToTruth3(lSt.rules.has(rId) && extE === "true", uSt.rules.has(rId))
            : normAccepted;
        map.set(
          rId,
          Object.freeze({
            normValid,
            conditionsSatisfied,
            procedurallyEstablished,
            normAccepted,
            legalEffectObtained,
          }),
        );
      }
      return map;
    };

    const stepUndecidedRules = new Set<string>();
    for (const rId of stepU.rules) {
      if (!stepL.rules.has(rId)) stepUndecidedRules.add(rId);
    }
    const paramEvalOpts: EvalConditionOptions = {
      ...evalOpts,
      effectiveRuleIds: stepL.rules,
      undecidedRuleIds: stepUndecidedRules,
      ruleDependencyTruths: buildStepDepTruths(stepL, stepU),
      judgmentTruths: stepJudgmentTruths,
      actValidityTruths: stepActValidityTruths,
    };
    const resolvedParams = resolveLayerParameters(ctx, chosenParamMods, paramEvalOpts);
    const ruleOpts: EvalConditionOptions = {
      ...paramEvalOpts,
      resolvedParameters: resolvedParams,
      rawSlotInputs: ctx.rawSlotInputs,
      slotsById: ctx.slotsById,
    };

    const resolveRuleEffective: RuleEffectiveResolver = (targetId, dep, isNeg) => {
      const isUpperForOcc = isNeg ? !isUpper : isUpper;
      if (dep === "normValid") {
        const attackerState = isNeg ? posState.rules : negState.rules;
        const known = allRuleIds.has(targetId);
        return {
          truth: known && !isRuleInvalidated(targetId, attackerState) ? "true" : "false",
          unknownDependencies: [],
        };
      }
      if (dep === "conditionsSatisfied") {
        if (epistemicLayerRef) {
          const inSet = isUpperForOcc
            ? epistemicLayerRef.upperBodies.has(targetId)
            : epistemicLayerRef.lowerBodies.has(targetId);
          return { truth: inSet ? "true" : "false", unknownDependencies: [] };
        }
        return {
          truth: (isNeg ? negState.bodies.has(targetId) : posState.bodies.has(targetId)) ? "true" : "false",
          unknownDependencies: [],
        };
      }
      if (dep === "procedurallyEstablished") {
        // 1:1 with `wfs_solver` component `P`: raw body satisfaction WITHOUT `preActivation` guards/params
        return {
          truth: (isNeg ? negState.rawBodies.has(targetId) : posState.rawBodies.has(targetId))
            ? "true"
            : "false",
          unknownDependencies: [],
        };
      }
      if (dep === "legalEffectObtained" && options.externalRuleDependencyTruths) {
        const ext = options.externalRuleDependencyTruths.get(targetId)?.legalEffectObtained;
        if (ext !== undefined) {
          if (layer === "pleadingClosure") {
            const holds = isUpperForOcc ? ext !== "false" : ext === "true";
            return { truth: holds ? "true" : "false", unknownDependencies: [] };
          }
          // For L1/L2, preserve unconditional `epistemic ⊑_p adjudicative ⊑_p pleadingClosure`:
          // lower bound requires BOTH rule active in this layer AND `ext === "true"`; upper bound allows rule active in this layer!
          const ruleHolds = isNeg ? negState.rules.has(targetId) : posState.rules.has(targetId);
          const holds = isUpperForOcc ? ruleHolds : ruleHolds && ext === "true";
          return { truth: holds ? "true" : "false", unknownDependencies: [] };
        }
      }
      return {
        truth: (isNeg ? negState.rules.has(targetId) : posState.rules.has(targetId)) ? "true" : "false",
        unknownDependencies: [],
      };
    };

    const resolveJudgment: JudgmentResolver = (key, ck, isNeg, expectedValidityKind) => {
      if (key.kind === "normValid") {
        const attackerState = isNeg ? posState.rules : negState.rules;
        const prodSet = isNeg ? negState.rules : posState.rules;
        const existsOrDerived =
          allRuleIds.has(key.normId) || isJudgmentDerivedFromRules(ck, prodSet, attackerState);
        return {
          truth: existsOrDerived && !isRuleInvalidated(key.normId, attackerState) ? "true" : "false",
          unknownDependencies: [],
        };
      }
      if (key.kind === "actValidity" && expectedValidityKind !== undefined) {
        const stipVal = stipulatedByCanonical.get(ck);
        if (stipVal === "false") {
          return { truth: "false", unknownDependencies: [] };
        }
        const isUpperForOcc = isNeg ? !isUpper : isUpper;
        const prodSet = isNeg ? negState.rules : posState.rules;
        const rebSet = isNeg ? posState.rules : negState.rules;
        const derivedKind = isJudgmentDerivedFromRules(ck, prodSet, rebSet, expectedValidityKind);
        if (stipVal === "unknown" || stipVal === "true") {
          if (isUpperForOcc) {
            // Un-rebutted `"true"`/`"unknown"` stipulation without specific kind admits any kind in upper bound
            const holds = derivedKind || !isJudgmentRebuttedAtRank(ck, 0, rebSet);
            return { truth: holds ? "true" : "false", unknownDependencies: [] };
          }
          return { truth: stipVal === "true" && derivedKind ? "true" : "false", unknownDependencies: [] };
        }
        return { truth: derivedKind ? "true" : "false", unknownDependencies: [] };
      }
      return {
        truth: (isNeg ? negState.judgments.has(ck) : posState.judgments.has(ck)) ? "true" : "false",
        unknownDependencies: [],
      };
    };

    const preProceduralCtx: ProceduralBurdenContext | undefined =
      layer === "epistemic"
        ? undefined
        : {
            branch: "preconditions",
            proponentActor: ctx.proponentActor,
            slotsById: ctx.slotsById,
            rawSlotInputs: ctx.rawSlotInputs,
          };

    const preRes = evalConditionExprSplitPolarityDetailed(
      effectivePre,
      false,
      posState.rules,
      negState.rules,
      ctx.rawFacts,
      ctx.burdenAssignment,
      ruleOpts,
      preProceduralCtx,
      "$.pre",
      resolveRuleEffective,
      resolveJudgment,
    );

    // 1:1 parity with Lean RefEvaluator.lean (`isDefTrue` / `canBeTrue` over `ApproxResult ApproxBool`)
    const preApprox = getConditionEvalApprox(preRes);
    const preOk = isUpper ? approxBoolCanBeTrue(preApprox) : approxBoolIsDefTrue(preApprox);
    if (!preOk) return false;

    if (!effectiveExc) return true;

    const excProceduralCtx: ProceduralBurdenContext | undefined =
      layer === "epistemic"
        ? undefined
        : {
            branch: "exceptions",
            proponentActor: ctx.proponentActor,
            slotsById: ctx.slotsById,
            rawSlotInputs: ctx.rawSlotInputs,
          };

    // Exceptions sit negatively in `pre ∧ ¬exc`: `negContext = true` swaps pos/neg!
    const excRes = evalConditionExprSplitPolarityDetailed(
      effectiveExc,
      true,
      posState.rules,
      negState.rules,
      ctx.rawFacts,
      ctx.burdenAssignment,
      ruleOpts,
      excProceduralCtx,
      "$.exc",
      resolveRuleEffective,
      resolveJudgment,
    );

    const excApprox = getConditionEvalApprox(excRes);
    if (layer === "pleadingClosure") {
      return approxBoolCanBeFalse(excApprox);
    }
    return isUpper ? approxBoolCanBeFalse(excApprox) : approxBoolIsDefFalse(excApprox);
  };

  const evalRuleBody = (
    ctx: PreparedRuleContext,
    isUpper: boolean,
    posState: BitState,
    negState: BitState,
  ): boolean => {
    const allGuards = preGuardModifiersOf.get(ctx.rule.id) ?? [];
    // Restrictive guards are anti-monotone in active modifier set -> read strictly from `negState.rules`!
    const activeGuards = allGuards.filter((m) => negState.rules.has(m.modifierRule.id));
    const allParamMods = preParamModifiersOf.get(ctx.rule.id) ?? [];
    return evalParamModifierInterval(allParamMods, posState.rules, negState.rules, isUpper, (chosenParams) =>
      evalRuleBodyOnce(ctx, isUpper, posState, negState, activeGuards, chosenParams),
    );
  };

  const stepProgram = (isUpper: boolean, posState: BitState, negState: BitState): BitState => {
    const nextRules = new Set<string>();
    const nextBodies = new Set<string>();
    const nextRawBodies = new Set<string>();
    const nextJudgments = new Set<string>();

    for (const ctx of contexts) {
      if (evalRuleBodyOnce(ctx, isUpper, posState, negState, [], [])) {
        nextRawBodies.add(ctx.rule.id);
      }
      const bodyOk = evalRuleBody(ctx, isUpper, posState, negState);
      if (bodyOk) {
        nextBodies.add(ctx.rule.id);
        if (!isRuleDefeated(ctx.rule.id, negState.rules)) {
          nextRules.add(ctx.rule.id);
        }
      }
    }

    for (const [ck, key] of keyByCanonical.entries()) {
      if (key.kind === "normValid") {
        const existsOrDerived =
          allRuleIds.has(key.normId) || isJudgmentDerivedFromRules(ck, posState.rules, negState.rules);
        if (existsOrDerived && !isRuleInvalidated(key.normId, negState.rules)) {
          nextJudgments.add(ck);
        }
        continue;
      }

      const derivedOk = isJudgmentDerivedFromRules(ck, posState.rules, negState.rules);
      const stipVal = stipulatedByCanonical.get(ck);
      if (stipVal === undefined) {
        if (derivedOk) nextJudgments.add(ck);
        continue;
      }

      // 1:1 parity with Lean `RefEvaluator.lean`:
      //   - `stipVal === "false"` constrains `j` to `false` in both `L` and `U`.
      //   - `stipVal === "true"` cannot bypass statutory `rebut` at rank >= 0 unless a higher-rank statutory rule survives (`derivedOk`).
      //   - `stipVal === "unknown"` yields `L = false`, `U = !rebuttedAt0 || derivedOk`.
      const stipAllows = isUpper ? stipVal !== "false" : stipVal === "true";
      const rebuttedAt0 = isJudgmentRebuttedAtRank(ck, 0, negState.rules);
      if (stipAllows && (!rebuttedAt0 || derivedOk)) {
        nextJudgments.add(ck);
      }
    }

    return { rules: nextRules, bodies: nextBodies, rawBodies: nextRawBodies, judgments: nextJudgments };
  };

  const maxLatticeSteps = contexts.length * 3 + keyByCanonical.size + 4;

  const computeLfp = (isUpper: boolean, negState: BitState): BitState => {
    let cur = emptyBitState();
    for (let i = 0; i < maxLatticeSteps; i++) {
      const nxt = stepProgram(isUpper, cur, negState);
      if (bitStatesEqual(nxt, cur)) return cur;
      cur = nxt;
    }
    throw new Error(
      `JUDGMENT_WFS_INNER_NON_CONVERGENCE: layer '${layer}' (isUpper=${isUpper}) failed to reach least fixed point within ${maxLatticeSteps} steps`,
    );
  };

  let L: BitState = emptyBitState();
  let U: BitState = {
    rules: new Set(allRuleIds),
    bodies: new Set(allRuleIds),
    rawBodies: new Set(allRuleIds),
    judgments: new Set(allJudgmentKeys),
  };
  let iterations = 0;
  let outerConverged = false;

  for (let pass = 0; pass < maxLatticeSteps; pass++) {
    iterations++;
    const nextL = computeLfp(false, U);
    const nextU = computeLfp(true, L);
    if (bitStatesEqual(nextL, L) && bitStatesEqual(nextU, U)) {
      outerConverged = true;
      break;
    }
    L = nextL;
    U = nextU;
  }

  if (!outerConverged) {
    throw new Error(
      `JUDGMENT_WFS_OUTER_NON_CONVERGENCE: layer '${layer}' failed to converge within ${maxLatticeSteps} alternating iterations`,
    );
  }

  const ruleTruths = new Map<string, Truth3>();
  const bodyRuleTruths = new Map<string, Truth3>();
  for (const rId of allRuleIds) {
    ruleTruths.set(rId, boundsToTruth3(L.rules.has(rId), U.rules.has(rId)));
    bodyRuleTruths.set(rId, boundsToTruth3(L.bodies.has(rId), U.bodies.has(rId)));
  }
  const judgmentTruths = new Map<string, Truth3>();
  for (const ck of allJudgmentKeys) {
    judgmentTruths.set(ck, boundsToTruth3(L.judgments.has(ck), U.judgments.has(ck)));
  }

  // Compute complete per-`actValidity` kind-discriminated truths across ALL LegalValidity kinds
  // so unproduced kinds resolve deterministically to `"false"` (never `"unknown"`).
  const actValidityTruths = new Map<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>();
  for (const [ck, key] of keyByCanonical.entries()) {
    if (key.kind !== "actValidity") continue;
    const stipVal = stipulatedByCanonical.get(ck);
    const mapForKey: Partial<Record<LegalValidity["kind"], Truth3>> = {};
    for (const vk of ALL_LEGAL_VALIDITY_KINDS) {
      if (stipVal === "false") {
        mapForKey[vk] = "false";
      } else if (stipVal === "unknown" || stipVal === "true") {
        const inL = stipVal === "true" && isJudgmentDerivedFromRules(ck, L.rules, U.rules, vk);
        const inU =
          isJudgmentDerivedFromRules(ck, U.rules, L.rules, vk) ||
          !isJudgmentRebuttedAtRank(ck, 0, L.rules);
        mapForKey[vk] = boundsToTruth3(inL, inU);
      } else {
        const inL = isJudgmentDerivedFromRules(ck, L.rules, U.rules, vk);
        const inU = isJudgmentDerivedFromRules(ck, U.rules, L.rules, vk);
        mapForKey[vk] = boundsToTruth3(inL, inU);
      }
    }
    actValidityTruths.set(ck, Object.freeze(mapForKey));
  }

  // Compute per-layer resolved parameters (strictly isolated to this layer's L/U modifiers!)
  const layerUndecidedRules = new Set<string>();
  for (const rId of U.rules) {
    if (!L.rules.has(rId)) layerUndecidedRules.add(rId);
  }
  const layerDepTruths = new Map<string, Readonly<Record<NormDependency, Truth3>>>();
  for (const rId of allRuleIds) {
    const normValid: Truth3 = isRuleInvalidated(rId, L.rules)
      ? "false"
      : isRuleInvalidated(rId, U.rules)
        ? "unknown"
        : "true";
    const conditionsSatisfied: Truth3 = epistemicLayerRef
      ? (epistemicLayerRef.bodyRuleTruths.get(rId) ?? "false")
      : boundsToTruth3(L.bodies.has(rId), U.bodies.has(rId));
    const procedurallyEstablished = boundsToTruth3(L.rawBodies.has(rId), U.rawBodies.has(rId));
    const normAccepted = boundsToTruth3(L.rules.has(rId), U.rules.has(rId));
    const extE = options.externalRuleDependencyTruths?.get(rId)?.legalEffectObtained;
    const legalEffectObtained: Truth3 =
      extE !== undefined
        ? layer === "pleadingClosure"
          ? extE
          : boundsToTruth3(L.rules.has(rId) && extE === "true", U.rules.has(rId))
        : normAccepted;
    layerDepTruths.set(
      rId,
      Object.freeze({
        normValid,
        conditionsSatisfied,
        procedurallyEstablished,
        normAccepted,
        legalEffectObtained,
      }),
    );
  }
  const layerParamEvalOpts: EvalConditionOptions = {
    ...evalOpts,
    effectiveRuleIds: L.rules,
    undecidedRuleIds: layerUndecidedRules,
    ruleDependencyTruths: layerDepTruths,
    judgmentTruths,
    actValidityTruths,
  };
  const resolvedParametersByRule = new Map<string, Readonly<Record<string, ValueEvalResult>>>();
  for (const ctx of contexts) {
    if (!ctx.rule.parameters) continue;
    const allParamMods = preParamModifiersOf.get(ctx.rule.id) ?? [];
    const definiteMods = allParamMods.filter((m) => L.rules.has(m.modifierRule.id));
    const undecidedMods = allParamMods.filter(
      (m) => U.rules.has(m.modifierRule.id) && !L.rules.has(m.modifierRule.id),
    );
    const resolved = { ...resolveLayerParameters(ctx, definiteMods, layerParamEvalOpts) };
    if (undecidedMods.length > 0) {
      for (const att of undecidedMods) {
        for (const pm of att.edge.modification?.preActivation?.parameterMods ?? []) {
          resolved[pm.outputKey] = Object.freeze({
            ok: false,
            status: "unknown",
            value: null,
            matchedTableRecordIds: [],
            unknownDependencies: Object.freeze([`undecidedModifier:${att.modifierRule.id}`]),
          });
        }
      }
    }
    resolvedParametersByRule.set(ctx.rule.id, Object.freeze(resolved));
  }

  return {
    layer,
    lowerRules: L.rules,
    upperRules: U.rules,
    lowerBodies: L.bodies,
    upperBodies: U.bodies,
    lowerJudgments: L.judgments,
    upperJudgments: U.judgments,
    ruleTruths,
    bodyRuleTruths,
    judgmentTruths,
    actValidityTruths,
    resolvedParametersByRule,
    iterations,
  };
}

function hasEqualRankDisjointConflict(
  items: ReadonlyArray<{ readonly rank: number; readonly val: ApproxResult<ApproxInt> }>,
): boolean {
  for (let i = 0; i < items.length; i++) {
    for (let j = i + 1; j < items.length; j++) {
      if (items[i]!.rank !== items[j]!.rank) continue;
      const aVal = items[i]!.val.val;
      const bVal = items[j]!.val.val;
      if (aVal !== null && bVal !== null && intersectApproxInt(aVal, bVal) === null) {
        return true;
      }
    }
  }
  return false;
}

function buildJudgmentValueForLayer(
  key: JudgmentKey,
  ck: string,
  layerRes: LayerWfsResult,
  producers: ReadonlyArray<ProducerEntry>,
  rebutters: ReadonlyArray<StatutoryRule>,
  stipVal: ApproxBool | undefined,
  evalOpts: EvalConditionOptions,
  externalRuleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>,
): JudgmentValue {
  const truth = layerRes.judgmentTruths.get(ck) ?? "false";
  const presence: ApproxResult<ApproxBool> = approxOk(truth);

  if (key.kind === "normValid" || key.kind === "institutionalFact" || key.kind === "juralPosition") {
    return Object.freeze({ kind: "proposition", value: presence });
  }

  const isRebuttedAt = (rankLevel: number, activeSet: ReadonlySet<string>): boolean =>
    rebutters.some((rk) => activeSet.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rankLevel);

  // When stipulated `"false"`, suppress all producer validities/amounts so `present = "false"` never leaks producer values.
  const activeProducers =
    stipVal === "false"
      ? []
      : producers.filter(
          (p) =>
            layerRes.lowerRules.has(p.rule.id) &&
            !isRebuttedAt(NORM_RANK_LEVEL[p.rule.rank], layerRes.upperRules),
        );
  const mayOnlyProducers =
    stipVal === "false"
      ? []
      : producers.filter(
          (p) =>
            !activeProducers.includes(p) &&
            layerRes.upperRules.has(p.rule.id) &&
            !isRebuttedAt(NORM_RANK_LEVEL[p.rule.rank], layerRes.lowerRules),
        );

  if (key.kind === "actValidity") {
    const validities: LegalValidity[] = [];
    for (const p of activeProducers) {
      if (p.spec.kind === "actValidity") validities.push(p.spec.validity);
    }
    const mayValidities: LegalValidity[] = [];
    for (const p of mayOnlyProducers) {
      if (p.spec.kind === "actValidity") mayValidities.push(p.spec.validity);
    }
    let conflicted = false;
    for (let i = 0; i < validities.length; i++) {
      for (let j = i + 1; j < validities.length; j++) {
        if (describeValidityIncompatibility(validities[i]!, validities[j]!) !== null) {
          conflicted = true;
        }
      }
    }
    let mayConflicted = conflicted;
    if (!mayConflicted && mayValidities.length > 0) {
      const combined = [...validities, ...mayValidities];
      for (let i = 0; i < combined.length && !mayConflicted; i++) {
        for (let j = i + 1; j < combined.length; j++) {
          if (describeValidityIncompatibility(combined[i]!, combined[j]!) !== null) {
            mayConflicted = true;
            break;
          }
        }
      }
    }
    return Object.freeze({
      kind: "actValidity",
      present: presence,
      validities: Object.freeze(validities),
      conflicted,
      ...(mayValidities.length > 0 ? { mayValidities: Object.freeze(mayValidities) } : {}),
      ...(mayConflicted ? { mayConflicted } : {}),
    });
  }

  // key.kind === "measure"
  const layerUndecidedRules = new Set<string>();
  for (const rId of layerRes.upperRules) {
    if (!layerRes.lowerRules.has(rId)) layerUndecidedRules.add(rId);
  }

  const evalProducerMeasure = (p: ProducerEntry): ApproxResult<ApproxInt> => {
    if (p.spec.kind !== "measure") return approxMayErr(APPROX_INT_TOP, ["NON_MEASURE_PRODUCER"]);
    const res = evalValueExpr(p.spec.expr, {
      facts: p.ctx.rawFacts,
      timeline: evalOpts.timeline,
      tables: evalOpts.tables,
      slotAssignment: p.ctx.burdenAssignment,
      isHoliday: evalOpts.isHoliday,
      effectiveRuleIds: layerRes.lowerRules,
      undecidedRuleIds: layerUndecidedRules,
      ...(layerRes.layer === "pleadingClosure" && externalRuleDependencyTruths
        ? { ruleDependencyTruths: externalRuleDependencyTruths }
        : {}),
      judgmentTruths: layerRes.judgmentTruths,
      actValidityTruths: layerRes.actValidityTruths,
      resolvedParameters: layerRes.resolvedParametersByRule.get(p.rule.id),
    });
    return valueEvalToApproxInt(res);
  };

  if (activeProducers.length === 0 && mayOnlyProducers.length === 0) {
    return Object.freeze({
      kind: "measure",
      present: presence,
      amount: approxOk(APPROX_INT_TOP),
    });
  }

  const activeItems = activeProducers.map((p) => ({
    rank: NORM_RANK_LEVEL[p.rule.rank],
    val: evalProducerMeasure(p),
  }));
  const mayOnlyItems = mayOnlyProducers.map((p) => ({
    rank: NORM_RANK_LEVEL[p.rule.rank],
    val: evalProducerMeasure(p),
  }));

  // When no producer is definitely active (`activeItems.length === 0`), preserve BOTH `mayOnly` `canErr`
  // AND realizable equal-rank `uniqueOrPriority` conflicts (AFT `canErr` precision monotonicity!).
  if (activeItems.length === 0) {
    const mayConflict =
      key.aggregation === "uniqueOrPriority" && hasEqualRankDisjointConflict(mayOnlyItems);
    const anyErr = mayConflict || mayOnlyItems.some((m) => m.val.canErr);
    const reasons = [
      ...new Set([
        ...mayOnlyItems.flatMap((m) => m.val.errReasons ?? []),
        ...(mayConflict ? ["MEASURE_PRIORITY_CONFLICT"] : []),
      ]),
    ].sort();
    return Object.freeze({
      kind: "measure",
      present: presence,
      amount: anyErr ? approxMayErr(APPROX_INT_TOP, reasons) : approxOk(APPROX_INT_TOP),
      ...(mayConflict ? { mayConflicted: true } : {}),
    });
  }

  // γ-sound O(k) interval aggregation across `(activeItems, mayOnlyItems)` for every aggregation mode
  let amount: ApproxResult<ApproxInt>;
  let conflicted = false;
  let mayConflicted = false;

  if (key.aggregation === "uniqueOrPriority") {
    const maxActiveRank = Math.max(...activeItems.map((x) => x.rank));
    const topActive = activeItems.filter((x) => x.rank === maxActiveRank);
    // Every `mayOnly` producer with `rank >= maxActiveRank` can win in some world (including intermediate ranks!)
    const winningCandidates = [
      ...topActive,
      ...mayOnlyItems.filter((m) => m.rank >= maxActiveRank),
    ];
    // Definite conflict strictly among `topActive`; possible conflict across ALL realizable equal-rank winning pairs
    conflicted = hasEqualRankDisjointConflict(topActive);
    mayConflicted = conflicted || hasEqualRankDisjointConflict(winningCandidates);

    let acc = winningCandidates[0]!.val;
    for (let i = 1; i < winningCandidates.length; i++) {
      acc = joinApproxResultsInt(acc, winningCandidates[i]!.val);
    }
    if (mayConflicted) {
      const mergedReasons = [...new Set([...(acc.errReasons ?? []), "MEASURE_PRIORITY_CONFLICT"])].sort();
      acc = Object.freeze({
        val: acc.val,
        canErr: true,
        errReasons: Object.freeze(mergedReasons),
      });
    }
    amount = acc;
  } else if (key.aggregation === "sum") {
    let acc = activeItems[0]!.val;
    for (let i = 1; i < activeItems.length; i++) {
      acc = approxIntAdd(acc, activeItems[i]!.val);
    }
    const zero = approxOk(approxIntExact(0n));
    for (const m of mayOnlyItems) {
      // Exact convex hull of optional summand `{0} ∪ γ(m.val)` (sound for mixed positive & negative summands!)
      const optionalContribution = joinApproxResultsInt(zero, m.val);
      acc = approxIntAdd(acc, optionalContribution);
    }
    amount = acc;
  } else if (key.aggregation === "capMin") {
    let acc = activeItems[0]!.val;
    for (let i = 1; i < activeItems.length; i++) {
      acc = approxIntMin(acc, activeItems[i]!.val);
    }
    for (const m of mayOnlyItems) {
      acc = joinApproxResultsInt(acc, approxIntMin(acc, m.val));
    }
    amount = acc;
  } else {
    // key.aggregation === "floorMax"
    let acc = activeItems[0]!.val;
    for (let i = 1; i < activeItems.length; i++) {
      acc = approxIntMax(acc, activeItems[i]!.val);
    }
    for (const m of mayOnlyItems) {
      acc = joinApproxResultsInt(acc, approxIntMax(acc, m.val));
    }
    amount = acc;
  }

  return Object.freeze({
    kind: "measure",
    present: presence,
    amount,
    ...(conflicted ? { conflicted: true } : {}),
    ...(mayConflicted ? { mayConflicted: true } : {}),
  });
}

function computeEffectiveFromHull(
  ck: string,
  producers: ReadonlyArray<ProducerEntry>,
  l3: LayerWfsResult,
  rebutters: ReadonlyArray<StatutoryRule>,
  stipInput: StipulatedJudgmentInput | undefined,
  evalOpts: EvalConditionOptions,
): ApproxDate | undefined {
  // Suppress effectiveFrom completely when judgment is stipulated `"false"` or definitively `"false"` at L3
  if (stipInput?.value === "false" || l3.judgmentTruths.get(ck) === "false") {
    return undefined;
  }

  const earliestDates: IsoDate[] = [];
  const latestDates: IsoDate[] = [];
  let earliestOpen = false;
  let latestOpen = false;

  const isRebuttedAt = (rankLevel: number, activeSet: ReadonlySet<string>): boolean =>
    rebutters.some((rk) => activeSet.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rankLevel);

  if (stipInput?.effectiveFrom && !isRebuttedAt(0, l3.lowerRules)) {
    if (stipInput.effectiveFrom.earliest) earliestDates.push(stipInput.effectiveFrom.earliest);
    else earliestOpen = true;
    if (stipInput.effectiveFrom.latest) latestDates.push(stipInput.effectiveFrom.latest);
    else latestOpen = true;
  }

  for (const p of producers) {
    if (!l3.upperRules.has(p.rule.id)) continue;
    if (isRebuttedAt(NORM_RANK_LEVEL[p.rule.rank], l3.lowerRules)) continue;
    if (!p.rule.temporalEffect || !evalOpts.timeline) continue;
    const outcome = evaluateTemporalEffect(p.rule.temporalEffect, evalOpts.timeline, evalOpts.isHoliday);
    if (outcome?.effectiveDate) {
      earliestDates.push(outcome.effectiveDate);
      latestDates.push(outcome.effectiveDate);
    }
  }

  if (earliestDates.length === 0 && latestDates.length === 0 && !earliestOpen && !latestOpen) {
    return undefined;
  }
  earliestDates.sort();
  latestDates.sort();
  return Object.freeze({
    earliest: earliestOpen || earliestDates.length === 0 ? null : earliestDates[0]!,
    latest: latestOpen || latestDates.length === 0 ? null : latestDates[latestDates.length - 1]!,
  });
}

function computeDerivationStatusForLayer(
  rId: string,
  rRank: number,
  layerRes: LayerWfsResult,
  invAttackers: ReadonlySet<string> | undefined,
  defAttackers: ReadonlySet<string> | undefined,
  rebutters: ReadonlyArray<StatutoryRule>,
): { readonly status: DerivationDefeatStatus; readonly relevant: boolean } {
  const isInvalidated =
    invAttackers !== undefined && [...invAttackers].some((k) => layerRes.lowerRules.has(k));
  const isExcluded =
    !isInvalidated &&
    defAttackers !== undefined &&
    [...defAttackers].some((k) => layerRes.lowerRules.has(k));
  const isRebuttedDefinite = rebutters.some(
    (rk) => layerRes.lowerRules.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rRank,
  );
  const isRebuttedPossible = rebutters.some(
    (rk) => layerRes.upperRules.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rRank,
  );

  if (isInvalidated) return { status: "invalidated", relevant: true };
  if (isExcluded) return { status: "excluded", relevant: true };
  if (isRebuttedDefinite) return { status: "rebutted", relevant: true };
  if (layerRes.lowerRules.has(rId) && !isRebuttedPossible) {
    return { status: "active", relevant: true };
  }
  if (layerRes.upperRules.has(rId)) {
    return { status: "undecided", relevant: true };
  }
  return { status: "undecided", relevant: false };
}

/**
 * Parametric 3-Layer Judgment-WFS Solver (`L1 epistemic ⊑_p L2 adjudicative ⊑_p L3 pleadingClosure`).
 *
 * Runs each evaluation layer independently from scratch using a single shared static graph so
 * Layer 2/3 burden resolutions and L3 `preActivation` modifiers NEVER leak into Layer 1 (`epistemic`).
 */
export function solveJudgmentWFS(
  contexts: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions = {},
  options: JudgmentWfsOptions = {},
): JudgmentWfsResolution {
  const graph = buildJudgmentGraph(contexts, evalOpts, options);

  const epistemic = solveJudgmentWFSForLayer(contexts, "epistemic", evalOpts, options, graph);
  const adjudicative = solveJudgmentWFSForLayer(contexts, "adjudicative", evalOpts, options, graph, epistemic);
  const pleadingClosure = solveJudgmentWFSForLayer(contexts, "pleadingClosure", evalOpts, options, graph, epistemic);

  const judgments = new Map<string, JudgmentState>();
  const sortedKeys = [...graph.keyByCanonical.keys()].sort();

  for (const ck of sortedKeys) {
    const key = graph.keyByCanonical.get(ck)!;
    const producers = graph.producersByCanonical.get(ck) ?? [];
    const rebutters = graph.rebuttersByCanonical.get(ck) ?? [];
    const stipInput = graph.stipulatedInputByCanonical.get(ck);

    const activeRebuttersL3 = rebutters
      .filter((rk) => pleadingClosure.lowerRules.has(rk.id))
      .map((rk) => rk.id)
      .sort();

    const derivations: DerivationRef[] = [];
    for (const p of producers) {
      const rId = p.rule.id;
      const rRank = NORM_RANK_LEVEL[p.rule.rank];
      const invAttackers = graph.ruleInvalidatorsByTarget.get(rId);
      const defAttackers = graph.ruleDefeatersByTarget.get(rId);

      const stL1 = computeDerivationStatusForLayer(rId, rRank, epistemic, invAttackers, defAttackers, rebutters);
      const stL2 = computeDerivationStatusForLayer(rId, rRank, adjudicative, invAttackers, defAttackers, rebutters);
      const stL3 = computeDerivationStatusForLayer(rId, rRank, pleadingClosure, invAttackers, defAttackers, rebutters);

      // Skip inactive rules that were neither defeated nor active/possible in any layer
      if (!stL1.relevant && !stL2.relevant && !stL3.relevant) {
        continue;
      }

      derivations.push(
        Object.freeze({
          derivingRuleId: rId,
          premiseKeys: collectRulePremiseKeys(p.rule),
          assumptionIds: Object.freeze((p.rule.interpretiveCommitments ?? []).map((c) => c.id)),
          authorityCeiling: options.ruleAuthorityCeilingById?.get(rId) ?? "statutoryText",
          defeatStatus: stL3.status,
          defeatStatusByLayer: Object.freeze({
            epistemic: stL1.status,
            adjudicative: stL2.status,
            pleadingClosure: stL3.status,
          }),
        }),
      );
    }

    const effectiveFrom = computeEffectiveFromHull(
      ck,
      producers,
      pleadingClosure,
      rebutters,
      stipInput,
      evalOpts,
    );

    const stipVal = graph.stipulatedByCanonical.get(ck);
    const state: JudgmentState = Object.freeze({
      key,
      canonicalKey: ck,
      epistemic: buildJudgmentValueForLayer(key, ck, epistemic, producers, rebutters, stipVal, evalOpts),
      adjudicative: buildJudgmentValueForLayer(key, ck, adjudicative, producers, rebutters, stipVal, evalOpts),
      pleadingClosure: buildJudgmentValueForLayer(
        key,
        ck,
        pleadingClosure,
        producers,
        rebutters,
        stipVal,
        evalOpts,
        options.externalRuleDependencyTruths,
      ),
      ...(effectiveFrom ? { effectiveFrom } : {}),
      derivations: Object.freeze(derivations),
      rebuttedBy: Object.freeze(activeRebuttersL3),
      ...(graph.stipulatedByCanonical.has(ck) ? { stipulated: true } : {}),
    });

    judgments.set(ck, state);
  }

  return Object.freeze({
    epistemic,
    adjudicative,
    pleadingClosure,
    judgments,
    judgmentList: Object.freeze([...judgments.values()]),
    stipulationWarnings: Object.freeze(graph.stipulationWarnings),
  });
}
