/**
 * Application Service: 3-Valued Van Gelder Alternating Fixed-Point (Well-Founded Semantics)
 * over the 4-Component Product Lattice (A, P, C, E), Interval-Monotonic `preActivation`
 * Modification, & Parity-Exact Tarjan SCC Cycle Analyzer (v0.6).
 *
 * Pure Application Layer: ZERO I/O.
 *
 * Mathematical guarantees (see `docs/semantics/well-founded-semantics.md`):
 *   1. Omitted preconditions (`pre_adj === "unknown"`) place rule B into `UNDECIDED` (NEVER `OUT`),
 *      so `C := NOT ruleEffective(B)` also stays `UNDECIDED` (`EPISTEMICALLY_UNDECIDED`).
 *   2. Typed `NormDependency` (`normValid`, `conditionsSatisfied`, `procedurallyEstablished`,
 *      `normAccepted`, `legalEffectObtained`) preserves monotonicity across `(A, P, C, E)`.
 *   3. `preActivation` modifiers (`additionalPreconditions`, `additionalExceptions`, `parameterMods`)
 *      are integrated interval-monotonically inside WFS so $L_k \subseteq L_{k+1} \subseteq U_{k+1} \subseteq U_k$.
 *   4. Parity-doubled BFS on $V \times \{0,1\}$ distinguishes `ODD_CYCLE_UNDECIDED` (0 stable models)
 *      from `WELL_FOUNDED_UNDECIDED` (even-parity negative cycles, e.g. mutual override `A <-> B`).
 */

import {
  NORM_RANK_LEVEL,
  collectRuleEffectiveOccurrences,
  evalConditionExprSplitPolarity,
  evalValueExpr,
  type ConditionExpr,
  type EvalConditionOptions,
  type FactMap,
  type InvalidationScope,
  type NormDependency,
  type OverrideEdge,
  type QuantitativeOutputModification,
  type RuleEffectiveResolver,
  type SlotAssignment3,
  type SlotInputMap,
  type StatutoryRule,
  type StatutorySlot,
  type Truth3,
  type ValueEvalResult,
} from "../domain/index.ts";

export type ConvergenceStatus =
  | "CONVERGED"
  | "EPISTEMICALLY_UNDECIDED"
  | "WELL_FOUNDED_UNDECIDED"
  | "ODD_CYCLE_UNDECIDED";

export interface SignedDependencyEdge {
  readonly from: string;
  readonly to: string;
  readonly kind: "ruleEffective" | "override" | "preModify";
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

function compareAttachmentPriority(a: ActiveModifierAttachment, b: ActiveModifierAttachment): number {
  const rankDiff = NORM_RANK_LEVEL[b.modifierRule.rank] - NORM_RANK_LEVEL[a.modifierRule.rank];
  if (rankDiff !== 0) return rankDiff;
  if (b.modifierRule.source.effectiveFrom !== a.modifierRule.source.effectiveFrom) {
    return b.modifierRule.source.effectiveFrom.localeCompare(a.modifierRule.source.effectiveFrom);
  }
  return a.modifierRule.id.localeCompare(b.modifierRule.id);
}

function sameAttachmentPriority(a: ActiveModifierAttachment, b: ActiveModifierAttachment): boolean {
  return (
    NORM_RANK_LEVEL[a.modifierRule.rank] === NORM_RANK_LEVEL[b.modifierRule.rank] &&
    a.modifierRule.source.effectiveFrom === b.modifierRule.source.effectiveFrom
  );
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

/**
 * Exact polynomial odd-parity negative cycle extraction via parity-doubled BFS on $V \times \{0,1\}$.
 * For each negative edge `u -> v`, searches for the shortest even-parity path from `(v, 0)` to `(u, 0)`
 * so that prepending the negative edge `u -> v` yields an odd-parity closed cycle.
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

    // BFS on (node, parity) from (e.to, 0) to (e.from, 0)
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
      path.reverse(); // [e.to, ..., e.from]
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
        edges.push({
          from: occ.ruleId,
          to: rule.id,
          kind: "ruleEffective",
          sign: occ.negated ? "pos" : "neg",
        });
      }
    }
    for (const ov of rule.overrides) {
      if (!ruleIds.has(ov.targetRuleId)) continue;
      if (ov.kind === "modify") {
        if (ov.modification?.preActivation) {
          const pre = ov.modification.preActivation;
          if (pre.additionalPreconditions || pre.additionalExceptions) {
            edges.push({ from: rule.id, to: ov.targetRuleId, kind: "preModify", sign: "neg" });
          }
          if (pre.parameterMods && pre.parameterMods.length > 0) {
            // Parameter modification can narrow (neg) or relax (pos); record conservative negative edge for stratification
            edges.push({ from: rule.id, to: ov.targetRuleId, kind: "preModify", sign: "neg" });
          }
        }
        continue;
      }
      edges.push({
        from: rule.id,
        to: ov.targetRuleId,
        kind: "override",
        sign: "neg",
      });
    }
  }

  return edges;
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

  const out: Record<string, ValueEvalResult> = {};
  for (const [k, expr] of Object.entries(baseParams)) {
    out[k] = evalValueExpr(expr, {
      facts,
      timeline: evalOpts.timeline,
      tables: evalOpts.tables,
      slotAssignment,
      isHoliday: evalOpts.isHoliday,
    });
  }

  if (activeParamAttachments.length === 0) {
    return { params: Object.freeze(out), conflicts: Object.freeze([]) };
  }

  const sorted = [...activeParamAttachments].sort(compareAttachmentPriority);
  const replaceWriters = new Map<string, { att: ActiveModifierAttachment; value: number }>();
  const conflicts: PreActivationConflict[] = [];

  for (const att of sorted) {
    const paramMods: ReadonlyArray<QuantitativeOutputModification> =
      att.edge.modification?.preActivation?.parameterMods ?? [];
    for (const pm of paramMods) {
      const cur = out[pm.outputKey];
      if (!cur) continue;
      let modRes: ValueEvalResult;
      if (pm.expr) {
        modRes = evalValueExpr(pm.expr, {
          facts,
          timeline: evalOpts.timeline,
          tables: evalOpts.tables,
          slotAssignment,
          isHoliday: evalOpts.isHoliday,
        });
      } else if (pm.constantValue !== undefined) {
        modRes = {
          status: "known",
          ok: true,
          value: pm.constantValue,
          matchedTableRecordIds: [],
          unknownDependencies: [],
        };
      } else {
        continue;
      }

      if (modRes.status !== "known" || modRes.value === null) {
        out[pm.outputKey] = {
          status: modRes.status === "error" ? "error" : "unknown",
          ok: false,
          value: null,
          matchedTableRecordIds: [],
          unknownDependencies: [...new Set([...cur.unknownDependencies, ...modRes.unknownDependencies])],
          ...(modRes.error ? { error: modRes.error } : {}),
        };
        continue;
      }

      if (pm.strategy === "replace") {
        const prev = replaceWriters.get(pm.outputKey);
        if (prev && sameAttachmentPriority(prev.att, att) && prev.value !== modRes.value) {
          conflicts.push(
            Object.freeze({
              targetRuleId: rule.id,
              paramKey: pm.outputKey,
              modifierAId: prev.att.modifierRule.id,
              modifierBId: att.modifierRule.id,
              detail: `동일 우선순위 preActivation parameterMod '${pm.outputKey}' 충돌 (${prev.value} vs ${modRes.value})`,
            }),
          );
          out[pm.outputKey] = {
            status: "unknown",
            ok: false,
            value: null,
            matchedTableRecordIds: [],
            unknownDependencies: [`paramConflict:${pm.outputKey}`],
          };
        } else if (!prev) {
          out[pm.outputKey] = modRes;
          replaceWriters.set(pm.outputKey, { att, value: modRes.value });
        }
      } else if (cur.status === "known" && cur.value !== null) {
        const nextVal =
          pm.strategy === "capMin" ? Math.min(cur.value, modRes.value) : Math.max(cur.value, modRes.value);
        out[pm.outputKey] = {
          ...cur,
          value: nextVal,
        };
      }
    }
  }

  return { params: Object.freeze(out), conflicts: Object.freeze(conflicts) };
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

/**
 * Computes exact 3-valued Well-Founded Semantics via Van Gelder's Alternating Fixed-Point (AFP)
 * over the 4-component product lattice `(A, P, C, E)` with interval-monotonic `preActivation`
 * modification and parity-exact Tarjan SCC cycle classification.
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
  const invalidatorsOf = new Map<string, string[]>();
  const modifiersOf = new Map<string, Array<ActiveModifierAttachment>>();
  const preGuardModifiersOf = new Map<string, Array<ActiveModifierAttachment>>();
  const preParamModifiersOf = new Map<string, Array<ActiveModifierAttachment>>();

  for (const id of allIds) {
    attackersOf.set(id, []);
    invalidatorsOf.set(id, []);
    modifiersOf.set(id, []);
    preGuardModifiersOf.set(id, []);
    preParamModifiersOf.set(id, []);
  }

  for (const rule of rules) {
    for (const ov of rule.overrides) {
      if (!idSet.has(ov.targetRuleId)) continue;
      const kind = ov.kind ?? "exclude";
      if (kind === "modify") {
        const att: ActiveModifierAttachment = {
          modifierRule: rule,
          edge: ov,
          label: `${rule.id}(${ov.reason}:modify)`,
        };
        modifiersOf.get(ov.targetRuleId)!.push(att);
        const pre = ov.modification?.preActivation;
        if (pre?.additionalPreconditions || pre?.additionalExceptions) {
          preGuardModifiersOf.get(ov.targetRuleId)!.push(att);
        }
        if (pre?.parameterMods && pre.parameterMods.length > 0) {
          preParamModifiersOf.get(ov.targetRuleId)!.push(att);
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

  const makeRuleResolver = (
    posState: ProductState,
    negState: ProductState,
  ): RuleEffectiveResolver => {
    return (ruleId, dep, isNeg) => {
      if (dep === "normValid") {
        if (!idSet.has(ruleId)) return { truth: "false", unknownDependencies: [] };
        const invs = invalidatorsOf.get(ruleId) ?? [];
        // Positive read: valid iff no invalidator in negState.A (anti-monotone in negState.A)
        // Negative read (inside NOT): returns "false" (invalidated) iff some invalidator in posState.A (so NOT is monotone in posState.A)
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

  const evalProceduralBody = (
    ctx: PreparedRuleContext,
    posState: ProductState,
    negState: ProductState,
    guardAttachments: ReadonlyArray<ActiveModifierAttachment>,
    paramAttachments: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
  ): boolean => {
    const resolver = makeRuleResolver(posState, negState);
    const { params } = resolveParametersUnderModifiers(
      ctx.rule,
      paramAttachments,
      ctx.rawFacts,
      ctx.burdenAssignment,
      evalOpts,
    );
    const optsWithParams: EvalConditionOptions = {
      ...evalOpts,
      resolvedParameters: params,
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

    const pre3 = evalConditionExprSplitPolarity(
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
    );

    if (bound === "lower" ? pre3 !== "true" : pre3 === "false") return false;

    const excArgs: ConditionExpr[] = [];
    if (ctx.rule.exceptions) excArgs.push(ctx.rule.exceptions);
    excArgs.push(...extraExcs);
    if (excArgs.length === 0) return true;

    const effectiveExc: ConditionExpr =
      excArgs.length === 1 ? excArgs[0]! : { op: "or", args: excArgs };

    const exc3 = evalConditionExprSplitPolarity(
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
    );
    return exc3 !== "true";
  };

  const evalEpistemicBody = (
    ctx: PreparedRuleContext,
    posState: ProductState,
    negState: ProductState,
    paramAttachments: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
  ): boolean => {
    const resolver = makeRuleResolver(posState, negState);
    const { params } = resolveParametersUnderModifiers(
      ctx.rule,
      paramAttachments,
      ctx.rawFacts,
      ctx.burdenAssignment,
      evalOpts,
    );
    const optsWithParams: EvalConditionOptions = {
      ...evalOpts,
      resolvedParameters: params,
    };
    const pre3 = evalConditionExprSplitPolarity(
      ctx.rule.preconditions,
      false,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      undefined,
      "$",
      resolver,
    );
    if (bound === "lower" ? pre3 !== "true" : pre3 === "false") return false;
    if (!ctx.rule.exceptions) return true;
    const exc3 = evalConditionExprSplitPolarity(
      ctx.rule.exceptions,
      true,
      posState.A,
      negState.A,
      ctx.rawFacts,
      ctx.burdenAssignment,
      optsWithParams,
      undefined,
      "$",
      resolver,
    );
    return bound === "lower" ? exc3 === "false" : exc3 !== "true";
  };

  const checkLegalEffectObtained = (
    ctx: PreparedRuleContext,
    activeModSet: ReadonlySet<string>,
    paramAttachments: ReadonlyArray<ActiveModifierAttachment>,
    bound: "lower" | "upper",
  ): boolean => {
    const postMods = (modifiersOf.get(ctx.rule.id) ?? []).filter((m) =>
      activeModSet.has(m.modifierRule.id),
    );
    const baseWasVoidOrUnenf =
      ctx.rule.validityEffect?.kind === "void" ||
      ctx.rule.validityEffect?.kind === "unenforceable" ||
      ctx.rule.validityEffect?.kind === "pendingVoid";
    if (!baseWasVoidOrUnenf) {
      for (const att of postMods) {
        const valOv =
          att.edge.modification?.postActivation?.validityOverride !== undefined
            ? att.edge.modification.postActivation.validityOverride
            : att.edge.modification?.validityOverride;
        if (
          valOv &&
          (valOv.kind === "void" || valOv.kind === "unenforceable" || valOv.kind === "pendingVoid")
        ) {
          return false;
        }
      }
    }
    if (ctx.rule.quantitativeOutputs) {
      const { params } = resolveParametersUnderModifiers(
        ctx.rule,
        paramAttachments,
        ctx.rawFacts,
        ctx.burdenAssignment,
        evalOpts,
      );
      for (const spec of Object.values(ctx.rule.quantitativeOutputs)) {
        const res = evalValueExpr(spec.expr, {
          facts: ctx.rawFacts,
          timeline: evalOpts.timeline,
          tables: evalOpts.tables,
          slotAssignment: ctx.burdenAssignment,
          isHoliday: evalOpts.isHoliday,
          resolvedParameters: params,
        });
        if (res.status === "error") return false;
        if (bound === "lower" && res.status !== "known") return false;
      }
    }
    return true;
  };

  /**
   * Inner least fixed point $\Gamma_L(S)$ or $\Gamma_U(S)$ on $\mathcal{P}(R)^4$:
   * strictly monotone in `cur` (pos) and anti-monotone in `negState` (neg).
   */
  const gamma = (negState: ProductState, bound: "lower" | "upper"): ProductState => {
    let cur = emptyProductState();
    const maxInner = Math.max(1, prepared.length * 4 + 1);

    for (let i = 0; i < maxInner; i++) {
      const nextA = new Set<string>();
      const nextP = new Set<string>();
      const nextC = new Set<string>();
      const nextE = new Set<string>();

      for (const ctx of prepared) {
        const id = ctx.rule.id;

        // 1) Pure K3 `conditionsSatisfied` (C) & raw `procedurallyEstablished` (P, without overrides/preGuards)
        if (evalEpistemicBody(ctx, cur, negState, [], bound)) {
          nextC.add(id);
        }
        if (evalProceduralBody(ctx, cur, negState, [], [], bound)) {
          nextP.add(id);
        }

        // 2) `normAccepted` (A): defeats by attackers in negState.A + interval-monotonic preActivation mods
        const attackers = attackersOf.get(id) ?? [];
        if (attackers.some((a) => negState.A.has(a.attackerId))) continue;

        const allGuards = preGuardModifiersOf.get(id) ?? [];
        const activeGuards = allGuards.filter((m) => negState.A.has(m.modifierRule.id));

        const allParamMods = preParamModifiersOf.get(id) ?? [];
        let accepted = false;
        if (allParamMods.length === 0) {
          accepted = evalProceduralBody(ctx, cur, negState, activeGuards, [], bound);
        } else if (bound === "lower") {
          // Interval [cur.A, negState.A]: must hold for ALL subsets W of undecided param mods (negState.A \ cur.A)
          const mustMods = allParamMods.filter((m) => cur.A.has(m.modifierRule.id));
          const maybeMods = allParamMods.filter(
            (m) => negState.A.has(m.modifierRule.id) && !cur.A.has(m.modifierRule.id),
          );
          if (maybeMods.length <= 4) {
            accepted = getSubsets(maybeMods).every((sub) =>
              evalProceduralBody(ctx, cur, negState, activeGuards, [...mustMods, ...sub], "lower"),
            );
          } else {
            // Conservative fallback for >4 simultaneous undecided param modifiers on a single rule
            accepted = false;
          }
        } else {
          // bound === "upper", interval [negState.A, negState.A ∪ cur.A]: must hold for SOME subset W of (cur.A \ negState.A)
          const mustMods = allParamMods.filter((m) => negState.A.has(m.modifierRule.id));
          const maybeMods = allParamMods.filter(
            (m) => cur.A.has(m.modifierRule.id) && !negState.A.has(m.modifierRule.id),
          );
          if (maybeMods.length <= 4) {
            accepted = getSubsets(maybeMods).some((sub) =>
              evalProceduralBody(ctx, cur, negState, activeGuards, [...mustMods, ...sub], "upper"),
            );
          } else {
            accepted = true;
          }
        }

        if (accepted) {
          nextA.add(id);
          // Anti-monotone in post-activation invalidators: check against negState.A (pessimistic for lower, optimistic for upper)
          const effectParamMods = allParamMods.filter((m) => cur.A.has(m.modifierRule.id));
          if (checkLegalEffectObtained(ctx, negState.A, effectParamMods, bound)) {
            nextE.add(id);
          }
        }
      }

      const next: ProductState = { A: nextA, P: nextP, C: nextC, E: nextE };
      if (productStatesEqual(cur, next)) break;
      cur = next;
    }

    return cur;
  };

  // Van Gelder 3-valued Alternating Fixed-Point:
  //   U_k = Gamma_U(L_k),   L_{k+1} = Gamma_L(U_k)
  let lower = emptyProductState();
  let upper = emptyProductState();
  let iterations = 0;
  const maxOuter = Math.max(1, prepared.length * 4 + 2);

  for (let k = 0; k < maxOuter; k++) {
    iterations++;
    upper = gamma(lower, "upper");
    const nextLower = gamma(upper, "lower");
    if (productStatesEqual(lower, nextLower)) {
      lower = nextLower;
      break;
    }
    lower = nextLower;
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

  // Per-rule 5-dimension NormDependency truths
  const toTruth3 = (id: string, lSet: ReadonlySet<string>, uSet: ReadonlySet<string>): Truth3 =>
    lSet.has(id) ? "true" : uSet.has(id) ? "unknown" : "false";

  const ruleDependencyTruths = new Map<string, Readonly<Record<NormDependency, Truth3>>>();
  for (const id of allIds) {
    const invs = invalidatorsOf.get(id) ?? [];
    const normValid: Truth3 = invs.some((a) => lower.A.has(a))
      ? "false"
      : invs.some((a) => upper.A.has(a))
        ? "unknown"
        : "true";
    ruleDependencyTruths.set(
      id,
      Object.freeze({
        normValid,
        conditionsSatisfied: toTruth3(id, lower.C, upper.C),
        procedurallyEstablished: toTruth3(id, lower.P, upper.P),
        normAccepted: toTruth3(id, lower.A, upper.A),
        legalEffectObtained: toTruth3(id, lower.E, upper.E),
      }),
    );
  }

  // Resolved parameters & pre-activation conflicts for final IN rules
  const resolvedParametersByRule = new Map<string, Readonly<Record<string, ValueEvalResult>>>();
  const preActivationConflictsByRule = new Map<string, ReadonlyArray<PreActivationConflict>>();
  for (const ctx of prepared) {
    const id = ctx.rule.id;
    const activeParamMods = (preParamModifiersOf.get(id) ?? []).filter((m) =>
      inSet.has(m.modifierRule.id),
    );
    const { params, conflicts } = resolveParametersUnderModifiers(
      ctx.rule,
      activeParamMods,
      ctx.rawFacts,
      ctx.burdenAssignment,
      evalOpts,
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

  // Non-destructive `modify` annotations & attachments from IN modifiers to IN targets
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

  // Parity-exact cycle classification over UNDECIDED subgraph
  let convergenceStatus: ConvergenceStatus = "CONVERGED";
  const oddNegativeCycles: ReadonlyArray<string>[] = [];
  const evenNegativeCycles: ReadonlyArray<string>[] = [];
  const cycleAffectedRuleIds = new Set<string>();

  if (undecidedSet.size > 0) {
    const uNodes = [...undecidedSet];
    const uEdges = allEdges.filter((e) => undecidedSet.has(e.from) && undecidedSet.has(e.to));
    const uSccs = tarjanSCC(uNodes, uEdges);

    for (const comp of uSccs) {
      const compSet = new Set(comp);
      const compEdges = uEdges.filter((e) => compSet.has(e.from) && compSet.has(e.to));
      if (!compEdges.some((e) => e.sign === "neg")) continue;

      const oddCycles = extractMinimalOddNegativeCycles(compSet, compEdges);
      if (oddCycles.length > 0) {
        oddNegativeCycles.push(...oddCycles);
      } else {
        evenNegativeCycles.push(...extractMinimalNegativeCycles(compSet, compEdges));
      }
    }

    // BFS forward along uEdges from negative-cycle nodes to distinguish cycle-affected vs purely epistemic undecided rules
    const uAdj = new Map<string, string[]>();
    for (const n of uNodes) uAdj.set(n, []);
    for (const e of uEdges) uAdj.get(e.from)!.push(e.to);
    const bfsQueue: string[] = [];
    for (const cyc of [...oddNegativeCycles, ...evenNegativeCycles]) {
      for (const n of cyc) {
        if (!cycleAffectedRuleIds.has(n)) {
          cycleAffectedRuleIds.add(n);
          bfsQueue.push(n);
        }
      }
    }
    while (bfsQueue.length > 0) {
      const cur = bfsQueue.shift()!;
      for (const nxt of uAdj.get(cur) ?? []) {
        if (!cycleAffectedRuleIds.has(nxt)) {
          cycleAffectedRuleIds.add(nxt);
          bfsQueue.push(nxt);
        }
      }
    }

    if (oddNegativeCycles.length > 0) {
      convergenceStatus = "ODD_CYCLE_UNDECIDED";
    } else if (evenNegativeCycles.length > 0) {
      convergenceStatus = "WELL_FOUNDED_UNDECIDED";
    } else {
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
