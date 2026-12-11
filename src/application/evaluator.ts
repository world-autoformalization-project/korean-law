/**
 * Application Service: Pure Statutory Evaluator, Kleene K3 3-Valued Logic,
 * Burden-Aware Non Liquet Resolver, Dispositive Cut-Set Analyzer,
 * Multi-Anchor Bi-Temporal Resolver, ValueExpr Quantitative Evaluator,
 * Dung Grounded Extension Defeasible Override Resolver & Plane 2 Compatibility Checker (Gate 3).
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  allowEContrario,
  allowInterpretiveOp,
  collectFactKeys,
  collectLiteralOccurrences,
  collectSlotIds,
  collectValueExprSlotIds,
  createEventTimeline,
  evalConditionExpr3Val,
  evalValueExpr,
  evaluateTemporalEffect,
  getPositionBeneficiary,
  getSlotBurdenBearer,
  isDateEffectiveOn,
  isEpistemicStatus,
  k3And,
  k3Not,
  normalizeTimeline,
  resolveAnchorDate,
  resolveEpistemic3Val,
  resolveUnprovenUnderBurden,
  type BiTemporalTable,
  type BurdenResolutionStep,
  type DerivedRuleProvenance,
  type EpistemicStatus,
  type EventTimeline,
  type FactMap,
  type FactValue,
  type HolidayPredicate,
  type IsoDate,
  type SlotAssignment3,
  type StatutePackage,
  type StatutoryRule,
  type StatutorySlot,
  type TemporalEffectOutcome,
  type Truth3,
  type ValueUnit,
} from "../domain/index.ts";
import type { InterpretivePlugin, SlotResolution } from "../ports/index.ts";
import { detectRuntimeConflicts, type NormativeConflict } from "./conflict_detector.ts";
import { expandRulesMutatisMutandis } from "./expander.ts";

export type SlotInputMap = Readonly<Record<string, EpistemicStatus | "undecided">>;

export interface SlotSensitivity {
  readonly slot: StatutorySlot;
  readonly status: EpistemicStatus | "undecided";
  readonly impact: "CRITICAL" | "IRRELEVANT";
  readonly burdenBearer: string | null;
}

export interface ComputedValueResult {
  readonly label: string;
  readonly unit: ValueUnit;
  readonly value: number | null;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  readonly error?: string;
}

export interface EvaluateRuleOptions {
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly isHoliday?: HolidayPredicate;
}

export interface EvaluatePackageOptions {
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly externalRules?: ReadonlyArray<StatutoryRule>;
  /** Automatically expand `mutatisMutandis` declarations into derived rules (default: true) */
  readonly expandMutatisMutandis?: boolean;
  readonly isHoliday?: HolidayPredicate;
}

export type GroundedOverrideStatus = "ACCEPTED" | "OVERRIDDEN" | "CYCLE_UNDECIDED" | "INACTIVE";

export interface RuleEvaluationResult {
  readonly ruleId: string;
  readonly articlePath: string;
  readonly title: string;
  /** v0.4: Pure Kleene K3 epistemic truth preserving missing facts & `unproven` as `"unknown"` */
  readonly epistemicTruth: Truth3;
  /** v0.4: Fact keys referenced in preconditions that were omitted (`undefined`) in `facts` */
  readonly missingPreconditionFacts: ReadonlyArray<string>;
  /** v0.4: Procedural Non Liquet burden resolution audit trail */
  readonly burdenResolutionTrace: ReadonlyArray<BurdenResolutionStep>;
  /** Procedural activation after resolving explicit `unproven` (Non Liquet) against `burdenBearer` */
  readonly burdenResolvedActive: boolean;
  readonly statusUnderOpenSlots: "DETERMINED_ACTIVE" | "DETERMINED_INACTIVE" | "CONTINGENT_ON_SLOTS";
  readonly criticalSlots: ReadonlyArray<SlotSensitivity>;
  readonly irrelevantSlots: ReadonlyArray<SlotSensitivity>;
  readonly overriddenBy: ReadonlyArray<string>;
  /** v0.4: Dung Grounded Extension status for defeasible override resolution */
  readonly overrideStatus: GroundedOverrideStatus;
  readonly finalEffective: boolean;
  /** v0.3: Temporal anchor key & resolved date used for this rule's Bi-Temporal evaluation */
  readonly evaluatedAnchorKey: string;
  readonly evaluatedAnchorDate: IsoDate;
  /** v0.3: Declarative ValueExpr quantitative outputs (populated when rule is burdenResolvedActive) */
  readonly computedValues: Readonly<Record<string, ComputedValueResult>>;
  /** v0.3: Evaluated TemporalEffect outcome (e.g., nextDayZeroHour date, Civil Code period end, backward window) */
  readonly temporalOutcome: TemporalEffectOutcome | null;
  /** v0.3: Provenance when this rule was derived via MutatisMutandisExpander */
  readonly derivedFrom?: DerivedRuleProvenance;
}

export interface LegalSystemEvaluationReport {
  readonly timeline: EventTimeline;
  readonly results: ReadonlyArray<RuleEvaluationResult>;
  readonly derivedRuleIds: ReadonlyArray<string>;
  readonly runtimeConflicts: ReadonlyArray<NormativeConflict>;
  /** v0.4: Active rules caught in an ungrounded override cycle */
  readonly overrideCycleRuleIds: ReadonlyArray<string>;
}

/**
 * Pure Kleene K3 rule evaluation:
 * `preconditions ∧ ¬exceptions`, preserving `"unknown"` for omitted facts and `unproven` inputs.
 */
function evalRuleK3(
  rule: StatutoryRule,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvaluateRuleOptions,
): Truth3 {
  const pre3 = evalConditionExpr3Val(rule.preconditions, facts, slotAssignment, options);
  if (pre3 === "false") return "false";
  if (!rule.exceptions) return pre3;
  const exc3 = evalConditionExpr3Val(rule.exceptions, facts, slotAssignment, options);
  return k3And([pre3, k3Not(exc3)]);
}

/**
 * Procedural rule evaluation under civil pleading & burden-of-proof semantics:
 * - Preconditions require `evalConditionExpr3Val(preconditions) === "true"` (omitted facts stay `"unknown"` and NEVER activate the rule).
 * - Affirmative exceptions (단서 배제사유) only defeat the rule when established (`evalConditionExpr3Val(exceptions) === "true"`).
 */
function evalRuleProcedural(
  rule: StatutoryRule,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  options: EvaluateRuleOptions,
): boolean {
  const pre3 = evalConditionExpr3Val(rule.preconditions, facts, slotAssignment, options);
  if (pre3 !== "true") return false;
  if (!rule.exceptions) return true;
  const exc3 = evalConditionExpr3Val(rule.exceptions, facts, slotAssignment, options);
  return exc3 !== "true";
}

function findLiteralBranchInfo(
  rule: StatutoryRule,
  kind: "fact" | "slot",
  id: string,
): { readonly branch: "preconditions" | "exceptions"; readonly negated: boolean } {
  const preOcc = collectLiteralOccurrences(rule.preconditions).find((o) => o.kind === kind && o.id === id);
  if (preOcc) return { branch: "preconditions", negated: preOcc.negated };
  const excOcc = collectLiteralOccurrences(rule.exceptions).find((o) => o.kind === kind && o.id === id);
  if (excOcc) return { branch: "exceptions", negated: excOcc.negated };
  return { branch: "preconditions", negated: false };
}

export function evaluateRule(
  rule: StatutoryRule,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: EvaluateRuleOptions = {},
): RuleEvaluationResult {
  const timeline = options.timeline ?? createEventTimeline("1970-01-01");
  const evalOpts: EvaluateRuleOptions = {
    timeline,
    tables: options.tables ?? [],
    isHoliday: options.isHoliday,
  };

  const beneficiaryActor = getPositionBeneficiary(rule.effect);

  const usedSlotIds = collectSlotIds(rule.preconditions);
  collectSlotIds(rule.exceptions, usedSlotIds);
  if (rule.quantitativeOutputs) {
    for (const spec of Object.values(rule.quantitativeOutputs)) {
      collectValueExprSlotIds(spec.expr, usedSlotIds);
    }
  }

  const usedSlots = rule.slots.filter((s) => usedSlotIds.has(s.slotId));

  // Track omitted precondition facts (never silently treated as false!)
  const preFactKeys = collectFactKeys(rule.preconditions);
  const missingPreconditionFacts: string[] = [];
  for (const key of preFactKeys) {
    if (facts[key] === undefined) {
      missingPreconditionFacts.push(key);
    }
  }

  // 1) Pure K3 epistemic slot map (keeps `undecided` and `unproven` as `"unknown"`)
  const pureK3Slots: Record<string, Truth3> = {};
  for (const slot of usedSlots) {
    const inp = slotInputs[slot.slotId] ?? "undecided";
    pureK3Slots[slot.slotId] = inp === "undecided" ? "unknown" : resolveEpistemic3Val(inp);
  }
  const epistemicTruth = evalRuleK3(rule, facts, pureK3Slots, evalOpts);

  // 2) Procedural burden-resolved assignment for explicit `unproven` facts & slots
  const burdenTrace: BurdenResolutionStep[] = [];
  const proceduralFacts: Record<string, FactValue> = { ...facts };

  for (const [key, val] of Object.entries(facts)) {
    if (isEpistemicStatus(val) && val.kind === "unproven") {
      const loc = findLiteralBranchInfo(rule, "fact", key);
      const resolvedTo = resolveUnprovenUnderBurden(
        val.burdenBearer,
        beneficiaryActor,
        loc.branch,
        loc.negated,
      );
      proceduralFacts[key] = resolvedTo;
      burdenTrace.push(
        Object.freeze({
          targetId: key,
          targetKind: "fact",
          burdenBearer: val.burdenBearer,
          beneficiaryActor,
          branch: loc.branch,
          negatedInBranch: loc.negated,
          resolvedTo,
          rationale: `Non Liquet on fact '${key}': burdenBearer='${val.burdenBearer}' vs beneficiary='${beneficiaryActor}' (${loc.branch}, negated=${loc.negated}) -> ${resolvedTo}`,
        }),
      );
    }
  }

  const burdenAssignment: Record<string, boolean> = {};
  const openSlotIds: string[] = [];

  for (const slot of usedSlots) {
    const inp = slotInputs[slot.slotId] ?? "undecided";
    const loc = findLiteralBranchInfo(rule, "slot", slot.slotId);
    if (inp === "undecided") {
      const slotBearer = getSlotBurdenBearer(slot);
      const resolvedTo = resolveUnprovenUnderBurden(
        slotBearer,
        beneficiaryActor,
        loc.branch,
        loc.negated,
      );
      burdenAssignment[slot.slotId] = resolvedTo;
      openSlotIds.push(slot.slotId);
    } else if (inp.kind === "unproven") {
      const effectiveBearer = inp.burdenBearer || getSlotBurdenBearer(slot);
      const resolvedTo = resolveUnprovenUnderBurden(
        effectiveBearer,
        beneficiaryActor,
        loc.branch,
        loc.negated,
      );
      burdenAssignment[slot.slotId] = resolvedTo;
      openSlotIds.push(slot.slotId);
      burdenTrace.push(
        Object.freeze({
          targetId: slot.slotId,
          targetKind: "slot",
          burdenBearer: effectiveBearer,
          beneficiaryActor,
          branch: loc.branch,
          negatedInBranch: loc.negated,
          resolvedTo,
          rationale: `Non Liquet on slot '${slot.slotId}': burdenBearer='${effectiveBearer ?? "default"}' vs beneficiary='${beneficiaryActor}' (${loc.branch}, negated=${loc.negated}) -> ${resolvedTo}`,
        }),
      );
    } else {
      burdenAssignment[slot.slotId] = resolveEpistemic3Val(inp) === "true";
    }
  }

  const burdenResolvedActive = evalRuleProcedural(rule, proceduralFacts, burdenAssignment, evalOpts);

  // 3) Dispositive Cut-Set sensitivity over open slots
  const totalCombos = 1 << openSlotIds.length;
  let sawTrue = false;
  let sawFalse = false;
  const assignments: Array<{ assign: Record<string, boolean>; outcome: boolean }> = [];

  for (let mask = 0; mask < totalCombos; mask++) {
    const assign: Record<string, boolean> = { ...burdenAssignment };
    for (let i = 0; i < openSlotIds.length; i++) {
      assign[openSlotIds[i]!] = Boolean((mask >> i) & 1);
    }
    const outcome = evalRuleProcedural(rule, proceduralFacts, assign, evalOpts);
    if (outcome) sawTrue = true;
    else sawFalse = true;
    assignments.push({ assign, outcome });
  }

  const statusUnderOpenSlots =
    sawTrue && sawFalse
      ? "CONTINGENT_ON_SLOTS"
      : sawTrue
        ? "DETERMINED_ACTIVE"
        : "DETERMINED_INACTIVE";

  const criticalSlots: SlotSensitivity[] = [];
  const irrelevantSlots: SlotSensitivity[] = [];

  for (const slot of usedSlots) {
    const status = slotInputs[slot.slotId] ?? "undecided";
    let isCritical = false;

    if (openSlotIds.includes(slot.slotId)) {
      for (const row of assignments) {
        const flipped: Record<string, boolean> = {
          ...row.assign,
          [slot.slotId]: !row.assign[slot.slotId],
        };
        if (evalRuleProcedural(rule, proceduralFacts, flipped, evalOpts) !== row.outcome) {
          isCritical = true;
          break;
        }
      }
    }

    const entry: SlotSensitivity = {
      slot,
      status,
      impact: isCritical ? "CRITICAL" : "IRRELEVANT",
      burdenBearer: getSlotBurdenBearer(slot),
    };
    if (isCritical) criticalSlots.push(entry);
    else irrelevantSlots.push(entry);
  }

  const computedValues: Record<string, ComputedValueResult> = {};
  if (burdenResolvedActive && rule.quantitativeOutputs) {
    for (const [key, spec] of Object.entries(rule.quantitativeOutputs)) {
      const res = evalValueExpr(spec.expr, {
        facts: proceduralFacts,
        timeline,
        tables: evalOpts.tables,
        slotAssignment: burdenAssignment,
        isHoliday: evalOpts.isHoliday,
      });
      computedValues[key] = Object.freeze({
        label: spec.label,
        unit: spec.unit,
        value: res.value,
        matchedTableRecordIds: res.matchedTableRecordIds,
        ...(res.error ? { error: res.error } : {}),
      });
    }
  }

  const temporalOutcome = rule.temporalEffect
    ? evaluateTemporalEffect(rule.temporalEffect, timeline, evalOpts.isHoliday)
    : null;

  const anchorKey = rule.temporalAnchorKey ?? "asOf";
  const anchorDate = resolveAnchorDate(timeline, anchorKey);

  return {
    ruleId: rule.id,
    articlePath: rule.source.articlePath,
    title: rule.title,
    epistemicTruth,
    missingPreconditionFacts: Object.freeze(missingPreconditionFacts),
    burdenResolutionTrace: Object.freeze(burdenTrace),
    burdenResolvedActive,
    statusUnderOpenSlots,
    criticalSlots,
    irrelevantSlots,
    overriddenBy: [],
    overrideStatus: burdenResolvedActive ? "ACCEPTED" : "INACTIVE",
    finalEffective: burdenResolvedActive,
    evaluatedAnchorKey: anchorKey,
    evaluatedAnchorDate: anchorDate,
    computedValues: Object.freeze(computedValues),
    temporalOutcome,
    ...(rule.derivedFrom ? { derivedFrom: rule.derivedFrom } : {}),
  };
}

export interface GroundedOverrideResolution {
  readonly acceptedIds: ReadonlySet<string>;
  readonly defeatedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly cycleUndecidedIds: ReadonlySet<string>;
}

/**
 * Dung Grounded Extension Fixed-Point Solver for Defeasible Overrides (v0.4).
 *
 * Replaces flat 1-hop override suppression so chained overrides (`C -> B -> A`)
 * properly reinstate `A` when `B` is defeated by `C`, while explicitly flagging
 * mutual override cycles (`A <-> B`) as `CYCLE_UNDECIDED`.
 *
 * Polynomial time $O(|V| \cdot |E|)$, unique, and deterministic.
 */
export function resolveGroundedOverrides(
  effectiveRules: ReadonlyArray<StatutoryRule>,
  activeSet: ReadonlySet<string>,
): GroundedOverrideResolution {
  const attackersOf = new Map<string, Array<{ readonly attackerId: string; readonly label: string }>>();
  for (const id of activeSet) {
    attackersOf.set(id, []);
  }

  for (const rule of effectiveRules) {
    if (!activeSet.has(rule.id)) continue;
    for (const ov of rule.overrides) {
      if (activeSet.has(ov.targetRuleId)) {
        attackersOf.get(ov.targetRuleId)!.push({
          attackerId: rule.id,
          label: `${rule.id}(${ov.reason})`,
        });
      }
    }
  }

  const inSet = new Set<string>();
  const outSet = new Set<string>();
  const defeatedBy = new Map<string, string[]>();

  let changed = true;
  while (changed) {
    changed = false;

    // 1) A rule becomes IN when all of its active attackers are already OUT (reinstatement!)
    for (const id of activeSet) {
      if (inSet.has(id) || outSet.has(id)) continue;
      const attackers = attackersOf.get(id) ?? [];
      if (attackers.every((a) => outSet.has(a.attackerId))) {
        inSet.add(id);
        changed = true;
      }
    }

    // 2) A rule becomes OUT when at least one of its active attackers is IN
    for (const id of activeSet) {
      if (inSet.has(id) || outSet.has(id)) continue;
      const attackers = attackersOf.get(id) ?? [];
      const winningAttackers = attackers.filter((a) => inSet.has(a.attackerId));
      if (winningAttackers.length > 0) {
        outSet.add(id);
        defeatedBy.set(
          id,
          winningAttackers.map((a) => a.label),
        );
        changed = true;
      }
    }
  }

  const cycleUndecidedIds = new Set<string>();
  for (const id of activeSet) {
    if (!inSet.has(id) && !outSet.has(id)) {
      cycleUndecidedIds.add(id);
    }
  }

  return {
    acceptedIds: inSet,
    defeatedBy,
    cycleUndecidedIds,
  };
}

/**
 * Evaluates a `StatutePackage` against either a single `IsoDate` (legacy compatible)
 * or a multi-event `EventTimeline` (selecting each rule's Bi-Temporal version using its `temporalAnchorKey`).
 */
export function evaluatePackage(
  pkg: StatutePackage,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: EvaluatePackageOptions = {},
): ReadonlyArray<RuleEvaluationResult> {
  const timeline = normalizeTimeline(asOfOrTimeline);
  const allTables = [...(pkg.tables ?? []), ...(options.tables ?? [])];
  const shouldExpand = options.expandMutatisMutandis ?? true;

  const candidateRules = shouldExpand
    ? expandRulesMutatisMutandis(pkg.rules, options.externalRules ?? []).expandedRules
    : pkg.rules;

  const effectiveRules = candidateRules.filter((r) => {
    const anchorDate = resolveAnchorDate(timeline, r.temporalAnchorKey);
    return isDateEffectiveOn(r.source.effectiveFrom, r.source.effectiveTo, anchorDate);
  });

  const evalOpts: EvaluateRuleOptions = {
    timeline,
    tables: allTables,
    isHoliday: options.isHoliday,
  };

  const initialResults = effectiveRules.map((r) => evaluateRule(r, facts, slotInputs, evalOpts));
  const activeSet = new Set(
    initialResults.filter((r) => r.burdenResolvedActive).map((r) => r.ruleId),
  );

  const grounded = resolveGroundedOverrides(effectiveRules, activeSet);

  return initialResults.map((r) => {
    if (!r.burdenResolvedActive) {
      return {
        ...r,
        overriddenBy: [],
        overrideStatus: "INACTIVE" as const,
        finalEffective: false,
      };
    }
    if (grounded.acceptedIds.has(r.ruleId)) {
      return {
        ...r,
        overriddenBy: [],
        overrideStatus: "ACCEPTED" as const,
        finalEffective: true,
      };
    }
    if (grounded.cycleUndecidedIds.has(r.ruleId)) {
      return {
        ...r,
        overriddenBy: ["OVERRIDE_CYCLE_UNDECIDED"],
        overrideStatus: "CYCLE_UNDECIDED" as const,
        finalEffective: false,
      };
    }
    const overriddenBy = grounded.defeatedBy.get(r.ruleId) ?? [];
    return {
      ...r,
      overriddenBy,
      overrideStatus: "OVERRIDDEN" as const,
      finalEffective: false,
    };
  });
}

/**
 * Evaluates multiple Korean legal hierarchy tiers simultaneously (e.g., Civil Code + Housing Lease Act + Decree)
 * with unified Bi-Temporal `EventTimeline`, cross-statute `MutatisMutandis` expansion, cross-statute
 * Grounded Extension overrides, and dynamic runtime Hohfeldian conflict detection.
 */
export function evaluateLegalSystem(
  packages: ReadonlyArray<StatutePackage>,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: { readonly expandMutatisMutandis?: boolean; readonly isHoliday?: HolidayPredicate } = {},
): LegalSystemEvaluationReport {
  const timeline = normalizeTimeline(asOfOrTimeline);
  const allTables = packages.flatMap((p) => p.tables ?? []);
  const rawRules = packages.flatMap((p) => p.rules);
  const shouldExpand = options.expandMutatisMutandis ?? true;
  const expansion = shouldExpand
    ? expandRulesMutatisMutandis(rawRules)
    : { expandedRules: rawRules, derivedRules: [] as ReadonlyArray<StatutoryRule>, cycles: [], errors: [] };

  const syntheticPkg: StatutePackage = {
    lawSlug: "_legal_system",
    statuteId: "KR-LEGAL-SYSTEM",
    title: "대한민국 통합 법령 체계",
    regime: "civilFlexible",
    sourceTexts: packages.flatMap((p) => p.sourceTexts),
    rules: expansion.expandedRules,
    tables: allTables,
  };

  const results = evaluatePackage(syntheticPkg, timeline, facts, slotInputs, {
    expandMutatisMutandis: false,
    isHoliday: options.isHoliday,
  });

  const ruleById = new Map(expansion.expandedRules.map((r) => [r.id, r]));
  const finalEffectiveRules = results
    .filter((r) => r.finalEffective)
    .map((r) => ruleById.get(r.ruleId)!)
    .filter(Boolean);

  const runtimeConflicts = detectRuntimeConflicts(finalEffectiveRules);
  const overrideCycleRuleIds = results
    .filter((r) => r.overrideStatus === "CYCLE_UNDECIDED")
    .map((r) => r.ruleId);

  return {
    timeline,
    results,
    derivedRuleIds: expansion.derivedRules.map((r) => r.id),
    runtimeConflicts,
    overrideCycleRuleIds,
  };
}

/** Validates that a Plane 2 InterpretivePlugin respects Plane 1's InterpretationRegime & ListNature guards */
export function validatePlane2PluginCompatibility(
  pkg: StatutePackage,
  plugin: InterpretivePlugin,
): ReadonlyArray<string> {
  const violations: string[] = [];
  const ruleById = new Map(pkg.rules.map((r) => [r.id, r]));

  for (const ov of plugin.overlays) {
    const rule = ruleById.get(ov.targetRuleId);
    if (!rule) {
      violations.push(`Overlay ${ov.overlayId}: 존재하지 않는 대상 규칙 ${ov.targetRuleId}`);
      continue;
    }
    if (!allowInterpretiveOp(rule.regime, ov.op, ov.direction)) {
      violations.push(
        `Overlay ${ov.overlayId}: 법영역(${rule.regime})이 금지한 해석 연산(${ov.op}, ${ov.direction}) 시도`,
      );
    }
    if (ov.op === "eContrario" && rule.listNature !== null && !allowEContrario(rule.listNature)) {
      violations.push(
        `Overlay ${ov.overlayId}: 예시열거(illustrative) 규칙 ${rule.id}에 반대해석(eContrario) 시도`,
      );
    }
  }

  return violations;
}

export interface PluginEvaluationReport {
  readonly pluginId: string;
  readonly pluginVersion: string;
  readonly compatibilityViolations: ReadonlyArray<string>;
  readonly slotResolutions: ReadonlyArray<SlotResolution>;
  readonly results: ReadonlyArray<RuleEvaluationResult>;
}

/**
 * v0.4: Evaluates a `StatutePackage` with a Plane 2 `InterpretivePlugin` attached through the Port.
 * 1) Validates Plane 1 regime & listNature guardrails (`validatePlane2PluginCompatibility`).
 * 2) Resolves open `StatutorySlot`s via `plugin.resolveSlot(slot, facts)` unless overridden by `manualSlotInputs`.
 * 3) Runs pure `evaluatePackage` with full Plane 2 resolution provenance.
 *
 * Throws if `compatibilityViolations.length > 0` unless `allowIncompatiblePlugin: true` is passed.
 */
export function evaluatePackageWithPlugin(
  pkg: StatutePackage,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  plugin: InterpretivePlugin,
  manualSlotInputs: SlotInputMap = {},
  options: EvaluatePackageOptions & { readonly allowIncompatiblePlugin?: boolean } = {},
): PluginEvaluationReport {
  const compatibilityViolations = validatePlane2PluginCompatibility(pkg, plugin);
  if (compatibilityViolations.length > 0 && !options.allowIncompatiblePlugin) {
    throw new Error(
      `Plane 2 InterpretivePlugin '${plugin.pluginId}' violates Plane 1 regime guardrails: ${compatibilityViolations.join("; ")}`,
    );
  }

  const mergedSlots: Record<string, EpistemicStatus | "undecided"> = { ...manualSlotInputs };
  const slotResolutions: SlotResolution[] = [];
  const seenSlots = new Set<string>();

  for (const rule of pkg.rules) {
    for (const slot of rule.slots) {
      if (seenSlots.has(slot.slotId)) continue;
      seenSlots.add(slot.slotId);
      if (manualSlotInputs[slot.slotId] !== undefined) continue;
      const resolved = plugin.resolveSlot(slot, facts);
      if (resolved) {
        mergedSlots[slot.slotId] = resolved.resolvedStatus;
        slotResolutions.push(resolved);
      }
    }
  }

  const results = evaluatePackage(pkg, asOfOrTimeline, facts, mergedSlots, options);
  return Object.freeze({
    pluginId: plugin.pluginId,
    pluginVersion: plugin.version,
    compatibilityViolations: Object.freeze(compatibilityViolations),
    slotResolutions: Object.freeze(slotResolutions),
    results,
  });
}
