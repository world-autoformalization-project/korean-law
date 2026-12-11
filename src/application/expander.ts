/**
 * Application Service: Mutatis Mutandis Expander (준용 자동 전개기)
 *
 * Transforms declarative `mutatisMutandis` references into concrete Derived `StatutoryRule`s
 * by cloning the target rule's AST (`preconditions`, `exceptions`, `effect`, `temporalEffect`,
 * `quantitativeOutputs`), applying term & fact-key substitutions, stripping `excludedClauses`,
 * filtering unused slots, and recording full `derivedFrom` provenance.
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  canonicalJudgmentKey,
  collectConditionClauseTokens,
  collectSlotIds,
  collectValueExprSlotIds,
  isActionTerm,
  type ActionSpec,
  type ActionTermModification,
  type BurdenOfProofSpec,
  type ConditionExpr,
  type HohfeldPosition,
  type JudgmentConclusionSpec,
  type JudgmentKey,
  type MutatisMutandis,
  type QuantitativeOutputModification,
  type QuantitativeOutputSpec,
  type RuleModification,
  type StatutePackage,
  type StatutoryRule,
  type TemporalConditionCheck,
  type TemporalEffect,
  type ValueExpr,
} from "../domain/index.ts";

export interface MutatisMutandisRuleExpansionResult {
  readonly expandedRules: ReadonlyArray<StatutoryRule>;
  readonly derivedRules: ReadonlyArray<StatutoryRule>;
  readonly cycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly errors: ReadonlyArray<string>;
}

export interface MutatisMutandisExpansionResult {
  readonly expandedPackage: StatutePackage;
  readonly derivedRules: ReadonlyArray<StatutoryRule>;
  readonly cycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly errors: ReadonlyArray<string>;
}

function applyTermSubs(
  text: string,
  subs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): string {
  let out = text;
  for (const s of subs) {
    if (s.from.length > 0) {
      out = out.split(s.from).join(s.to);
    }
  }
  return out;
}

function subFactKey(
  key: string,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): string {
  for (const s of factSubs) {
    if (s.from === key) return s.to;
  }
  return key;
}

function nodeMatchesExcluded(expr: ConditionExpr, excluded: ReadonlySet<string>): boolean {
  if (expr.clauseId && excluded.has(expr.clauseId)) return true;
  if ("label" in expr && excluded.has(expr.label)) return true;
  switch (expr.op) {
    case "fact":
    case "cmp":
      return excluded.has(expr.key);
    case "slot":
      return excluded.has(expr.slotId);
    case "ruleEffective":
      return excluded.has(expr.ruleId);
    case "judgment":
      return excluded.has(canonicalJudgmentKey(expr.key));
    default:
      return false;
  }
}

function transformJudgmentKey(
  key: JudgmentKey,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  subRuleId?: (id: string) => string,
): JudgmentKey {
  switch (key.kind) {
    case "normValid":
      return { kind: "normValid", normId: subRuleId ? subRuleId(key.normId) : key.normId };
    case "institutionalFact":
      return {
        kind: "institutionalFact",
        predicateId: subFactKey(key.predicateId, factSubs),
        args: key.args.map((a) => applyTermSubs(subFactKey(a, factSubs), termSubs)),
      };
    case "juralPosition":
      return {
        kind: "juralPosition",
        position: transformHohfeld(key.position, termSubs, factSubs),
      };
    case "actValidity":
      return {
        kind: "actValidity",
        targetAct: applyTermSubs(subFactKey(key.targetAct, factSubs), termSubs),
      };
    case "measure":
      return {
        ...key,
        measureId: subFactKey(key.measureId, factSubs),
        args: key.args.map((a) => applyTermSubs(subFactKey(a, factSubs), termSubs)),
      };
  }
}

function transformJudgmentConclusionSpec(
  spec: JudgmentConclusionSpec,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  excluded: ReadonlySet<string>,
  subRuleId?: (id: string) => string,
): JudgmentConclusionSpec {
  switch (spec.kind) {
    case "normValid":
      return { kind: "normValid", normId: subRuleId ? subRuleId(spec.normId) : spec.normId };
    case "institutionalFact":
      return {
        kind: "institutionalFact",
        predicateId: subFactKey(spec.predicateId, factSubs),
        args: spec.args.map((a) => applyTermSubs(subFactKey(a, factSubs), termSubs)),
      };
    case "juralPosition":
      return {
        kind: "juralPosition",
        position: transformHohfeld(spec.position, termSubs, factSubs),
      };
    case "actValidity":
      return {
        kind: "actValidity",
        targetAct: applyTermSubs(subFactKey(spec.targetAct, factSubs), termSubs),
        validity: spec.validity,
      };
    case "measure":
      return {
        ...spec,
        measureId: subFactKey(spec.measureId, factSubs),
        args: spec.args.map((a) => applyTermSubs(subFactKey(a, factSubs), termSubs)),
        expr: transformValueExpr(spec.expr, termSubs, factSubs, excluded, subRuleId),
        ...(spec.label ? { label: applyTermSubs(spec.label, termSubs) } : {}),
      };
  }
}

function transformTemporalCheck(
  check: TemporalConditionCheck,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): TemporalConditionCheck {
  switch (check.kind) {
    case "nextDayZeroHourReached":
      return {
        ...check,
        requiredEventKeys: check.requiredEventKeys.map((k) => subFactKey(k, factSubs)),
        ...(check.asOfEventKey ? { asOfEventKey: subFactKey(check.asOfEventKey, factSubs) } : {}),
      };
    case "periodElapsed":
      return {
        ...check,
        fromEventKey: subFactKey(check.fromEventKey, factSubs),
        ...(check.asOfEventKey ? { asOfEventKey: subFactKey(check.asOfEventKey, factSubs) } : {}),
      };
    case "withinBackwardMonthWindow":
      return {
        ...check,
        referenceExpiryEventKey: subFactKey(check.referenceExpiryEventKey, factSubs),
        ...(check.eventKey ? { eventKey: subFactKey(check.eventKey, factSubs) } : {}),
      };
    case "dateBefore":
    case "dateOnOrBefore":
    case "dateAfter":
    case "dateOnOrAfter":
      return {
        ...check,
        leftEventKey: subFactKey(check.leftEventKey, factSubs),
        rightEventKey: subFactKey(check.rightEventKey, factSubs),
      };
  }
}

function transformValueExpr(
  expr: ValueExpr,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  excluded: ReadonlySet<string>,
  subRuleId?: (id: string) => string,
): ValueExpr {
  switch (expr.op) {
    case "const":
      return {
        ...expr,
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    case "factNum":
      return {
        ...expr,
        key: subFactKey(expr.key, factSubs),
        label: applyTermSubs(expr.label, termSubs),
      };
    case "param":
      return {
        ...expr,
        label: applyTermSubs(expr.label, termSubs),
        ...(expr.defaultExpr
          ? { defaultExpr: transformValueExpr(expr.defaultExpr, termSubs, factSubs, excluded, subRuleId) }
          : {}),
      };
    case "add":
    case "mul":
    case "min":
    case "max":
      return {
        ...expr,
        args: expr.args.map((a) => transformValueExpr(a, termSubs, factSubs, excluded, subRuleId)),
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    case "sub":
      return {
        ...expr,
        left: transformValueExpr(expr.left, termSubs, factSubs, excluded, subRuleId),
        right: transformValueExpr(expr.right, termSubs, factSubs, excluded, subRuleId),
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    case "divFloor":
    case "divRatio":
      return {
        ...expr,
        numerator: transformValueExpr(expr.numerator, termSubs, factSubs, excluded, subRuleId),
        denominator: transformValueExpr(expr.denominator, termSubs, factSubs, excluded, subRuleId),
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    case "clamp":
      return {
        ...expr,
        value: transformValueExpr(expr.value, termSubs, factSubs, excluded, subRuleId),
        minVal: transformValueExpr(expr.minVal, termSubs, factSubs, excluded, subRuleId),
        maxVal: transformValueExpr(expr.maxVal, termSubs, factSubs, excluded, subRuleId),
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    case "if": {
      const cond = transformConditionExpr(expr.condition, termSubs, factSubs, excluded, subRuleId);
      const thenExpr = transformValueExpr(expr.thenExpr, termSubs, factSubs, excluded, subRuleId);
      const elseExpr = transformValueExpr(expr.elseExpr, termSubs, factSubs, excluded, subRuleId);
      if (!cond) return thenExpr;
      return {
        ...expr,
        condition: cond,
        thenExpr,
        elseExpr,
        ...(expr.label ? { label: applyTermSubs(expr.label, termSubs) } : {}),
      };
    }
    case "tableLookup": {
      const nextMatch: Record<string, string> = {};
      for (const [col, fk] of Object.entries(expr.matchFactKeys)) {
        nextMatch[col] = subFactKey(fk, factSubs);
      }
      return {
        ...expr,
        matchFactKeys: nextMatch,
        ...(expr.temporalAnchorKey
          ? { temporalAnchorKey: subFactKey(expr.temporalAnchorKey, factSubs) }
          : {}),
        label: applyTermSubs(expr.label, termSubs),
      };
    }
  }
}

function transformBurdenOfProof(
  bop: BurdenOfProofSpec | undefined,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): BurdenOfProofSpec | undefined {
  if (!bop) return undefined;
  return {
    ...bop,
    ...(bop.bearer ? { bearer: applyTermSubs(bop.bearer, termSubs) } : {}),
  };
}

function transformConditionExpr(
  expr: ConditionExpr,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  excluded: ReadonlySet<string>,
  subRuleId?: (id: string) => string,
): ConditionExpr | null {
  if (nodeMatchesExcluded(expr, excluded)) return null;

  switch (expr.op) {
    case "fact":
      return {
        ...expr,
        key: subFactKey(expr.key, factSubs),
        label: applyTermSubs(expr.label, termSubs),
        ...(expr.burdenOfProof ? { burdenOfProof: transformBurdenOfProof(expr.burdenOfProof, termSubs) } : {}),
      };
    case "slot":
      return {
        ...expr,
        label: applyTermSubs(expr.label, termSubs),
        ...(expr.burdenOfProof ? { burdenOfProof: transformBurdenOfProof(expr.burdenOfProof, termSubs) } : {}),
      };
    case "ruleEffective":
      return {
        ...expr,
        ruleId: subRuleId ? subRuleId(expr.ruleId) : expr.ruleId,
        label: applyTermSubs(expr.label, termSubs),
      };
    case "judgment":
      return {
        ...expr,
        key: transformJudgmentKey(expr.key, termSubs, factSubs, subRuleId),
        label: applyTermSubs(expr.label, termSubs),
      };
    case "cmp":
      return {
        ...expr,
        key: subFactKey(expr.key, factSubs),
        label: applyTermSubs(expr.label, termSubs),
        ...(expr.burdenOfProof ? { burdenOfProof: transformBurdenOfProof(expr.burdenOfProof, termSubs) } : {}),
      };
    case "cmpExpr":
      return {
        ...expr,
        left: transformValueExpr(expr.left, termSubs, factSubs, excluded, subRuleId),
        right: transformValueExpr(expr.right, termSubs, factSubs, excluded, subRuleId),
        label: applyTermSubs(expr.label, termSubs),
      };
    case "temporal":
      return {
        ...expr,
        check: transformTemporalCheck(expr.check, factSubs),
        label: applyTermSubs(expr.label, termSubs),
      };
    case "not": {
      const arg = transformConditionExpr(expr.arg, termSubs, factSubs, excluded, subRuleId);
      if (!arg) return null;
      return { ...expr, arg };
    }
    case "and":
    case "or": {
      const args: ConditionExpr[] = [];
      for (const a of expr.args) {
        const transformed = transformConditionExpr(a, termSubs, factSubs, excluded, subRuleId);
        if (transformed) args.push(transformed);
      }
      if (args.length === 0) return null;
      if (args.length === 1) return args[0]!;
      return { ...expr, args };
    }
    case "guardedFallback": {
      const primary = transformConditionExpr(expr.primary, termSubs, factSubs, excluded, subRuleId);
      const fallback = transformConditionExpr(expr.fallback, termSubs, factSubs, excluded, subRuleId);
      if (!primary && !fallback) return null;
      if (!primary) return fallback;
      if (!fallback) return primary;
      return {
        ...expr,
        canonicalKeys: expr.canonicalKeys.map((k) => subFactKey(k, factSubs)),
        primary,
        fallback,
        label: applyTermSubs(expr.label, termSubs),
      };
    }
  }
}

function transformActionSpec(
  spec: ActionSpec,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): ActionSpec {
  if (!isActionTerm(spec)) {
    return applyTermSubs(spec, termSubs);
  }
  return Object.freeze({
    ...spec,
    actionId: subFactKey(spec.actionId, factSubs),
    ...(spec.object ? { object: applyTermSubs(spec.object, termSubs) } : {}),
    ...(spec.label ? { label: applyTermSubs(spec.label, termSubs) } : {}),
  });
}

function transformHohfeld(
  pos: HohfeldPosition,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): HohfeldPosition {
  const subActor = (actor: string) => applyTermSubs(actor, termSubs);
  switch (pos.kind) {
    case "claim":
      return {
        kind: "claim",
        holder: subActor(pos.holder),
        counterparty: subActor(pos.counterparty),
        action: transformActionSpec(pos.action, termSubs, factSubs),
      };
    case "duty":
      return {
        kind: "duty",
        bearer: subActor(pos.bearer),
        beneficiary: subActor(pos.beneficiary),
        action: transformActionSpec(pos.action, termSubs, factSubs),
      };
    case "privilege":
      return {
        kind: "privilege",
        holder: subActor(pos.holder),
        counterparty: subActor(pos.counterparty),
        action: transformActionSpec(pos.action, termSubs, factSubs),
      };
    case "noRight":
      return {
        kind: "noRight",
        bearer: subActor(pos.bearer),
        counterparty: subActor(pos.counterparty),
        action: transformActionSpec(pos.action, termSubs, factSubs),
      };
    case "power":
      return {
        kind: "power",
        holder: subActor(pos.holder),
        subject: subActor(pos.subject),
        legalChange: transformActionSpec(pos.legalChange, termSubs, factSubs),
      };
    case "liability":
      return {
        kind: "liability",
        bearer: subActor(pos.bearer),
        actor: subActor(pos.actor),
        legalChange: transformActionSpec(pos.legalChange, termSubs, factSubs),
      };
    case "immunity":
      return {
        kind: "immunity",
        holder: subActor(pos.holder),
        counterparty: subActor(pos.counterparty),
        protectedStatus: transformActionSpec(pos.protectedStatus, termSubs, factSubs),
      };
    case "disability":
      return {
        kind: "disability",
        bearer: subActor(pos.bearer),
        counterparty: subActor(pos.counterparty),
        blockedChange: transformActionSpec(pos.blockedChange, termSubs, factSubs),
      };
  }
}

function transformTemporalEffect(
  te: TemporalEffect,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): TemporalEffect {
  switch (te.kind) {
    case "immediate":
      return {
        ...te,
        anchorEventKey: subFactKey(te.anchorEventKey, factSubs),
        ...(te.label ? { label: applyTermSubs(te.label, termSubs) } : {}),
      };
    case "nextDayZeroHour":
      return {
        ...te,
        anchorEventKeys: te.anchorEventKeys.map((k) => subFactKey(k, factSubs)),
        ...(te.label ? { label: applyTermSubs(te.label, termSubs) } : {}),
      };
    case "afterPeriod":
      return {
        ...te,
        anchorEventKey: subFactKey(te.anchorEventKey, factSubs),
        ...(te.label ? { label: applyTermSubs(te.label, termSubs) } : {}),
      };
    case "withinBackwardWindow":
      return {
        ...te,
        referenceEventKey: subFactKey(te.referenceEventKey, factSubs),
        ...(te.label ? { label: applyTermSubs(te.label, termSubs) } : {}),
      };
    case "durationExtension":
      return {
        ...te,
        ...(te.label ? { label: applyTermSubs(te.label, termSubs) } : {}),
      };
  }
}

/** Detects directed cycles in the `mutatisMutandis` graph (e.g., A -> B -> A) */
export function detectMutatisMutandisCycles(
  rules: ReadonlyArray<StatutoryRule>,
): ReadonlyArray<ReadonlyArray<string>> {
  const nextByRule = new Map<string, string>();
  for (const r of rules) {
    if (r.mutatisMutandis) {
      nextByRule.set(r.id, r.mutatisMutandis.targetRuleId);
    }
  }

  const visited = new Set<string>();
  const cycles: string[][] = [];

  for (const start of nextByRule.keys()) {
    if (visited.has(start)) continue;
    const path: string[] = [];
    const indexInPath = new Map<string, number>();
    let curr: string | undefined = start;

    while (curr !== undefined) {
      if (indexInPath.has(curr)) {
        const cycleStart = indexInPath.get(curr)!;
        cycles.push([...path.slice(cycleStart), curr]);
        break;
      }
      if (visited.has(curr)) break;
      indexInPath.set(curr, path.length);
      path.push(curr);
      visited.add(curr);
      curr = nextByRule.get(curr);
    }
  }

  return cycles;
}

/** Returns any `excludedClauses` identifiers that do not match any clause in `targetRule` */
export function findUnmatchedExcludedClauses(
  targetRule: StatutoryRule,
  mm: MutatisMutandis,
): ReadonlyArray<string> {
  if (mm.excludedClauses.length === 0) return [];
  const available = collectConditionClauseTokens(targetRule.preconditions);
  collectConditionClauseTokens(targetRule.exceptions, available);
  return mm.excludedClauses.filter((c) => !available.has(c));
}

function transformActionPatch(
  patch: ActionTermModification | undefined,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
): ActionTermModification | undefined {
  if (!patch) return undefined;
  return {
    ...patch,
    ...(patch.actionId ? { actionId: subFactKey(patch.actionId, factSubs) } : {}),
    ...(patch.object ? { object: applyTermSubs(patch.object, termSubs) } : {}),
    ...(patch.label ? { label: applyTermSubs(patch.label, termSubs) } : {}),
  };
}

function transformQuantMods(
  mods: ReadonlyArray<QuantitativeOutputModification> | undefined,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  excluded: ReadonlySet<string>,
  subRuleId?: (id: string) => string,
): ReadonlyArray<QuantitativeOutputModification> | undefined {
  if (!mods) return undefined;
  return mods.map((m) => ({
    ...m,
    ...(m.expr ? { expr: transformValueExpr(m.expr, termSubs, factSubs, excluded, subRuleId) } : {}),
    ...(m.rationale ? { rationale: applyTermSubs(m.rationale, termSubs) } : {}),
  }));
}

function transformRuleModification(
  mod: RuleModification | undefined,
  termSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  factSubs: ReadonlyArray<{ readonly from: string; readonly to: string }>,
  excluded: ReadonlySet<string>,
  subRuleId: (id: string) => string,
): RuleModification | undefined {
  if (!mod) return undefined;
  const pre = mod.preActivation;
  const post = mod.postActivation;
  const transformedPre = pre
    ? {
        ...(pre.additionalPreconditions
          ? (() => {
              const t = transformConditionExpr(pre.additionalPreconditions, termSubs, factSubs, excluded, subRuleId);
              return t ? { additionalPreconditions: t } : {};
            })()
          : {}),
        ...(pre.additionalExceptions
          ? (() => {
              const t = transformConditionExpr(pre.additionalExceptions, termSubs, factSubs, excluded, subRuleId);
              return t ? { additionalExceptions: t } : {};
            })()
          : {}),
        ...(pre.parameterMods
          ? { parameterMods: transformQuantMods(pre.parameterMods, termSubs, factSubs, excluded, subRuleId) }
          : {}),
      }
    : undefined;
  const transformedPost = post
    ? {
        ...(post.actionPatch ? { actionPatch: transformActionPatch(post.actionPatch, termSubs, factSubs) } : {}),
        ...(post.quantitativeMods
          ? { quantitativeMods: transformQuantMods(post.quantitativeMods, termSubs, factSubs, excluded, subRuleId) }
          : {}),
        ...(post.validityOverride !== undefined ? { validityOverride: post.validityOverride } : {}),
      }
    : undefined;
  return {
    ...(transformedPre ? { preActivation: transformedPre } : {}),
    ...(transformedPost ? { postActivation: transformedPost } : {}),
    ...(mod.actionPatch ? { actionPatch: transformActionPatch(mod.actionPatch, termSubs, factSubs) } : {}),
    ...(mod.quantitativeMods
      ? { quantitativeMods: transformQuantMods(mod.quantitativeMods, termSubs, factSubs, excluded, subRuleId) }
      : {}),
    ...(mod.validityOverride !== undefined ? { validityOverride: mod.validityOverride } : {}),
    ...(mod.note ? { note: applyTermSubs(mod.note, termSubs) } : {}),
  };
}

function deriveRuleFromMutatisMutandis(
  invokingRule: StatutoryRule,
  targetRule: StatutoryRule,
  mm: MutatisMutandis,
): StatutoryRule {
  const termSubs = mm.termSubstitutions;
  const factSubs = mm.factKeySubstitutions ?? [];
  const overrideSubs = mm.overrideTargetSubstitutions ?? [];
  const excludedSet = new Set(mm.excludedClauses);

  const subRuleId = (id: string): string => {
    for (const s of overrideSubs) {
      if (s.from === id) return s.to;
    }
    return id;
  };

  const preconditions =
    transformConditionExpr(targetRule.preconditions, termSubs, factSubs, excludedSet, subRuleId) ??
    targetRule.preconditions;
  const exceptions = targetRule.exceptions
    ? (transformConditionExpr(targetRule.exceptions, termSubs, factSubs, excludedSet, subRuleId) ?? undefined)
    : undefined;

  let parameters: Record<string, ValueExpr> | undefined;
  if (targetRule.parameters) {
    parameters = {};
    for (const [k, expr] of Object.entries(targetRule.parameters)) {
      parameters[k] = transformValueExpr(expr, termSubs, factSubs, excludedSet, subRuleId);
    }
  }

  let quantitativeOutputs: Record<string, QuantitativeOutputSpec> | undefined;
  if (targetRule.quantitativeOutputs) {
    quantitativeOutputs = {};
    for (const [k, spec] of Object.entries(targetRule.quantitativeOutputs)) {
      quantitativeOutputs[k] = {
        label: applyTermSubs(spec.label, termSubs),
        unit: spec.unit,
        expr: transformValueExpr(spec.expr, termSubs, factSubs, excludedSet, subRuleId),
      };
    }
  }

  const transformedOverrides = targetRule.overrides.map((ov) => ({
    ...ov,
    targetRuleId: subRuleId(ov.targetRuleId),
    ...(ov.targetJudgmentKey
      ? { targetJudgmentKey: transformJudgmentKey(ov.targetJudgmentKey, termSubs, factSubs, subRuleId) }
      : {}),
    ...(ov.modification
      ? {
          modification: transformRuleModification(
            ov.modification,
            termSubs,
            factSubs,
            excludedSet,
            subRuleId,
          ),
        }
      : {}),
  }));

  const transformedConclusions = targetRule.conclusions
    ? targetRule.conclusions.map((c) =>
        transformJudgmentConclusionSpec(c, termSubs, factSubs, excludedSet, subRuleId),
      )
    : undefined;
  const transformedRebuts = targetRule.rebuts
    ? targetRule.rebuts.map((k) => transformJudgmentKey(k, termSubs, factSubs, subRuleId))
    : undefined;

  const usedSlots = collectSlotIds(preconditions);
  collectSlotIds(exceptions, usedSlots);
  if (parameters) {
    for (const pExpr of Object.values(parameters)) {
      collectValueExprSlotIds(pExpr, usedSlots);
    }
  }
  if (quantitativeOutputs) {
    for (const spec of Object.values(quantitativeOutputs)) {
      collectValueExprSlotIds(spec.expr, usedSlots);
    }
  }
  if (transformedConclusions) {
    for (const concl of transformedConclusions) {
      if (concl.kind === "measure") collectValueExprSlotIds(concl.expr, usedSlots);
    }
  }
  for (const ov of transformedOverrides) {
    const mod = ov.modification;
    if (!mod) continue;
    collectSlotIds(mod.preActivation?.additionalPreconditions, usedSlots);
    collectSlotIds(mod.preActivation?.additionalExceptions, usedSlots);
    for (const pm of mod.preActivation?.parameterMods ?? []) collectValueExprSlotIds(pm.expr, usedSlots);
    for (const qm of mod.postActivation?.quantitativeMods ?? []) collectValueExprSlotIds(qm.expr, usedSlots);
    for (const qm of mod.quantitativeMods ?? []) collectValueExprSlotIds(qm.expr, usedSlots);
  }
  const slots = targetRule.slots
    .filter((s) => usedSlots.has(s.slotId))
    .map((s) => ({ ...s, label: applyTermSubs(s.label, termSubs) }));

  const derivedId = mm.derivedRuleId ?? `${invokingRule.id}::MM::${targetRule.id}`;

  return Object.freeze({
    id: derivedId,
    title: `[준용 전개] ${applyTermSubs(targetRule.title, termSubs)} (← ${invokingRule.source.articlePath})`,
    rank: invokingRule.rank,
    ...(targetRule.normCategory ? { normCategory: targetRule.normCategory } : {}),
    regime: invokingRule.regime,
    source: invokingRule.source,
    delegatedFrom: invokingRule.delegatedFrom,
    mandatory: invokingRule.mandatory,
    ...(invokingRule.asymmetricProtection
      ? { asymmetricProtection: invokingRule.asymmetricProtection }
      : {}),
    listNature: targetRule.listNature,
    mutatisMutandis: null,
    overrides: transformedOverrides,
    references: Array.from(
      new Set([
        invokingRule.id,
        targetRule.id,
        ...targetRule.references.map(subRuleId),
        ...overrideSubs.map((s) => s.to),
      ]),
    ),
    slots,
    preconditions,
    ...(exceptions ? { exceptions } : {}),
    ...(targetRule.epistemicDevice
      ? {
          epistemicDevice: {
            ...targetRule.epistemicDevice,
            statement: applyTermSubs(targetRule.epistemicDevice.statement, termSubs),
          },
        }
      : {}),
    effect: transformHohfeld(targetRule.effect, termSubs, factSubs),
    ...(transformedConclusions ? { conclusions: transformedConclusions } : {}),
    ...(transformedRebuts ? { rebuts: transformedRebuts } : {}),
    ...(targetRule.proponentParty
      ? { proponentParty: applyTermSubs(targetRule.proponentParty, termSubs) }
      : {}),
    validityEffect: targetRule.validityEffect,
    koreanSummaryTemplate: `[준용(${invokingRule.source.articlePath}→${targetRule.source.articlePath})] ${applyTermSubs(targetRule.koreanSummaryTemplate, termSubs)}`,
    ...(targetRule.temporalAnchorKey
      ? { temporalAnchorKey: subFactKey(targetRule.temporalAnchorKey, factSubs) }
      : {}),
    ...(targetRule.temporalEffect
      ? { temporalEffect: transformTemporalEffect(targetRule.temporalEffect, termSubs, factSubs) }
      : {}),
    ...(parameters ? { parameters } : {}),
    ...(quantitativeOutputs ? { quantitativeOutputs } : {}),
    derivedFrom: Object.freeze({
      kind: "mutatisMutandis",
      invokingRuleId: invokingRule.id,
      targetRuleId: targetRule.id,
      appliedSubstitutions: termSubs,
      excludedClauses: mm.excludedClauses,
    }),
  });
}

export function expandRulesMutatisMutandis(
  rules: ReadonlyArray<StatutoryRule>,
  externalRules: ReadonlyArray<StatutoryRule> = [],
): MutatisMutandisRuleExpansionResult {
  const allRules = [...externalRules, ...rules];
  const ruleById = new Map<string, StatutoryRule>(allRules.map((r) => [r.id, r]));
  const cycles = detectMutatisMutandisCycles(allRules);
  const errors: string[] = [];

  for (const cyc of cycles) {
    errors.push(`준용 순환 감지: ${cyc.join(" → ")}`);
  }

  const cycleMembers = new Set<string>(cycles.flat());
  const derivedRules: StatutoryRule[] = [];
  const seenDerivedIds = new Set<string>(rules.map((r) => r.id));

  for (const rule of rules) {
    const mm = rule.mutatisMutandis;
    if (!mm) continue;
    if (cycleMembers.has(rule.id)) continue;

    const target = ruleById.get(mm.targetRuleId);
    if (!target) {
      errors.push(`규칙 ${rule.id}: 준용 대상 규칙(${mm.targetRuleId})을 찾을 수 없습니다.`);
      continue;
    }

    const unmatched = findUnmatchedExcludedClauses(target, mm);
    if (unmatched.length > 0) {
      errors.push(
        `규칙 ${rule.id}: excludedClauses에 대상 규칙(${target.id})에 존재하지 않는 조항 식별자 포함: ${unmatched.join(", ")}`,
      );
    }

    const derived = deriveRuleFromMutatisMutandis(rule, target, mm);
    if (!seenDerivedIds.has(derived.id)) {
      seenDerivedIds.add(derived.id);
      derivedRules.push(derived);
    }
  }

  return {
    expandedRules: Object.freeze([...rules, ...derivedRules]),
    derivedRules: Object.freeze(derivedRules),
    cycles,
    errors,
  };
}

export function expandMutatisMutandis(
  pkg: StatutePackage,
  externalRules: ReadonlyArray<StatutoryRule> = [],
): MutatisMutandisExpansionResult {
  const res = expandRulesMutatisMutandis(pkg.rules, externalRules);
  return {
    expandedPackage: Object.freeze({
      ...pkg,
      rules: res.expandedRules,
    }),
    derivedRules: res.derivedRules,
    cycles: res.cycles,
    errors: res.errors,
  };
}
