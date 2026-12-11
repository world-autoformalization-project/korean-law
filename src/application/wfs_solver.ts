/**
 * Application Service: Van Gelder Alternating Fixed-Point (Well-Founded Semantics)
 * & Tarjan SCC Stratification / Non-Monotonic Cycle Analyzer (v0.5).
 *
 * Pure Application Layer: ZERO I/O.
 *
 * Strictly generalizes Dung's Grounded Extension when rules combine:
 *   - Positive / negative `ruleEffective` chaining dependencies
 *   - Defeating `override` edges (`exclude`, `rebut`, `invalidate`)
 *   - Non-destructive `modify` annotations
 *
 * Mathematical guarantees (polynomial time $O(|R|^2(|R|+|E|))$):
 *   1. Positive self-loops (`A :- ruleEffective(A)`) are unfounded -> `OUT`.
 *   2. Non-monotonic oscillation (`A` active, `B :- ruleEffective(A)` overrides `A`)
 *      never returns a parity-dependent last pass -> `UNDECIDED` + `OSCILLATION_DETECTED`.
 *   3. Pure override cycles (`A <-> B`) -> `UNDECIDED` + `WELL_FOUNDED_UNDECIDED`.
 *   4. Chained reinstatement (`C -> B -> A`) -> `A, C ∈ IN`, `B ∈ OUT` + `CONVERGED`.
 */

import {
  collectRuleEffectiveOccurrences,
  evalConditionExprSplitPolarity,
  type EvalConditionOptions,
  type FactMap,
  type InvalidationScope,
  type OverrideEdge,
  type SlotAssignment3,
  type SlotInputMap,
  type StatutoryRule,
  type StatutorySlot,
} from "../domain/index.ts";

export type ConvergenceStatus =
  | "CONVERGED"
  | "WELL_FOUNDED_UNDECIDED"
  | "OSCILLATION_DETECTED";

export interface SignedDependencyEdge {
  readonly from: string;
  readonly to: string;
  readonly kind: "ruleEffective" | "override";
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

export interface WellFoundedResolution {
  readonly inSet: ReadonlySet<string>;
  readonly outSet: ReadonlySet<string>;
  readonly undecidedSet: ReadonlySet<string>;
  readonly defeatedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly invalidatedIds: ReadonlySet<string>;
  readonly invalidationScopes: ReadonlyMap<string, ReadonlyArray<InvalidationScope>>;
  readonly modifiedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly activeModifiers: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  readonly isStratified: boolean;
  readonly convergenceStatus: ConvergenceStatus;
  readonly oscillatingCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly undecidedCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly iterations: number;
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
  // cycle is [v0, v1, ..., vk, v0]
  const body = cycle.slice(0, -1);
  if (body.length === 0) return "";
  let minIdx = 0;
  for (let i = 1; i < body.length; i++) {
    if (body[i]! < body[minIdx]!) minIdx = i;
  }
  const rotated = [...body.slice(minIdx), ...body.slice(0, minIdx), body[minIdx]!];
  return rotated.join(" -> ");
}

/**
 * Extracts minimal negative cycles inside a non-monotonic SCC in polynomial time
 * via shortest-path BFS from `e.to` back to `e.from` for each negative edge `e`.
 */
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

    // BFS shortest path from e.to to e.from inside sccNodes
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
      path.reverse(); // [e.to, ..., e.from]
      const cyc = [e.from, ...path]; // [e.from, e.to, ..., e.from]
      const key = canonicalizeCycle(cyc);
      if (!seenKeys.has(key)) {
        seenKeys.add(key);
        cycles.push(cyc);
      }
    }
  }

  return cycles;
}

export function buildSignedDependencyGraph(
  rules: ReadonlyArray<StatutoryRule>,
): ReadonlyArray<SignedDependencyEdge> {
  const ruleIds = new Set(rules.map((r) => r.id));
  const edges: SignedDependencyEdge[] = [];

  for (const rule of rules) {
    for (const occ of collectRuleEffectiveOccurrences(rule.preconditions, false)) {
      if (ruleIds.has(occ.ruleId)) {
        edges.push({
          from: occ.ruleId,
          to: rule.id,
          kind: "ruleEffective",
          sign: occ.negated ? "neg" : "pos",
        });
      }
    }
    for (const occ of collectRuleEffectiveOccurrences(rule.exceptions, false)) {
      if (ruleIds.has(occ.ruleId)) {
        // Inside exceptions: positive occurrence negates rule (`neg`), negated occurrence supports rule (`pos`)
        edges.push({
          from: occ.ruleId,
          to: rule.id,
          kind: "ruleEffective",
          sign: occ.negated ? "pos" : "neg",
        });
      }
    }
    for (const ov of rule.overrides) {
      if (ov.kind === "modify") continue;
      if (ruleIds.has(ov.targetRuleId)) {
        edges.push({
          from: rule.id,
          to: ov.targetRuleId,
          kind: "override",
          sign: "neg",
        });
      }
    }
  }

  return edges;
}

function setsEqual(a: ReadonlySet<string>, b: ReadonlySet<string>): boolean {
  if (a.size !== b.size) return false;
  for (const x of a) {
    if (!b.has(x)) return false;
  }
  return true;
}

/**
 * Computes exact 3-valued Well-Founded Semantics via Van Gelder's Alternating Fixed-Point (AFP)
 * and analyzes stratification & minimal negative cycles via Tarjan SCC.
 */
export function solveWellFoundedPackage(
  prepared: ReadonlyArray<PreparedRuleContext>,
  evalOpts: EvalConditionOptions,
): WellFoundedResolution {
  const rules = prepared.map((p) => p.rule);
  const allIds = rules.map((r) => r.id);
  const idSet = new Set(allIds);

  const attackersOf = new Map<
    string,
    Array<{
      readonly attackerId: string;
      readonly label: string;
      readonly kind: "exclude" | "rebut" | "invalidate";
      readonly invalidationScope?: InvalidationScope;
    }>
  >();
  const modifiersOf = new Map<string, Array<ActiveModifierAttachment>>();

  for (const id of allIds) {
    attackersOf.set(id, []);
    modifiersOf.set(id, []);
  }

  for (const rule of rules) {
    for (const ov of rule.overrides) {
      if (!idSet.has(ov.targetRuleId)) continue;
      const kind = ov.kind ?? "exclude";
      if (kind === "modify") {
        modifiersOf.get(ov.targetRuleId)!.push({
          modifierRule: rule,
          edge: ov,
          label: `${rule.id}(${ov.reason}:modify)`,
        });
      } else {
        attackersOf.get(ov.targetRuleId)!.push({
          attackerId: rule.id,
          label: `${rule.id}(${ov.reason}${ov.kind ? `:${ov.kind}` : ""})`,
          kind,
          ...(ov.invalidationScope ? { invalidationScope: ov.invalidationScope } : {}),
        });
      }
    }
  }

  const bodyActive = (
    ctx: PreparedRuleContext,
    posSet: ReadonlySet<string>,
    negSet: ReadonlySet<string>,
  ): boolean => {
    const pre3 = evalConditionExprSplitPolarity(
      ctx.rule.preconditions,
      false,
      posSet,
      negSet,
      ctx.rawFacts,
      ctx.burdenAssignment,
      evalOpts,
      {
        branch: "preconditions",
        proponentActor: ctx.proponentActor,
        slotsById: ctx.slotsById,
        rawSlotInputs: ctx.rawSlotInputs,
      },
    );
    if (pre3 !== "true") return false;
    if (!ctx.rule.exceptions) return true;
    const exc3 = evalConditionExprSplitPolarity(
      ctx.rule.exceptions,
      true,
      posSet,
      negSet,
      ctx.rawFacts,
      ctx.burdenAssignment,
      evalOpts,
      {
        branch: "exceptions",
        proponentActor: ctx.proponentActor,
        slotsById: ctx.slotsById,
        rawSlotInputs: ctx.rawSlotInputs,
      },
    );
    return exc3 !== "true";
  };

  /**
   * Inner least fixed point $\Gamma(S) = \text{lfp}(T_S)$:
   * monotonic in `posSet` ($P$), anti-monotonic in `negSet` ($S$).
   */
  const gamma = (negSet: ReadonlySet<string>): Set<string> => {
    let cur = new Set<string>();
    const maxInner = Math.max(1, prepared.length + 1);
    for (let i = 0; i < maxInner; i++) {
      const next = new Set<string>();
      for (const ctx of prepared) {
        const id = ctx.rule.id;
        const attackers = attackersOf.get(id) ?? [];
        if (attackers.some((a) => negSet.has(a.attackerId))) continue;
        if (bodyActive(ctx, cur, negSet)) {
          next.add(id);
        }
      }
      if (setsEqual(cur, next)) break;
      cur = next;
    }
    return cur;
  };

  // Van Gelder Alternating Fixed-Point: L_{k+1} = Gamma(Gamma(L_k))
  let lower = new Set<string>();
  let upper = new Set<string>();
  let iterations = 0;
  const maxOuter = Math.max(1, prepared.length + 1);

  for (let k = 0; k < maxOuter; k++) {
    iterations++;
    upper = gamma(lower);
    const nextLower = gamma(upper);
    if (setsEqual(lower, nextLower)) {
      lower = nextLower;
      break;
    }
    lower = nextLower;
  }

  const inSet = lower;
  const undecidedSet = new Set<string>();
  const outSet = new Set<string>();
  for (const id of allIds) {
    if (inSet.has(id)) continue;
    if (upper.has(id)) undecidedSet.add(id);
    else outSet.add(id);
  }

  // Defeat & invalidation attribution for OUT rules whose body was otherwise active
  const defeatedBy = new Map<string, string[]>();
  const invalidatedIds = new Set<string>();
  const invalidationScopes = new Map<string, InvalidationScope[]>();
  for (const ctx of prepared) {
    const id = ctx.rule.id;
    if (!outSet.has(id)) continue;
    const winningAttackers = (attackersOf.get(id) ?? []).filter((a) => inSet.has(a.attackerId));
    if (winningAttackers.length > 0 && bodyActive(ctx, upper, inSet)) {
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

  // Non-destructive `modify` annotations & executable attachments from IN modifiers to IN targets
  const modifiedBy = new Map<string, string[]>();
  const activeModifiers = new Map<string, ActiveModifierAttachment[]>();
  for (const id of inSet) {
    const activeMods = (modifiersOf.get(id) ?? []).filter((m) => inSet.has(m.modifierRule.id));
    if (activeMods.length > 0) {
      modifiedBy.set(
        id,
        activeMods.map((m) => m.label),
      );
      activeModifiers.set(id, activeMods);
    }
  }

  // Static stratification via Tarjan SCC on full signed dependency graph
  const allEdges = buildSignedDependencyGraph(rules);
  const fullSccs = tarjanSCC(allIds, allEdges);
  let isStratified = true;
  for (const comp of fullSccs) {
    const compSet = new Set(comp);
    const hasNegInternal = allEdges.some(
      (e) => e.sign === "neg" && compSet.has(e.from) && compSet.has(e.to),
    );
    if (hasNegInternal) {
      isStratified = false;
      break;
    }
  }

  // Dynamic convergence status & minimal negative cycle extraction over UNDECIDED subgraph
  let convergenceStatus: ConvergenceStatus = "CONVERGED";
  const oscillatingCycles: ReadonlyArray<string>[] = [];
  const undecidedCycles: ReadonlyArray<string>[] = [];

  if (undecidedSet.size > 0) {
    const uNodes = [...undecidedSet];
    const uEdges = allEdges.filter((e) => undecidedSet.has(e.from) && undecidedSet.has(e.to));
    const uSccs = tarjanSCC(uNodes, uEdges);
    let hasRuleEffectiveFeedback = false;

    for (const comp of uSccs) {
      const compSet = new Set(comp);
      const compEdges = uEdges.filter((e) => compSet.has(e.from) && compSet.has(e.to));
      const hasNeg = compEdges.some((e) => e.sign === "neg");
      if (!hasNeg) continue;

      const cycles = extractMinimalNegativeCycles(compSet, compEdges);
      const involvesRuleEffective = compEdges.some((e) => e.kind === "ruleEffective");
      if (involvesRuleEffective) {
        hasRuleEffectiveFeedback = true;
        oscillatingCycles.push(...cycles);
      } else {
        undecidedCycles.push(...cycles);
      }
    }

    convergenceStatus = hasRuleEffectiveFeedback ? "OSCILLATION_DETECTED" : "WELL_FOUNDED_UNDECIDED";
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
    isStratified,
    convergenceStatus,
    oscillatingCycles,
    undecidedCycles,
    iterations,
  };
}
