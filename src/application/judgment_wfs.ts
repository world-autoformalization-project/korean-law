/**
 * Application Service: Parametric 3-Layer Typed Judgment-WFS Engine (v0.7 Pillar S2).
 *
 * 1:1 TypeScript mirror of `lean/LexKernel/Semantics/RefEvaluator.lean`:
 *   - Runs the same AFT Alternating Fixed-Point solver across three independent layers:
 *       `L1 (epistemic) ⊑_p L2 (adjudicative) ⊑_p L3 (pleadingClosure)`
 *     eliminating Epistemic Laundering by construction.
 *   - Decouples legal propositions (`JudgmentKey`) from concrete statutory producer rule IDs.
 *   - Enforces the 4-way defeat semantics:
 *       `exclude`    → defeats specific rule only (preserves alternative producers of the same Judgment)
 *       `rebut`      → defeats target Judgment conclusion for all equal/lower NormRank producers
 *       `invalidate` → negates `normValid(normId)` and defeats the target rule
 *       `modify`     → handled orthogonally (non-defeating)
 *   - Records lossless `DerivationRef[]` provenance for every producer path (Stage 4 ASPIC+ ready).
 *   - Guards `stipulatedJudgments` with `canonicalVsCoarse` override protection.
 *
 * Pure Application Layer: ZERO I/O, ZERO concrete law imports (ArchRule 3).
 */

import {
  APPROX_INT_TOP,
  NORM_RANK_LEVEL,
  approxDefinitelyErr,
  approxIntAdd,
  approxIntExact,
  approxIntMax,
  approxIntMin,
  approxOk,
  canonicalJudgmentKey,
  collectFactKeys,
  collectJudgmentRefs,
  collectSlotIds,
  conclusionSpecToKey,
  evalConditionExprSplitPolarity,
  evalValueExpr,
  evaluateTemporalEffect,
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
  type InputContradiction,
  type IsoDate,
  type JudgmentAuthority,
  type JudgmentConclusionSpec,
  type JudgmentKey,
  type JudgmentResolver,
  type JudgmentState,
  type JudgmentValue,
  type LegalValidity,
  type ProceduralBurdenContext,
  type RuleEffectiveResolver,
  type StatutoryRule,
  type StipulatedJudgmentInput,
  type Truth3,
  type ValueEvalResult,
} from "../domain/index.ts";
import { describeValidityIncompatibility } from "./conflict_detector.ts";
import type { PreparedRuleContext } from "./wfs_solver.ts";

export interface JudgmentWfsOptions {
  readonly stipulatedJudgments?: ReadonlyArray<StipulatedJudgmentInput>;
  readonly resolvedParametersByRule?: ReadonlyMap<string, Readonly<Record<string, ValueEvalResult>>>;
  readonly ruleAuthorityCeilingById?: ReadonlyMap<string, JudgmentAuthority>;
  readonly preActivationGuardsByRule?: ReadonlyMap<
    string,
    {
      readonly additionalPreconditions: ReadonlyArray<ConditionExpr>;
      readonly additionalExceptions: ReadonlyArray<ConditionExpr>;
    }
  >;
}

export interface LayerWfsResult {
  readonly layer: EvalLayer;
  readonly lowerRules: ReadonlySet<string>;
  readonly upperRules: ReadonlySet<string>;
  readonly lowerJudgments: ReadonlySet<string>;
  readonly upperJudgments: ReadonlySet<string>;
  readonly ruleTruths: ReadonlyMap<string, Truth3>;
  readonly judgmentTruths: ReadonlyMap<string, Truth3>;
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
  readonly judgments: ReadonlySet<string>;
}

interface ProducerEntry {
  readonly rule: StatutoryRule;
  readonly ctx: PreparedRuleContext;
  readonly spec: JudgmentConclusionSpec;
  readonly canonicalKey: string;
  readonly key: JudgmentKey;
}

function setsEqual(a: ReadonlySet<string>, b: ReadonlySet<string>): boolean {
  if (a.size !== b.size) return false;
  for (const x of a) {
    if (!b.has(x)) return false;
  }
  return true;
}

function bitStatesEqual(a: BitState, b: BitState): boolean {
  return setsEqual(a.rules, b.rules) && setsEqual(a.judgments, b.judgments);
}

function emptyBitState(): BitState {
  return { rules: new Set(), judgments: new Set() };
}

function boundsToTruth3(inLower: boolean, inUpper: boolean): Truth3 {
  if (inLower && inUpper) return "true";
  if (!inLower && !inUpper) return "false";
  return "unknown";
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
  return {
    val,
    canErr: a.canErr || b.canErr,
    ...(a.errReasons || b.errReasons
      ? { errReasons: [...new Set([...(a.errReasons ?? []), ...(b.errReasons ?? [])])] }
      : {}),
  };
}

function valueEvalToApproxInt(res: ValueEvalResult): ApproxResult<ApproxInt> {
  if (res.status === "error") {
    return approxDefinitelyErr([res.error ?? "VALUE_EXPR_ERROR"]);
  }
  if (res.status === "known" && res.value !== null && Number.isSafeInteger(res.value)) {
    return approxOk(approxIntExact(BigInt(res.value)));
  }
  return approxOk(APPROX_INT_TOP);
}

/**
 * Evaluates a single `EvalLayer` (`epistemic` | `adjudicative` | `pleadingClosure`)
 * via the exact AFT Alternating Fixed-Point algorithm mirroring `RefEvaluator.lean`.
 */
export function solveJudgmentWFSForLayer(
  contexts: ReadonlyArray<PreparedRuleContext>,
  layer: EvalLayer,
  evalOpts: EvalConditionOptions,
  options: JudgmentWfsOptions = {},
): LayerWfsResult {
  const {
    keyByCanonical,
    producersByCanonical,
    rebuttersByCanonical,
    ruleDefeatersByTarget,
    ruleInvalidatorsByTarget,
    stipulatedByCanonical,
  } = buildJudgmentGraph(contexts, evalOpts, options);

  const allRuleIds = new Set(contexts.map((c) => c.rule.id));
  const allJudgmentKeys = new Set(keyByCanonical.keys());
  const ctxById = new Map(contexts.map((c) => [c.rule.id, c]));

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

  const evalRuleBody = (
    ctx: PreparedRuleContext,
    isUpper: boolean,
    posState: BitState,
    negState: BitState,
  ): boolean => {
    const rule = ctx.rule;
    const guards = options.preActivationGuardsByRule?.get(rule.id);
    const effectivePre: ConditionExpr =
      guards && guards.additionalPreconditions.length > 0
        ? { op: "and", args: [rule.preconditions, ...guards.additionalPreconditions] }
        : rule.preconditions;
    const effectiveExc: ConditionExpr | undefined =
      guards && guards.additionalExceptions.length > 0
        ? rule.exceptions
          ? { op: "or", args: [rule.exceptions, ...guards.additionalExceptions] }
          : guards.additionalExceptions.length === 1
            ? guards.additionalExceptions[0]!
            : { op: "or", args: guards.additionalExceptions }
        : rule.exceptions;

    const ruleOpts: EvalConditionOptions = {
      ...evalOpts,
      resolvedParameters: options.resolvedParametersByRule?.get(rule.id),
      rawSlotInputs: ctx.rawSlotInputs,
      slotsById: ctx.slotsById,
    };

    const resolveRuleEffective: RuleEffectiveResolver = (targetId, dep, isNeg) => {
      if (dep === "normValid") {
        const attackerState = isNeg ? posState.rules : negState.rules;
        return {
          truth: isRuleInvalidated(targetId, attackerState) ? "false" : "true",
          unknownDependencies: [],
        };
      }
      return {
        truth: (isNeg ? negState.rules.has(targetId) : posState.rules.has(targetId))
          ? "true"
          : "false",
        unknownDependencies: [],
      };
    };

    const resolveJudgment: JudgmentResolver = (key, ck, isNeg) => {
      if (key.kind === "normValid") {
        const attackerState = isNeg ? posState.rules : negState.rules;
        return {
          truth: isRuleInvalidated(key.normId, attackerState) ? "false" : "true",
          unknownDependencies: [],
        };
      }
      return {
        truth: (isNeg ? negState.judgments.has(ck) : posState.judgments.has(ck))
          ? "true"
          : "false",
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

    const preTruth = evalConditionExprSplitPolarity(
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

    const preOk = isUpper ? preTruth !== "false" : preTruth === "true";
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
    const excTruth = evalConditionExprSplitPolarity(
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

    if (layer === "pleadingClosure") {
      return excTruth !== "true";
    }
    return isUpper ? excTruth !== "true" : excTruth === "false";
  };

  const stepProgram = (isUpper: boolean, posState: BitState, negState: BitState): BitState => {
    const nextRules = new Set<string>();
    const nextJudgments = new Set<string>();

    for (const ctx of contexts) {
      if (isRuleDefeated(ctx.rule.id, negState.rules)) continue;
      if (evalRuleBody(ctx, isUpper, posState, negState)) {
        nextRules.add(ctx.rule.id);
      }
    }

    for (const [ck, key] of keyByCanonical.entries()) {
      if (key.kind === "normValid") {
        if (!isRuleInvalidated(key.normId, negState.rules)) {
          nextJudgments.add(ck);
        }
        continue;
      }

      const stipVal = stipulatedByCanonical.get(ck);
      const stipOk =
        stipVal !== undefined && (isUpper ? stipVal !== "false" : stipVal === "true");
      if (stipOk) {
        nextJudgments.add(ck);
        continue;
      }

      const producers = producersByCanonical.get(ck);
      if (producers) {
        for (const prod of producers) {
          if (
            posState.rules.has(prod.rule.id) &&
            !isJudgmentRebuttedAtRank(ck, NORM_RANK_LEVEL[prod.rule.rank], negState.rules)
          ) {
            nextJudgments.add(ck);
            break;
          }
        }
      }
    }

    return { rules: nextRules, judgments: nextJudgments };
  };

  const maxLatticeSteps = contexts.length + keyByCanonical.size + 2;

  const computeLfp = (isUpper: boolean, negState: BitState): BitState => {
    let cur = emptyBitState();
    for (let i = 0; i < maxLatticeSteps; i++) {
      const nxt = stepProgram(isUpper, cur, negState);
      if (bitStatesEqual(nxt, cur)) return cur;
      cur = nxt;
    }
    return cur;
  };

  let L: BitState = emptyBitState();
  let U: BitState = { rules: new Set(allRuleIds), judgments: new Set(allJudgmentKeys) };
  let iterations = 0;

  for (let pass = 0; pass < maxLatticeSteps; pass++) {
    iterations++;
    const nextL = computeLfp(false, U);
    const nextU = computeLfp(true, L);
    if (bitStatesEqual(nextL, L) && bitStatesEqual(nextU, U)) {
      break;
    }
    L = nextL;
    U = nextU;
  }

  const ruleTruths = new Map<string, Truth3>();
  for (const rId of allRuleIds) {
    ruleTruths.set(rId, boundsToTruth3(L.rules.has(rId), U.rules.has(rId)));
  }
  const judgmentTruths = new Map<string, Truth3>();
  for (const ck of allJudgmentKeys) {
    judgmentTruths.set(ck, boundsToTruth3(L.judgments.has(ck), U.judgments.has(ck)));
  }

  // Silence unused lookup helper check
  void ctxById;

  return {
    layer,
    lowerRules: L.rules,
    upperRules: U.rules,
    lowerJudgments: L.judgments,
    upperJudgments: U.judgments,
    ruleTruths,
    judgmentTruths,
    iterations,
  };
}

function buildJudgmentGraph(
  contexts: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions,
  options: JudgmentWfsOptions,
): {
  readonly keyByCanonical: Map<string, JudgmentKey>;
  readonly producersByCanonical: Map<string, ProducerEntry[]>;
  readonly rebuttersByCanonical: Map<string, StatutoryRule[]>;
  readonly ruleDefeatersByTarget: Map<string, Set<string>>;
  readonly ruleInvalidatorsByTarget: Map<string, Set<string>>;
  readonly stipulatedByCanonical: Map<string, ApproxBool>;
  readonly stipulatedInputByCanonical: Map<string, StipulatedJudgmentInput>;
  readonly stipulationWarnings: InputContradiction[];
} {
  const keyByCanonical = new Map<string, JudgmentKey>();
  const producersByCanonical = new Map<string, ProducerEntry[]>();
  const ruleDefeatersByTarget = new Map<string, Set<string>>();
  const ruleInvalidatorsByTarget = new Map<string, Set<string>>();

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

  // 1. Collect all JudgmentKeys from conclusions, implicit effects, rebuts, premises, overrides, and stipulations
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
      }
    }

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
    scanCondForKeys(rule.preconditions);
    scanCondForKeys(rule.exceptions);
  }

  // 2. Register stipulations with `canonicalVsCoarse` bypass guard
  const stipulatedByCanonical = new Map<string, ApproxBool>();
  const stipulatedInputByCanonical = new Map<string, StipulatedJudgmentInput>();
  const stipulationWarnings: InputContradiction[] = [];
  const sampleFacts = contexts[0]?.rawFacts ?? {};

  for (const stip of options.stipulatedJudgments ?? []) {
    const ck = registerKey(stip.key);
    const blockedByCanonical =
      (stip.canonicalGuardKeys ?? []).some((k) =>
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
    keyByCanonical,
    producersByCanonical,
    rebuttersByCanonical,
    ruleDefeatersByTarget,
    ruleInvalidatorsByTarget,
    stipulatedByCanonical,
    stipulatedInputByCanonical,
    stipulationWarnings,
  };
}

function buildJudgmentValueForLayer(
  key: JudgmentKey,
  ck: string,
  layerRes: LayerWfsResult,
  producers: ReadonlyArray<ProducerEntry>,
  rebutters: ReadonlyArray<StatutoryRule>,
  evalOpts: EvalConditionOptions,
  options: JudgmentWfsOptions,
): JudgmentValue {
  const truth = layerRes.judgmentTruths.get(ck) ?? "false";
  const presence: ApproxResult<ApproxBool> = approxOk(truth);

  if (key.kind === "normValid" || key.kind === "institutionalFact" || key.kind === "juralPosition") {
    return Object.freeze({ kind: "proposition", value: presence });
  }

  const isRebuttedAt = (rankLevel: number, activeSet: ReadonlySet<string>): boolean =>
    rebutters.some((rk) => activeSet.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rankLevel);

  const activeProducers = producers.filter(
    (p) =>
      layerRes.lowerRules.has(p.rule.id) &&
      !isRebuttedAt(NORM_RANK_LEVEL[p.rule.rank], layerRes.upperRules),
  );
  const mayOnlyProducers = producers.filter(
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
    let conflicted = false;
    for (let i = 0; i < validities.length; i++) {
      for (let j = i + 1; j < validities.length; j++) {
        if (describeValidityIncompatibility(validities[i]!, validities[j]!) !== null) {
          conflicted = true;
        }
      }
    }
    return Object.freeze({
      kind: "actValidity",
      present: presence,
      validities: Object.freeze(validities),
      conflicted,
    });
  }

  // key.kind === "measure"
  const evalProducerMeasure = (p: ProducerEntry): ApproxResult<ApproxInt> => {
    if (p.spec.kind !== "measure") return approxOk(APPROX_INT_TOP);
    const res = evalValueExpr(p.spec.expr, {
      facts: p.ctx.rawFacts,
      timeline: evalOpts.timeline,
      tables: evalOpts.tables,
      slotAssignment: p.ctx.burdenAssignment,
      isHoliday: evalOpts.isHoliday,
      resolvedParameters: options.resolvedParametersByRule?.get(p.rule.id),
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

  const combineValues = (
    items: ReadonlyArray<{ readonly rank: number; readonly val: ApproxResult<ApproxInt> }>,
  ): ApproxResult<ApproxInt> => {
    if (items.length === 0) return approxOk(APPROX_INT_TOP);
    if (key.aggregation === "uniqueOrPriority") {
      const maxRank = Math.max(...items.map((x) => x.rank));
      const top = items.filter((x) => x.rank === maxRank);
      let acc = top[0]!.val;
      for (let i = 1; i < top.length; i++) {
        acc = joinApproxResultsInt(acc, top[i]!.val);
      }
      return acc;
    }
    let acc = items[0]!.val;
    for (let i = 1; i < items.length; i++) {
      const next = items[i]!.val;
      if (key.aggregation === "capMin") acc = approxIntMin(acc, next);
      else if (key.aggregation === "floorMax") acc = approxIntMax(acc, next);
      else acc = approxIntAdd(acc, next);
    }
    return acc;
  };

  const activeItems = activeProducers.map((p) => ({
    rank: NORM_RANK_LEVEL[p.rule.rank],
    val: evalProducerMeasure(p),
  }));
  const allMayItems = [
    ...activeItems,
    ...mayOnlyProducers.map((p) => ({
      rank: NORM_RANK_LEVEL[p.rule.rank],
      val: evalProducerMeasure(p),
    })),
  ];

  const amount =
    activeItems.length === 0
      ? approxOk(APPROX_INT_TOP)
      : mayOnlyProducers.length === 0
        ? combineValues(activeItems)
        : joinApproxResultsInt(combineValues(activeItems), combineValues(allMayItems));

  return Object.freeze({
    kind: "measure",
    present: presence,
    amount,
  });
}

function computeEffectiveFromHull(
  producers: ReadonlyArray<ProducerEntry>,
  l3: LayerWfsResult,
  rebutters: ReadonlyArray<StatutoryRule>,
  stipInput: StipulatedJudgmentInput | undefined,
  evalOpts: EvalConditionOptions,
): ApproxDate | undefined {
  const earliestDates: IsoDate[] = [];
  const latestDates: IsoDate[] = [];
  let earliestOpen = false;
  let latestOpen = false;

  if (stipInput?.effectiveFrom) {
    if (stipInput.effectiveFrom.earliest) earliestDates.push(stipInput.effectiveFrom.earliest);
    else earliestOpen = true;
    if (stipInput.effectiveFrom.latest) latestDates.push(stipInput.effectiveFrom.latest);
    else latestOpen = true;
  }

  const isRebuttedAt = (rankLevel: number, activeSet: ReadonlySet<string>): boolean =>
    rebutters.some((rk) => activeSet.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rankLevel);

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

/**
 * Parametric 3-Layer Judgment-WFS Solver (`L1 epistemic ⊑_p L2 adjudicative ⊑_p L3 pleadingClosure`).
 *
 * Runs each evaluation layer independently from scratch so Layer 2/3 burden resolutions NEVER
 * leak into Layer 1 (`epistemic`) Judgment truth values.
 */
export function solveJudgmentWFS(
  contexts: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions = {},
  options: JudgmentWfsOptions = {},
): JudgmentWfsResolution {
  const graph = buildJudgmentGraph(contexts, evalOpts, options);

  const epistemic = solveJudgmentWFSForLayer(contexts, "epistemic", evalOpts, options);
  const adjudicative = solveJudgmentWFSForLayer(contexts, "adjudicative", evalOpts, options);
  const pleadingClosure = solveJudgmentWFSForLayer(contexts, "pleadingClosure", evalOpts, options);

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

      const isInvalidated =
        invAttackers !== undefined &&
        [...invAttackers].some((k) => pleadingClosure.lowerRules.has(k));
      const isExcluded =
        !isInvalidated &&
        defAttackers !== undefined &&
        [...defAttackers].some((k) => pleadingClosure.lowerRules.has(k));
      const isRebuttedDefinite = rebutters.some(
        (rk) => pleadingClosure.lowerRules.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rRank,
      );
      const isRebuttedPossible = rebutters.some(
        (rk) => pleadingClosure.upperRules.has(rk.id) && NORM_RANK_LEVEL[rk.rank] >= rRank,
      );

      // Skip inactive rules whose preconditions failed and which were not defeated
      if (!isInvalidated && !isExcluded && !pleadingClosure.upperRules.has(rId)) {
        continue;
      }

      let defeatStatus: DerivationDefeatStatus;
      if (isInvalidated) {
        defeatStatus = "invalidated";
      } else if (isExcluded) {
        defeatStatus = "excluded";
      } else if (isRebuttedDefinite) {
        defeatStatus = "rebutted";
      } else if (pleadingClosure.lowerRules.has(rId) && !isRebuttedPossible) {
        defeatStatus = "active";
      } else {
        defeatStatus = "undecided";
      }

      derivations.push(
        Object.freeze({
          derivingRuleId: rId,
          premiseKeys: collectRulePremiseKeys(p.rule),
          assumptionIds: Object.freeze((p.rule.interpretiveCommitments ?? []).map((c) => c.id)),
          authorityCeiling: options.ruleAuthorityCeilingById?.get(rId) ?? "statutoryText",
          defeatStatus,
        }),
      );
    }

    const effectiveFrom = computeEffectiveFromHull(
      producers,
      pleadingClosure,
      rebutters,
      stipInput,
      evalOpts,
    );

    const state: JudgmentState = Object.freeze({
      key,
      canonicalKey: ck,
      epistemic: buildJudgmentValueForLayer(key, ck, epistemic, producers, rebutters, evalOpts, options),
      adjudicative: buildJudgmentValueForLayer(key, ck, adjudicative, producers, rebutters, evalOpts, options),
      pleadingClosure: buildJudgmentValueForLayer(key, ck, pleadingClosure, producers, rebutters, evalOpts, options),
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
