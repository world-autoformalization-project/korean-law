/**
 * Application Service: 3-Valued Van Gelder Alternating Fixed-Point (Well-Founded Semantics)
 * over the 4-Component Product Lattice (A, P, C, E), Interval-Monotonic `preActivation` &
 * `postActivation` Modification, & Parity-Exact Component-Indexed Tarjan SCC Analyzer (v0.6).
 *
 * Pure Application Layer: ZERO I/O.
 *
 * Mathematical guarantees (see `docs/semantics/well-founded-semantics.md`):
 *   1. Omitted preconditions (`pre_adj === "unknown"`) place rule B into `UNDECIDED` (NEVER `OUT`),
 *      so `C := NOT ruleEffective(B)` also stays `UNDECIDED` (`EPISTEMICALLY_UNDECIDED`).
 *   2. Typed `NormDependency` (`normValid`, `conditionsSatisfied`, `procedurallyEstablished`,
 *      `normAccepted`, `legalEffectObtained`) preserves monotonicity across `(A, P, C, E)`.
 *   3. Knaster–Tarski interval duality (`∀ M ∈ [cur, U]` in Γ_L(U) with `cur ⊆ U`, and
 *      `∃ M ∈ [L, cur]` in Γ_U(L)) guarantees strict monotonicity in `cur`, anti-monotonicity in
 *      `negState`, and $L_X^* \subseteq U_X^*$ for ALL $X \in \{A, P, C, E\}$.
 *   4. Component-indexed Tarjan SCC + parity-doubled BFS on $(R \times \{C,P,A,E\}) \times \{0,1\}$
 *      cleanly distinguishes `ODD_CYCLE_UNDECIDED`, `WELL_FOUNDED_UNDECIDED`, and
 *      `EPISTEMICALLY_UNDECIDED` without conflating `P` and `A` or missing `normValid` self-cycles.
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
  approxIntExact,
  approxIntMax,
  approxIntMin,
  approxMayErr,
  approxOk,
  canonicalJudgmentKey,
  collectConditionValueExprJudgmentRefs,
  collectJudgmentOccurrences,
  collectRuleEffectiveOccurrences,
  collectValueExprJudgmentRefs,
  collectValueExprRuleEffectiveOccurrences,
  conclusionSpecToKey,
  evalConditionExprSplitPolarityDetailed,
  evalValueExpr,
  evaluateRuleBaseParameters,
  getConditionEvalApprox,
  isCanonicalInputPresent,
  joinApproxInt,
  judgmentKeyMatchesRebut,
  juralPositionKey,
  projectApproxToValueEvalResult,
  type ApproxBool,
  type ApproxInt,
  type ApproxResult,
  type ConditionExpr,
  type EvalConditionOptions,
  type FactMap,
  type InvalidationScope,
  type JudgmentConclusionSpec,
  type JudgmentKey,
  type JudgmentResolver,
  type LegalValidity,
  type NormDependency,
  type OverrideEdge,
  type QuantitativeOutputModification,
  type RuleEffectiveOccurrence,
  type RuleEffectiveResolver,
  type SlotAssignment3,
  type SlotInputMap,
  type StatutoryRule,
  type StatutorySlot,
  type StipulatedJudgmentInput,
  type Truth3,
  type ValueEvalResult,
  type ValueExpr,
} from "../domain/index.ts";

export type ConvergenceStatus =
  | "CONVERGED"
  | "EPISTEMICALLY_UNDECIDED"
  | "WELL_FOUNDED_UNDECIDED"
  | "ODD_CYCLE_UNDECIDED";

export interface SignedDependencyEdge {
  readonly from: string;
  readonly to: string;
  readonly kind: "ruleEffective" | "override" | "preModify" | "postModify";
  readonly sign: "pos" | "neg";
}

export interface PreparedRuleContext {
  readonly rule: StatutoryRule;
  readonly rawFacts: FactMap;
  readonly rawSlotInputs: SlotInputMap;
  readonly proponentActor: string;
  readonly slotsById: ReadonlyMap<string, StatutorySlot>;
  readonly burdenAssignment: SlotAssignment3;
}

export interface ActiveModifierAttachment {
  readonly modifierRule: StatutoryRule;
  readonly edge: OverrideEdge;
  readonly label: string;
}

export interface QuantitativeModificationConflict {
  readonly targetRuleId: string;
  readonly key: string;
  readonly modifierAId: string;
  readonly modifierBId: string;
  readonly detail: string;
}

export interface PreActivationConflict {
  readonly targetRuleId: string;
  readonly paramKey: string;
  readonly modifierAId: string;
  readonly modifierBId: string;
  readonly detail: string;
}

export interface WellFoundedResolution {
  readonly inSet: ReadonlySet<string>;
  readonly outSet: ReadonlySet<string>;
  readonly undecidedSet: ReadonlySet<string>;
  readonly defeatedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly invalidatedIds: ReadonlySet<string>;
  readonly invalidationScopes: ReadonlyMap<string, ReadonlyArray<InvalidationScope>>;
  readonly modifiedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly activeModifiers: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): Active (`IN`) modifiers targeting `UNDECIDED` rules so `possibleBaselineEffects` preserves post-mod bounds */
  readonly activeModifiersForUndecided: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): `UNDECIDED` (`may`) modifiers targeting `IN` or `UNDECIDED` rules */
  readonly undecidedModifiersByRule: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.6: Active (`IN`) `preActivation` guard/parameter modifiers targeting ANY rule (incl. blocked/OUT rules) */
  readonly activePreModifiers: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.6: Per-rule 5-dimension `NormDependency` truths from converged `(A, P, C, E)` bounds */
  readonly ruleDependencyTruths: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.6: Resolved parameter values (incorporating active `preActivation.parameterMods`) per rule */
  readonly resolvedParametersByRule: ReadonlyMap<string, Readonly<Record<string, ValueEvalResult>>>;
  /** v0.6: Equal-priority conflicting `preActivation.parameterMods` detected during WFS */
  readonly preActivationConflictsByRule: ReadonlyMap<string, ReadonlyArray<PreActivationConflict>>;
  readonly isStratified: boolean;
  readonly convergenceStatus: ConvergenceStatus;
  /** v0.6: Minimal odd-parity negative cycles (admit 0 stable models) */
  readonly oddNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  /** v0.6: Minimal even-parity negative cycles (e.g., mutual defeat `A <-> B`) */
  readonly evenNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  /** v0.6: Undecided rules inside or downstream of a negative cycle (vs purely epistemic missing-fact rules) */
  readonly cycleAffectedRuleIds: ReadonlySet<string>;
  /** Backward-compatible aliases pointing to `oddNegativeCycles` / `evenNegativeCycles` */
  readonly oscillatingCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly undecidedCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly iterations: number;
}

type LatticeComponent = "C" | "P" | "A" | "E";

interface ProductState {
  readonly A: ReadonlySet<string>; // normAccepted
  readonly P: ReadonlySet<string>; // procedurallyEstablished
  readonly C: ReadonlySet<string>; // conditionsSatisfied (pure K3)
  readonly E: ReadonlySet<string>; // legalEffectObtained
}

function emptyProductState(): ProductState {
  return { A: new Set(), P: new Set(), C: new Set(), E: new Set() };
}

function setsEqual(a: ReadonlySet<string>, b: ReadonlySet<string>): boolean {
  if (a.size !== b.size) return false;
  for (const x of a) {
    if (!b.has(x)) return false;
  }
  return true;
}

function productStatesEqual(a: ProductState, b: ProductState): boolean {
  return (
    setsEqual(a.A, b.A) &&
    setsEqual(a.P, b.P) &&
    setsEqual(a.C, b.C) &&
    setsEqual(a.E, b.E)
  );
}

/** Shared canonical modifier priority comparator: NormRank desc -> effectiveFrom desc -> ruleId asc. */
export function compareAttachmentPriority(a: ActiveModifierAttachment, b: ActiveModifierAttachment): number {
  const rankDiff = NORM_RANK_LEVEL[b.modifierRule.rank] - NORM_RANK_LEVEL[a.modifierRule.rank];
  if (rankDiff !== 0) return rankDiff;
  if (b.modifierRule.source.effectiveFrom !== a.modifierRule.source.effectiveFrom) {
    return b.modifierRule.source.effectiveFrom.localeCompare(a.modifierRule.source.effectiveFrom);
  }
  return a.modifierRule.id.localeCompare(b.modifierRule.id);
}

/** Shared canonical modifier priority equality predicate (same NormRank & effectiveFrom). */
export function sameAttachmentPriority(a: ActiveModifierAttachment, b: ActiveModifierAttachment): boolean {
  return (
    NORM_RANK_LEVEL[a.modifierRule.rank] === NORM_RANK_LEVEL[b.modifierRule.rank] &&
    a.modifierRule.source.effectiveFrom === b.modifierRule.source.effectiveFrom
  );
}

/** Structural equality for `LegalValidity | null` used by both WFS and `applyRuleModifications`. */
export function areValiditiesStructurallyEqual(
  a: LegalValidity | null,
  b: LegalValidity | null,
): boolean {
  if (a === b) return true;
  if (!a || !b || a.kind !== b.kind) return false;
  switch (a.kind) {
    case "valid":
      return true;
    case "notInvalidated":
      return b.kind === "notInvalidated" && a.byRuleId === b.byRuleId && (a.note ?? null) === (b.note ?? null);
    case "void":
      return b.kind === "void" && a.reason === b.reason;
    case "unenforceable":
      return b.kind === "unenforceable" && a.reason === b.reason;
    case "voidable":
      return (
        b.kind === "voidable" &&
        a.holder === b.holder &&
        (a.deadlineRule ?? null) === (b.deadlineRule ?? null)
      );
    case "pendingVoid":
      return b.kind === "pendingVoid" && a.cureCondition === b.cureCondition;
    case "relativeValid":
      return (
        b.kind === "relativeValid" &&
        a.interPartesValid === b.interPartesValid &&
        a.opposableToThirdParty === b.opposableToThirdParty
      );
  }
}

/**
 * Shared priority-safe quantitative modification evaluator used identically by:
 *   1. `preActivation.parameterMods` inside WFS (`conflictPrefix = "paramConflict"`), and
 *   2. `postActivation.quantitativeMods` in both WFS `legalEffectObtained` and `applyRuleModifications` (`conflictPrefix = "quantConflict"`).
 *
 * Guarantees:
 *   - Higher-priority `replace` CANNOT be clobbered by a lower-priority `unknown`/`error` `replace`.
 *   - Conflicting equal-priority `replace` modifiers set the output to `status: "unknown"` and emit a conflict record.
 */
export function applyQuantitativeModificationsToMap(
  targetRuleId: string,
  baseMap: Readonly<Record<string, ValueEvalResult>>,
  sortedAttachments: ReadonlyArray<ActiveModifierAttachment>,
  extractMods: (att: ActiveModifierAttachment) => ReadonlyArray<QuantitativeOutputModification>,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  evalOpts: EvalConditionOptions,
  conflictPrefix: "paramConflict" | "quantConflict",
): {
  readonly values: Readonly<Record<string, ValueEvalResult>>;
  readonly conflicts: ReadonlyArray<QuantitativeModificationConflict>;
} {
  const out: Record<string, ValueEvalResult> = { ...baseMap };
  const conflicts: QuantitativeModificationConflict[] = [];
  const replaceLockedKeys = new Set<string>();

  // Group attachments by priority tier `(NormRank, effectiveFrom)` descending so every intra-tier
  // combination (replace, capMin, floorMax) is 100% commutative & invariant under modifierRule.id permutation!
  const tiers: ActiveModifierAttachment[][] = [];
  for (const att of sortedAttachments) {
    const lastTier = tiers[tiers.length - 1];
    if (lastTier && sameAttachmentPriority(lastTier[0]!, att)) {
      lastTier.push(att);
    } else {
      tiers.push([att]);
    }
  }

  const evalMod = (mod: QuantitativeOutputModification): ValueEvalResult | null => {
    if (mod.expr) {
      return evalValueExpr(mod.expr, {
        facts,
        timeline: evalOpts.timeline,
        tables: evalOpts.tables,
        slotAssignment,
        isHoliday: evalOpts.isHoliday,
        effectiveRuleIds: evalOpts.effectiveRuleIds,
        undecidedRuleIds: evalOpts.undecidedRuleIds,
        ruleDependencyTruths: evalOpts.ruleDependencyTruths,
        judgmentTruths: evalOpts.judgmentTruths,
        actValidityTruths: evalOpts.actValidityTruths,
        resolvedParameters: evalOpts.resolvedParameters,
      });
    }
    if (mod.constantValue !== undefined) {
      return {
        status: "known",
        ok: true,
        value: mod.constantValue,
        matchedTableRecordIds: [],
        unknownDependencies: [],
        ...(Number.isSafeInteger(mod.constantValue)
          ? { approx: approxOk(approxIntExact(mod.constantValue)) }
          : {}),
      };
    }
    return null;
  };

  // Phase A: Process ALL `replace` modifiers across priority tiers first (highest-priority tier wins & locks key).
  // Phase B: Process ALL `capMin` / `floorMax` modifiers across priority tiers (highest tier bounds dominate lower tiers,
  //          so a lower-rank `replace` or `capMin`/`floorMax` can NEVER bypass a higher-rank constitutional bound!).
  const tierEntriesByKey = tiers.map((tier) => {
    const byKey = new Map<
      string,
      Array<{ readonly att: ActiveModifierAttachment; readonly mod: QuantitativeOutputModification }>
    >();
    for (const att of tier) {
      for (const mod of extractMods(att)) {
        if (!(mod.outputKey in out)) continue;
        const list = byKey.get(mod.outputKey);
        if (list) list.push({ att, mod });
        else byKey.set(mod.outputKey, [{ att, mod }]);
      }
    }
    return byKey;
  });

  const joinApproxIntRes = (
    a: ApproxResult<ApproxInt>,
    b: ApproxResult<ApproxInt>,
  ): ApproxResult<ApproxInt> => {
    const val = joinApproxInt(a.val, b.val);
    const reasons = [...new Set([...(a.errReasons ?? []), ...(b.errReasons ?? [])])].sort();
    return Object.freeze({
      val,
      canErr: a.canErr || b.canErr,
      ...(reasons.length > 0 ? { errReasons: Object.freeze(reasons) } : {}),
    });
  };

  const toConservativeApproxInt = (res: ValueEvalResult): ApproxResult<ApproxInt> | null => {
    if (res.approx) return res.approx;
    if (res.status === "error") return approxDefinitelyErr([res.error ?? "VALUE_EXPR_ERROR"]);
    if (res.status === "known" && res.value !== null) {
      return Number.isSafeInteger(res.value) ? approxOk(approxIntExact(res.value)) : null;
    }
    return approxMayErr(
      APPROX_INT_TOP,
      res.unknownDependencies.length > 0 ? res.unknownDependencies : ["UNKNOWN_MODIFIER_VALUE"],
    );
  };

  // Phase A across all tiers (highest priority first)
  for (const tierByKey of tierEntriesByKey) {
    for (const [outputKey, entries] of tierByKey.entries()) {
      if (replaceLockedKeys.has(outputKey)) continue;
      const replaceEntries = entries.filter((e) => e.mod.strategy === "replace");
      if (replaceEntries.length === 0) continue;

      const knownReplaces: Array<{ att: ActiveModifierAttachment; result: ValueEvalResult }> = [];
      const evaluatedReplaces: ValueEvalResult[] = [];
      let errorResult: ValueEvalResult | null = null;
      const unknownDeps: string[] = [];
      const matchedRecs: string[] = [];
      let sawUnknown = false;

      for (const e of replaceEntries) {
        const res = evalMod(e.mod);
        if (!res) continue;
        evaluatedReplaces.push(res);
        matchedRecs.push(...res.matchedTableRecordIds);
        if (res.status === "error") {
          if (!errorResult) errorResult = res;
        } else if (res.status === "known" && res.value !== null) {
          knownReplaces.push({ att: e.att, result: res });
        } else {
          sawUnknown = true;
          unknownDeps.push(...res.unknownDependencies);
        }
      }

      if (!errorResult && knownReplaces.length === 0 && !sawUnknown) continue;
      replaceLockedKeys.add(outputKey);

      if (errorResult) {
        out[outputKey] = errorResult;
        continue;
      }

      // Check deterministic disagreement among concrete `known` replaces in the same tier
      let replaceConflicted = false;
      if (knownReplaces.length >= 2) {
        const first = knownReplaces[0]!;
        for (let i = 1; i < knownReplaces.length; i++) {
          const curRep = knownReplaces[i]!;
          if (curRep.result.value !== first.result.value) {
            conflicts.push(
              Object.freeze({
                targetRuleId,
                key: outputKey,
                modifierAId: first.att.modifierRule.id,
                modifierBId: curRep.att.modifierRule.id,
                detail: `동일 우선순위 ${conflictPrefix === "paramConflict" ? "preActivation parameterMod" : "postActivation quantitativeMod"} '${outputKey}' 충돌 (${String(first.result.value)} vs ${String(curRep.result.value)})`,
              }),
            );
            replaceConflicted = true;
          }
        }
      }

      const foldEvaluatedApproxs = (): ApproxResult<ApproxInt> | undefined => {
        let acc: ApproxResult<ApproxInt> | undefined;
        for (const r of evaluatedReplaces) {
          const ar = toConservativeApproxInt(r);
          if (!ar) return undefined;
          acc = acc ? joinApproxIntRes(acc, ar) : ar;
        }
        return acc;
      };

      if (replaceConflicted) {
        const joinedApprox = foldEvaluatedApproxs();
        out[outputKey] = {
          status: "unknown",
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          unknownDependencies: [`${conflictPrefix}:${outputKey}`],
          ...(joinedApprox ? { approx: joinedApprox } : {}),
        };
      } else if (sawUnknown) {
        // Genuine unknown replace(s) without known disagreement -> preserve exact AFT `.approx` & `canErr`!
        const joinedApprox = foldEvaluatedApproxs();
        const dedupDeps = [...new Set(unknownDeps)];
        out[outputKey] = {
          status: "unknown",
          ok: false,
          value: null,
          matchedTableRecordIds: [...new Set(matchedRecs)],
          unknownDependencies: dedupDeps,
          ...(joinedApprox ? { approx: joinedApprox } : {}),
        };
      } else {
        out[outputKey] = knownReplaces[0]!.result;
      }
    }
  }

  // Phase B across all tiers (highest priority first): higher-tier bounds strictly constrain lower-tier bounds!
  // Uses exact AFT `ApproxResult<ApproxInt>` interval algebra (`approxIntMin` / `approxIntMax`) so unknown &
  // `mayErr` modifiers NEVER drop `canErr`, interval precision, or higher-tier constitutional bounds!
  const effectiveCapByKey = new Map<string, number>();
  const effectiveFloorByKey = new Map<string, number>();
  const effectiveCapApproxByKey = new Map<string, ApproxResult<ApproxInt>>();
  const effectiveFloorApproxByKey = new Map<string, ApproxResult<ApproxInt>>();
  const phaseBUnknownDepsByKey = new Map<string, string[]>();
  const phaseBMatchedRecsByKey = new Map<string, string[]>();
  const phaseBFloatUnknownByKey = new Set<string>();
  const phaseBHasFloatBoundByKey = new Set<string>();
  const phaseBLockedKeys = new Set<string>();

  for (const tierByKey of tierEntriesByKey) {
    for (const [outputKey, entries] of tierByKey.entries()) {
      if (phaseBLockedKeys.has(outputKey)) continue;
      const boundEntries = entries.filter(
        (e) => e.mod.strategy === "capMin" || e.mod.strategy === "floorMax",
      );
      if (boundEntries.length === 0) continue;

      let minCap: { value: number; att: ActiveModifierAttachment } | null = null;
      let maxFloor: { value: number; att: ActiveModifierAttachment } | null = null;
      let firstCapAtt: ActiveModifierAttachment | null = null;
      let firstFloorAtt: ActiveModifierAttachment | null = null;
      let tierCapApprox: ApproxResult<ApproxInt> | null = null;
      let tierFloorApprox: ApproxResult<ApproxInt> | null = null;
      let tierErrorRes: ValueEvalResult | null = null;
      const tierDeps: string[] = [];
      const tierRecs: string[] = [];

      for (const e of boundEntries) {
        const res = evalMod(e.mod);
        if (!res) continue;
        tierRecs.push(...res.matchedTableRecordIds);
        if (e.mod.strategy === "capMin" && !firstCapAtt) firstCapAtt = e.att;
        if (e.mod.strategy === "floorMax" && !firstFloorAtt) firstFloorAtt = e.att;
        if (res.status === "error") {
          if (!tierErrorRes) tierErrorRes = res;
          continue;
        }
        if (res.status !== "known" || res.value === null) {
          tierDeps.push(...res.unknownDependencies);
          if (!res.approx) {
            phaseBFloatUnknownByKey.add(outputKey);
          }
        } else if (e.mod.strategy === "capMin") {
          if (!minCap || res.value < minCap.value) minCap = { value: res.value, att: e.att };
        } else {
          if (!maxFloor || res.value > maxFloor.value) maxFloor = { value: res.value, att: e.att };
        }
        const ar = toConservativeApproxInt(res);
        if (ar) {
          if (e.mod.strategy === "capMin") {
            tierCapApprox = tierCapApprox ? approxIntMin(tierCapApprox, ar) : ar;
          } else {
            tierFloorApprox = tierFloorApprox ? approxIntMax(tierFloorApprox, ar) : ar;
          }
        } else {
          phaseBHasFloatBoundByKey.add(outputKey);
        }
      }

      const cur = out[outputKey]!;
      if (tierErrorRes) {
        phaseBLockedKeys.add(outputKey);
        out[outputKey] = {
          status: "error",
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          unknownDependencies: [...new Set([...cur.unknownDependencies, ...tierDeps])],
          ...(tierErrorRes.error ? { error: tierErrorRes.error } : {}),
          approx: tierErrorRes.approx ?? approxDefinitelyErr([tierErrorRes.error ?? "VALUE_EXPR_ERROR"]),
        };
        continue;
      }

      const definiteScalarConflict = Boolean(minCap && maxFloor && maxFloor.value > minCap.value);
      const definiteIntervalConflict = Boolean(
        tierFloorApprox?.val &&
          tierCapApprox?.val &&
          tierFloorApprox.val.lo !== null &&
          tierCapApprox.val.hi !== null &&
          tierFloorApprox.val.lo > tierCapApprox.val.hi,
      );
      if (definiteScalarConflict || definiteIntervalConflict) {
        phaseBLockedKeys.add(outputKey);
        const floorAtt = maxFloor?.att ?? firstFloorAtt!;
        const capAtt = minCap?.att ?? firstCapAtt!;
        const floorDesc = maxFloor
          ? String(maxFloor.value)
          : `[${String(tierFloorApprox?.val?.lo ?? "-∞")},${String(tierFloorApprox?.val?.hi ?? "+∞")}]`;
        const capDesc = minCap
          ? String(minCap.value)
          : `[${String(tierCapApprox?.val?.lo ?? "-∞")},${String(tierCapApprox?.val?.hi ?? "+∞")}]`;
        conflicts.push(
          Object.freeze({
            targetRuleId,
            key: outputKey,
            modifierAId: floorAtt.modifierRule.id,
            modifierBId: capAtt.modifierRule.id,
            detail: `동일 우선순위 floorMax(${floorDesc}) > capMin(${capDesc}) 충돌 ('${outputKey}')`,
          }),
        );
        const conflictDep = `${conflictPrefix}:${outputKey}`;
        out[outputKey] = {
          status: "unknown",
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          unknownDependencies: [conflictDep],
          approx: approxMayErr(APPROX_INT_TOP, [conflictDep]),
        };
        continue;
      }

      // Precision-monotonic possible same-tier conflict: if some concrete refinement `w ∈ γ(state)`
      // can satisfy `floorMax > capMin`, widen monotonically to `mayErr(TOP)` so no `"true" -> "unknown"` flip can occur!
      const hasCapInTier = minCap !== null || tierCapApprox !== null;
      const hasFloorInTier = maxFloor !== null || tierFloorApprox !== null;
      const possibleIntervalConflict =
        hasCapInTier &&
        hasFloorInTier &&
        (tierCapApprox !== null && tierFloorApprox !== null
          ? tierCapApprox.val === null ||
            tierFloorApprox.val === null ||
            tierFloorApprox.val.hi === null ||
            tierCapApprox.val.lo === null ||
            tierFloorApprox.val.hi > tierCapApprox.val.lo
          : !(minCap !== null && maxFloor !== null && maxFloor.value <= minCap.value));
      if (possibleIntervalConflict) {
        phaseBLockedKeys.add(outputKey);
        const deps = [...new Set([...cur.unknownDependencies, ...tierDeps, `${conflictPrefix}:${outputKey}`])];
        out[outputKey] = {
          status: "unknown",
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          unknownDependencies: deps,
          approx: approxMayErr(APPROX_INT_TOP, deps),
        };
        continue;
      }

      if (tierDeps.length > 0) {
        const prevDeps = phaseBUnknownDepsByKey.get(outputKey) ?? [];
        phaseBUnknownDepsByKey.set(outputKey, [...prevDeps, ...tierDeps]);
      }
      if (tierRecs.length > 0) {
        const prevRecs = phaseBMatchedRecsByKey.get(outputKey) ?? [];
        phaseBMatchedRecsByKey.set(outputKey, [...prevRecs, ...tierRecs]);
      }

      // Clamp this tier's numeric bounds inside higher-priority tiers' already-established `[higherFloor, higherCap]`
      const higherFloor = effectiveFloorByKey.get(outputKey);
      const higherCap = effectiveCapByKey.get(outputKey);
      if (minCap) {
        const clampedCap = higherFloor !== undefined ? Math.max(minCap.value, higherFloor) : minCap.value;
        const nextCap = higherCap !== undefined ? Math.min(higherCap, clampedCap) : clampedCap;
        effectiveCapByKey.set(outputKey, nextCap);
      }
      if (maxFloor) {
        const clampedFloor = higherCap !== undefined ? Math.min(maxFloor.value, higherCap) : maxFloor.value;
        const nextFloor = higherFloor !== undefined ? Math.max(higherFloor, clampedFloor) : clampedFloor;
        effectiveFloorByKey.set(outputKey, nextFloor);
      }

      // Clamp this tier's AFT interval bounds inside higher-priority tiers' `[higherFloorApprox, higherCapApprox]`
      const higherFloorApprox = effectiveFloorApproxByKey.get(outputKey);
      const higherCapApprox = effectiveCapApproxByKey.get(outputKey);
      if (tierCapApprox) {
        const clampedCapA = higherFloorApprox ? approxIntMax(tierCapApprox, higherFloorApprox) : tierCapApprox;
        const nextCapA = higherCapApprox ? approxIntMin(higherCapApprox, clampedCapA) : clampedCapA;
        effectiveCapApproxByKey.set(outputKey, nextCapA);
      }
      if (tierFloorApprox) {
        const clampedFloorA = higherCapApprox ? approxIntMin(tierFloorApprox, higherCapApprox) : tierFloorApprox;
        const nextFloorA = higherFloorApprox ? approxIntMax(higherFloorApprox, clampedFloorA) : clampedFloorA;
        effectiveFloorApproxByKey.set(outputKey, nextFloorA);
      }
    }
  }

  // Apply final hierarchical `[effectiveFloor, effectiveCap]` clamp onto each output (preserving exact AFT `.approx` & `canErr`)
  for (const outputKey of Object.keys(out)) {
    if (phaseBLockedKeys.has(outputKey)) continue;
    const cur = out[outputKey]!;
    const capApprox = effectiveCapApproxByKey.get(outputKey);
    const flrApprox = effectiveFloorApproxByKey.get(outputKey);
    const cap = effectiveCapByKey.get(outputKey);
    const flr = effectiveFloorByKey.get(outputKey);
    const extraDeps = phaseBUnknownDepsByKey.get(outputKey) ?? [];
    const extraRecs = phaseBMatchedRecsByKey.get(outputKey) ?? [];

    if (capApprox === undefined && flrApprox === undefined && cap === undefined && flr === undefined) {
      continue;
    }

    if (cur.approx && !phaseBFloatUnknownByKey.has(outputKey) && !phaseBHasFloatBoundByKey.has(outputKey)) {
      let nextApprox = cur.approx;
      if (capApprox) nextApprox = approxIntMin(nextApprox, capApprox);
      if (flrApprox) nextApprox = approxIntMax(nextApprox, flrApprox);
      out[outputKey] = projectApproxToValueEvalResult({
        approx: nextApprox,
        matchedTableRecordIds: [...new Set([...cur.matchedTableRecordIds, ...extraRecs])],
        unknownDependencies: [...new Set([...cur.unknownDependencies, ...extraDeps])],
        ...(nextApprox.canErr && nextApprox.errReasons?.[0] ? { error: nextApprox.errReasons[0] } : {}),
        hasFloat: false,
      });
      continue;
    }

    // Float fallback path (when base value or any bound is non-integer float)
    if (cur.status === "error") continue;
    if (phaseBFloatUnknownByKey.has(outputKey) || extraDeps.length > 0) {
      out[outputKey] = {
        status: "unknown",
        ok: false,
        value: null,
        matchedTableRecordIds: [],
        unknownDependencies: [...new Set([...cur.unknownDependencies, ...extraDeps])],
      };
      continue;
    }
    if (cur.status === "known" && cur.value !== null) {
      let nextVal = cur.value;
      if (cap !== undefined) nextVal = Math.min(nextVal, cap);
      if (flr !== undefined) nextVal = Math.max(nextVal, flr);
      const nextApprox = Number.isSafeInteger(nextVal) ? approxOk(approxIntExact(nextVal)) : undefined;
      out[outputKey] = {
        status: "known",
        ok: true,
        value: nextVal,
        matchedTableRecordIds: [...new Set([...cur.matchedTableRecordIds, ...extraRecs])],
        unknownDependencies: [],
        ...(nextApprox ? { approx: nextApprox } : {}),
      };
    } else {
      out[outputKey] = {
        status: "unknown",
        ok: false,
        value: null,
        matchedTableRecordIds: [],
        unknownDependencies: [...new Set([...cur.unknownDependencies, ...extraDeps])],
      };
    }
  }

  return { values: Object.freeze(out), conflicts: Object.freeze(conflicts) };
}

export interface PostActivationConflictSummary {
  readonly effectiveValidity: LegalValidity | null;
  readonly hasValidityConflict: boolean;
  readonly hasActionConflict: boolean;
  readonly conflictedActionFields: ReadonlySet<string>;
}

/**
 * Inspects sorted active `postActivation` modifiers for unified highest-priority-wins
 * `validityOverride` and equal-priority `actionPatch` / `validityOverride` conflicts.
 */
export function analyzePostActivationValidityAndActionConflicts(
  targetRule: StatutoryRule,
  sortedPostMods: ReadonlyArray<ActiveModifierAttachment>,
): PostActivationConflictSummary {
  let effectiveValidity: LegalValidity | null = targetRule.validityEffect;
  let validityWinner: { att: ActiveModifierAttachment; value: LegalValidity | null } | undefined;
  let hasValidityConflict = false;

  const actionFieldWinners = new Map<string, { att: ActiveModifierAttachment; value: unknown }>();
  const conflictedActionFields = new Set<string>();

  const recordActionField = (field: string, val: unknown, att: ActiveModifierAttachment): void => {
    const prev = actionFieldWinners.get(field);
    if (!prev) {
      actionFieldWinners.set(field, { att, value: val });
    } else if (sameAttachmentPriority(prev.att, att) && prev.value !== val) {
      conflictedActionFields.add(field);
    }
  };

  for (const att of sortedPostMods) {
    const mod = att.edge.modification;
    if (!mod) continue;
    const post = mod.postActivation;
    const actionPatch = post?.actionPatch ?? mod.actionPatch;
    if (actionPatch) {
      if (actionPatch.actionId !== undefined) recordActionField("actionId", actionPatch.actionId, att);
      if (actionPatch.polarity !== undefined) recordActionField("polarity", actionPatch.polarity, att);
      if (actionPatch.verb !== undefined) recordActionField("verb", actionPatch.verb, att);
      if (actionPatch.object !== undefined) recordActionField("object", actionPatch.object, att);
      if (actionPatch.label !== undefined) recordActionField("label", actionPatch.label, att);
      if (actionPatch.qualifiersPatch) {
        for (const [k, v] of Object.entries(actionPatch.qualifiersPatch)) {
          recordActionField(`qualifiers.${k}`, v, att);
        }
      }
    }

    const valOv = post?.validityOverride !== undefined ? post.validityOverride : mod.validityOverride;
    if (valOv !== undefined) {
      if (!validityWinner) {
        effectiveValidity = valOv;
        validityWinner = { att, value: valOv };
      } else if (
        sameAttachmentPriority(validityWinner.att, att) &&
        !areValiditiesStructurallyEqual(validityWinner.value, valOv)
      ) {
        hasValidityConflict = true;
      }
    }
  }

  return {
    effectiveValidity: hasValidityConflict ? targetRule.validityEffect : effectiveValidity,
    hasValidityConflict,
    hasActionConflict: conflictedActionFields.size > 0,
    conflictedActionFields,
  };
}

/** Standard Tarjan's Strongly Connected Components algorithm in $O(|V| + |E|)$. */
function tarjanSCC(
  nodes: ReadonlyArray<string>,
  edges: ReadonlyArray<SignedDependencyEdge>,
): ReadonlyArray<ReadonlyArray<string>> {
  const adj = new Map<string, string[]>();
  for (const n of nodes) adj.set(n, []);
  for (const e of edges) {
    if (adj.has(e.from) && adj.has(e.to)) {
      adj.get(e.from)!.push(e.to);
    }
  }

  let index = 0;
  const indices = new Map<string, number>();
  const lowlink = new Map<string, number>();
  const onStack = new Set<string>();
  const stack: string[] = [];
  const sccs: string[][] = [];

  const strongConnect = (v: string): void => {
    indices.set(v, index);
    lowlink.set(v, index);
    index++;
    stack.push(v);
    onStack.add(v);

    for (const w of adj.get(v) ?? []) {
      if (!indices.has(w)) {
        strongConnect(w);
        lowlink.set(v, Math.min(lowlink.get(v)!, lowlink.get(w)!));
      } else if (onStack.has(w)) {
        lowlink.set(v, Math.min(lowlink.get(v)!, indices.get(w)!));
      }
    }

    if (lowlink.get(v) === indices.get(v)) {
      const comp: string[] = [];
      let w: string;
      do {
        w = stack.pop()!;
        onStack.delete(w);
        comp.push(w);
      } while (w !== v);
      sccs.push(comp);
    }
  };

  for (const n of nodes) {
    if (!indices.has(n)) strongConnect(n);
  }

  return sccs;
}

function canonicalizeCycle(cycle: ReadonlyArray<string>): string {
  const body = cycle.slice(0, -1);
  if (body.length === 0) return "";
  let minIdx = 0;
  for (let i = 1; i < body.length; i++) {
    if (body[i]! < body[minIdx]!) minIdx = i;
  }
  const rotated = [...body.slice(minIdx), ...body.slice(0, minIdx), body[minIdx]!];
  return rotated.join(" -> ");
}

function stripComp(vertex: string): string {
  const idx = vertex.lastIndexOf("::");
  return idx >= 0 ? vertex.slice(0, idx) : vertex;
}

function projectCycleToRuleIds(compCycle: ReadonlyArray<string>): ReadonlyArray<string> {
  const raw = compCycle.map(stripComp);
  const collapsed: string[] = [];
  for (const r of raw) {
    if (collapsed.length === 0 || collapsed[collapsed.length - 1] !== r) {
      collapsed.push(r);
    }
  }
  if (collapsed.length === 1) {
    return [collapsed[0]!, collapsed[0]!];
  }
  if (collapsed[0] !== collapsed[collapsed.length - 1]) {
    collapsed.push(collapsed[0]!);
  }
  return collapsed;
}

/**
 * Exact polynomial-time odd-parity negative cycle detection via parity-doubled BFS on $V \times \{0, 1\}$.
 * A closed walk containing an odd number of `"neg"` edges exists iff some `"neg"` edge $u \to v$
 * has an even-parity path from $v$ back to $u$.
 */
function extractMinimalOddNegativeCycles(
  sccNodes: ReadonlySet<string>,
  sccEdges: ReadonlyArray<SignedDependencyEdge>,
): ReadonlyArray<ReadonlyArray<string>> {
  const adj = new Map<string, Array<{ readonly to: string; readonly flip: number }>>();
  for (const n of sccNodes) adj.set(n, []);
  for (const e of sccEdges) {
    if (sccNodes.has(e.from) && sccNodes.has(e.to)) {
      adj.get(e.from)!.push({ to: e.to, flip: e.sign === "neg" ? 1 : 0 });
    }
  }

  const seenKeys = new Set<string>();
  const oddCycles: ReadonlyArray<string>[] = [];

  for (const e of sccEdges) {
    if (e.sign !== "neg") continue;
    if (!sccNodes.has(e.from) || !sccNodes.has(e.to)) continue;

    if (e.from === e.to) {
      const cyc = [e.from, e.from];
      const key = canonicalizeCycle(cyc);
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        oddCycles.push(cyc);
      }
      continue;
    }

    const startKey = `${e.to}|0`;
    const targetKey = `${e.from}|0`;
    const parent = new Map<string, string>();
    const nodeOfKey = new Map<string, string>([[startKey, e.to]]);
    const queue: string[] = [startKey];
    parent.set(startKey, "");
    let found = false;

    while (queue.length > 0 && !found) {
      const curKey = queue.shift()!;
      const curNode = nodeOfKey.get(curKey)!;
      const curParity = curKey.endsWith("|1") ? 1 : 0;

      for (const edge of adj.get(curNode) ?? []) {
        const nxtParity = curParity ^ edge.flip;
        const nxtKey = `${edge.to}|${nxtParity}`;
        if (parent.has(nxtKey)) continue;
        parent.set(nxtKey, curKey);
        nodeOfKey.set(nxtKey, edge.to);
        if (nxtKey === targetKey) {
          found = true;
          break;
        }
        queue.push(nxtKey);
      }
    }

    if (found) {
      const path: string[] = [];
      let cur = targetKey;
      while (cur !== "") {
        path.push(nodeOfKey.get(cur)!);
        cur = parent.get(cur) ?? "";
      }
      path.reverse();
      const cyc = [e.from, ...path];
      const key = canonicalizeCycle(cyc);
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        oddCycles.push(cyc);
      }
    }
  }

  return oddCycles;
}

/** Extracts minimal negative cycles (any parity) for even-parity negative SCC reporting. */
function extractMinimalNegativeCycles(
  sccNodes: ReadonlySet<string>,
  sccEdges: ReadonlyArray<SignedDependencyEdge>,
): ReadonlyArray<ReadonlyArray<string>> {
  const adj = new Map<string, string[]>();
  for (const n of sccNodes) adj.set(n, []);
  for (const e of sccEdges) {
    if (sccNodes.has(e.from) && sccNodes.has(e.to)) {
      adj.get(e.from)!.push(e.to);
    }
  }

  const seenKeys = new Set<string>();
  const cycles: ReadonlyArray<string>[] = [];

  for (const e of sccEdges) {
    if (e.sign !== "neg") continue;
    if (!sccNodes.has(e.from) || !sccNodes.has(e.to)) continue;

    if (e.from === e.to) {
      const cyc = [e.from, e.from];
      const key = canonicalizeCycle(cyc);
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        cycles.push(cyc);
      }
      continue;
    }

    const parent = new Map<string, string>();
    const queue: string[] = [e.to];
    parent.set(e.to, "");
    let found = false;

    while (queue.length > 0 && !found) {
      const cur = queue.shift()!;
      for (const nxt of adj.get(cur) ?? []) {
        if (parent.has(nxt)) continue;
        parent.set(nxt, cur);
        if (nxt === e.from) {
          found = true;
          break;
        }
        queue.push(nxt);
      }
    }

    if (found) {
      const path: string[] = [];
      let cur: string = e.from;
      while (cur !== "") {
        path.push(cur);
        cur = parent.get(cur) ?? "";
      }
      path.reverse();
      const cyc = [e.from, ...path];
      const key = canonicalizeCycle(cyc);
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        cycles.push(cyc);
      }
    }
  }

  return cycles;
}

/**
 * Component-indexed signed dependency graph over $V = R \times \{C, P, A, E\}$.
 * Accurately separates all 5 `NormDependency` modes (`normValid` expanded directly to invalidators,
 * `conditionsSatisfied -> C`, `procedurallyEstablished -> P`, `normAccepted -> A`, `legalEffectObtained -> E`)
 * and includes `preActivation` / `postActivation` modification dependencies.
 */
export function buildComponentSignedDependencyGraph(
  rules: ReadonlyArray<StatutoryRule>,
): {
  readonly vertices: ReadonlyArray<string>;
  readonly edges: ReadonlyArray<SignedDependencyEdge>;
} {
  const ruleIds = new Set(rules.map((r) => r.id));
  const vertices: string[] = [];
  const invalidatorsOf = new Map<string, string[]>();
  for (const r of rules) {
    vertices.push(`${r.id}::C`, `${r.id}::P`, `${r.id}::A`, `${r.id}::E`);
    invalidatorsOf.set(r.id, []);
  }
  for (const r of rules) {
    for (const ov of r.overrides) {
      if (ruleIds.has(ov.targetRuleId) && ov.kind === "invalidate") {
        invalidatorsOf.get(ov.targetRuleId)!.push(r.id);
      }
    }
  }

  // Index Judgment producers & rebutters so `op: "judgment"` participates in Tarjan SCC cycle detection
  const judgmentProducers = new Map<string, Array<{ readonly rule: StatutoryRule; readonly key: JudgmentKey }>>();
  const registerGraphProd = (rule: StatutoryRule, key: JudgmentKey): void => {
    const ck = canonicalJudgmentKey(key);
    const list = judgmentProducers.get(ck);
    if (list) {
      if (!list.some((p) => p.rule.id === rule.id)) list.push({ rule, key });
    } else {
      judgmentProducers.set(ck, [{ rule, key }]);
    }
  };
  for (const r of rules) {
    for (const spec of r.conclusions ?? []) {
      registerGraphProd(r, conclusionSpecToKey(spec));
    }
    registerGraphProd(r, juralPositionKey(r.effect));
  }

  const findGraphRebutters = (key: JudgmentKey): ReadonlyArray<StatutoryRule> => {
    const out: StatutoryRule[] = [];
    for (const r of rules) {
      const targets: JudgmentKey[] = [...(r.rebuts ?? [])];
      for (const ov of r.overrides) {
        if (ov.kind === "rebut" && ov.targetJudgmentKey) targets.push(ov.targetJudgmentKey);
      }
      if (targets.some((t) => judgmentKeyMatchesRebut(key, t))) out.push(r);
    }
    return out;
  };

  const edges: SignedDependencyEdge[] = [];
  const emitCondEdges = (
    expr: ConditionExpr | undefined,
    targetVertex: string,
    inExceptions: boolean,
  ): void => {
    if (!expr) return;
    for (const occ of collectRuleEffectiveOccurrences(expr, false)) {
      if (!ruleIds.has(occ.ruleId)) continue;
      const netNeg = inExceptions ? !occ.negated : occ.negated;
      const dep = occ.dependency ?? "normAccepted";
      if (dep === "normValid") {
        for (const invId of invalidatorsOf.get(occ.ruleId) ?? []) {
          // normValid(u) = NOT(any inv in A) -> positive read is negative in inv::A; negated read is positive in inv::A
          edges.push({
            from: `${invId}::A`,
            to: targetVertex,
            kind: "ruleEffective",
            sign: netNeg ? "pos" : "neg",
          });
        }
      } else {
        const srcComp: LatticeComponent =
          dep === "conditionsSatisfied"
            ? "C"
            : dep === "procedurallyEstablished"
              ? "P"
              : dep === "legalEffectObtained"
                ? "E"
                : "A";
        edges.push({
          from: `${occ.ruleId}::${srcComp}`,
          to: targetVertex,
          kind: "ruleEffective",
          sign: netNeg ? "neg" : "pos",
        });
      }
    }

    for (const jOcc of collectJudgmentOccurrences(expr, false)) {
      const netNeg = inExceptions ? !jOcc.negated : jOcc.negated;
      if (jOcc.key.kind === "normValid") {
        for (const invId of invalidatorsOf.get(jOcc.key.normId) ?? []) {
          edges.push({
            from: `${invId}::A`,
            to: targetVertex,
            kind: "ruleEffective",
            sign: netNeg ? "pos" : "neg",
          });
        }
        continue;
      }
      const jProducers = judgmentProducers.get(jOcc.canonicalKey) ?? [];
      for (const prod of jProducers) {
        edges.push({
          from: `${prod.rule.id}::A`,
          to: targetVertex,
          kind: "ruleEffective",
          sign: netNeg ? "neg" : "pos",
        });
      }
      for (const reb of findGraphRebutters(jOcc.key)) {
        // Rank-aware SCC filtering: a lower-rank rebutter cannot defeat any higher-rank producer
        const canRebutAny =
          jProducers.length === 0 ||
          jProducers.some((prod) => NORM_RANK_LEVEL[reb.rank] >= NORM_RANK_LEVEL[prod.rule.rank]);
        if (!canRebutAny) continue;
        edges.push({
          from: `${reb.id}::A`,
          to: targetVertex,
          kind: "override",
          sign: netNeg ? "pos" : "neg",
        });
      }
    }
  };

  const emitValueExprEdges = (
    occs: ReadonlyArray<RuleEffectiveOccurrence>,
    targetVertex: string,
  ): void => {
    for (const occ of occs) {
      if (!ruleIds.has(occ.ruleId)) continue;
      const dep = occ.dependency ?? "normAccepted";
      if (dep === "normValid") {
        for (const invId of invalidatorsOf.get(occ.ruleId) ?? []) {
          // ValueExpr.if can error on either branch -> emit conservative non-monotonic negative edge
          edges.push({ from: `${invId}::A`, to: targetVertex, kind: "ruleEffective", sign: "neg" });
        }
      } else {
        const srcComp: LatticeComponent =
          dep === "conditionsSatisfied"
            ? "C"
            : dep === "procedurallyEstablished"
              ? "P"
              : dep === "legalEffectObtained"
                ? "E"
                : "A";
        edges.push({ from: `${occ.ruleId}::${srcComp}`, to: targetVertex, kind: "ruleEffective", sign: "neg" });
      }
    }
  };

  for (const rule of rules) {
    for (const comp of ["C", "P", "A"] as const) {
      emitCondEdges(rule.preconditions, `${rule.id}::${comp}`, false);
      emitCondEdges(rule.exceptions, `${rule.id}::${comp}`, true);
    }
    edges.push({ from: `${rule.id}::A`, to: `${rule.id}::E`, kind: "ruleEffective", sign: "pos" });

    if (rule.quantitativeOutputs) {
      const qOccs: RuleEffectiveOccurrence[] = [];
      for (const spec of Object.values(rule.quantitativeOutputs)) {
        collectValueExprRuleEffectiveOccurrences(spec.expr, qOccs);
      }
      emitValueExprEdges(qOccs, `${rule.id}::E`);
    }

    for (const ov of rule.overrides) {
      if (!ruleIds.has(ov.targetRuleId)) continue;
      if (ov.kind === "modify") {
        const mod = ov.modification;
        const pre = mod?.preActivation;
        if (pre?.additionalPreconditions) {
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::A`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::C`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          emitCondEdges(pre.additionalPreconditions, `${ov.targetRuleId}::A`, false);
          emitCondEdges(pre.additionalPreconditions, `${ov.targetRuleId}::C`, false);
        }
        if (pre?.additionalExceptions) {
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::A`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::C`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          emitCondEdges(pre.additionalExceptions, `${ov.targetRuleId}::A`, true);
          emitCondEdges(pre.additionalExceptions, `${ov.targetRuleId}::C`, true);
        }
        if (pre?.parameterMods && pre.parameterMods.length > 0) {
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::A`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::C`, to: `${ov.targetRuleId}::C`, kind: "preModify", sign: "neg" });
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::E`, kind: "preModify", sign: "neg" });
        }
        const post = mod?.postActivation;
        const postQMods = [...(post?.quantitativeMods ?? []), ...(mod?.quantitativeMods ?? [])];
        const hasPost =
          post?.validityOverride !== undefined ||
          mod?.validityOverride !== undefined ||
          postQMods.length > 0 ||
          Boolean(post?.actionPatch ?? mod?.actionPatch);
        if (hasPost) {
          edges.push({ from: `${rule.id}::A`, to: `${ov.targetRuleId}::E`, kind: "postModify", sign: "neg" });
          const postQOccs: RuleEffectiveOccurrence[] = [];
          for (const qm of postQMods) collectValueExprRuleEffectiveOccurrences(qm.expr, postQOccs);
          emitValueExprEdges(postQOccs, `${ov.targetRuleId}::E`);
        }
        continue;
      }
      edges.push({
        from: `${rule.id}::A`,
        to: `${ov.targetRuleId}::A`,
        kind: "override",
        sign: "neg",
      });
    }
  }

  return { vertices, edges };
}

/** Rule-level projection of the signed dependency graph (backward-compatible helper). */
export function buildSignedDependencyGraph(
  rules: ReadonlyArray<StatutoryRule>,
): ReadonlyArray<SignedDependencyEdge> {
  const { edges } = buildComponentSignedDependencyGraph(rules);
  return edges.map((e) => ({
    from: stripComp(e.from),
    to: stripComp(e.to),
    kind: e.kind,
    sign: e.sign,
  }));
}

function resolveParametersUnderModifiers(
  rule: StatutoryRule,
  activeParamAttachments: ReadonlyArray<ActiveModifierAttachment>,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  evalOpts: EvalConditionOptions,
): {
  readonly params: Readonly<Record<string, ValueEvalResult>>;
  readonly conflicts: ReadonlyArray<PreActivationConflict>;
} {
  const baseParams = rule.parameters;
  if (!baseParams) return { params: Object.freeze({}), conflicts: Object.freeze([]) };

  const baseMap = evaluateRuleBaseParameters(baseParams, {
    facts,
    timeline: evalOpts.timeline,
    tables: evalOpts.tables,
    slotAssignment,
    isHoliday: evalOpts.isHoliday,
    effectiveRuleIds: evalOpts.effectiveRuleIds,
    undecidedRuleIds: evalOpts.undecidedRuleIds,
    ruleDependencyTruths: evalOpts.ruleDependencyTruths,
    judgmentTruths: evalOpts.judgmentTruths,
    actValidityTruths: evalOpts.actValidityTruths,
  });

  if (activeParamAttachments.length === 0) {
    return { params: baseMap, conflicts: Object.freeze([]) };
  }

  const sorted = [...activeParamAttachments].sort(compareAttachmentPriority);
  const { values, conflicts } = applyQuantitativeModificationsToMap(
    rule.id,
    baseMap,
    sorted,
    (att) => att.edge.modification?.preActivation?.parameterMods ?? [],
    facts,
    slotAssignment,
    evalOpts,
    "paramConflict",
  );

  return {
    params: values,
    conflicts: Object.freeze(
      conflicts.map((c) =>
        Object.freeze({
          targetRuleId: c.targetRuleId,
          paramKey: c.key,
          modifierAId: c.modifierAId,
          modifierBId: c.modifierBId,
          detail: c.detail,
        }),
      ),
    ),
  };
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

export interface EpistemicBoundsInput {
  readonly lowerC: ReadonlySet<string>;
  readonly upperC: ReadonlySet<string>;
}

/**
 * Defense-in-depth invariant (Gate 2 + v0.7 S2): rejects non-monotonic `ruleEffective` or `judgment`
 * inside `cmpExpr` (`ValueExpr.if`), `rule.parameters`, and `preActivation` guards/parameterMods.
 */
export function assertNoNonMonotonicValueExprRefs(rules: ReadonlyArray<StatutoryRule>): void {
  const assertNoDynamicRefInValueExpr = (
    vExpr: ValueExpr | undefined,
    ownerRuleId: string,
    contextLabel: string,
  ): void => {
    if (!vExpr) return;
    const occs = collectValueExprRuleEffectiveOccurrences(vExpr);
    if (occs.length > 0) {
      throw new Error(
        `NON_MONOTONIC_RULE_EFFECTIVE_IN_VALUE_EXPR: rule '${ownerRuleId}' embeds ruleEffective(${occs.map((o) => o.ruleId).join(", ")}) inside ${contextLabel}`,
      );
    }
    const jRefs = collectValueExprJudgmentRefs(vExpr);
    if (jRefs.size > 0) {
      throw new Error(
        `NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR: rule '${ownerRuleId}' embeds judgment(${[...jRefs].join(", ")}) inside ${contextLabel}`,
      );
    }
  };

  const assertNoRuleEffectiveInCmpExpr = (expr: ConditionExpr | undefined, ownerRuleId: string): void => {
    if (!expr) return;
    if (expr.op === "cmpExpr") {
      assertNoDynamicRefInValueExpr(expr.left, ownerRuleId, "cmpExpr");
      assertNoDynamicRefInValueExpr(expr.right, ownerRuleId, "cmpExpr");
      const jRefs = collectConditionValueExprJudgmentRefs(expr);
      if (jRefs.size > 0) {
        throw new Error(
          `NON_MONOTONIC_JUDGMENT_IN_VALUE_EXPR: rule '${ownerRuleId}' embeds judgment(${[...jRefs].join(", ")}) inside cmpExpr`,
        );
      }
    } else if (expr.op === "not") {
      assertNoRuleEffectiveInCmpExpr(expr.arg, ownerRuleId);
    } else if (expr.op === "and" || expr.op === "or") {
      for (const a of expr.args) assertNoRuleEffectiveInCmpExpr(a, ownerRuleId);
    } else if (expr.op === "guardedFallback") {
      assertNoRuleEffectiveInCmpExpr(expr.primary, ownerRuleId);
      assertNoRuleEffectiveInCmpExpr(expr.fallback, ownerRuleId);
    }
  };

  for (const r of rules) {
    assertNoRuleEffectiveInCmpExpr(r.preconditions, r.id);
    assertNoRuleEffectiveInCmpExpr(r.exceptions, r.id);
    if (r.parameters) {
      for (const [pKey, pExpr] of Object.entries(r.parameters)) {
        assertNoDynamicRefInValueExpr(pExpr, r.id, `parameters['${pKey}']`);
      }
    }
    for (const ov of r.overrides) {
      assertNoRuleEffectiveInCmpExpr(ov.modification?.preActivation?.additionalPreconditions, r.id);
      assertNoRuleEffectiveInCmpExpr(ov.modification?.preActivation?.additionalExceptions, r.id);
      for (const pm of ov.modification?.preActivation?.parameterMods ?? []) {
        assertNoDynamicRefInValueExpr(pm.expr, r.id, `preActivation.parameterMods['${pm.outputKey}']`);
      }
    }
  }
}

/**
 * Computes exact 3-valued Well-Founded Semantics via Van Gelder's Alternating Fixed-Point (AFP)
 * over the 4-component product lattice `(A, P, C, E)` with interval-monotonic `preActivation` &
 * `postActivation` modification and component-indexed parity-exact Tarjan SCC cycle classification.
 */
export function solveWellFoundedPackage(
  prepared: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions,
  stipulatedJudgments: ReadonlyArray<StipulatedJudgmentInput> = [],
  rawFacts?: FactMap,
  epistemicBounds?: EpistemicBoundsInput,
): WellFoundedResolution {
  const rules = prepared.map((p) => p.rule);
  const allIds = rules.map((r) => r.id);
  const idSet = new Set(allIds);

  assertNoNonMonotonicValueExprRefs(rules);

  const attackersOf = new Map<
    string,
    Array<{
      readonly attackerId: string;
      readonly label: string;
      readonly kind: "exclude" | "rebut" | "invalidate";
      readonly invalidationScope?: InvalidationScope;
    }>
  >();
  const invalidatorsOf = new Map<string, string[]>();
  const modifiersOf = new Map<string, Array<ActiveModifierAttachment>>();
  const preGuardModifiersOf = new Map<string, Array<ActiveModifierAttachment>>();
  const preParamModifiersOf = new Map<string, Array<ActiveModifierAttachment>>();
  const postEffectModifiersOf = new Map<string, Array<ActiveModifierAttachment>>();

  for (const id of allIds) {
    attackersOf.set(id, []);
    invalidatorsOf.set(id, []);
    modifiersOf.set(id, []);
    preGuardModifiersOf.set(id, []);
    preParamModifiersOf.set(id, []);
    postEffectModifiersOf.set(id, []);
  }

  for (const rule of rules) {
    for (const ov of rule.overrides) {
      const kind = ov.kind ?? "exclude";
      if (kind === "rebut" && ov.targetJudgmentKey) {
        // v0.7 (S2): Judgment-targeted `rebut` defeats the target Judgment conclusion regardless of targetRuleId presence
        continue;
      }
      if (!idSet.has(ov.targetRuleId)) continue;
      if (kind === "modify") {
        const att: ActiveModifierAttachment = {
          modifierRule: rule,
          edge: ov,
          label: `${rule.id}(${ov.reason}:modify)`,
        };
        modifiersOf.get(ov.targetRuleId)!.push(att);
        const mod = ov.modification;
        const pre = mod?.preActivation;
        if (pre?.additionalPreconditions || pre?.additionalExceptions) {
          preGuardModifiersOf.get(ov.targetRuleId)!.push(att);
        }
        if (pre?.parameterMods && pre.parameterMods.length > 0) {
          preParamModifiersOf.get(ov.targetRuleId)!.push(att);
        }
        const post = mod?.postActivation;
        const hasPostEffect =
          post?.validityOverride !== undefined ||
          mod?.validityOverride !== undefined ||
          (post?.quantitativeMods && post.quantitativeMods.length > 0) ||
          (mod?.quantitativeMods && mod.quantitativeMods.length > 0) ||
          Boolean(post?.actionPatch ?? mod?.actionPatch);
        if (hasPostEffect) {
          postEffectModifiersOf.get(ov.targetRuleId)!.push(att);
        }
      } else {
        attackersOf.get(ov.targetRuleId)!.push({
          attackerId: rule.id,
          label: `${rule.id}(${ov.reason}${ov.kind ? `:${ov.kind}` : ""})`,
          kind,
          ...(ov.invalidationScope ? { invalidationScope: ov.invalidationScope } : {}),
        });
        if (kind === "invalidate") {
          invalidatorsOf.get(ov.targetRuleId)!.push(rule.id);
        }
      }
    }
  }

  // v0.7 (S2): Index Typed Judgment producers, rebutters, and canonical-guarded stipulations
  const ruleByIdMap = new Map(rules.map((r) => [r.id, r]));
  const producersByCanonical = new Map<
    string,
    Array<{ readonly rule: StatutoryRule; readonly spec: JudgmentConclusionSpec; readonly key: JudgmentKey }>
  >();
  const addProd = (rule: StatutoryRule, spec: JudgmentConclusionSpec): void => {
    const key = conclusionSpecToKey(spec);
    const ck = canonicalJudgmentKey(key);
    const list = producersByCanonical.get(ck);
    if (list) {
      if (!list.some((p) => p.rule.id === rule.id && p.spec.kind === spec.kind)) {
        list.push({ rule, spec, key });
      }
    } else {
      producersByCanonical.set(ck, [{ rule, spec, key }]);
    }
  };
  for (const r of rules) {
    for (const spec of r.conclusions ?? []) addProd(r, spec);
    addProd(r, { kind: "juralPosition", position: r.effect });
  }

  const rebutTargetsByRule = new Map<string, ReadonlyArray<JudgmentKey>>();
  for (const r of rules) {
    const targets: JudgmentKey[] = [...(r.rebuts ?? [])];
    for (const ov of r.overrides) {
      if (ov.kind === "rebut" && ov.targetJudgmentKey) targets.push(ov.targetJudgmentKey);
    }
    if (targets.length > 0) rebutTargetsByRule.set(r.id, targets);
  }

  const sampleFacts: FactMap = rawFacts ?? prepared[0]?.rawFacts ?? {};
  const stipulatedByCanonical = new Map<string, ApproxBool>();
  for (const stip of stipulatedJudgments) {
    const blocked = (stip.canonicalGuardKeys ?? []).some((k) =>
      isCanonicalInputPresent(k, sampleFacts, evalOpts.timeline),
    );
    if (!blocked) {
      stipulatedByCanonical.set(canonicalJudgmentKey(stip.key), stip.value);
    }
  }

  const isRebuttedAtRankInSet = (
    key: JudgmentKey,
    minRankLevel: number,
    activeRebutterSet: ReadonlySet<string>,
  ): boolean => {
    for (const [rebId, targets] of rebutTargetsByRule.entries()) {
      if (!activeRebutterSet.has(rebId)) continue;
      const rebRule = ruleByIdMap.get(rebId);
      if (!rebRule || NORM_RANK_LEVEL[rebRule.rank] < minRankLevel) continue;
      if (targets.some((t) => judgmentKeyMatchesRebut(key, t))) return true;
    }
    return false;
  };

  // Judgments ALWAYS derive from accepted (`A`) producers and are defeated by accepted (`A`) rebutters,
  // with split-polarity stipulation semantics matching `judgment_wfs.ts` and Lean `RefEvaluator.lean` 1:1.
  const makeJudgmentResolver = (
    posState: ProductState,
    negState: ProductState,
    bound: "lower" | "upper",
  ): JudgmentResolver => {
    const posSet = posState.A;
    const negSet = negState.A;
    return (key, ck, isNeg, expectedValidityKind) => {
      const activeProducerSet = isNeg ? negSet : posSet;
      const activeRebutterSet = isNeg ? posSet : negSet;
      const isUpperForOcc = isNeg ? bound === "lower" : bound === "upper";
      const producers = producersByCanonical.get(ck) ?? [];

      const checkDerived = (filterValidityKind?: LegalValidity["kind"]): boolean =>
        producers.some((prod) => {
          if (
            filterValidityKind !== undefined &&
            (prod.spec.kind !== "actValidity" || prod.spec.validity.kind !== filterValidityKind)
          ) {
            return false;
          }
          if (!activeProducerSet.has(prod.rule.id)) return false;
          return !isRebuttedAtRankInSet(key, NORM_RANK_LEVEL[prod.rule.rank], activeRebutterSet);
        });

      if (key.kind === "normValid") {
        const existsOrDerived = idSet.has(key.normId) || checkDerived();
        if (!existsOrDerived) return { truth: "false", unknownDependencies: [] };
        const invs = invalidatorsOf.get(key.normId) ?? [];
        const valid = !invs.some((a) => activeRebutterSet.has(a));
        return { truth: valid ? "true" : "false", unknownDependencies: [] };
      }

      const stipVal = stipulatedByCanonical.get(ck);
      if (key.kind === "actValidity" && expectedValidityKind !== undefined) {
        if (stipVal === "false") {
          return { truth: "false", unknownDependencies: [] };
        }
        const derivedKind = checkDerived(expectedValidityKind);
        if (stipVal === "unknown" || stipVal === "true") {
          if (isUpperForOcc) {
            const holds = derivedKind || !isRebuttedAtRankInSet(key, 0, activeRebutterSet);
            return { truth: holds ? "true" : "false", unknownDependencies: [] };
          }
          return { truth: stipVal === "true" && derivedKind ? "true" : "false", unknownDependencies: [] };
        }
        return { truth: derivedKind ? "true" : "false", unknownDependencies: [] };
      }

      const derived = checkDerived();
      if (stipVal !== undefined) {
        const stipAllows = isUpperForOcc ? stipVal !== "false" : stipVal === "true";
        const rebuttedAt0 = isRebuttedAtRankInSet(key, 0, activeRebutterSet);
        return {
          truth: stipAllows && (!rebuttedAt0 || derived) ? "true" : "false",
          unknownDependencies: [],
        };
      }
      return { truth: derived ? "true" : "false", unknownDependencies: [] };
    };
  };

  const buildIntervalJudgmentTruths = (
    lState: ProductState,
    uState: ProductState,
  ): {
    readonly judgmentTruths: ReadonlyMap<string, Truth3>;
    readonly actValidityTruths: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
  } => {
    const judgmentTruths = new Map<string, Truth3>();
    const actValidityTruths = new Map<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>();
    const allTrackedKeys = new Map<string, JudgmentKey>();
    for (const [ck, list] of producersByCanonical.entries()) {
      if (list[0]) allTrackedKeys.set(ck, list[0].key);
    }
    for (const stip of stipulatedJudgments) {
      allTrackedKeys.set(canonicalJudgmentKey(stip.key), stip.key);
    }
    const lowerResolver = makeJudgmentResolver(lState, uState, "lower");
    const upperResolver = makeJudgmentResolver(uState, lState, "upper");
    for (const [ck, key] of allTrackedKeys.entries()) {
      const inL = lowerResolver(key, ck, false).truth === "true";
      const inU = upperResolver(key, ck, false).truth === "true";
      judgmentTruths.set(ck, inL && inU ? "true" : !inL && !inU ? "false" : "unknown");
      if (key.kind === "actValidity") {
        const mapForKey: Partial<Record<LegalValidity["kind"], Truth3>> = {};
        for (const vk of ALL_LEGAL_VALIDITY_KINDS) {
          const vkL = lowerResolver(key, ck, false, vk).truth === "true";
          const vkU = upperResolver(key, ck, false, vk).truth === "true";
          mapForKey[vk] = vkL && vkU ? "true" : !vkL && !vkU ? "false" : "unknown";
        }
        actValidityTruths.set(ck, Object.freeze(mapForKey));
      }
    }
    return { judgmentTruths, actValidityTruths };
  };

  const makeRuleResolver = (
    posState: ProductState,
    negState: ProductState,
  ): RuleEffectiveResolver => {
    return (ruleId, dep, isNeg) => {
      if (dep === "normValid") {
        if (!idSet.has(ruleId)) return { truth: "false", unknownDependencies: [] };
        const invs = invalidatorsOf.get(ruleId) ?? [];
        const valid = isNeg
          ? !invs.some((a) => posState.A.has(a))
          : !invs.some((a) => negState.A.has(a));
        return { truth: valid ? "true" : "false", unknownDependencies: [] };
      }
      const posSet =
        dep === "conditionsSatisfied"
          ? posState.C
          : dep === "procedurallyEstablished"
            ? posState.P
            : dep === "legalEffectObtained"
              ? posState.E
              : posState.A;
      const negSet =
        dep === "conditionsSatisfied"
          ? negState.C
          : dep === "procedurallyEstablished"
            ? negState.P
            : dep === "legalEffectObtained"
              ? negState.E
              : negState.A;
      return {
        truth: (isNeg ? negSet.has(ruleId) : posSet.has(ruleId)) ? "true" : "false",
        unknownDependencies: [],
      };
    };
  };

  const buildIntervalDepTruths = (
    lState: ProductState,
    uState: ProductState,
  ): ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>> => {
    const map = new Map<string, Readonly<Record<NormDependency, Truth3>>>();
    const t3 = (id: string, lSet: ReadonlySet<string>, uSet: ReadonlySet<string>): Truth3 =>
      lSet.has(id) ? "true" : uSet.has(id) ? "unknown" : "false";
    for (const id of allIds) {
      const invs = invalidatorsOf.get(id) ?? [];
      const normValid: Truth3 = invs.some((a) => lState.A.has(a))
        ? "false"
        : invs.some((a) => uState.A.has(a))
          ? "unknown"
          : "true";
      map.set(
        id,
        Object.freeze({
          normValid,
          conditionsSatisfied: t3(id, lState.C, uState.C),
          procedurallyEstablished: t3(id, lState.P, uState.P),
          normAccepted: t3(id, lState.A, uState.A),
          legalEffectObtained: t3(id, lState.E, uState.E),
        }),
      );
    }
    return map;
  };

  const intersectSet = (a: ReadonlySet<string>, b: ReadonlySet<string>): ReadonlySet<string> => {
    const out = new Set<string>();
    for (const x of a) if (b.has(x)) out.add(x);
    return out;
  };
  const unionSet = (a: ReadonlySet<string>, b: ReadonlySet<string>): ReadonlySet<string> => {
    const out = new Set<string>(a);
    for (const x of b) out.add(x);
    return out;
  };
  const intersectProductStates = (a: ProductState, b: ProductState): ProductState => ({
    A: intersectSet(a.A, b.A),
    P: intersectSet(a.P, b.P),
    C: intersectSet(a.C, b.C),
    E: intersectSet(a.E, b.E),
  });
  const unionProductStates = (a: ProductState, b: ProductState): ProductState => ({
    A: unionSet(a.A, b.A),
    P: unionSet(a.P, b.P),
    C: unionSet(a.C, b.C),
    E: unionSet(a.E, b.E),
  });

  const evalProceduralBody = (
    ctx: PreparedRuleContext,
    posState: ProductState,
    negState: ProductState,
    guardAttachments: ReadonlyArray<ActiveModifierAttachment>,
    paramAttachments: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
  ): boolean => {
    const resolver = makeRuleResolver(posState, negState);
    const judgmentResolver = makeJudgmentResolver(posState, negState, bound);
    // Enforce `stepL ⊆ stepU` monotonically at every inner LFP step (Knaster–Tarski interval invariant)
    const stepL = bound === "lower" ? intersectProductStates(posState, negState) : negState;
    const stepU = bound === "lower" ? negState : unionProductStates(negState, posState);
    const { judgmentTruths: stepJTruths, actValidityTruths: stepAvTruths } =
      buildIntervalJudgmentTruths(stepL, stepU);
    const stepUndecidedA = new Set<string>();
    for (const rId of stepU.A) {
      if (!stepL.A.has(rId)) stepUndecidedA.add(rId);
    }
    const stepParamOpts: EvalConditionOptions = {
      ...evalOpts,
      effectiveRuleIds: stepL.A,
      undecidedRuleIds: stepUndecidedA,
      ruleDependencyTruths: buildIntervalDepTruths(stepL, stepU),
      judgmentTruths: stepJTruths,
      actValidityTruths: stepAvTruths,
    };
    const { params } = resolveParametersUnderModifiers(
      ctx.rule,
      paramAttachments,
      ctx.rawFacts,
      ctx.burdenAssignment,
      stepParamOpts,
    );
    const optsWithParams: EvalConditionOptions = {
      ...stepParamOpts,
      resolvedParameters: params,
      rawSlotInputs: ctx.rawSlotInputs,
      slotsById: ctx.slotsById,
    };

    const extraPres: ConditionExpr[] = [];
    const extraExcs: ConditionExpr[] = [];
    for (const att of guardAttachments) {
      const pre = att.edge.modification?.preActivation;
      if (pre?.additionalPreconditions) extraPres.push(pre.additionalPreconditions);
      if (pre?.additionalExceptions) extraExcs.push(pre.additionalExceptions);
    }

    const effectivePre: ConditionExpr =
      extraPres.length > 0
        ? { op: "and", args: [ctx.rule.preconditions, ...extraPres] }
        : ctx.rule.preconditions;

    const preRes = evalConditionExprSplitPolarityDetailed(
      effectivePre,
      false,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      {
        branch: "preconditions",
        proponentActor: ctx.proponentActor,
        slotsById: ctx.slotsById,
        rawSlotInputs: ctx.rawSlotInputs,
      },
      "$",
      resolver,
      judgmentResolver,
    );

    const preApprox = getConditionEvalApprox(preRes);
    const preOk = bound === "upper" ? approxBoolCanBeTrue(preApprox) : approxBoolIsDefTrue(preApprox);
    if (!preOk) return false;

    const excArgs: ConditionExpr[] = [];
    if (ctx.rule.exceptions) excArgs.push(ctx.rule.exceptions);
    excArgs.push(...extraExcs);
    if (excArgs.length === 0) return true;

    const effectiveExc: ConditionExpr =
      excArgs.length === 1 ? excArgs[0]! : { op: "or", args: excArgs };

    const excRes = evalConditionExprSplitPolarityDetailed(
      effectiveExc,
      true,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      {
        branch: "exceptions",
        proponentActor: ctx.proponentActor,
        slotsById: ctx.slotsById,
        rawSlotInputs: ctx.rawSlotInputs,
      },
      "$",
      resolver,
      judgmentResolver,
    );
    return approxBoolCanBeFalse(getConditionEvalApprox(excRes));
  };

  const evalEpistemicBody = (
    ctx: PreparedRuleContext,
    posState: ProductState,
    negState: ProductState,
    guardAttachments: ReadonlyArray<ActiveModifierAttachment>,
    paramAttachments: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
  ): boolean => {
    const resolver = makeRuleResolver(posState, negState);
    const judgmentResolver = makeJudgmentResolver(posState, negState, bound);
    const stepL = bound === "lower" ? intersectProductStates(posState, negState) : negState;
    const stepU = bound === "lower" ? negState : unionProductStates(negState, posState);
    const { judgmentTruths: stepJTruths, actValidityTruths: stepAvTruths } =
      buildIntervalJudgmentTruths(stepL, stepU);
    const stepUndecidedA = new Set<string>();
    for (const rId of stepU.A) {
      if (!stepL.A.has(rId)) stepUndecidedA.add(rId);
    }
    const stepParamOpts: EvalConditionOptions = {
      ...evalOpts,
      effectiveRuleIds: stepL.A,
      undecidedRuleIds: stepUndecidedA,
      ruleDependencyTruths: buildIntervalDepTruths(stepL, stepU),
      judgmentTruths: stepJTruths,
      actValidityTruths: stepAvTruths,
    };
    const { params } = resolveParametersUnderModifiers(
      ctx.rule,
      paramAttachments,
      ctx.rawFacts,
      ctx.burdenAssignment,
      stepParamOpts,
    );
    const optsWithParams: EvalConditionOptions = {
      ...stepParamOpts,
      resolvedParameters: params,
      rawSlotInputs: ctx.rawSlotInputs,
      slotsById: ctx.slotsById,
    };

    const extraPres: ConditionExpr[] = [];
    const extraExcs: ConditionExpr[] = [];
    for (const att of guardAttachments) {
      const pre = att.edge.modification?.preActivation;
      if (pre?.additionalPreconditions) extraPres.push(pre.additionalPreconditions);
      if (pre?.additionalExceptions) extraExcs.push(pre.additionalExceptions);
    }
    const effectivePre: ConditionExpr =
      extraPres.length > 0
        ? { op: "and", args: [ctx.rule.preconditions, ...extraPres] }
        : ctx.rule.preconditions;

    const preRes = evalConditionExprSplitPolarityDetailed(
      effectivePre,
      false,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      undefined,
      "$",
      resolver,
      judgmentResolver,
    );
    const preApprox = getConditionEvalApprox(preRes);
    const preOk = bound === "upper" ? approxBoolCanBeTrue(preApprox) : approxBoolIsDefTrue(preApprox);
    if (!preOk) return false;

    const excArgs: ConditionExpr[] = [];
    if (ctx.rule.exceptions) excArgs.push(ctx.rule.exceptions);
    excArgs.push(...extraExcs);
    if (excArgs.length === 0) return true;

    const effectiveExc: ConditionExpr =
      excArgs.length === 1 ? excArgs[0]! : { op: "or", args: excArgs };
    const excRes = evalConditionExprSplitPolarityDetailed(
      effectiveExc,
      true,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      undefined,
      "$",
      resolver,
      judgmentResolver,
    );
    const excApprox = getConditionEvalApprox(excRes);
    return bound === "upper" ? approxBoolCanBeFalse(excApprox) : approxBoolIsDefFalse(excApprox);
  };

  const evalQuantOutputsOnce = (
    ctx: PreparedRuleContext,
    sortedPost: ReadonlyArray<ActiveModifierAttachment>,
    activeParamMods: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
    depOpts: EvalConditionOptions,
  ): boolean => {
    const { params, conflicts: paramConflicts } = resolveParametersUnderModifiers(
      ctx.rule,
      activeParamMods,
      ctx.rawFacts,
      ctx.burdenAssignment,
      depOpts,
    );
    if (paramConflicts.length > 0) return false;
    const qEvalOpts: EvalConditionOptions = { ...depOpts, resolvedParameters: params };
    const baseQuant: Record<string, ValueEvalResult> = {};
    for (const [k, spec] of Object.entries(ctx.rule.quantitativeOutputs!)) {
      baseQuant[k] = evalValueExpr(spec.expr, {
        facts: ctx.rawFacts,
        timeline: qEvalOpts.timeline,
        tables: qEvalOpts.tables,
        slotAssignment: ctx.burdenAssignment,
        isHoliday: qEvalOpts.isHoliday,
        effectiveRuleIds: qEvalOpts.effectiveRuleIds,
        undecidedRuleIds: qEvalOpts.undecidedRuleIds,
        ruleDependencyTruths: qEvalOpts.ruleDependencyTruths,
        judgmentTruths: qEvalOpts.judgmentTruths,
        actValidityTruths: qEvalOpts.actValidityTruths,
        resolvedParameters: params,
      });
    }
    const { values: finalQuant, conflicts: quantConflicts } = applyQuantitativeModificationsToMap(
      ctx.rule.id,
      baseQuant,
      sortedPost,
      (att) => [
        ...(att.edge.modification?.postActivation?.quantitativeMods ?? []),
        ...(att.edge.modification?.quantitativeMods ?? []),
      ],
      ctx.rawFacts,
      ctx.burdenAssignment,
      qEvalOpts,
      "quantConflict",
    );
    if (quantConflicts.length > 0) return false;
    for (const res of Object.values(finalQuant)) {
      if (res.status === "error") return false;
      if (bound === "lower" && res.status !== "known") return false;
    }
    return true;
  };

  const checkLegalEffectObtained = (
    ctx: PreparedRuleContext,
    activePostMods: ReadonlyArray<ActiveModifierAttachment>,
    activeParamMods: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
    curState: ProductState,
    negState: ProductState,
    lowerStepDepOpts: EvalConditionOptions,
  ): boolean => {
    const sortedPost = [...activePostMods].sort(compareAttachmentPriority);
    const summary = analyzePostActivationValidityAndActionConflicts(ctx.rule, sortedPost);
    if (summary.hasValidityConflict || summary.hasActionConflict) return false;

    const baseWasBlocking =
      ctx.rule.validityEffect?.kind === "void" ||
      ctx.rule.validityEffect?.kind === "unenforceable" ||
      ctx.rule.validityEffect?.kind === "pendingVoid";
    if (
      !baseWasBlocking &&
      summary.effectiveValidity &&
      (summary.effectiveValidity.kind === "void" ||
        summary.effectiveValidity.kind === "unenforceable" ||
        summary.effectiveValidity.kind === "pendingVoid")
    ) {
      return false;
    }

    if (!ctx.rule.quantitativeOutputs) return true;

    if (bound === "lower") {
      return evalQuantOutputsOnce(ctx, sortedPost, activeParamMods, "lower", lowerStepDepOpts);
    }

    // bound === "upper": avoid passing `"unknown"` for `cur \ negState` into pessimistic `optIf`
    // (which eagerly errors on either branch). Instead, existentially quantify over crisp 2-valued
    // assignments for undecided `(ruleId, dep)` occurrences in `[negState, curState ∪ negState]`:
    // strictly monotone in `curState` and anti-monotone in `negState`!
    const qOccs: RuleEffectiveOccurrence[] = [];
    for (const spec of Object.values(ctx.rule.quantitativeOutputs)) {
      collectValueExprRuleEffectiveOccurrences(spec.expr, qOccs);
    }
    for (const att of sortedPost) {
      const qMods = [
        ...(att.edge.modification?.postActivation?.quantitativeMods ?? []),
        ...(att.edge.modification?.quantitativeMods ?? []),
      ];
      for (const qm of qMods) collectValueExprRuleEffectiveOccurrences(qm.expr, qOccs);
    }

    // Deduplicate referenced `(ruleId, dep)` keys and separate fixed vs undecided over `[negState, curState ∪ negState]`
    const undecidedDepKeys: Array<{ readonly ruleId: string; readonly dep: NormDependency }> = [];
    const seenKeys = new Set<string>();
    const readBounds = (
      ruleId: string,
      dep: NormDependency,
    ): { readonly lo: boolean; readonly hi: boolean } => {
      if (dep === "normValid") {
        if (!idSet.has(ruleId)) return { lo: false, hi: false };
        const invs = invalidatorsOf.get(ruleId) ?? [];
        const loValid = !invs.some((a) => curState.A.has(a) || negState.A.has(a));
        const hiValid = !invs.some((a) => negState.A.has(a));
        return { lo: loValid, hi: hiValid };
      }
      const negSet =
        dep === "conditionsSatisfied"
          ? negState.C
          : dep === "procedurallyEstablished"
            ? negState.P
            : dep === "legalEffectObtained"
              ? negState.E
              : negState.A;
      const curSet =
        dep === "conditionsSatisfied"
          ? curState.C
          : dep === "procedurallyEstablished"
            ? curState.P
            : dep === "legalEffectObtained"
              ? curState.E
              : curState.A;
      const lo = negSet.has(ruleId);
      const hi = lo || curSet.has(ruleId);
      return { lo, hi };
    };

    for (const occ of qOccs) {
      const dep = occ.dependency ?? "normAccepted";
      const key = `${occ.ruleId}::${dep}`;
      if (seenKeys.has(key)) continue;
      seenKeys.add(key);
      const { lo, hi } = readBounds(occ.ruleId, dep);
      if (hi && !lo) {
        undecidedDepKeys.push({ ruleId: occ.ruleId, dep });
      }
    }

    if (undecidedDepKeys.length > 4) return true;

    const baseTruths = new Map(buildIntervalDepTruths(negState, negState));
    for (const occ of qOccs) {
      if (!idSet.has(occ.ruleId) && !baseTruths.has(occ.ruleId)) {
        baseTruths.set(
          occ.ruleId,
          Object.freeze({
            normValid: "false",
            conditionsSatisfied: "false",
            procedurallyEstablished: "false",
            normAccepted: "false",
            legalEffectObtained: "false",
          }),
        );
      }
    }
    const subsets = getSubsets(undecidedDepKeys);
    for (const chosenTrue of subsets) {
      const overrideMap = new Map<string, Record<NormDependency, Truth3>>();
      const effSet = new Set<string>(negState.A);
      for (const u of undecidedDepKeys) {
        const isTrue = chosenTrue.includes(u);
        const existing =
          overrideMap.get(u.ruleId) ??
          ({ ...(baseTruths.get(u.ruleId) ?? { normValid: "true", conditionsSatisfied: "false", procedurallyEstablished: "false", normAccepted: "false", legalEffectObtained: "false" }) } as Record<NormDependency, Truth3>);
        existing[u.dep] = isTrue ? "true" : "false";
        overrideMap.set(u.ruleId, existing);
        if (u.dep === "normAccepted") {
          if (isTrue) effSet.add(u.ruleId);
          else effSet.delete(u.ruleId);
        }
      }
      const mergedTruths = new Map(baseTruths);
      for (const [rid, rec] of overrideMap.entries()) {
        mergedTruths.set(rid, Object.freeze(rec));
      }
      const concreteOpts: EvalConditionOptions = {
        ...evalOpts,
        effectiveRuleIds: effSet,
        undecidedRuleIds: new Set(),
        ruleDependencyTruths: mergedTruths,
      };
      if (evalQuantOutputsOnce(ctx, sortedPost, activeParamMods, "upper", concreteOpts)) {
        return true;
      }
    }
    return false;
  };

  /**
   * Knaster–Tarski interval duality for non-monotonic modifier predicates $f(M)$:
   *   - `lower` (in Γ_L(U), where `cur ⊆ U` inductively): `∀ M ∈ [cur ∩ rel, U ∩ rel]: f(M)`
   *   - `upper` (in Γ_U(L)):                              `∃ M ∈ [L ∩ rel, (L ∪ cur) ∩ rel]: f(M)`
   * Strictly monotone in `cur` and anti-monotone in `negState` at every inner step $i \ge 0$.
   */
  const evalModifierInterval = (
    relevantMods: ReadonlyArray<ActiveModifierAttachment>,
    curA: ReadonlySet<string>,
    negA: ReadonlySet<string>,
    bound: "lower" | "upper",
    predicate: (chosen: ReadonlyArray<ActiveModifierAttachment>) => boolean,
  ): boolean => {
    if (relevantMods.length === 0) return predicate([]);
    if (bound === "lower") {
      const must = relevantMods.filter((m) => curA.has(m.modifierRule.id) && negA.has(m.modifierRule.id));
      const maybe = relevantMods.filter((m) => negA.has(m.modifierRule.id) && !curA.has(m.modifierRule.id));
      if (maybe.length > 4) return false;
      return getSubsets(maybe).every((sub) => predicate([...must, ...sub]));
    }
    // bound === "upper": `must = L ∩ rel` are already definitely accepted; `maybe = (cur \ L) ∩ rel`
    const must = relevantMods.filter((m) => negA.has(m.modifierRule.id));
    const maybe = relevantMods.filter((m) => curA.has(m.modifierRule.id) && !negA.has(m.modifierRule.id));
    if (maybe.length > 4) return true;
    return getSubsets(maybe).some((sub) => predicate([...must, ...sub]));
  };

  /**
   * Inner least fixed point $\Gamma_L(S)$ or $\Gamma_U(S)$ on $\mathcal{P}(R)^4$:
   * strictly monotone in `cur` (pos) and anti-monotone in `negState` (neg).
   */
  const gamma = (negState: ProductState, bound: "lower" | "upper"): ProductState => {
    let cur = emptyProductState();
    const maxInner = Math.max(1, prepared.length * 4 + 2);
    let innerConverged = false;

    for (let i = 0; i < maxInner; i++) {
      const nextA = new Set<string>();
      const nextP = new Set<string>();
      const nextC = new Set<string>();
      const nextE = new Set<string>();

      const lForDep = bound === "lower" ? intersectProductStates(cur, negState) : negState;
      const uForDep = bound === "lower" ? negState : unionProductStates(negState, cur);
      const stepDepTruths = buildIntervalDepTruths(lForDep, uForDep);
      const stepUndecided = new Set<string>();
      for (const id of uForDep.A) {
        if (!lForDep.A.has(id)) stepUndecided.add(id);
      }
      const { judgmentTruths: stepJudgmentTruths, actValidityTruths: stepActValidityTruths } =
        buildIntervalJudgmentTruths(lForDep, uForDep);
      const stepDepOpts: EvalConditionOptions = {
        ...evalOpts,
        effectiveRuleIds: lForDep.A,
        undecidedRuleIds: stepUndecided,
        ruleDependencyTruths: stepDepTruths,
        judgmentTruths: stepJudgmentTruths,
        actValidityTruths: stepActValidityTruths,
      };
      const curCA = new Set<string>();
      for (const rId of cur.C) {
        if (cur.A.has(rId)) curCA.add(rId);
      }
      const negCA = new Set<string>();
      for (const rId of negState.C) {
        if (negState.A.has(rId)) negCA.add(rId);
      }

      for (const ctx of prepared) {
        const id = ctx.rule.id;
        const allGuards = preGuardModifiersOf.get(id) ?? [];
        const activeGuards = allGuards.filter((m) => negState.A.has(m.modifierRule.id));
        const activeGuardsForC = allGuards.filter((m) => negCA.has(m.modifierRule.id));
        const allParamMods = preParamModifiersOf.get(id) ?? [];

        // 1) Pure L1 Epistemic `conditionsSatisfied` (C):
        //    When layer-isolated `epistemicBounds` from `solveJudgmentWFSForLayer(..., "epistemic")` are provided,
        //    use them directly so L3 `A` can NEVER launder into `C` via `op: "judgment"` or L3-defeated guards!
        if (epistemicBounds) {
          const condOk = bound === "lower" ? epistemicBounds.lowerC.has(id) : epistemicBounds.upperC.has(id);
          if (condOk) nextC.add(id);
        } else if (bound === "upper" || negState.C.has(id)) {
          const condOk = evalModifierInterval(allParamMods, curCA, negCA, bound, (chosenParams) =>
            evalEpistemicBody(ctx, cur, negState, activeGuardsForC, chosenParams, bound),
          );
          if (condOk) nextC.add(id);
        }
        if (
          (bound === "upper" || negState.P.has(id)) &&
          evalProceduralBody(ctx, cur, negState, [], [], bound)
        ) {
          nextP.add(id);
        }

        // 2) `normAccepted` (A): defeats by attackers in negState.A + interval-monotonic preActivation mods
        if (bound === "lower" && !negState.A.has(id)) continue;
        const attackers = attackersOf.get(id) ?? [];
        if (attackers.some((a) => negState.A.has(a.attackerId))) continue;

        const accepted = evalModifierInterval(allParamMods, cur.A, negState.A, bound, (chosenParams) =>
          evalProceduralBody(ctx, cur, negState, activeGuards, chosenParams, bound),
        );

        if (accepted) {
          nextA.add(id);
          if (bound === "lower" && !negState.E.has(id)) continue;

          // 3) `legalEffectObtained` (E): interval-monotonic over unified relevantMods = paramMods ∪ postMods
          const allPostMods = postEffectModifiersOf.get(id) ?? [];
          const seenModIds = new Set<string>();
          const relevantEffectMods: ActiveModifierAttachment[] = [];
          for (const m of [...allParamMods, ...allPostMods]) {
            if (!seenModIds.has(m.modifierRule.id)) {
              seenModIds.add(m.modifierRule.id);
              relevantEffectMods.push(m);
            }
          }
          const paramModIdSet = new Set(allParamMods.map((m) => m.modifierRule.id));
          const postModIdSet = new Set(allPostMods.map((m) => m.modifierRule.id));

          const effectOk = evalModifierInterval(
            relevantEffectMods,
            cur.A,
            negState.A,
            bound,
            (chosen) => {
              const chosenParams = chosen.filter((m) => paramModIdSet.has(m.modifierRule.id));
              const chosenPosts = chosen.filter((m) => postModIdSet.has(m.modifierRule.id));
              return checkLegalEffectObtained(
                ctx,
                chosenPosts,
                chosenParams,
                bound,
                cur,
                negState,
                stepDepOpts,
              );
            },
          );
          if (effectOk) {
            nextE.add(id);
          }
        }
      }

      const next: ProductState = { A: nextA, P: nextP, C: nextC, E: nextE };
      if (productStatesEqual(cur, next)) {
        innerConverged = true;
        break;
      }
      cur = next;
    }

    if (!innerConverged) {
      throw new Error(
        `WFS internal invariant violation: inner ${bound} fixed-point failed to converge within ${maxInner} iterations (|R|=${prepared.length})`,
      );
    }

    return cur;
  };

  // Van Gelder 3-valued Alternating Fixed-Point:
  //   U_k = Gamma_U(L_k),   L_{k+1} = Gamma_L(U_k)
  let lower = emptyProductState();
  let upper = emptyProductState();
  let iterations = 0;
  const maxOuter = Math.max(1, prepared.length * 4 + 2);
  let outerConverged = false;

  for (let k = 0; k < maxOuter; k++) {
    iterations++;
    upper = gamma(lower, "upper");
    const nextLower = gamma(upper, "lower");
    if (productStatesEqual(lower, nextLower)) {
      lower = nextLower;
      outerConverged = true;
      break;
    }
    lower = nextLower;
  }
  if (!outerConverged) {
    throw new Error(
      `WFS internal invariant violation: alternating fixed-point failed to converge within ${maxOuter} iterations (|R|=${prepared.length})`,
    );
  }
  upper = gamma(lower, "upper");

  const inSet = lower.A;
  const undecidedSet = new Set<string>();
  const outSet = new Set<string>();
  for (const id of allIds) {
    if (inSet.has(id)) continue;
    if (upper.A.has(id)) undecidedSet.add(id);
    else outSet.add(id);
  }

  const ruleDependencyTruths = buildIntervalDepTruths(lower, upper);
  const { judgmentTruths: finalJudgmentTruths, actValidityTruths: finalActValidityTruths } =
    buildIntervalJudgmentTruths(lower, upper);
  const finalDepOpts: EvalConditionOptions = {
    ...evalOpts,
    effectiveRuleIds: inSet,
    undecidedRuleIds: undecidedSet,
    ruleDependencyTruths,
    judgmentTruths: finalJudgmentTruths,
    actValidityTruths: finalActValidityTruths,
  };

  // Resolved parameters, pre-activation conflicts, and active preActivation modifiers (for ALL rules, incl. blocked rules)
  const resolvedParametersByRule = new Map<string, Readonly<Record<string, ValueEvalResult>>>();
  const preActivationConflictsByRule = new Map<string, ReadonlyArray<PreActivationConflict>>();
  const activePreModifiers = new Map<string, ReadonlyArray<ActiveModifierAttachment>>();
  for (const ctx of prepared) {
    const id = ctx.rule.id;
    const activePreMods = (modifiersOf.get(id) ?? []).filter(
      (m) => inSet.has(m.modifierRule.id) && Boolean(m.edge.modification?.preActivation),
    );
    if (activePreMods.length > 0) {
      activePreModifiers.set(id, activePreMods);
    }
    const activeParamMods = (preParamModifiersOf.get(id) ?? []).filter((m) =>
      inSet.has(m.modifierRule.id),
    );
    const { params, conflicts } = resolveParametersUnderModifiers(
      ctx.rule,
      activeParamMods,
      ctx.rawFacts,
      ctx.burdenAssignment,
      finalDepOpts,
    );
    if (Object.keys(params).length > 0) {
      resolvedParametersByRule.set(id, params);
    }
    if (conflicts.length > 0) {
      preActivationConflictsByRule.set(id, conflicts);
    }
  }

  // Defeat & invalidation attribution for OUT rules whose body was possibly active
  const defeatedBy = new Map<string, string[]>();
  const invalidatedIds = new Set<string>();
  const invalidationScopes = new Map<string, InvalidationScope[]>();
  for (const ctx of prepared) {
    const id = ctx.rule.id;
    if (!outSet.has(id)) continue;
    const winningAttackers = (attackersOf.get(id) ?? []).filter((a) => inSet.has(a.attackerId));
    if (winningAttackers.length > 0) {
      const activeGuards = (preGuardModifiersOf.get(id) ?? []).filter((m) =>
        inSet.has(m.modifierRule.id),
      );
      const activeParamMods = (preParamModifiersOf.get(id) ?? []).filter((m) =>
        inSet.has(m.modifierRule.id),
      );
      if (evalProceduralBody(ctx, upper, lower, activeGuards, activeParamMods, "upper")) {
        defeatedBy.set(
          id,
          winningAttackers.map((a) => a.label),
        );
        if (winningAttackers.some((a) => a.kind === "invalidate")) {
          invalidatedIds.add(id);
          const scopes = winningAttackers
            .filter((a) => a.kind === "invalidate" && a.invalidationScope !== undefined)
            .map((a) => a.invalidationScope!);
          if (scopes.length > 0) {
            invalidationScopes.set(id, [...new Set(scopes)]);
          }
        }
      }
    }
  }

  // Non-destructive `modify` annotations & attachments from IN / UNDECIDED modifiers to IN / UNDECIDED targets
  const modifiedBy = new Map<string, string[]>();
  const activeModifiers = new Map<string, ActiveModifierAttachment[]>();
  const activeModifiersForUndecided = new Map<string, ActiveModifierAttachment[]>();
  const undecidedModifiersByRule = new Map<string, ActiveModifierAttachment[]>();
  for (const id of inSet) {
    const allTargetMods = modifiersOf.get(id) ?? [];
    const activeMods = allTargetMods.filter((m) => inSet.has(m.modifierRule.id));
    if (activeMods.length > 0) {
      modifiedBy.set(
        id,
        activeMods.map((m) => m.label),
      );
      activeModifiers.set(id, activeMods);
    }
    const undMods = allTargetMods.filter((m) => undecidedSet.has(m.modifierRule.id));
    if (undMods.length > 0) {
      undecidedModifiersByRule.set(id, undMods);
    }
  }
  for (const id of undecidedSet) {
    const allTargetMods = modifiersOf.get(id) ?? [];
    const activeMods = allTargetMods.filter((m) => inSet.has(m.modifierRule.id));
    if (activeMods.length > 0) {
      activeModifiersForUndecided.set(id, activeMods);
    }
    const undMods = allTargetMods.filter((m) => undecidedSet.has(m.modifierRule.id));
    if (undMods.length > 0) {
      undecidedModifiersByRule.set(id, undMods);
    }
  }

  // Component-indexed static stratification via Tarjan SCC on R × {C, P, A, E}
  const { vertices: compVertices, edges: compEdges } = buildComponentSignedDependencyGraph(rules);
  const fullSccs = tarjanSCC(compVertices, compEdges);
  let isStratified = true;
  for (const comp of fullSccs) {
    const compSet = new Set(comp);
    const hasNegInternal = compEdges.some(
      (e) => e.sign === "neg" && compSet.has(e.from) && compSet.has(e.to),
    );
    if (hasNegInternal) {
      isStratified = false;
      break;
    }
  }

  // Parity-exact cycle classification over UNDECIDED component subgraph {(r, comp) | r ∈ U_comp \ L_comp}
  let convergenceStatus: ConvergenceStatus = "CONVERGED";
  const oddNegativeCycles: ReadonlyArray<string>[] = [];
  const evenNegativeCycles: ReadonlyArray<string>[] = [];
  const cycleAffectedRuleIds = new Set<string>();

  const uCompSet = new Set<string>();
  for (const id of allIds) {
    if (upper.C.has(id) && !lower.C.has(id)) uCompSet.add(`${id}::C`);
    if (upper.P.has(id) && !lower.P.has(id)) uCompSet.add(`${id}::P`);
    if (upper.A.has(id) && !lower.A.has(id)) uCompSet.add(`${id}::A`);
    if (upper.E.has(id) && !lower.E.has(id)) uCompSet.add(`${id}::E`);
  }

  if (undecidedSet.size > 0 || uCompSet.size > 0) {
    const uCompNodes = [...uCompSet];
    const uCompEdges = compEdges.filter((e) => uCompSet.has(e.from) && uCompSet.has(e.to));
    const uSccs = tarjanSCC(uCompNodes, uCompEdges);

    const oddCompCycles: ReadonlyArray<string>[] = [];
    const evenCompCycles: ReadonlyArray<string>[] = [];
    for (const comp of uSccs) {
      const compSet = new Set(comp);
      const localEdges = uCompEdges.filter((e) => compSet.has(e.from) && compSet.has(e.to));
      if (!localEdges.some((e) => e.sign === "neg")) continue;

      const oddCycles = extractMinimalOddNegativeCycles(compSet, localEdges);
      if (oddCycles.length > 0) {
        oddCompCycles.push(...oddCycles);
      } else {
        evenCompCycles.push(...extractMinimalNegativeCycles(compSet, localEdges));
      }
    }

    const seenOddKeys = new Set<string>();
    for (const cc of oddCompCycles) {
      const proj = projectCycleToRuleIds(cc);
      const k = canonicalizeCycle(proj);
      if (!seenOddKeys.has(k)) {
        seenOddKeys.add(k);
        oddNegativeCycles.push(proj);
      }
    }
    const seenEvenKeys = new Set<string>();
    for (const cc of evenCompCycles) {
      const proj = projectCycleToRuleIds(cc);
      const k = canonicalizeCycle(proj);
      if (!seenEvenKeys.has(k)) {
        seenEvenKeys.add(k);
        evenNegativeCycles.push(proj);
      }
    }

    // BFS forward along uCompEdges from negative-cycle component vertices to isolate cycle-affected rules
    const uAdj = new Map<string, string[]>();
    for (const n of uCompNodes) uAdj.set(n, []);
    for (const e of uCompEdges) uAdj.get(e.from)!.push(e.to);

    const visitedComp = new Set<string>();
    const bfsQueue: string[] = [];
    for (const cyc of [...oddCompCycles, ...evenCompCycles]) {
      for (const v of cyc) {
        if (!visitedComp.has(v)) {
          visitedComp.add(v);
          bfsQueue.push(v);
        }
      }
    }
    while (bfsQueue.length > 0) {
      const curV = bfsQueue.shift()!;
      for (const nxt of uAdj.get(curV) ?? []) {
        if (!visitedComp.has(nxt)) {
          visitedComp.add(nxt);
          bfsQueue.push(nxt);
        }
      }
    }
    for (const v of visitedComp) {
      cycleAffectedRuleIds.add(stripComp(v));
    }

    if (oddNegativeCycles.length > 0) {
      convergenceStatus = "ODD_CYCLE_UNDECIDED";
    } else if (evenNegativeCycles.length > 0) {
      convergenceStatus = "WELL_FOUNDED_UNDECIDED";
    } else if (undecidedSet.size > 0) {
      convergenceStatus = "EPISTEMICALLY_UNDECIDED";
    }
  }

  return {
    inSet,
    outSet,
    undecidedSet,
    defeatedBy,
    invalidatedIds,
    invalidationScopes,
    modifiedBy,
    activeModifiers,
    activeModifiersForUndecided,
    undecidedModifiersByRule,
    activePreModifiers,
    ruleDependencyTruths,
    resolvedParametersByRule,
    preActivationConflictsByRule,
    isStratified,
    convergenceStatus,
    oddNegativeCycles,
    evenNegativeCycles,
    cycleAffectedRuleIds,
    oscillatingCycles: oddNegativeCycles,
    undecidedCycles: evenNegativeCycles,
    iterations,
  };
}
