/**
 * Application Service: Hohfeldian & LegalValidity Implicit Normative Conflict Detector.
 *
 * Detects hidden contradictions between statutory rules that lack an explicit `overrides` edge:
 *   1. DIRECT_OPPOSITE          (Hohfeld 1913 opposite: Claim↔NoRight, Duty(do)↔Privilege(refrain), Power↔Disability, Liability↔Immunity)
 *   2. CORRELATIVE_OPPOSITE     (via Correlative: e.g., Power(X→Y, Δ) vs Immunity(Y vs X, Δ), Claim(Y→X, do A) vs Privilege(X/Y, refrain A))
 *   3. DEONTIC_POLARITY_CONFLICT (Duty(X→Y, do A) vs Duty(X→Y, refrain A), or via Claim correlative)
 *   4. VALIDITY_LATTICE_CONFLICT (incompatible LegalValidity on the same actors & action)
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  NORM_RANK_LEVEL,
  canonicalActionKey,
  checkHohfeldContradiction,
  doDateRangesOverlap,
  formatActionSpecText,
  getPositionAction,
  getPositionActors,
  judgmentKeyMatchesRebut,
  juralPositionKey,
  type ActionSpec,
  type HohfeldContradictionKind,
  type LegalValidity,
  type OverrideReason,
  type StatutoryRule,
} from "../domain/index.ts";

export type NormativeConflictType = HohfeldContradictionKind | "VALIDITY_LATTICE_CONFLICT";

export interface OverrideResolutionInfo {
  readonly winnerRuleId: string;
  readonly loserRuleId: string;
  readonly reason: OverrideReason | "transitiveOverride";
}

export interface NormativeConflict {
  readonly ruleAId: string;
  readonly ruleBId: string;
  readonly conflictType: NormativeConflictType;
  readonly status: "UNRESOLVED" | "RESOLVED_BY_OVERRIDE";
  readonly actionTerm: ActionSpec;
  readonly actionKey: string;
  readonly detail: string;
  readonly resolvedBy?: OverrideResolutionInfo;
}

/**
 * Checks whether two `LegalValidity` effects are mutually incompatible on the same legal act.
 */
export function describeValidityIncompatibility(
  a: LegalValidity | null,
  b: LegalValidity | null,
): string | null {
  if (!a || !b) return null;
  if (a.kind === "valid" && (b.kind === "void" || b.kind === "voidable" || b.kind === "pendingVoid" || b.kind === "unenforceable")) {
    return `효력 격자 충돌: valid vs ${b.kind}`;
  }
  if (b.kind === "valid" && (a.kind === "void" || a.kind === "voidable" || a.kind === "pendingVoid" || a.kind === "unenforceable")) {
    return `효력 격자 충돌: ${a.kind} vs valid`;
  }
  if (a.kind === "void" && b.kind === "relativeValid" && b.interPartesValid) {
    return "효력 격자 충돌: void vs relativeValid(interPartesValid=true)";
  }
  if (b.kind === "void" && a.kind === "relativeValid" && a.interPartesValid) {
    return "효력 격자 충돌: relativeValid(interPartesValid=true) vs void";
  }
  if (
    a.kind === "relativeValid" &&
    b.kind === "relativeValid" &&
    (a.opposableToThirdParty !== b.opposableToThirdParty ||
      a.interPartesValid !== b.interPartesValid)
  ) {
    return `효력 격자 충돌: relativeValid(interPartes=${a.interPartesValid}, 3rdParty=${a.opposableToThirdParty}) vs relativeValid(interPartes=${b.interPartesValid}, 3rdParty=${b.opposableToThirdParty})`;
  }
  return null;
}

function findOverrideResolution(
  ruleA: StatutoryRule,
  ruleB: StatutoryRule,
  overrideAdj: ReadonlyMap<string, ReadonlyArray<{ readonly target: string; readonly reason: OverrideReason }>>,
): OverrideResolutionInfo | null {
  const reaches = (from: string, target: string): boolean => {
    const visited = new Set<string>([from]);
    const stack = [from];
    while (stack.length > 0) {
      const cur = stack.pop()!;
      for (const edge of overrideAdj.get(cur) ?? []) {
        if (edge.target === target) return true;
        if (!visited.has(edge.target)) {
          visited.add(edge.target);
          stack.push(edge.target);
        }
      }
    }
    return false;
  };

  const aBeatsB = reaches(ruleA.id, ruleB.id);
  const bBeatsA = reaches(ruleB.id, ruleA.id);

  // Mutual / cyclic override (A overrides B AND B overrides A) cannot resolve a conflict under Kelsenian hierarchy!
  if (aBeatsB && bBeatsA) {
    return null;
  }

  if (aBeatsB) {
    const directAB = ruleA.overrides.find((o) => o.targetRuleId === ruleB.id && o.kind !== "modify");
    return {
      winnerRuleId: ruleA.id,
      loserRuleId: ruleB.id,
      reason: directAB ? directAB.reason : "transitiveOverride",
    };
  }

  if (bBeatsA) {
    const directBA = ruleB.overrides.find((o) => o.targetRuleId === ruleA.id && o.kind !== "modify");
    return {
      winnerRuleId: ruleB.id,
      loserRuleId: ruleA.id,
      reason: directBA ? directBA.reason : "transitiveOverride",
    };
  }

  return null;
}

function sameActorPairSameBaseAction(ruleA: StatutoryRule, ruleB: StatutoryRule): boolean {
  const actA = getPositionActors(ruleA.effect);
  const actB = getPositionActors(ruleB.effect);
  const samePair =
    (actA.primary === actB.primary && actA.counterparty === actB.counterparty) ||
    (actA.primary === actB.counterparty && actA.counterparty === actB.primary);
  if (!samePair) return false;
  return (
    canonicalActionKey(getPositionAction(ruleA.effect), false) ===
    canonicalActionKey(getPositionAction(ruleB.effect), false)
  );
}

/**
 * Static Implicit Conflict Detection across a set of rules (Gate 2).
 * Checks every pair of rules with overlapping Bi-Temporal effective intervals.
 */
export function detectImplicitConflicts(
  rules: ReadonlyArray<StatutoryRule>,
  options: { readonly ignoreTemporalOverlap?: boolean } = {},
): ReadonlyArray<NormativeConflict> {
  const conflicts: NormativeConflict[] = [];
  const ruleById = new Map(rules.map((r) => [r.id, r]));
  const overrideAdj = new Map<string, Array<{ readonly target: string; readonly reason: OverrideReason }>>();
  for (const r of rules) {
    // v0.5 (P1): `kind === "modify"` is non-destructive and does NOT defeat a conflicting rule!
    // v0.7 (S2): A judgment-targeted `rebut` (`ov.targetJudgmentKey` OR `r.rebuts`) resolves a Hohfeld
    // conflict against `target` iff the rebutted key matches `juralPosition(target.effect)` at >= NormRank.
    const edges: Array<{ readonly target: string; readonly reason: OverrideReason }> = r.overrides
      .filter((o) => {
        if (o.kind === "modify") return false;
        if (o.kind === "rebut" && o.targetJudgmentKey) {
          const targetRule = ruleById.get(o.targetRuleId);
          if (!targetRule) return false;
          return (
            NORM_RANK_LEVEL[r.rank] >= NORM_RANK_LEVEL[targetRule.rank] &&
            judgmentKeyMatchesRebut(juralPositionKey(targetRule.effect), o.targetJudgmentKey)
          );
        }
        return true;
      })
      .map((o) => ({ target: o.targetRuleId, reason: o.reason }));

    if (r.rebuts && r.rebuts.length > 0) {
      const seenTargets = new Set(edges.map((e) => e.target));
      for (const targetRule of rules) {
        if (targetRule.id === r.id || seenTargets.has(targetRule.id)) continue;
        if (NORM_RANK_LEVEL[r.rank] < NORM_RANK_LEVEL[targetRule.rank]) continue;
        const targetPosKey = juralPositionKey(targetRule.effect);
        if (r.rebuts.some((rebKey) => judgmentKeyMatchesRebut(targetPosKey, rebKey))) {
          edges.push({ target: targetRule.id, reason: "lexSpecialis" });
          seenTargets.add(targetRule.id);
        }
      }
    }
    overrideAdj.set(r.id, edges);
  }

  for (let i = 0; i < rules.length; i++) {
    const ruleA = rules[i]!;
    for (let j = i + 1; j < rules.length; j++) {
      const ruleB = rules[j]!;

      // Skip if derived from the same rule or comparing a rule against itself
      if (ruleA.id === ruleB.id) continue;

      if (
        !options.ignoreTemporalOverlap &&
        !doDateRangesOverlap(
          ruleA.source.effectiveFrom,
          ruleA.source.effectiveTo,
          ruleB.source.effectiveFrom,
          ruleB.source.effectiveTo,
        )
      ) {
        continue;
      }

      const hohfeldConflict = checkHohfeldContradiction(ruleA.effect, ruleB.effect);
      const validityConflict =
        sameActorPairSameBaseAction(ruleA, ruleB)
          ? describeValidityIncompatibility(ruleA.validityEffect, ruleB.validityEffect)
          : null;

      if (!hohfeldConflict && !validityConflict) continue;

      const resolved = findOverrideResolution(ruleA, ruleB, overrideAdj);
      const actionSpec = getPositionAction(ruleA.effect);
      const actionKey = canonicalActionKey(actionSpec, true);

      if (hohfeldConflict) {
        conflicts.push({
          ruleAId: ruleA.id,
          ruleBId: ruleB.id,
          conflictType: hohfeldConflict,
          status: resolved ? "RESOLVED_BY_OVERRIDE" : "UNRESOLVED",
          actionTerm: actionSpec,
          actionKey,
          detail: `${ruleA.id}(${ruleA.effect.kind}) vs ${ruleB.id}(${ruleB.effect.kind}) [${formatActionSpecText(actionSpec)}]: ${hohfeldConflict}`,
          ...(resolved ? { resolvedBy: resolved } : {}),
        });
      } else if (validityConflict) {
        conflicts.push({
          ruleAId: ruleA.id,
          ruleBId: ruleB.id,
          conflictType: "VALIDITY_LATTICE_CONFLICT",
          status: resolved ? "RESOLVED_BY_OVERRIDE" : "UNRESOLVED",
          actionTerm: actionSpec,
          actionKey,
          detail: `${ruleA.id} vs ${ruleB.id} [${formatActionSpecText(actionSpec)}]: ${validityConflict}`,
          ...(resolved ? { resolvedBy: resolved } : {}),
        });
      }
    }
  }

  return conflicts;
}

/**
 * Dynamic Runtime Conflict Detection on rules that are simultaneously `finalEffective`
 * in a concrete fact scenario (Gate 3). Any contradiction among co-active final rules
 * is necessarily unresolved at runtime.
 */
export function detectRuntimeConflicts(
  finalEffectiveRules: ReadonlyArray<StatutoryRule>,
): ReadonlyArray<NormativeConflict> {
  return detectImplicitConflicts(finalEffectiveRules, { ignoreTemporalOverlap: true }).filter(
    (c) => c.status === "UNRESOLVED",
  );
}
