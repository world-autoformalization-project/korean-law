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
  evalValueExpr,
  type BiTemporalTable,
  type EntityId,
  type EventTimeline,
  type FactMap,
  type GlobalConstraintSpec,
  type HolidayPredicate,
  type NormDependency,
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

export interface GlobalConstraintResult {
  readonly constraintId: string;
  readonly kind: GlobalConstraintSpec["kind"];
  readonly label: string;
  readonly scopeObjectRole: string;
  readonly objectId: EntityId;
  readonly status:
    | "SATISFIED"
    | "PRO_RATA_REDUCED"
    | "CAP_DISAGREEMENT"
    | "UNKNOWN_DEPENDENCIES"
    | "EXCLUSIVITY_VIOLATED"
    | "ERROR";
  readonly participatingRelationIds: ReadonlyArray<string>;
  readonly rawSum?: number;
  readonly effectiveCap?: number;
  readonly adjustedSum?: number;
  readonly adjustments: ReadonlyArray<GlobalConstraintAdjustment>;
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
 *   `error` dominates `unknown`, which dominates `known`; `known(a) ⊓ known(b) = known(min(a, b))`.
 */
type OutputOutcome =
  | { readonly kind: "error"; readonly errors: ReadonlyArray<string> }
  | { readonly kind: "unknown"; readonly deps: ReadonlyArray<string> }
  | { readonly kind: "known"; readonly value: number };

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
  return { kind: "known", value: Math.min(prev.value, next.value) };
}

type NumericClassification =
  | { readonly kind: "valid"; readonly value: number }
  | { readonly kind: "negative"; readonly value: number }
  | { readonly kind: "invalid"; readonly reason: string }
  | { readonly kind: "unknown"; readonly deps: ReadonlyArray<string> };

/**
 * Single canonical classifier enforcing strict integer discipline (zero silent `Math.trunc`,
 * zero `NaN`/`Infinity` crashes, explicit error vs unknown separation).
 */
function classifyNonNegativeSafeInt(
  res: {
    readonly status: "known" | "unknown" | "error";
    readonly value: number | null;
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
    return {
      kind: "unknown",
      deps: res.unknownDependencies.length > 0 ? res.unknownDependencies : [missingDepKey],
    };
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
  const { specs, baselineEffects, relationContexts, tables, isHoliday } = input;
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

  for (const spec of specs) {
    const targetRuleSet = new Set(spec.targetRuleIds);
    const byObject = new Map<EntityId, number[]>();
    const missingScopeIndices: number[] = [];

    for (let i = 0; i < baselineEffects.length; i++) {
      const eff = baselineEffects[i]!;
      if (!targetRuleSet.has(eff.ruleId)) continue;
      const objId = eff.objectBindings[spec.scopeObjectRole];
      if (!objId || objId.trim().length === 0) {
        missingScopeIndices.push(i);
        continue;
      }
      const bucket = byObject.get(objId);
      if (bucket) bucket.push(i);
      else byObject.set(objId, [i]);
    }

    // Fail-closed: active target rules missing `objectBindings[scopeObjectRole]` can NEVER bypass constraints!
    if (missingScopeIndices.length > 0) {
      const participatingRelationIds = dedupRelationIds(baselineEffects, missingScopeIndices);
      const detail =
        `${spec.label}: 대상 규칙 활성 효과 중 목적물 바인딩('${spec.scopeObjectRole}')이 누락된 관계` +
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

    for (const [objectId, indices] of byObject.entries()) {
      const participatingRelationIds = dedupRelationIds(baselineEffects, indices);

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
              adjustments: Object.freeze([]),
              detail: `${spec.label} (${objectId}): ${indices.length}/${spec.maxActive} 충족`,
            }),
          );
        }
        continue;
      }

      // kind === "proRataAggregateCap"
      const amounts: number[] = [];
      const caps: number[] = [];
      const unknownDeps: string[] = [];
      const invalidReasons: string[] = [];
      let hasNegative = false;

      const absorbClassification = (
        cls: NumericClassification,
        sink: number[],
      ): void => {
        switch (cls.kind) {
          case "valid":
            sink.push(cls.value);
            return;
          case "negative":
            hasNegative = true;
            return;
          case "invalid":
            invalidReasons.push(cls.reason);
            return;
          case "unknown":
            unknownDeps.push(...cls.deps);
            return;
        }
      };

      for (const idx of indices) {
        const eff = baselineEffects[idx]!;
        const amtCls = classifyNonNegativeSafeInt(
          eff.computedValues[spec.amountOutputKey],
          `${eff.relationId}:${spec.amountOutputKey}`,
        );
        absorbClassification(amtCls, amounts);

        let capCls: NumericClassification;
        if (spec.capOutputKey !== undefined) {
          capCls = classifyNonNegativeSafeInt(
            eff.computedValues[spec.capOutputKey],
            `${eff.relationId}:${spec.capOutputKey}`,
          );
        } else if (spec.capExpr !== undefined) {
          const relCtx = relationContexts.get(eff.relationId);
          if (!relCtx) {
            capCls = { kind: "unknown", deps: [`missingRelationContext:${eff.relationId}`] };
          } else {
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
            capCls = classifyNonNegativeSafeInt(capRes, `${eff.relationId}:capExpr:${spec.constraintId}`);
          }
        } else if (spec.capConstant !== undefined) {
          capCls = classifyNonNegativeSafeInt(
            { status: "known", value: spec.capConstant, unknownDependencies: [] },
            `capConstant:${spec.constraintId}`,
          );
        } else {
          capCls = { kind: "unknown", deps: [`missingCapSpec:${spec.constraintId}`] };
        }
        absorbClassification(capCls, caps);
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

      if (unknownDeps.length > 0) {
        const dedupDeps = [...new Set(unknownDeps)].sort();
        const detail = `${spec.label} (${objectId}): 미확인 배분액/상한 의존성(${dedupDeps.join(", ")})으로 공동 상한 확정 불가`;
        for (const idx of indices) {
          recordOutcome(idx, spec.amountOutputKey, {
            kind: "unknown",
            deps: [`globalConstraint:UNKNOWN:${spec.constraintId}`, ...dedupDeps],
          });
        }
        violations.push(
          Object.freeze({
            constraintId: spec.constraintId,
            kind: spec.kind,
            objectId,
            reason: "UNKNOWN_DEPENDENCIES",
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
            status: "UNKNOWN_DEPENDENCIES",
            participatingRelationIds,
            adjustments: Object.freeze([]),
            detail,
          }),
        );
        continue;
      }

      // Every element in `amounts` and `caps` is guaranteed to be a non-negative safe integer!
      const aggMode = spec.capAggregation ?? "requireEqual";
      const distinctCaps = [...new Set(caps)].sort((a, b) => a - b);
      if (aggMode === "requireEqual" && distinctCaps.length > 1) {
        const detail =
          `${spec.label} (${objectId}): 동일 목적물(${objectId})에 대해 참여 관계 간 상한 불일치 ` +
          `(${distinctCaps.join(" vs ")})`;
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

      const effectiveCap = distinctCaps[0]!;
      const effectiveCapBig = BigInt(effectiveCap);
      let rawSumBig = 0n;
      for (const a of amounts) rawSumBig += BigInt(a);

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
            rawSum,
            effectiveCap,
            adjustedSum: rawSum,
            adjustments: Object.freeze([]),
            detail: `${spec.label} (${objectId}): 합계 ${rawSum.toLocaleString("en-US")} <= 상한 ${effectiveCap.toLocaleString("en-US")} (조정 불필요)`,
          }),
        );
        continue;
      }

      // Exact BigInt floor pro-rata reduction: floor((alloc_i * effectiveCap) / rawSum)
      // Since rawSumBig > effectiveCapBig >= 0n, division by zero is impossible and adjustedSumBig <= effectiveCapBig <= MAX_SAFE_BIGINT.
      const adjustments: GlobalConstraintAdjustment[] = [];
      let adjustedSumBig = 0n;
      for (let k = 0; k < indices.length; k++) {
        const idx = indices[k]!;
        const eff = baselineEffects[idx]!;
        const origInt = amounts[k]!;
        const adjustedBig = (BigInt(origInt) * effectiveCapBig) / rawSumBig;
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
