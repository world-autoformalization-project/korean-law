/**
 * Application Service: Law-Agnostic Cross-Relation Global Constraint Engine (v0.6 P1-5)
 *
 * Evaluates declarative `GlobalConstraintSpec`s (`proRataAggregateCap`, `exclusivityMutex`)
 * over pre-constraint baseline `InstantiatedRuleEffect`s using a commutative, associative
 * join-semilattice (`OutputOutcome`) so overlapping constraints are 100% permutation-invariant.
 *
 * Pure Application Layer: ZERO I/O, ZERO concrete law imports (ArchRule 3 & ArchRule 5).
 */

import {
  approxDefinitelyErr,
  approxIntExact,
  approxIntInterval,
  approxIntIsExact,
  approxIntMin,
  approxMayErr,
  approxOk,
  evalProRataInterval,
  evalValueExpr,
  intersectRequireEqualCaps,
  type ApproxInt,
  type ApproxResult,
  type BiTemporalTable,
  type EntityId,
  type EventTimeline,
  type FactMap,
  type GlobalConstraintSpec,
  type HolidayPredicate,
  type NormDependency,
  type ProRataParticipantInput,
  type SlotAssignment3,
  type Truth3,
} from "../domain/index.ts";
import type { ComputedValueResult, InstantiatedRuleEffect } from "./evaluator.ts";

export interface GlobalConstraintAdjustment {
  readonly relationId: string;
  readonly ruleId: string;
  readonly outputKey: string;
  readonly originalValue: number;
  readonly adjustedValue: number;
}

/** v0.7 (S1): Exact AFT interval allocation bound for `must` or `may` (`UNDECIDED`) participants. */
export interface GlobalConstraintIntervalBound {
  readonly relationId: string;
  readonly ruleId: string;
  readonly outputKey: string;
  readonly membership: "must" | "may";
  readonly allocation: ApproxResult<ApproxInt>;
}

export interface GlobalConstraintResult {
  readonly constraintId: string;
  readonly kind: GlobalConstraintSpec["kind"];
  readonly label: string;
  readonly scopeObjectRole: string;
  readonly objectId: EntityId;
  readonly status:
    | "SATISFIED"
    | "PRO_RATA_REDUCED"
    | "INTERVAL_BOUNDED"
    | "CAP_DISAGREEMENT"
    | "UNKNOWN_DEPENDENCIES"
    | "EXCLUSIVITY_VIOLATED"
    | "ERROR";
  readonly participatingRelationIds: ReadonlyArray<string>;
  /** v0.7 (S1): `UNDECIDED` relations (`may \ must`) competing on this object */
  readonly undecidedRelationIds?: ReadonlyArray<string>;
  /** v0.7 (S1): `true` when external unknown participants may exist on `objectId` (`ApproxSet.may === null`) */
  readonly openWorld?: boolean;
  readonly rawSum?: number;
  readonly effectiveCap?: number;
  readonly adjustedSum?: number;
  readonly adjustments: ReadonlyArray<GlobalConstraintAdjustment>;
  /** v0.7 (S1): Exact AFT `[allocLo, allocHi]` interval bounds when `UNDECIDED` participants or Open World exist */
  readonly intervalBounds?: ReadonlyArray<GlobalConstraintIntervalBound>;
  /** v0.7 (S1): Diagnostic error reasons when any participant bound has `canErr === true` */
  readonly possibleErrors?: ReadonlyArray<string>;
  /** v0.7 (S1): Sum of `must` participant lower bounds (`≤ effectiveCap` by Lean `must_allocLo_sum_le_capLo_with_may`) */
  readonly mustAllocLoSum?: bigint;
  readonly detail: string;
}

export interface GlobalConstraintViolation {
  readonly constraintId: string;
  readonly kind: GlobalConstraintSpec["kind"];
  readonly objectId: EntityId;
  readonly reason:
    | "CAP_DISAGREEMENT"
    | "UNKNOWN_DEPENDENCIES"
    | "EXCLUSIVITY_VIOLATED"
    | "NEGATIVE_VALUE"
    | "INVALID_VALUE"
    | "MISSING_OBJECT_SCOPE";
  readonly participatingRelationIds: ReadonlyArray<string>;
  readonly detail: string;
}

export interface RelationCapEvalContext {
  readonly facts: FactMap;
  readonly timeline: EventTimeline;
  readonly slotAssignment: SlotAssignment3;
  readonly effectiveRuleIds: ReadonlySet<string>;
  readonly undecidedRuleIds: ReadonlySet<string>;
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
}

export interface EvaluateGlobalConstraintsInput {
  readonly specs: ReadonlyArray<GlobalConstraintSpec>;
  readonly baselineEffects: ReadonlyArray<InstantiatedRuleEffect>;
  /** v0.7 (S1): `UNDECIDED` (`may \ must`) instantiated effects competing on the same shared objects */
  readonly possibleBaselineEffects?: ReadonlyArray<InstantiatedRuleEffect>;
  /** v0.7 (S1): Per-object world completeness (`"closed"` default vs `"open"` allowing unseen participants) */
  readonly objectScopeCompleteness?: Readonly<Record<EntityId, "closed" | "open">>;
  readonly relationContexts: ReadonlyMap<string, RelationCapEvalContext>;
  readonly tables: ReadonlyArray<BiTemporalTable>;
  readonly isHoliday?: HolidayPredicate;
}

export interface EvaluateGlobalConstraintsOutput {
  readonly effects: ReadonlyArray<InstantiatedRuleEffect>;
  readonly results: ReadonlyArray<GlobalConstraintResult>;
  readonly violations: ReadonlyArray<GlobalConstraintViolation>;
}

const MAX_SAFE_BIGINT = BigInt(Number.MAX_SAFE_INTEGER);
const MISSING_SCOPE_ENTITY_ID = "<missing>" as EntityId;

/**
 * Commutative, associative join-semilattice for combining overlapping constraint outcomes
 * on the same `(effectIdx, outputKey)` pair:
 *   `error` dominates `unknown`, which dominates `interval`/`known`;
 *   `[l1, h1] ⊓ [l2, h2] = [min(l1, l2), min(h1, h2)]` (exact pointwise min).
 */
type OutputOutcome =
  | { readonly kind: "error"; readonly errors: ReadonlyArray<string> }
  | { readonly kind: "unknown"; readonly deps: ReadonlyArray<string> }
  | {
      readonly kind: "interval";
      readonly lo: bigint;
      readonly hi: bigint | null;
      readonly mayErr?: boolean;
      readonly errReasons?: ReadonlyArray<string>;
      readonly deps: ReadonlyArray<string>;
    }
  | { readonly kind: "known"; readonly value: number };

function bigMinOpt(a: bigint | null, b: bigint | null): bigint | null {
  if (a === null) return b;
  if (b === null) return a;
  return a <= b ? a : b;
}

function meetOutputOutcome(prev: OutputOutcome | undefined, next: OutputOutcome): OutputOutcome {
  if (!prev) return next;
  if (prev.kind === "error" && next.kind === "error") {
    return { kind: "error", errors: [...new Set([...prev.errors, ...next.errors])].sort() };
  }
  if (prev.kind === "error") return prev;
  if (next.kind === "error") return next;
  if (prev.kind === "unknown" && next.kind === "unknown") {
    return { kind: "unknown", deps: [...new Set([...prev.deps, ...next.deps])].sort() };
  }
  if (prev.kind === "unknown") return prev;
  if (next.kind === "unknown") return next;
  if (prev.kind === "known" && next.kind === "known") {
    return { kind: "known", value: Math.min(prev.value, next.value) };
  }
  const l1 = prev.kind === "interval" ? prev.lo : BigInt(prev.value);
  const h1 = prev.kind === "interval" ? prev.hi : BigInt(prev.value);
  const e1 = prev.kind === "interval" ? Boolean(prev.mayErr) : false;
  const r1 = prev.kind === "interval" ? (prev.errReasons ?? []) : [];
  const d1 = prev.kind === "interval" ? prev.deps : [];
  const l2 = next.kind === "interval" ? next.lo : BigInt(next.value);
  const h2 = next.kind === "interval" ? next.hi : BigInt(next.value);
  const e2 = next.kind === "interval" ? Boolean(next.mayErr) : false;
  const r2 = next.kind === "interval" ? (next.errReasons ?? []) : [];
  const d2 = next.kind === "interval" ? next.deps : [];
  const lo = l1 <= l2 ? l1 : l2;
  const hi = bigMinOpt(h1, h2);
  const mayErr = e1 || e2;
  const errReasons = [...new Set([...r1, ...r2])].sort();
  if (!mayErr && hi !== null && lo === hi && lo <= MAX_SAFE_BIGINT) {
    return { kind: "known", value: Number(lo) };
  }
  return {
    kind: "interval",
    lo,
    hi,
    ...(mayErr ? { mayErr: true } : {}),
    ...(errReasons.length > 0 ? { errReasons } : {}),
    deps: [...new Set([...d1, ...d2])].sort(),
  };
}

type NumericClassification =
  | { readonly kind: "valid"; readonly value: number }
  | {
      readonly kind: "interval";
      readonly interval: ApproxInt;
      readonly canErr: boolean;
      readonly errReasons: ReadonlyArray<string>;
      readonly deps: ReadonlyArray<string>;
    }
  | { readonly kind: "negative"; readonly value: number }
  | { readonly kind: "invalid"; readonly reason: string }
  | { readonly kind: "unknown"; readonly deps: ReadonlyArray<string> };

/**
 * Single canonical classifier enforcing strict integer discipline (zero silent `Math.trunc`,
 * zero `NaN`/`Infinity` crashes, explicit error vs unknown separation, and AFT interval preservation).
 */
function classifyNonNegativeSafeInt(
  res: {
    readonly status: "known" | "unknown" | "error";
    readonly value: number | null;
    readonly interval?: ApproxInt;
    readonly canErr?: boolean;
    readonly possibleErrors?: ReadonlyArray<string>;
    readonly unknownDependencies: ReadonlyArray<string>;
    readonly error?: string;
  } | undefined,
  missingDepKey: string,
): NumericClassification {
  if (!res) {
    return { kind: "unknown", deps: [missingDepKey] };
  }
  if (res.status === "error") {
    return { kind: "invalid", reason: res.error ?? `UPSTREAM_ERROR:${missingDepKey}` };
  }
  if (res.status !== "known" || res.value === null) {
    const deps = res.unknownDependencies.length > 0 ? res.unknownDependencies : [missingDepKey];
    if (res.interval !== undefined) {
      if (res.interval.hi !== null && res.interval.hi < 0n) {
        return { kind: "negative", value: Number(res.interval.hi) };
      }
      return {
        kind: "interval",
        interval: res.interval,
        canErr: Boolean(res.canErr),
        errReasons: res.possibleErrors ?? [],
        deps,
      };
    }
    return { kind: "unknown", deps };
  }
  if (!Number.isFinite(res.value)) {
    return { kind: "invalid", reason: `NON_FINITE_VALUE(${String(res.value)})` };
  }
  if (res.value < 0) {
    return { kind: "negative", value: res.value };
  }
  if (!Number.isSafeInteger(res.value)) {
    return { kind: "invalid", reason: `NON_SAFE_INTEGER(${String(res.value)})` };
  }
  return { kind: "valid", value: res.value };
}

function dedupRelationIds(
  effects: ReadonlyArray<InstantiatedRuleEffect>,
  indices: ReadonlyArray<number>,
): ReadonlyArray<string> {
  return Object.freeze([...new Set(indices.map((idx) => effects[idx]!.relationId))]);
}

/**
 * Evaluates all `GlobalConstraintSpec`s against an immutable baseline snapshot of
 * `InstantiatedRuleEffect`s and applies the merged outcome lattice in one final pass.
 */
export function evaluateGlobalConstraints(
  input: EvaluateGlobalConstraintsInput,
): EvaluateGlobalConstraintsOutput {
  const {
    specs,
    baselineEffects,
    possibleBaselineEffects = [],
    objectScopeCompleteness,
    relationContexts,
    tables,
    isHoliday,
  } = input;
  const results: GlobalConstraintResult[] = [];
  const violations: GlobalConstraintViolation[] = [];
  const pendingOutcomes = new Map<string, { readonly idx: number; readonly outputKey: string; outcome: OutputOutcome }>();

  const recordOutcome = (idx: number, outputKey: string, outcome: OutputOutcome): void => {
    const key = `${idx}::${outputKey}`;
    const existing = pendingOutcomes.get(key);
    if (existing) {
      existing.outcome = meetOutputOutcome(existing.outcome, outcome);
    } else {
      pendingOutcomes.set(key, { idx, outputKey, outcome });
    }
  };

  const evalCapForEffect = (
    spec: Extract<GlobalConstraintSpec, { readonly kind: "proRataAggregateCap" }>,
    eff: InstantiatedRuleEffect,
  ): NumericClassification => {
    if (spec.capOutputKey !== undefined) {
      return classifyNonNegativeSafeInt(
        eff.computedValues[spec.capOutputKey],
        `${eff.relationId}:${spec.capOutputKey}`,
      );
    }
    if (spec.capExpr !== undefined) {
      const relCtx = relationContexts.get(eff.relationId);
      if (!relCtx) {
        return { kind: "unknown", deps: [`missingRelationContext:${eff.relationId}`] };
      }
      const capRes = evalValueExpr(spec.capExpr, {
        facts: relCtx.facts,
        timeline: relCtx.timeline,
        tables,
        isHoliday,
        slotAssignment: relCtx.slotAssignment,
        effectiveRuleIds: relCtx.effectiveRuleIds,
        undecidedRuleIds: relCtx.undecidedRuleIds,
        ruleDependencyTruths: relCtx.ruleDependencyTruths,
      });
      return classifyNonNegativeSafeInt(capRes, `${eff.relationId}:capExpr:${spec.constraintId}`);
    }
    if (spec.capConstant !== undefined) {
      return classifyNonNegativeSafeInt(
        { status: "known", value: spec.capConstant, unknownDependencies: [] },
        `capConstant:${spec.constraintId}`,
      );
    }
    return { kind: "unknown", deps: [`missingCapSpec:${spec.constraintId}`] };
  };

  for (const spec of specs) {
    const targetRuleSet = new Set(spec.targetRuleIds);
    const byObject = new Map<EntityId, { mustIndices: number[]; mayIndices: number[] }>();
    const missingScopeIndices: number[] = [];
    const missingScopeMayRelationIds: string[] = [];

    const ensureBucket = (objId: EntityId): { mustIndices: number[]; mayIndices: number[] } => {
      let bucket = byObject.get(objId);
      if (!bucket) {
        bucket = { mustIndices: [], mayIndices: [] };
        byObject.set(objId, bucket);
      }
      return bucket;
    };

    for (let i = 0; i < baselineEffects.length; i++) {
      const eff = baselineEffects[i]!;
      if (!targetRuleSet.has(eff.ruleId)) continue;
      const objId = eff.objectBindings[spec.scopeObjectRole];
      if (!objId || objId.trim().length === 0) {
        missingScopeIndices.push(i);
        continue;
      }
      ensureBucket(objId).mustIndices.push(i);
    }

    for (let i = 0; i < possibleBaselineEffects.length; i++) {
      const eff = possibleBaselineEffects[i]!;
      if (!targetRuleSet.has(eff.ruleId)) continue;
      const objId = eff.objectBindings[spec.scopeObjectRole];
      if (!objId || objId.trim().length === 0) {
        missingScopeMayRelationIds.push(eff.relationId);
        continue;
      }
      ensureBucket(objId).mayIndices.push(i);
    }

    // Fail-closed: active or undecided target rules missing `objectBindings[scopeObjectRole]` can NEVER bypass constraints!
    if (missingScopeIndices.length > 0 || missingScopeMayRelationIds.length > 0) {
      const participatingRelationIds = Object.freeze([
        ...new Set([
          ...missingScopeIndices.map((idx) => baselineEffects[idx]!.relationId),
          ...missingScopeMayRelationIds,
        ]),
      ]);
      const detail =
        `${spec.label}: 대상 규칙 효과 중 목적물 바인딩('${spec.scopeObjectRole}')이 누락된 관계` +
        `(${participatingRelationIds.join(", ")})가 있어 전역 제약조건을 확정할 수 없습니다.`;
      violations.push(
        Object.freeze({
          constraintId: spec.constraintId,
          kind: spec.kind,
          objectId: MISSING_SCOPE_ENTITY_ID,
          reason: "MISSING_OBJECT_SCOPE",
          participatingRelationIds,
          detail,
        }),
      );
      results.push(
        Object.freeze({
          constraintId: spec.constraintId,
          kind: spec.kind,
          label: spec.label,
          scopeObjectRole: spec.scopeObjectRole,
          objectId: MISSING_SCOPE_ENTITY_ID,
          status: "UNKNOWN_DEPENDENCIES",
          participatingRelationIds,
          adjustments: Object.freeze([]),
          detail,
        }),
      );
      if (spec.kind === "proRataAggregateCap") {
        for (const idx of missingScopeIndices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "unknown",
            deps: [`globalConstraint:MISSING_OBJECT_SCOPE:${spec.constraintId}`],
          });
        }
      }
    }

    // HIGH-2: Any participant missing `objectBindings[scopeObjectRole]` could land in ANY sibling objectId
    // bucket once its binding is supplied, so every bucket MUST conservatively enter Open World!
    const hasMissingScopeAny = missingScopeIndices.length > 0 || missingScopeMayRelationIds.length > 0;

    for (const [objectId, { mustIndices: indices, mayIndices }] of byObject.entries()) {
      const openWorld = objectScopeCompleteness?.[objectId] === "open" || hasMissingScopeAny;
      const participatingRelationIds = dedupRelationIds(baselineEffects, indices);
      const undecidedRelationIds = Object.freeze([
        ...new Set(mayIndices.map((idx) => possibleBaselineEffects[idx]!.relationId)),
      ]);

      if (spec.kind === "exclusivityMutex") {
        if (!Number.isSafeInteger(spec.maxActive) || spec.maxActive < 1) {
          const detail = `${spec.label} (${objectId}): 유효하지 않은 maxActive(${String(spec.maxActive)}) 설정`;
          violations.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              objectId,
              reason: "INVALID_VALUE",
              participatingRelationIds,
              detail,
            }),
          );
          results.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              label: spec.label,
              scopeObjectRole: spec.scopeObjectRole,
              objectId,
              status: "ERROR",
              participatingRelationIds,
              adjustments: Object.freeze([]),
              detail,
            }),
          );
          continue;
        }
        if (indices.length > spec.maxActive) {
          const detail =
            `${spec.label} (${objectId}): 최대 ${spec.maxActive}개 허용이나 ${indices.length}개 규범이 동시 활성화됨 ` +
            `(${indices.map((i) => `${baselineEffects[i]!.relationId}/${baselineEffects[i]!.ruleId}`).join(", ")})`;
          violations.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              objectId,
              reason: "EXCLUSIVITY_VIOLATED",
              participatingRelationIds,
              detail,
            }),
          );
          results.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              label: spec.label,
              scopeObjectRole: spec.scopeObjectRole,
              objectId,
              status: "EXCLUSIVITY_VIOLATED",
              participatingRelationIds,
              ...(undecidedRelationIds.length > 0 ? { undecidedRelationIds } : {}),
              ...(openWorld ? { openWorld } : {}),
              adjustments: Object.freeze([]),
              detail,
            }),
          );
        } else if (openWorld || indices.length + mayIndices.length > spec.maxActive) {
          const detail = openWorld
            ? `${spec.label} (${objectId}): 열린 세계(openWorld) 하에서 미확인 경쟁 규범 존재 가능 (${indices.length} 확정 / 최대 ${spec.maxActive})`
            : `${spec.label} (${objectId}): 확정 ${indices.length}개 + 미확정 ${mayIndices.length}개(${undecidedRelationIds.join(", ")})로 최대 ${spec.maxActive}개 충족 여부 미확정`;
          results.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              label: spec.label,
              scopeObjectRole: spec.scopeObjectRole,
              objectId,
              status: "INTERVAL_BOUNDED",
              participatingRelationIds,
              ...(undecidedRelationIds.length > 0 ? { undecidedRelationIds } : {}),
              ...(openWorld ? { openWorld } : {}),
              adjustments: Object.freeze([]),
              detail,
            }),
          );
        } else {
          results.push(
            Object.freeze({
              constraintId: spec.constraintId,
              kind: spec.kind,
              label: spec.label,
              scopeObjectRole: spec.scopeObjectRole,
              objectId,
              status: "SATISFIED",
              participatingRelationIds,
              ...(undecidedRelationIds.length > 0 ? { undecidedRelationIds } : {}),
              adjustments: Object.freeze([]),
              detail: `${spec.label} (${objectId}): ${indices.length}/${spec.maxActive} 충족`,
            }),
          );
        }
        continue;
      }

      // kind === "proRataAggregateCap"
      const mustAmountApprox: ApproxResult<ApproxInt>[] = [];
      const exactAmounts: number[] = [];
      let allMustAmountsExact = true;
      const mustCapApproxList: ApproxResult<ApproxInt>[] = [];
      const exactCaps: number[] = [];
      const invalidReasons: string[] = [];
      let hasNegative = false;

      for (const idx of indices) {
        const eff = baselineEffects[idx]!;
        const amtCls = classifyNonNegativeSafeInt(
          eff.computedValues[spec.amountOutputKey],
          `${eff.relationId}:${spec.amountOutputKey}`,
        );
        if (amtCls.kind === "valid") {
          exactAmounts.push(amtCls.value);
          mustAmountApprox.push(approxOk(approxIntExact(BigInt(amtCls.value))));
        } else if (amtCls.kind === "interval") {
          allMustAmountsExact = false;
          mustAmountApprox.push(
            amtCls.canErr
              ? approxMayErr(amtCls.interval, amtCls.errReasons)
              : approxOk(amtCls.interval),
          );
        } else if (amtCls.kind === "unknown") {
          // Round 2 HIGH-2: Keep unknown `must` claims inside the unified AFT interval lattice
          // (`[0n, +∞)` + `canErr: true`) instead of aborting to `UNKNOWN_DEPENDENCIES` and erasing sibling intervals!
          allMustAmountsExact = false;
          mustAmountApprox.push(
            approxMayErr(
              approxIntInterval(0n, null),
              amtCls.deps.map((d) => `POSSIBLE_ERROR_FROM_UNKNOWN:${d}`),
            ),
          );
        } else if (amtCls.kind === "negative") {
          hasNegative = true;
        } else {
          invalidReasons.push(amtCls.reason);
        }

        const capCls = evalCapForEffect(spec, eff);
        if (capCls.kind === "valid") {
          exactCaps.push(capCls.value);
          mustCapApproxList.push(approxOk(approxIntExact(BigInt(capCls.value))));
        } else if (capCls.kind === "interval") {
          mustCapApproxList.push(
            capCls.canErr
              ? approxMayErr(capCls.interval, capCls.errReasons)
              : approxOk(capCls.interval),
          );
        } else if (capCls.kind === "unknown") {
          // Round 2 HIGH-2: Feed unknown `must` caps into unified AFT interval cap evaluation!
          mustCapApproxList.push(
            approxMayErr(
              approxIntInterval(0n, null),
              capCls.deps.map((d) => `POSSIBLE_CAP_ERROR_FROM_UNKNOWN:${d}`),
            ),
          );
        } else if (capCls.kind === "negative") {
          hasNegative = true;
        } else {
          invalidReasons.push(capCls.reason);
        }
      }

      // When ONLY undecided (`may`) participants exist on this object (no `must` participants),
      // evaluate cap from `may` participants so interval bounds are still accurately reported.
      const mayCapApproxList: ApproxResult<ApproxInt>[] = [];
      const mayParticipantInputs: Array<{
        readonly eff: InstantiatedRuleEffect;
        readonly input: ProRataParticipantInput;
      }> = [];
      for (const mIdx of mayIndices) {
        const eff = possibleBaselineEffects[mIdx]!;
        const amtCls = classifyNonNegativeSafeInt(
          eff.computedValues[spec.amountOutputKey],
          `${eff.relationId}:${spec.amountOutputKey}`,
        );
        let claimApprox: ApproxResult<ApproxInt>;
        if (amtCls.kind === "valid") {
          claimApprox = approxOk(approxIntExact(BigInt(amtCls.value)));
        } else if (amtCls.kind === "interval") {
          claimApprox = amtCls.canErr
            ? approxMayErr(amtCls.interval, amtCls.errReasons)
            : approxOk(amtCls.interval);
        } else if (amtCls.kind === "unknown") {
          // HIGH-1: v0.6 ValueEvalResult "unknown" may refine to error or negative -> MUST set `canErr = true`!
          claimApprox = approxMayErr(
            approxIntInterval(0n, null),
            amtCls.deps.map((d) => `POSSIBLE_ERROR_FROM_UNKNOWN:${d}`),
          );
        } else if (amtCls.kind === "negative") {
          claimApprox = approxDefinitelyErr([`NEGATIVE_CLAIM:${eff.relationId}`]);
        } else {
          claimApprox = approxDefinitelyErr([amtCls.reason]);
        }
        mayParticipantInputs.push({
          eff,
          input: {
            id: `${eff.relationId}/${eff.ruleId}`,
            membership: "may",
            claim: claimApprox,
          },
        });
        const mCapCls = evalCapForEffect(spec, eff);
        if (mCapCls.kind === "valid") {
          mayCapApproxList.push(approxOk(approxIntExact(BigInt(mCapCls.value))));
        } else if (mCapCls.kind === "interval") {
          mayCapApproxList.push(
            mCapCls.canErr
              ? approxMayErr(mCapCls.interval, mCapCls.errReasons)
              : approxOk(mCapCls.interval),
          );
        } else if (mCapCls.kind === "unknown") {
          // HIGH-1: unknown cap may refine to error or negative -> MUST set `canErr = true`!
          mayCapApproxList.push(
            approxMayErr(
              approxIntInterval(0n, null),
              mCapCls.deps.map((d) => `POSSIBLE_CAP_ERROR_FROM_UNKNOWN:${d}`),
            ),
          );
        } else if (mCapCls.kind === "negative") {
          mayCapApproxList.push(approxDefinitelyErr([`NEGATIVE_CAP:${eff.relationId}`]));
        } else {
          mayCapApproxList.push(approxDefinitelyErr([mCapCls.reason]));
        }
      }

      if (hasNegative) {
        const detail = `${spec.label} (${objectId}): 음수 배분액 또는 음수 공동 상한으로 비례배분 불가`;
        for (const idx of indices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "error",
            errors: [`GLOBAL_CONSTRAINT_NEGATIVE:${spec.constraintId}`],
          });
        }
        violations.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            objectId,
            reason: "NEGATIVE_VALUE",
            participatingRelationIds,
            detail,
          }),
        );
        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "ERROR",
            participatingRelationIds,
            adjustments: Object.freeze([]),
            detail,
          }),
        );
        continue;
      }

      if (invalidReasons.length > 0) {
        const dedupErrors = [...new Set(invalidReasons)].sort();
        const detail = `${spec.label} (${objectId}): 유효하지 않은 수치 또는 비정수/오류 값(${dedupErrors.join(", ")})으로 비례배분 불가`;
        for (const idx of indices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "error",
            errors: [`GLOBAL_CONSTRAINT_INVALID_VALUE:${spec.constraintId}`, ...dedupErrors],
          });
        }
        violations.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            objectId,
            reason: "INVALID_VALUE",
            participatingRelationIds,
            detail,
          }),
        );
        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "ERROR",
            participatingRelationIds,
            adjustments: Object.freeze([]),
            detail,
          }),
        );
        continue;
      }

      const aggMode = spec.capAggregation ?? "requireEqual";
      const distinctExactCaps = [...new Set(exactCaps)].sort((a, b) => a - b);
      const mustCapBase: ApproxResult<ApproxInt> | null =
        mustCapApproxList.length === 0
          ? null
          : aggMode === "requireEqual"
            ? intersectRequireEqualCaps(mustCapApproxList)
            : mustCapApproxList.reduce((acc, cur) => approxIntMin(acc, cur));

      if (
        aggMode === "requireEqual" &&
        (distinctExactCaps.length > 1 || (mustCapBase !== null && mustCapBase.val === null))
      ) {
        const detail =
          distinctExactCaps.length > 1
            ? `${spec.label} (${objectId}): 동일 목적물(${objectId})에 대해 참여 관계 간 상한 불일치 ` +
              `(${distinctExactCaps.join(" vs ")})`
            : `${spec.label} (${objectId}): 동일 목적물(${objectId})에 대해 참여 관계 간 상한 구간 불일치`;
        for (const idx of indices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "unknown",
            deps: [`globalConstraint:CAP_DISAGREEMENT:${spec.constraintId}`],
          });
        }
        violations.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            objectId,
            reason: "CAP_DISAGREEMENT",
            participatingRelationIds,
            detail,
          }),
        );
        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "CAP_DISAGREEMENT",
            participatingRelationIds,
            adjustments: Object.freeze([]),
            detail,
          }),
        );
        continue;
      }

      // Build unified AFT cap interval across `must` (and `may` if only `may` exist or `min` mode)
      let capApprox: ApproxResult<ApproxInt>;
      let effectiveCapNum: number | undefined;
      if (mustCapBase !== null && mustCapBase.val !== null) {
        let capLo: bigint | null = mustCapBase.val.lo;
        const capHi: bigint | null = mustCapBase.val.hi;
        let capCanErr = mustCapBase.canErr;
        const capErrReasons: string[] = [...(mustCapBase.errReasons ?? [])];
        const baseIsExact = approxIntIsExact(mustCapBase.val);

        for (const mc of mayCapApproxList) {
          if (aggMode === "requireEqual") {
            if (
              mc.val === null ||
              !baseIsExact ||
              !approxIntIsExact(mc.val) ||
              mc.val.lo !== mustCapBase.val.lo
            ) {
              capCanErr = true;
              capErrReasons.push("POSSIBLE_CAP_DISAGREEMENT");
            }
            if (mc.canErr) {
              capCanErr = true;
              if (mc.errReasons) capErrReasons.push(...mc.errReasons);
            }
          } else {
            // Round 2 HIGH-3: `min` cap aggregation — `mc.val.lo === null` (`-∞`) MUST lower `capLo` to `null`!
            if (mc.val !== null) {
              if (mc.val.lo === null) {
                capLo = null;
              } else if (capLo !== null && mc.val.lo < capLo) {
                capLo = mc.val.lo;
              }
            } else {
              capCanErr = true;
            }
            if (mc.canErr) {
              capCanErr = true;
              if (mc.errReasons) capErrReasons.push(...mc.errReasons);
            }
          }
        }
        const capInterval = approxIntInterval(capLo, capHi);
        capApprox = capCanErr
          ? Object.freeze({ val: capInterval, canErr: true, errReasons: Object.freeze([...new Set(capErrReasons)].sort()) })
          : approxOk(capInterval);
        if (approxIntIsExact(capInterval) && capInterval.lo! <= MAX_SAFE_BIGINT) {
          effectiveCapNum = Number(capInterval.lo!);
        }
      } else if (mayCapApproxList.length > 0) {
        if (aggMode === "requireEqual") {
          // `may`-only participants: convex hull of valid caps preserving unbounded `lo = null` (`-∞`)!
          let hullLo: bigint | null = null;
          let hullHi: bigint | null = null;
          let hasAnyValid = false;
          let hasUnboundedLo = false;
          let hasUnboundedHi = false;
          let mayCapCanErr = false;
          const mayCapReasons: string[] = [];
          const exactVals = new Set<bigint>();
          let nonExactCount = 0;
          for (const mc of mayCapApproxList) {
            if (mc.canErr) {
              mayCapCanErr = true;
              if (mc.errReasons) mayCapReasons.push(...mc.errReasons);
            }
            if (mc.val === null) {
              mayCapCanErr = true;
              continue;
            }
            hasAnyValid = true;
            if (mc.val.lo === null) {
              hasUnboundedLo = true;
            } else if (!hasUnboundedLo) {
              hullLo = hullLo === null || mc.val.lo < hullLo ? mc.val.lo : hullLo;
            }
            if (mc.val.hi === null) {
              hasUnboundedHi = true;
            } else if (!hasUnboundedHi) {
              hullHi = hullHi === null || mc.val.hi > hullHi ? mc.val.hi : hullHi;
            }
            if (approxIntIsExact(mc.val)) {
              exactVals.add(mc.val.lo!);
            } else {
              nonExactCount++;
            }
          }
          if (exactVals.size > 1 || (mayCapApproxList.length > 1 && nonExactCount > 0)) {
            mayCapCanErr = true;
            mayCapReasons.push("POSSIBLE_CAP_DISAGREEMENT");
          }
          const val = hasAnyValid
            ? approxIntInterval(hasUnboundedLo ? null : hullLo, hasUnboundedHi ? null : hullHi)
            : null;
          const dedup = mayCapReasons.length > 0 ? Object.freeze([...new Set(mayCapReasons)].sort()) : undefined;
          capApprox = Object.freeze(dedup ? { val, canErr: mayCapCanErr, errReasons: dedup } : { val, canErr: mayCapCanErr });
        } else {
          // MEDIUM-1 + Round 2 HIGH-3: `may`-only `min` cap hull preserving unbounded `lo = null` (`-∞`)!
          let hullLo: bigint | null = null;
          let hullHi: bigint | null = null;
          let hasAnyValid = false;
          let hasUnboundedLo = false;
          let hasUnboundedHi = false;
          let mayCapCanErr = false;
          const mayCapReasons: string[] = [];
          for (const mc of mayCapApproxList) {
            if (mc.canErr) {
              mayCapCanErr = true;
              if (mc.errReasons) mayCapReasons.push(...mc.errReasons);
            }
            if (mc.val === null) {
              mayCapCanErr = true;
              continue;
            }
            hasAnyValid = true;
            if (mc.val.lo === null) {
              hasUnboundedLo = true;
            } else if (!hasUnboundedLo) {
              hullLo = hullLo === null || mc.val.lo < hullLo ? mc.val.lo : hullLo;
            }
            if (mc.val.hi === null) {
              hasUnboundedHi = true;
            } else if (!hasUnboundedHi) {
              hullHi = hullHi === null || mc.val.hi > hullHi ? mc.val.hi : hullHi;
            }
          }
          const val = hasAnyValid
            ? approxIntInterval(hasUnboundedLo ? null : hullLo, hasUnboundedHi ? null : hullHi)
            : null;
          const dedup = mayCapReasons.length > 0 ? Object.freeze([...new Set(mayCapReasons)].sort()) : undefined;
          capApprox = Object.freeze(dedup ? { val, canErr: mayCapCanErr, errReasons: dedup } : { val, canErr: mayCapCanErr });
        }
        if (capApprox.val !== null && approxIntIsExact(capApprox.val) && capApprox.val.lo! <= MAX_SAFE_BIGINT) {
          effectiveCapNum = Number(capApprox.val.lo!);
        }
      } else {
        capApprox = approxOk(approxIntInterval(0n, null));
      }

      // Single Source of Truth: execute Lean-verified `evalProRataInterval` over `(must, may, openWorld)`!
      const proRataInputs: ProRataParticipantInput[] = [
        ...indices.map((idx, k) => ({
          id: `${baselineEffects[idx]!.relationId}/${baselineEffects[idx]!.ruleId}`,
          membership: "must" as const,
          claim: mustAmountApprox[k]!,
        })),
        ...mayParticipantInputs.map((m) => m.input),
      ];

      // MEDIUM-2: When there are 0 `must` participants and no global `capConstant`, cap is derived purely
      // from `may` realizations, so the empty realization P = ∅ still yields allocation 0 (not definitelyErr).
      const capRequiredWhenEmpty = indices.length > 0 || spec.capConstant !== undefined;
      const intervalOutcome = evalProRataInterval(proRataInputs, capApprox, openWorld, capRequiredWhenEmpty);

      // Check whether ANY uncertainty (non-exact interval, non-exact/unbounded cap, or `canErr`)
      const mustBounds = intervalOutcome.bounds.slice(0, indices.length);
      const hasIntervalUncertainty =
        indices.length === 0 ||
        !allMustAmountsExact ||
        effectiveCapNum === undefined ||
        mustBounds.some(
          (b) => b.allocation.val === null || !approxIntIsExact(b.allocation.val) || b.allocation.canErr,
        );

      if (hasIntervalUncertainty) {
        const intervalBounds: GlobalConstraintIntervalBound[] = [
          ...indices.map((idx, k) =>
            Object.freeze({
              relationId: baselineEffects[idx]!.relationId,
              ruleId: baselineEffects[idx]!.ruleId,
              outputKey: spec.amountOutputKey,
              membership: "must" as const,
              allocation: mustBounds[k]!.allocation,
            }),
          ),
          ...mayParticipantInputs.map((m, k) =>
            Object.freeze({
              relationId: m.eff.relationId,
              ruleId: m.eff.ruleId,
              outputKey: spec.amountOutputKey,
              membership: "may" as const,
              allocation: intervalOutcome.bounds[indices.length + k]!.allocation,
            }),
          ),
        ];

        const possibleErrorSet = new Set<string>();
        for (const b of intervalBounds) {
          if (b.allocation.canErr && b.allocation.errReasons) {
            for (const r of b.allocation.errReasons) possibleErrorSet.add(r);
          }
        }
        const possibleErrors =
          possibleErrorSet.size > 0 ? Object.freeze([...possibleErrorSet].sort()) : undefined;

        const uncertaintyDep = openWorld
          ? `globalConstraint:OPEN_WORLD:${spec.constraintId}`
          : `globalConstraint:INTERVAL_BOUNDED:${spec.constraintId}`;

        for (let k = 0; k < indices.length; k++) {
          const idx = indices[k]!;
          const allocRes = mustBounds[k]!.allocation;
          if (allocRes.val === null) {
            recordOutcome(idx, spec.amountOutputKey, {
              kind: "error",
              errors: [`GLOBAL_CONSTRAINT_INTERVAL_ERROR:${spec.constraintId}`, ...(allocRes.errReasons ?? [])],
            });
          } else if (approxIntIsExact(allocRes.val) && !allocRes.canErr && allocRes.val.lo! <= MAX_SAFE_BIGINT) {
            recordOutcome(idx, spec.amountOutputKey, { kind: "known", value: Number(allocRes.val.lo!) });
          } else {
            recordOutcome(idx, spec.amountOutputKey, {
              kind: "interval",
              lo: allocRes.val.lo ?? 0n,
              hi: allocRes.val.hi,
              ...(allocRes.canErr ? { mayErr: true } : {}),
              ...(allocRes.errReasons && allocRes.errReasons.length > 0 ? { errReasons: allocRes.errReasons } : {}),
              deps: [uncertaintyDep, ...undecidedRelationIds.map((r) => `undecidedRelation:${r}`)],
            });
          }
        }

        const detail = openWorld
          ? `${spec.label} (${objectId}): 열린 세계(openWorld) 하에서 미확인 임차인 존재 가능 → AFT 구간 배분 산출`
          : `${spec.label} (${objectId}): 미확정 참여 관계(${undecidedRelationIds.join(", ")}) 존재로 배분액 조기 확정 보류 → AFT 구간 배분 산출`;

        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "INTERVAL_BOUNDED",
            participatingRelationIds,
            ...(undecidedRelationIds.length > 0 ? { undecidedRelationIds } : {}),
            ...(openWorld ? { openWorld } : {}),
            ...(effectiveCapNum !== undefined ? { effectiveCap: effectiveCapNum } : {}),
            adjustments: Object.freeze([]),
            intervalBounds: Object.freeze(intervalBounds),
            ...(possibleErrors ? { possibleErrors } : {}),
            ...(intervalOutcome.mustAllocLoSum !== null ? { mustAllocLoSum: intervalOutcome.mustAllocLoSum } : {}),
            detail,
          }),
        );
        continue;
      }

      // Exact singleton resolution for every `must` participant!
      const effectiveCap = effectiveCapNum!;
      const effectiveCapBig = BigInt(effectiveCap);
      let rawSumBig = 0n;
      for (const a of exactAmounts) rawSumBig += BigInt(a);

      if (rawSumBig > MAX_SAFE_BIGINT) {
        const detail = `${spec.label} (${objectId}): 합산 배분액(${rawSumBig.toString()})이 안전 정수 범위를 초과했습니다.`;
        for (const idx of indices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "error",
            errors: [`GLOBAL_CONSTRAINT_OVERFLOW:${spec.constraintId}`],
          });
        }
        violations.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            objectId,
            reason: "INVALID_VALUE",
            participatingRelationIds,
            detail,
          }),
        );
        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "ERROR",
            participatingRelationIds,
            adjustments: Object.freeze([]),
            detail,
          }),
        );
        continue;
      }

      const rawSum = Number(rawSumBig);

      if (rawSumBig <= effectiveCapBig) {
        results.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            label: spec.label,
            scopeObjectRole: spec.scopeObjectRole,
            objectId,
            status: "SATISFIED",
            participatingRelationIds,
            ...(undecidedRelationIds.length > 0 ? { undecidedRelationIds } : {}),
            rawSum,
            effectiveCap,
            adjustedSum: rawSum,
            adjustments: Object.freeze([]),
            detail: `${spec.label} (${objectId}): 합계 ${rawSum.toLocaleString("en-US")} <= 상한 ${effectiveCap.toLocaleString("en-US")} (조정 불필요)`,
          }),
        );
        continue;
      }

      // Exact BigInt floor pro-rata reduction sourced directly from `evalProRataInterval` (SSOT)
      const adjustments: GlobalConstraintAdjustment[] = [];
      let adjustedSumBig = 0n;
      for (let k = 0; k < indices.length; k++) {
        const idx = indices[k]!;
        const eff = baselineEffects[idx]!;
        const origInt = exactAmounts[k]!;
        const adjustedBig = mustBounds[k]!.allocation.val!.lo!;
        if (adjustedBig < 0n || adjustedBig > MAX_SAFE_BIGINT) {
          throw new Error(`Pro-rata adjusted value out of safe integer range: ${adjustedBig.toString()}`);
        }
        const adjusted = Number(adjustedBig);
        adjustedSumBig += adjustedBig;
        recordOutcome(idx, spec.amountOutputKey, { kind: "known", value: adjusted });
        adjustments.push(
          Object.freeze({
            relationId: eff.relationId,
            ruleId: eff.ruleId,
            outputKey: spec.amountOutputKey,
            originalValue: origInt,
            adjustedValue: adjusted,
          }),
        );
      }

      const adjustedSum = Number(adjustedSumBig);
      results.push(
        Object.freeze({
          constraintId: spec.constraintId,
          kind: spec.kind,
          label: spec.label,
          scopeObjectRole: spec.scopeObjectRole,
          objectId,
          status: "PRO_RATA_REDUCED",
          participatingRelationIds,
          rawSum,
          effectiveCap,
          adjustedSum,
          adjustments: Object.freeze(adjustments),
          detail:
            `${spec.label} (${objectId}): 합계 ${rawSum.toLocaleString("en-US")} > 상한 ${effectiveCap.toLocaleString("en-US")} → ` +
            `BigInt 절사 비례배분 적용(조정 합계 ${adjustedSum.toLocaleString("en-US")})`,
        }),
      );
    }
  }

  // Apply merged commutative lattice outcomes onto baseline effects in one final pass
  const postEffects = [...baselineEffects];
  const outputsByEffectIdx = new Map<number, Record<string, ComputedValueResult>>();
  for (const entry of pendingOutcomes.values()) {
    const cur = postEffects[entry.idx]!;
    const prevVal = cur.computedValues[entry.outputKey];
    if (!prevVal) continue;
    let map = outputsByEffectIdx.get(entry.idx);
    if (!map) {
      map = { ...cur.computedValues };
      outputsByEffectIdx.set(entry.idx, map);
    }
    const oc = entry.outcome;
    if (oc.kind === "error") {
      map[entry.outputKey] = Object.freeze<ComputedValueResult>({
        label: prevVal.label,
        unit: prevVal.unit,
        status: "error",
        value: null,
        matchedTableRecordIds: prevVal.matchedTableRecordIds,
        unknownDependencies: Object.freeze([]),
        error: oc.errors.join("; "),
      });
    } else if (oc.kind === "unknown") {
      map[entry.outputKey] = Object.freeze<ComputedValueResult>({
        label: prevVal.label,
        unit: prevVal.unit,
        status: "unknown",
        value: null,
        matchedTableRecordIds: prevVal.matchedTableRecordIds,
        unknownDependencies: Object.freeze(oc.deps),
      });
    } else if (oc.kind === "interval") {
      map[entry.outputKey] = Object.freeze<ComputedValueResult>({
        label: prevVal.label,
        unit: prevVal.unit,
        status: "unknown",
        value: null,
        interval: approxIntInterval(oc.lo, oc.hi),
        ...(oc.mayErr ? { canErr: true } : {}),
        ...(oc.errReasons && oc.errReasons.length > 0 ? { possibleErrors: Object.freeze(oc.errReasons) } : {}),
        matchedTableRecordIds: prevVal.matchedTableRecordIds,
        unknownDependencies: Object.freeze(oc.deps),
      });
    } else {
      map[entry.outputKey] = Object.freeze<ComputedValueResult>({
        label: prevVal.label,
        unit: prevVal.unit,
        status: "known",
        value: oc.value,
        matchedTableRecordIds: prevVal.matchedTableRecordIds,
        unknownDependencies: Object.freeze([]),
      });
    }
  }
  for (const [idx, nextComputed] of outputsByEffectIdx.entries()) {
    postEffects[idx] = Object.freeze({
      ...postEffects[idx]!,
      computedValues: Object.freeze(nextComputed),
    });
  }

  return Object.freeze({
    effects: Object.freeze(postEffects),
    results: Object.freeze(results),
    violations: Object.freeze(violations),
  });
}
