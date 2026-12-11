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
  bindHohfeldPosition,
  canonicalActionKey,
  checkHohfeldContradiction,
  collectMissingFactKeys,
  collectSlotIds,
  collectValueExprSlotIds,
  createEventTimeline,
  evalConditionExpr3Val,
  evalConditionExprProcedural,
  evalValueExpr,
  evaluateTemporalEffect,
  getPositionAction,
  getPositionActors,
  getPositionBeneficiary,
  getSlotBurdenBearer,
  isCanonicalInputPresent,
  isDateEffectiveOn,
  k3And,
  k3Not,
  normalizeActionTerm,
  normalizeTimeline,
  resolveAnchorDate,
  resolveEpistemic3Val,
  withReplacedPositionAction,
  type ActionSpec,
  type BiTemporalTable,
  type BurdenResolutionStep,
  type ConditionExpr,
  type DerivedRuleProvenance,
  type EntityId,
  type EpistemicStatus,
  type EventTimeline,
  type FactMap,
  type HohfeldPosition,
  type HolidayPredicate,
  type InputContradiction,
  type InvalidationScope,
  type IsoDate,
  type LegalEntity,
  type LegalValidity,
  type NormDependency,
  type ProceduralBurdenContext,
  type RelationBinding,
  type SlotAssignment3,
  type SlotInputMap,
  type StatutePackage,
  type StatutoryRule,
  type StatutorySlot,
  type TemporalEffectOutcome,
  type Truth3,
  type ValueEvalResult,
  type ValueEvalStatus,
  type ValueUnit,
} from "../domain/index.ts";
import type {
  AggregationMethod,
  InterpretiveAuthorityLevel,
  InterpretivePlugin,
  ReasoningAuthority,
  SlotResolution,
} from "../ports/index.ts";
import {
  describeValidityIncompatibility,
  detectRuntimeConflicts,
  type NormativeConflict,
  type NormativeConflictType,
} from "./conflict_detector.ts";
import { expandRulesMutatisMutandis } from "./expander.ts";
import {
  applyQuantitativeModificationsToMap,
  areValiditiesStructurallyEqual,
  compareAttachmentPriority,
  sameAttachmentPriority,
  solveWellFoundedPackage,
  type ActiveModifierAttachment,
  type ConvergenceStatus,
  type PreparedRuleContext,
} from "./wfs_solver.ts";

export type { SlotInputMap };

export interface SlotSensitivity {
  readonly slot: StatutorySlot;
  readonly status: EpistemicStatus | "undecided";
  readonly impact: "CRITICAL" | "IRRELEVANT";
  readonly burdenBearer: string | null;
}

export interface ComputedValueResult {
  readonly label: string;
  readonly unit: ValueUnit;
  readonly status: ValueEvalStatus;
  readonly value: number | null;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  readonly unknownDependencies: ReadonlyArray<string>;
  readonly error?: string;
}

export interface EvaluateRuleOptions {
  readonly timeline?: EventTimeline;
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly isHoliday?: HolidayPredicate;
  /** v0.4: Upstream `finalEffective` rule IDs (WFS `IN`) for `ruleEffective` chaining */
  readonly effectiveRuleIds?: ReadonlySet<string>;
  /** v0.5: Upstream WFS `UNDECIDED` rule IDs (evaluate `ruleEffective` to `"unknown"`) */
  readonly undecidedRuleIds?: ReadonlySet<string>;
  /** v0.6 (P0-2): Per-rule 5-dimension `NormDependency` truths from converged WFS */
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.6 (P0-3): Pre-resolved rule parameters (incorporating `preActivation.parameterMods`) */
  readonly resolvedParameters?: Readonly<Record<string, ValueEvalResult>>;
}

export interface EvaluatePackageOptions {
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly externalRules?: ReadonlyArray<StatutoryRule>;
  /** Automatically expand `mutatisMutandis` declarations into derived rules (default: true) */
  readonly expandMutatisMutandis?: boolean;
  readonly isHoliday?: HolidayPredicate;
  /** v0.5 (P0-2): When true, throw if `validateCaseInputs` finds any `severity === "error"` contradiction */
  readonly rejectContradictoryInputs?: boolean;
}

export type GroundedOverrideStatus =
  | "ACCEPTED"
  | "OVERRIDDEN"
  | "INVALIDATED"
  | "EPISTEMICALLY_UNDECIDED"
  | "CYCLE_UNDECIDED"
  | "INACTIVE";

export interface AppliedModificationSummary {
  readonly appliedModifierRuleIds: ReadonlyArray<string>;
  readonly effectiveActionSpec: ActionSpec;
  readonly effectiveValidity: LegalValidity | null;
  readonly notes: ReadonlyArray<string>;
}

export interface ModificationConflict {
  readonly targetRuleId: string;
  readonly field: string;
  readonly modifierAId: string;
  readonly modifierBId: string;
  readonly detail: string;
}

export interface RuleEvaluationResult {
  readonly ruleId: string;
  readonly articlePath: string;
  readonly title: string;
  /** v0.4: Layer 1 — Pure Kleene K3 epistemic truth preserving missing facts & `unproven` as `"unknown"` */
  readonly epistemicTruth: Truth3;
  /** v0.6: Layer 2 — Per-occurrence adjudicative K3 truth resolving explicit `unproven` while keeping omitted inputs `"unknown"` */
  readonly adjudicativeTruth: Truth3;
  /** v0.4: Fact keys referenced in preconditions that were omitted (`undefined`) in `facts` */
  readonly missingPreconditionFacts: ReadonlyArray<string>;
  /** v0.4/v0.5: Procedural Non Liquet per-occurrence burden resolution audit trail */
  readonly burdenResolutionTrace: ReadonlyArray<BurdenResolutionStep>;
  /** Layer 3 — Civil pleading closure (`preAdj === "true" && excAdj !== "true"`) */
  readonly burdenResolvedActive: boolean;
  readonly statusUnderOpenSlots: "DETERMINED_ACTIVE" | "DETERMINED_INACTIVE" | "CONTINGENT_ON_SLOTS";
  readonly criticalSlots: ReadonlyArray<SlotSensitivity>;
  readonly irrelevantSlots: ReadonlyArray<SlotSensitivity>;
  readonly overriddenBy: ReadonlyArray<string>;
  /** v0.4: Active rules applying non-destructive `OverrideKind = "modify"` to this rule */
  readonly modifiedBy: ReadonlyArray<string>;
  /** v0.5 (P1): Synthesized executable modification result when `kind === "modify"` edges carry payloads */
  readonly effectiveModification?: AppliedModificationSummary;
  /** v0.5 (P1): Conflicting equal-priority modifications detected on this rule */
  readonly modificationConflicts?: ReadonlyArray<ModificationConflict>;
  /** v0.5 (P1): Invalidation scope(s) when defeated by `kind === "invalidate"` */
  readonly invalidationScopes?: ReadonlyArray<InvalidationScope>;
  /** v0.4/v0.6: Well-Founded Semantics override/epistemic status */
  readonly overrideStatus: GroundedOverrideStatus;
  readonly finalEffective: boolean;
  /** v0.3: Temporal anchor key & resolved date used for this rule's Bi-Temporal evaluation */
  readonly evaluatedAnchorKey: string;
  readonly evaluatedAnchorDate: IsoDate;
  /** v0.3: Declarative ValueExpr quantitative outputs (populated when rule is burdenResolvedActive; modified by `kind === "modify"` payloads) */
  readonly computedValues: Readonly<Record<string, ComputedValueResult>>;
  /** v0.3: Evaluated TemporalEffect outcome (e.g., nextDayZeroHour date, Civil Code period end, backward window) */
  readonly temporalOutcome: TemporalEffectOutcome | null;
  /** v0.3: Provenance when this rule was derived via MutatisMutandisExpander */
  readonly derivedFrom?: DerivedRuleProvenance;
}

export interface PackageEvaluationReport {
  readonly results: ReadonlyArray<RuleEvaluationResult>;
  readonly isStratified: boolean;
  readonly convergenceStatus: ConvergenceStatus;
  /** v0.6: Minimal odd-parity negative cycles (admit 0 stable models) */
  readonly oddNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  /** v0.6: Minimal even-parity negative cycles (e.g. mutual override `A <-> B`) */
  readonly evenNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  /** Backward-compatible aliases pointing to `oddNegativeCycles` / `evenNegativeCycles` */
  readonly oscillatingCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly undecidedCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly undecidedRuleIds: ReadonlyArray<string>;
  readonly iterations: number;
  /** v0.5 (P0-2): Contradictions or canonical-vs-coarse warnings detected by `pkg.inputConstraints` */
  readonly inputContradictions: ReadonlyArray<InputContradiction>;
}

export interface LegalSystemEvaluationReport {
  readonly timeline: EventTimeline;
  readonly results: ReadonlyArray<RuleEvaluationResult>;
  readonly derivedRuleIds: ReadonlyArray<string>;
  readonly runtimeConflicts: ReadonlyArray<NormativeConflict>;
  /** v0.4/v0.6: Active rules caught in an ungrounded negative cycle (excludes purely epistemic missing-fact rules) */
  readonly overrideCycleRuleIds: ReadonlyArray<string>;
  /** v0.5/v0.6: 3-valued Van Gelder WFS + Tarjan SCC convergence metadata */
  readonly isStratified: boolean;
  readonly convergenceStatus: ConvergenceStatus;
  readonly oddNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly evenNegativeCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly oscillatingCycles: ReadonlyArray<ReadonlyArray<string>>;
  readonly undecidedCycles: ReadonlyArray<ReadonlyArray<string>>;
  /** v0.5 (P0-2): Aggregated input contradictions across evaluated packages */
  readonly inputContradictions: ReadonlyArray<InputContradiction>;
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
 * v0.5/v0.6: Per-occurrence non-mutating adjudicative & procedural rule evaluation.
 * - Computes BOTH Layer 2 `adjudicativeTruth = k3And([preAdj, k3Not(excAdj)])` (never hides
 *   `excAdj === "true"` behind early return when `preAdj === "unknown"`!)
 *   AND Layer 3 `burdenResolvedActive = (preAdj === "true" && excAdj !== "true")`.
 */
function evalRuleAdjudicativePerOccurrence(
  rule: StatutoryRule,
  facts: FactMap,
  slotAssignmentForValueExpr: SlotAssignment3,
  proponentActor: string,
  slotsById: ReadonlyMap<string, StatutorySlot>,
  rawSlotInputs: SlotInputMap,
  options: EvaluateRuleOptions,
  slotOverride?: Readonly<Record<string, boolean>>,
  trace?: BurdenResolutionStep[],
): { readonly adjudicativeTruth: Truth3; readonly burdenResolvedActive: boolean } {
  const preCtx: ProceduralBurdenContext = {
    branch: "preconditions",
    proponentActor,
    slotsById,
    rawSlotInputs,
    slotOverride,
    trace,
  };
  const preAdj = evalConditionExprProcedural(
    rule.preconditions,
    facts,
    slotAssignmentForValueExpr,
    preCtx,
    options,
  );
  if (!rule.exceptions) {
    return {
      adjudicativeTruth: preAdj,
      burdenResolvedActive: preAdj === "true",
    };
  }
  const excCtx: ProceduralBurdenContext = {
    branch: "exceptions",
    proponentActor,
    slotsById,
    rawSlotInputs,
    slotOverride,
    trace,
  };
  const excAdj = evalConditionExprProcedural(
    rule.exceptions,
    facts,
    slotAssignmentForValueExpr,
    excCtx,
    options,
  );
  return {
    adjudicativeTruth: k3And([preAdj, k3Not(excAdj)]),
    burdenResolvedActive: preAdj === "true" && excAdj !== "true",
  };
}

export function evaluateRule(
  rule: StatutoryRule,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: EvaluateRuleOptions = {},
): RuleEvaluationResult {
  const timeline = options.timeline ?? createEventTimeline("1970-01-01");

  // v0.5 (P1): Explicit `proponentParty` overrides `getPositionBeneficiary(rule.effect)`
  const proponentActor = rule.proponentParty ?? getPositionBeneficiary(rule.effect);

  const usedSlotIds = collectSlotIds(rule.preconditions);
  collectSlotIds(rule.exceptions, usedSlotIds);
  if (rule.parameters) {
    for (const pExpr of Object.values(rule.parameters)) {
      collectValueExprSlotIds(pExpr, usedSlotIds);
    }
  }
  if (rule.quantitativeOutputs) {
    for (const spec of Object.values(rule.quantitativeOutputs)) {
      collectValueExprSlotIds(spec.expr, usedSlotIds);
    }
  }

  const usedSlots = rule.slots.filter((s) => usedSlotIds.has(s.slotId));
  const slotsById = new Map(rule.slots.map((s) => [s.slotId, s]));

  // Track omitted precondition facts (never silently treated as false, respects guardedFallback active branch!)
  const missingPreconditionFacts = [...collectMissingFactKeys(rule.preconditions, facts, timeline)];

  // 1) Pure K3 epistemic slot map (enforces `slot.proofStandard`; insufficient proof -> `"unknown"`)
  const pureK3Slots: Record<string, Truth3> = {};
  const openSlotIds: string[] = [];
  for (const slot of usedSlots) {
    const inp = slotInputs[slot.slotId] ?? "undecided";
    if (inp === "undecided") {
      pureK3Slots[slot.slotId] = "unknown";
      openSlotIds.push(slot.slotId);
    } else {
      const k3Val = resolveEpistemic3Val(inp, slot.proofStandard);
      pureK3Slots[slot.slotId] = k3Val;
      if (k3Val === "unknown") {
        openSlotIds.push(slot.slotId);
      }
    }
  }

  // Evaluate unmodified base statutory parameters (for Layer 1 `epistemicTruth ≡ conditionsSatisfied` & standalone fallback)
  let baseStatutoryParams: Readonly<Record<string, ValueEvalResult>> | undefined;
  if (rule.parameters) {
    const baseParams: Record<string, ValueEvalResult> = {};
    for (const [k, expr] of Object.entries(rule.parameters)) {
      baseParams[k] = evalValueExpr(expr, {
        facts,
        timeline,
        tables: options.tables ?? [],
        slotAssignment: pureK3Slots,
        isHoliday: options.isHoliday,
        effectiveRuleIds: options.effectiveRuleIds,
        undecidedRuleIds: options.undecidedRuleIds,
        ruleDependencyTruths: options.ruleDependencyTruths,
      });
    }
    baseStatutoryParams = Object.freeze(baseParams);
  }
  const resolvedParameters = options.resolvedParameters ?? baseStatutoryParams;

  const epistemicEvalOpts: EvaluateRuleOptions = {
    timeline,
    tables: options.tables ?? [],
    isHoliday: options.isHoliday,
    effectiveRuleIds: options.effectiveRuleIds,
    undecidedRuleIds: options.undecidedRuleIds,
    ruleDependencyTruths: options.ruleDependencyTruths,
    resolvedParameters: baseStatutoryParams,
    rawSlotInputs: slotInputs,
    slotsById,
  };
  const evalOpts: EvaluateRuleOptions = {
    ...epistemicEvalOpts,
    resolvedParameters,
  };

  const epistemicTruth = evalRuleK3(rule, facts, pureK3Slots, epistemicEvalOpts);

  // 2) Per-occurrence non-mutating adjudicative (L2) + procedural closure (L3) evaluation
  const burdenTrace: BurdenResolutionStep[] = [];
  const adjRes = evalRuleAdjudicativePerOccurrence(
    rule,
    facts,
    pureK3Slots,
    proponentActor,
    slotsById,
    slotInputs,
    evalOpts,
    undefined,
    burdenTrace,
  );
  const adjudicativeTruth = adjRes.adjudicativeTruth;
  const burdenResolvedActive = adjRes.burdenResolvedActive;

  // 3) Dispositive Cut-Set sensitivity over open slots
  const totalCombos = 1 << openSlotIds.length;
  let sawTrue = false;
  let sawFalse = false;
  const assignments: Array<{ assign: Record<string, boolean>; outcome: boolean }> = [];

  for (let mask = 0; mask < totalCombos; mask++) {
    const assign: Record<string, boolean> = {};
    for (const slot of usedSlots) {
      const k3 = pureK3Slots[slot.slotId];
      if (k3 === "true") assign[slot.slotId] = true;
      else if (k3 === "false") assign[slot.slotId] = false;
    }
    for (let i = 0; i < openSlotIds.length; i++) {
      assign[openSlotIds[i]!] = Boolean((mask >> i) & 1);
    }
    const outcome = evalRuleAdjudicativePerOccurrence(
      rule,
      facts,
      assign,
      proponentActor,
      slotsById,
      slotInputs,
      evalOpts,
      assign,
    ).burdenResolvedActive;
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
        if (
          evalRuleAdjudicativePerOccurrence(
            rule,
            facts,
            flipped,
            proponentActor,
            slotsById,
            slotInputs,
            evalOpts,
            flipped,
          ).burdenResolvedActive !== row.outcome
        ) {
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
        facts,
        timeline,
        tables: evalOpts.tables,
        slotAssignment: pureK3Slots,
        isHoliday: evalOpts.isHoliday,
        effectiveRuleIds: evalOpts.effectiveRuleIds,
        undecidedRuleIds: evalOpts.undecidedRuleIds,
        ruleDependencyTruths: evalOpts.ruleDependencyTruths,
        resolvedParameters,
      });
      computedValues[key] = Object.freeze({
        label: spec.label,
        unit: spec.unit,
        status: res.status,
        value: res.value,
        matchedTableRecordIds: res.matchedTableRecordIds,
        unknownDependencies: res.unknownDependencies,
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
    adjudicativeTruth,
    missingPreconditionFacts: Object.freeze(missingPreconditionFacts),
    burdenResolutionTrace: Object.freeze(burdenTrace),
    burdenResolvedActive,
    statusUnderOpenSlots,
    criticalSlots,
    irrelevantSlots,
    overriddenBy: [],
    modifiedBy: [],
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
  readonly invalidatedIds: ReadonlySet<string>;
  readonly modifiedBy: ReadonlyMap<string, ReadonlyArray<string>>;
  readonly cycleUndecidedIds: ReadonlySet<string>;
}

/**
 * Backward-compatible Dung Grounded Extension adapter delegating directly to the sole
 * canonical fixed-point solver `solveWellFoundedPackage` (zero duplicate solver logic).
 *
 * @deprecated Prefer `solveWellFoundedPackage` / `evaluatePackageDetailed`.
 */
export function resolveGroundedOverrides(
  effectiveRules: ReadonlyArray<StatutoryRule>,
  activeSet: ReadonlySet<string>,
): GroundedOverrideResolution {
  const prepared: PreparedRuleContext[] = effectiveRules.map((rule) => {
    const isActive = activeSet.has(rule.id);
    const syntheticRule: StatutoryRule = {
      ...rule,
      preconditions: { op: "fact", key: "__active", label: "synthetic active" },
      exceptions: undefined,
    };
    return {
      rule: syntheticRule,
      rawFacts: { __active: isActive },
      rawSlotInputs: {},
      proponentActor: rule.proponentParty ?? getPositionBeneficiary(rule.effect),
      slotsById: new Map(),
      burdenAssignment: {},
    };
  });
  const wfs = solveWellFoundedPackage(prepared, {});
  return {
    acceptedIds: wfs.inSet,
    defeatedBy: wfs.defeatedBy,
    invalidatedIds: wfs.invalidatedIds,
    modifiedBy: wfs.modifiedBy,
    cycleUndecidedIds: wfs.undecidedSet,
  };
}

function prepareRuleContextForWfs(
  rule: StatutoryRule,
  facts: FactMap,
  slotInputs: SlotInputMap,
  packageSlotsById?: ReadonlyMap<string, StatutorySlot>,
): PreparedRuleContext {
  const proponentActor = rule.proponentParty ?? getPositionBeneficiary(rule.effect);
  const usedSlotIds = collectSlotIds(rule.preconditions);
  collectSlotIds(rule.exceptions, usedSlotIds);
  if (rule.parameters) {
    for (const pExpr of Object.values(rule.parameters)) {
      collectValueExprSlotIds(pExpr, usedSlotIds);
    }
  }
  if (rule.quantitativeOutputs) {
    for (const spec of Object.values(rule.quantitativeOutputs)) {
      collectValueExprSlotIds(spec.expr, usedSlotIds);
    }
  }

  const slotsById = new Map<string, StatutorySlot>();
  if (packageSlotsById) {
    for (const [k, s] of packageSlotsById.entries()) slotsById.set(k, s);
  }
  for (const s of rule.slots) slotsById.set(s.slotId, s);

  const pureK3Slots: Record<string, Truth3> = {};
  for (const slot of slotsById.values()) {
    const inp = slotInputs[slot.slotId] ?? "undecided";
    pureK3Slots[slot.slotId] =
      inp === "undecided" ? "unknown" : resolveEpistemic3Val(inp, slot.proofStandard);
  }

  return {
    rule,
    rawFacts: facts,
    rawSlotInputs: slotInputs,
    proponentActor,
    slotsById,
    burdenAssignment: pureK3Slots,
  };
}

/**
 * v0.5/v0.6 (P1-4): Deterministically applies executable `postActivation` (and legacy top-level)
 * `RuleModification` payloads from active `kind === "modify"` edges onto a target rule's
 * `ActionSpec`, `computedValues`, and `LegalValidity`.
 * Enforces UNIFIED highest-priority-wins + permutation-invariant equal-priority conflict detection
 * across ALL `ActionTermModification` fields (`actionId`, `polarity`, `verb`, `object`, `label`,
 * `qualifiersPatch`), `validityOverride`, and `replace` quantitative mods (sharing priority &
 * quantitative evaluation helpers directly with `wfs_solver.ts`).
 */
function applyRuleModifications(
  rule: StatutoryRule,
  baseResult: RuleEvaluationResult,
  attachments: ReadonlyArray<ActiveModifierAttachment>,
  facts: FactMap,
  slotAssignment: SlotAssignment3,
  evalOpts: EvaluateRuleOptions,
  preActivationConflicts: ReadonlyArray<ModificationConflict> = [],
): {
  readonly computedValues: Readonly<Record<string, ComputedValueResult>>;
  readonly effectiveModification?: AppliedModificationSummary;
  readonly modificationConflicts?: ReadonlyArray<ModificationConflict>;
} {
  const withPayloads = attachments.filter((a) => a.edge.modification !== undefined);
  if (withPayloads.length === 0 && preActivationConflicts.length === 0) {
    return { computedValues: baseResult.computedValues };
  }

  const sorted = [...withPayloads].sort(compareAttachmentPriority);
  const conflicts: ModificationConflict[] = [...preActivationConflicts];
  const notes: string[] = [];

  // 1) ActionTerm modification with UNIFIED highest-priority-wins + permutation-invariant conflict revert
  const baseNorm = normalizeActionTerm(getPositionAction(rule.effect));
  let effActionId = baseNorm.actionId;
  let effPolarity = baseNorm.polarity;
  let effVerb = baseNorm.verb;
  let effObject = baseNorm.object;
  let effLabel = baseNorm.label;
  const baseQualifiers: Readonly<Record<string, string | number | boolean>> = baseNorm.qualifiers ?? {};
  const nextQualifiers: Record<string, string | number | boolean> = { ...baseQualifiers };

  const scalarFieldWriters = new Map<string, { att: ActiveModifierAttachment; value: string }>();
  const conflictedScalarFields = new Set<string>();
  const qualifierWriters = new Map<string, { att: ActiveModifierAttachment; value: string | number | boolean }>();
  const conflictedQualifierKeys = new Set<string>();

  const applyScalarActionField = <T extends string>(
    fieldName: string,
    incoming: T | undefined,
    att: ActiveModifierAttachment,
    assign: (v: T) => void,
    revertToBase: () => void,
  ): void => {
    if (incoming === undefined) return;
    const prev = scalarFieldWriters.get(fieldName);
    if (prev) {
      if (sameAttachmentPriority(prev.att, att) && prev.value !== incoming) {
        conflicts.push(
          Object.freeze({
            targetRuleId: rule.id,
            field: `action.${fieldName}`,
            modifierAId: prev.att.modifierRule.id,
            modifierBId: att.modifierRule.id,
            detail: `동일 우선순위 수정 규범 간 action.${fieldName} 충돌 (${prev.value} vs ${incoming})`,
          }),
        );
        conflictedScalarFields.add(fieldName);
        // Permutation-invariant: revert conflicted field to base rather than picking alphabetically first rule ID!
        revertToBase();
      }
      return;
    }
    assign(incoming);
    scalarFieldWriters.set(fieldName, { att, value: incoming });
  };

  // 2) Validity modification (permutation-invariant on equal-priority conflict)
  let effectiveValidity: LegalValidity | null = rule.validityEffect;
  let validityWriter: { att: ActiveModifierAttachment; value: LegalValidity | null } | null = null;
  let hasValidityConflict = false;

  for (const att of sorted) {
    const mod = att.edge.modification!;
    if (mod.note) notes.push(`${att.modifierRule.id}: ${mod.note}`);

    const actionPatch = mod.postActivation?.actionPatch ?? mod.actionPatch;
    if (actionPatch) {
      applyScalarActionField(
        "actionId",
        actionPatch.actionId,
        att,
        (v) => { effActionId = v; },
        () => { effActionId = baseNorm.actionId; },
      );
      applyScalarActionField(
        "polarity",
        actionPatch.polarity,
        att,
        (v) => { effPolarity = v; },
        () => { effPolarity = baseNorm.polarity; },
      );
      applyScalarActionField(
        "verb",
        actionPatch.verb,
        att,
        (v) => { effVerb = v; },
        () => { effVerb = baseNorm.verb; },
      );
      applyScalarActionField(
        "object",
        actionPatch.object,
        att,
        (v) => { effObject = v; },
        () => { effObject = baseNorm.object; },
      );
      applyScalarActionField(
        "label",
        actionPatch.label,
        att,
        (v) => { effLabel = v; },
        () => { effLabel = baseNorm.label; },
      );

      if (actionPatch.qualifiersPatch) {
        for (const [k, v] of Object.entries(actionPatch.qualifiersPatch)) {
          const prev = qualifierWriters.get(k);
          if (prev && sameAttachmentPriority(prev.att, att) && prev.value !== v) {
            conflicts.push(
              Object.freeze({
                targetRuleId: rule.id,
                field: `action.qualifiers.${k}`,
                modifierAId: prev.att.modifierRule.id,
                modifierBId: att.modifierRule.id,
                detail: `동일 우선순위 수정 규범 간 action qualifier '${k}' 충돌 (${String(prev.value)} vs ${String(v)})`,
              }),
            );
            conflictedQualifierKeys.add(k);
            if (k in baseQualifiers) nextQualifiers[k] = baseQualifiers[k]!;
            else delete nextQualifiers[k];
          } else if (!prev) {
            nextQualifiers[k] = v;
            qualifierWriters.set(k, { att, value: v });
          }
        }
      }
    }

    const validityOverride =
      mod.postActivation?.validityOverride !== undefined
        ? mod.postActivation.validityOverride
        : mod.validityOverride;
    if (validityOverride !== undefined) {
      if (
        validityWriter &&
        sameAttachmentPriority(validityWriter.att, att) &&
        !areValiditiesStructurallyEqual(validityWriter.value, validityOverride)
      ) {
        conflicts.push(
          Object.freeze({
            targetRuleId: rule.id,
            field: "validityEffect",
            modifierAId: validityWriter.att.modifierRule.id,
            modifierBId: att.modifierRule.id,
            detail: `동일 우선순위 수정 규범 간 validityOverride 충돌`,
          }),
        );
        hasValidityConflict = true;
        effectiveValidity = rule.validityEffect;
      } else if (!validityWriter) {
        effectiveValidity = validityOverride;
        validityWriter = { att, value: validityOverride };
      }
    }
  }

  // 3) Quantitative output modifications via shared priority-safe helper (prevents lower-priority clobber + equal-priority -> unknown)
  const baseValueMap: Record<string, ValueEvalResult> = {};
  for (const [k, cv] of Object.entries(baseResult.computedValues)) {
    baseValueMap[k] = {
      status: cv.status,
      ok: cv.status === "known",
      value: cv.value,
      matchedTableRecordIds: cv.matchedTableRecordIds,
      unknownDependencies: cv.unknownDependencies,
      ...(cv.error ? { error: cv.error } : {}),
    };
  }
  const quantApplied = applyQuantitativeModificationsToMap(
    rule.id,
    baseValueMap,
    sorted,
    (att) => [
      ...(att.edge.modification?.postActivation?.quantitativeMods ?? []),
      ...(att.edge.modification?.quantitativeMods ?? []),
    ],
    facts,
    slotAssignment,
    evalOpts,
    "quantConflict",
  );
  for (const qc of quantApplied.conflicts) {
    conflicts.push(
      Object.freeze({
        targetRuleId: qc.targetRuleId,
        field: `quantitativeOutputs.${qc.key}`,
        modifierAId: qc.modifierAId,
        modifierBId: qc.modifierBId,
        detail: qc.detail,
      }),
    );
  }
  const nextComputed: Record<string, ComputedValueResult> = {};
  for (const [k, cv] of Object.entries(baseResult.computedValues)) {
    const updated = quantApplied.values[k];
    if (!updated) {
      nextComputed[k] = cv;
      continue;
    }
    nextComputed[k] = Object.freeze({
      ...cv,
      status: updated.status,
      value: updated.value,
      matchedTableRecordIds: updated.matchedTableRecordIds,
      unknownDependencies: updated.unknownDependencies,
      ...(updated.error ? { error: updated.error } : {}),
    });
  }

  void conflictedScalarFields;
  void conflictedQualifierKeys;
  void hasValidityConflict;

  const effectiveActionSpec: ActionSpec = Object.freeze({
    actionId: effActionId,
    polarity: effPolarity,
    ...(effVerb !== undefined ? { verb: effVerb } : {}),
    ...(effObject !== undefined ? { object: effObject } : {}),
    ...(effLabel !== undefined ? { label: effLabel } : {}),
    ...(Object.keys(nextQualifiers).length > 0 ? { qualifiers: Object.freeze(nextQualifiers) } : {}),
  });

  return {
    computedValues: Object.freeze(nextComputed),
    effectiveModification: Object.freeze({
      appliedModifierRuleIds: Object.freeze(sorted.map((a) => a.modifierRule.id)),
      effectiveActionSpec,
      effectiveValidity,
      notes: Object.freeze(notes),
    }),
    ...(conflicts.length > 0 ? { modificationConflicts: Object.freeze(conflicts) } : {}),
  };
}

/**
 * v0.5 (P0-2): Validates caller-supplied `facts` & `timeline` against a package's declarative
 * `inputConstraints` to detect contradictory redundant encodings (e.g., canonical amounts vs
 * conflicting coarse ratio, negative amounts, or mixed canonical+coarse inputs).
 */
export function validateCaseInputs(
  pkg: StatutePackage,
  facts: FactMap,
  asOfOrTimeline: IsoDate | EventTimeline,
): ReadonlyArray<InputContradiction> {
  const constraints = pkg.inputConstraints;
  if (!constraints || constraints.length === 0) return Object.freeze([]);
  const timeline = normalizeTimeline(asOfOrTimeline);
  const contradictions: InputContradiction[] = [];

  for (const c of constraints) {
    switch (c.kind) {
      case "redundantRatioCheck": {
        const base = facts[c.baseKey];
        const target = facts[c.targetKey];
        const ratio = facts[c.ratioPctKey];
        if (typeof base === "number" && typeof target === "number" && typeof ratio === "number") {
          if (base > 0) {
            const actualRatioPct = ((target - base) / base) * 100;
            if (Math.abs(actualRatioPct - ratio) > c.tolerancePct) {
              contradictions.push(
                Object.freeze({
                  constraintId: c.constraintId,
                  severity: "error",
                  keys: Object.freeze([c.baseKey, c.targetKey, c.ratioPctKey]),
                  message:
                    `${c.label}: 정규 입력(${c.baseKey}=${base}, ${c.targetKey}=${target})의 실증감률(${actualRatioPct.toFixed(2)}%)이 ` +
                    `보조 입력(${c.ratioPctKey}=${ratio}%)과 허용오차(±${c.tolerancePct}%p)를 초과하여 모순됩니다.`,
                }),
              );
            }
          }
        }
        break;
      }
      case "canonicalVsCoarseGroup": {
        const hasCanonical = c.canonicalKeys.some((k) => isCanonicalInputPresent(k, facts, timeline));
        const presentCoarse = c.coarseKeys.filter((k) => isCanonicalInputPresent(k, facts, timeline));
        if (hasCanonical && presentCoarse.length > 0) {
          contradictions.push(
            Object.freeze({
              constraintId: c.constraintId,
              severity: c.severity,
              keys: Object.freeze([...c.canonicalKeys, ...presentCoarse]),
              message:
                `${c.label}: 정규 입력(${c.canonicalKeys.join(", ")})과 근사 입력(${presentCoarse.join(", ")})이 함께 제공되었습니다. ` +
                `guardedFallback 정책에 따라 정규 입력만 사용됩니다.`,
            }),
          );
        }
        break;
      }
      case "nonNegativeNumeric": {
        for (const key of c.keys) {
          const val = facts[key];
          if (typeof val === "number" && val < 0) {
            contradictions.push(
              Object.freeze({
                constraintId: c.constraintId,
                severity: "error",
                keys: Object.freeze([key]),
                message: `${c.label}: '${key}' 값이 음수(${val})입니다.`,
              }),
            );
          }
        }
        break;
      }
    }
  }

  return Object.freeze(contradictions);
}

/**
 * v0.5: Evaluates a `StatutePackage` via Van Gelder Alternating Fixed-Point (Well-Founded Semantics)
 * + Tarjan SCC stratification and returns both per-rule results and formal convergence metadata.
 */
export function evaluatePackageDetailed(
  pkg: StatutePackage,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: EvaluatePackageOptions = {},
): PackageEvaluationReport {
  const timeline = normalizeTimeline(asOfOrTimeline);
  const inputContradictions = validateCaseInputs(pkg, facts, timeline);
  if (options.rejectContradictoryInputs) {
    const errors = inputContradictions.filter((c) => c.severity === "error");
    if (errors.length > 0) {
      throw new Error(
        `Contradictory case inputs rejected for '${pkg.lawSlug}': ${errors.map((e) => e.message).join("; ")}`,
      );
    }
  }
  const allTables = [...(pkg.tables ?? []), ...(options.tables ?? [])];
  const shouldExpand = options.expandMutatisMutandis ?? true;

  const candidateRules = shouldExpand
    ? expandRulesMutatisMutandis(pkg.rules, options.externalRules ?? []).expandedRules
    : pkg.rules;

  const effectiveRules = candidateRules.filter((r) => {
    const anchorDate = resolveAnchorDate(timeline, r.temporalAnchorKey);
    return isDateEffectiveOn(r.source.effectiveFrom, r.source.effectiveTo, anchorDate);
  });

  const baseEvalOpts: EvaluateRuleOptions = {
    timeline,
    tables: allTables,
    isHoliday: options.isHoliday,
  };

  const packageSlotsById = new Map<string, StatutorySlot>();
  for (const r of effectiveRules) {
    for (const s of r.slots) {
      if (!packageSlotsById.has(s.slotId)) packageSlotsById.set(s.slotId, s);
    }
  }

  const prepared = effectiveRules.map((r) =>
    prepareRuleContextForWfs(r, facts, slotInputs, packageSlotsById),
  );
  const preparedById = new Map(prepared.map((p) => [p.rule.id, p]));
  const wfs = solveWellFoundedPackage(prepared, baseEvalOpts);

  const finalEvalOptsBase: EvaluateRuleOptions = {
    ...baseEvalOpts,
    effectiveRuleIds: wfs.inSet,
    undecidedRuleIds: wfs.undecidedSet,
    ruleDependencyTruths: wfs.ruleDependencyTruths,
  };

  const results = effectiveRules.map((rule) => {
    const activePreMods = wfs.activePreModifiers.get(rule.id) ?? [];
    const extraPres: ConditionExpr[] = [];
    const extraExcs: ConditionExpr[] = [];
    for (const att of activePreMods) {
      const pre = att.edge.modification?.preActivation;
      if (pre?.additionalPreconditions) extraPres.push(pre.additionalPreconditions);
      if (pre?.additionalExceptions) extraExcs.push(pre.additionalExceptions);
    }
    let effectiveRuleForEval: StatutoryRule = rule;
    if (extraPres.length > 0 || extraExcs.length > 0) {
      const mergedPre: ConditionExpr =
        extraPres.length > 0 ? { op: "and", args: [rule.preconditions, ...extraPres] } : rule.preconditions;
      const excList: ConditionExpr[] = [];
      if (rule.exceptions) excList.push(rule.exceptions);
      excList.push(...extraExcs);
      const mergedExc: ConditionExpr | undefined =
        excList.length === 0 ? undefined : excList.length === 1 ? excList[0]! : { op: "or", args: excList };
      const mergedSlotMap = new Map(rule.slots.map((s) => [s.slotId, s]));
      for (const att of activePreMods) {
        for (const ms of att.modifierRule.slots) {
          if (!mergedSlotMap.has(ms.slotId)) mergedSlotMap.set(ms.slotId, ms);
        }
      }
      effectiveRuleForEval = {
        ...rule,
        preconditions: mergedPre,
        ...(mergedExc ? { exceptions: mergedExc } : {}),
        slots: [...mergedSlotMap.values()],
      };
    }

    const ruleEvalOpts: EvaluateRuleOptions = {
      ...finalEvalOptsBase,
      resolvedParameters: wfs.resolvedParametersByRule.get(rule.id),
    };
    const r = evaluateRule(effectiveRuleForEval, facts, slotInputs, ruleEvalOpts);
    const preModifiedLabels = activePreMods.map((m) => m.label);
    const preConflicts: ModificationConflict[] = (
      wfs.preActivationConflictsByRule.get(rule.id) ?? []
    ).map((c) =>
      Object.freeze({
        targetRuleId: c.targetRuleId,
        field: `parameters.${c.paramKey}`,
        modifierAId: c.modifierAId,
        modifierBId: c.modifierBId,
        detail: c.detail,
      }),
    );

    if (wfs.inSet.has(rule.id)) {
      const attachments = wfs.activeModifiers.get(rule.id) ?? [];
      const prepCtx = preparedById.get(rule.id);
      const modApplied = applyRuleModifications(
        rule,
        r,
        attachments,
        facts,
        prepCtx?.burdenAssignment ?? {},
        ruleEvalOpts,
        preConflicts,
      );
      return {
        ...r,
        burdenResolvedActive: true,
        overriddenBy: [],
        modifiedBy: wfs.modifiedBy.get(rule.id) ?? [],
        computedValues: modApplied.computedValues,
        ...(modApplied.effectiveModification
          ? { effectiveModification: modApplied.effectiveModification }
          : {}),
        ...(modApplied.modificationConflicts
          ? { modificationConflicts: modApplied.modificationConflicts }
          : {}),
        overrideStatus: "ACCEPTED" as const,
        finalEffective: true,
      };
    }

    if (wfs.undecidedSet.has(rule.id)) {
      if (!wfs.cycleAffectedRuleIds.has(rule.id)) {
        return {
          ...r,
          overriddenBy: [],
          modifiedBy: preModifiedLabels,
          ...(preConflicts.length > 0 ? { modificationConflicts: Object.freeze(preConflicts) } : {}),
          overrideStatus: "EPISTEMICALLY_UNDECIDED" as const,
          finalEffective: false,
        };
      }
      const label =
        wfs.convergenceStatus === "ODD_CYCLE_UNDECIDED"
          ? "WFS_ODD_CYCLE_UNDECIDED"
          : "OVERRIDE_CYCLE_UNDECIDED";
      return {
        ...r,
        overriddenBy: [label],
        modifiedBy: preModifiedLabels,
        ...(preConflicts.length > 0 ? { modificationConflicts: Object.freeze(preConflicts) } : {}),
        overrideStatus: "CYCLE_UNDECIDED" as const,
        finalEffective: false,
      };
    }

    const defeatedBy = wfs.defeatedBy.get(rule.id);
    if (defeatedBy && defeatedBy.length > 0) {
      const invScopes = wfs.invalidationScopes.get(rule.id);
      return {
        ...r,
        overriddenBy: defeatedBy,
        modifiedBy: preModifiedLabels,
        ...(preConflicts.length > 0 ? { modificationConflicts: Object.freeze(preConflicts) } : {}),
        ...(invScopes && invScopes.length > 0 ? { invalidationScopes: invScopes } : {}),
        overrideStatus: wfs.invalidatedIds.has(rule.id)
          ? ("INVALIDATED" as const)
          : ("OVERRIDDEN" as const),
        finalEffective: false,
      };
    }

    return {
      ...r,
      overriddenBy: [],
      modifiedBy: preModifiedLabels,
      ...(preConflicts.length > 0 ? { modificationConflicts: Object.freeze(preConflicts) } : {}),
      overrideStatus: "INACTIVE" as const,
      finalEffective: false,
    };
  });

  return {
    results,
    isStratified: wfs.isStratified,
    convergenceStatus: wfs.convergenceStatus,
    oddNegativeCycles: wfs.oddNegativeCycles,
    evenNegativeCycles: wfs.evenNegativeCycles,
    oscillatingCycles: wfs.oscillatingCycles,
    undecidedCycles: wfs.undecidedCycles,
    undecidedRuleIds: [...wfs.undecidedSet],
    iterations: wfs.iterations,
    inputContradictions,
  };
}

/**
 * Evaluates a `StatutePackage` against either a single `IsoDate` (legacy compatible)
 * or a multi-event `EventTimeline` using Van Gelder Well-Founded Semantics.
 */
export function evaluatePackage(
  pkg: StatutePackage,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  slotInputs: SlotInputMap = {},
  options: EvaluatePackageOptions = {},
): ReadonlyArray<RuleEvaluationResult> {
  return evaluatePackageDetailed(pkg, asOfOrTimeline, facts, slotInputs, options).results;
}

/**
 * Evaluates multiple Korean legal hierarchy tiers simultaneously (e.g., Civil Code + Housing Lease Act + Decree)
 * with unified Bi-Temporal `EventTimeline`, cross-statute `MutatisMutandis` expansion, cross-statute
 * Well-Founded Semantics override/chaining resolution, and dynamic runtime Hohfeldian conflict detection.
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
    inputConstraints: packages.flatMap((p) => p.inputConstraints ?? []),
  };

  const pkgReport = evaluatePackageDetailed(syntheticPkg, timeline, facts, slotInputs, {
    expandMutatisMutandis: false,
    isHoliday: options.isHoliday,
  });
  const results = pkgReport.results;

  const ruleById = new Map(expansion.expandedRules.map((r) => [r.id, r]));
  // v0.6 (P1-4): Run runtime conflict detection on POST-MODIFICATION effective effects & validities!
  const finalEffectiveRules = results
    .filter((r) => r.finalEffective)
    .map((r) => {
      const base = ruleById.get(r.ruleId);
      if (!base) return null;
      if (!r.effectiveModification) return base;
      return {
        ...base,
        effect: withReplacedPositionAction(base.effect, r.effectiveModification.effectiveActionSpec),
        validityEffect: r.effectiveModification.effectiveValidity,
      };
    })
    .filter((r): r is StatutoryRule => r !== null);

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
    isStratified: pkgReport.isStratified,
    convergenceStatus: pkgReport.convergenceStatus,
    oddNegativeCycles: pkgReport.oddNegativeCycles,
    evenNegativeCycles: pkgReport.evenNegativeCycles,
    oscillatingCycles: pkgReport.oscillatingCycles,
    undecidedCycles: pkgReport.undecidedCycles,
    inputContradictions: pkgReport.inputContradictions,
  };
}

export interface LegalRelationInstance {
  readonly binding: RelationBinding;
  readonly facts: FactMap;
  readonly slotInputs?: SlotInputMap;
  readonly timeline?: EventTimeline;
}

export interface MultiRelationCaseInput {
  readonly entities: ReadonlyArray<LegalEntity>;
  readonly relations: ReadonlyArray<LegalRelationInstance>;
  readonly defaultTimeline: IsoDate | EventTimeline;
  readonly expandMutatisMutandis?: boolean;
  readonly isHoliday?: HolidayPredicate;
}

export interface InstantiatedRuleEffect {
  readonly relationId: string;
  readonly ruleId: string;
  readonly articlePath: string;
  readonly title: string;
  readonly abstractEffect: HohfeldPosition;
  readonly boundEffect: HohfeldPosition;
  readonly validityEffect: LegalValidity | null;
  readonly objectBindings: Readonly<Record<string, EntityId>>;
  readonly computedValues: Readonly<Record<string, ComputedValueResult>>;
  readonly temporalOutcome: TemporalEffectOutcome | null;
}

export interface CrossRelationConflict {
  readonly relationAId: string;
  readonly ruleAId: string;
  readonly relationBId: string;
  readonly ruleBId: string;
  readonly conflictType: NormativeConflictType;
  readonly sharedObjectIds: ReadonlyArray<EntityId>;
  readonly detail: string;
}

export interface MultiRelationEvaluationReport {
  readonly entities: ReadonlyArray<LegalEntity>;
  readonly perRelationReports: Readonly<Record<string, LegalSystemEvaluationReport>>;
  readonly instantiatedEffects: ReadonlyArray<InstantiatedRuleEffect>;
  readonly effectsByEntity: Readonly<Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>>>;
  readonly effectsByObject: Readonly<Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>>>;
  readonly crossRelationConflicts: ReadonlyArray<CrossRelationConflict>;
}

function getSharedObjectScope(
  a: Readonly<Record<string, EntityId>>,
  b: Readonly<Record<string, EntityId>>,
): { readonly compatible: boolean; readonly sharedObjectIds: ReadonlyArray<EntityId> } {
  const keysA = Object.keys(a);
  const keysB = Object.keys(b);
  if (keysA.length === 0 && keysB.length === 0) {
    return { compatible: true, sharedObjectIds: [] };
  }
  const shared: EntityId[] = [];
  for (const k of keysA) {
    if (k in b) {
      if (a[k] !== b[k]) {
        // Explicit conflicting object binding on same object role (e.g., different houses) -> disjoint legal objects!
        return { compatible: false, sharedObjectIds: [] };
      }
      shared.push(a[k]!);
    }
  }
  return { compatible: true, sharedObjectIds: [...new Set(shared)] };
}

/**
 * v0.5 (P1): Evaluates a multi-party, multi-property legal case by running each concrete
 * `LegalRelationInstance` in abstract role space (preserving role-based `burdenBearer` &
 * `proponentParty` semantics), then instantiating `finalEffective` Hohfeldian positions onto
 * concrete `LegalEntity` IDs and detecting object-scoped cross-relation normative conflicts.
 */
export function evaluateMultiRelationCase(
  packages: ReadonlyArray<StatutePackage>,
  caseInput: MultiRelationCaseInput,
): MultiRelationEvaluationReport {
  const defaultTl = normalizeTimeline(caseInput.defaultTimeline);
  const rawRules = packages.flatMap((p) => p.rules);
  const shouldExpand = caseInput.expandMutatisMutandis ?? true;
  const expansion = shouldExpand
    ? expandRulesMutatisMutandis(rawRules)
    : { expandedRules: rawRules, derivedRules: [] as ReadonlyArray<StatutoryRule>, cycles: [], errors: [] };
  const ruleById = new Map(expansion.expandedRules.map((r) => [r.id, r]));

  const perRelationReports: Record<string, LegalSystemEvaluationReport> = {};
  const instantiatedEffects: InstantiatedRuleEffect[] = [];
  const effectsByEntityMap = new Map<EntityId, InstantiatedRuleEffect[]>();
  const effectsByObjectMap = new Map<EntityId, InstantiatedRuleEffect[]>();

  const pushMap = (map: Map<EntityId, InstantiatedRuleEffect[]>, id: EntityId, eff: InstantiatedRuleEffect): void => {
    const list = map.get(id);
    if (list) list.push(eff);
    else map.set(id, [eff]);
  };

  for (const rel of caseInput.relations) {
    const report = evaluateLegalSystem(
      packages,
      rel.timeline ?? defaultTl,
      rel.facts,
      rel.slotInputs ?? {},
      {
        expandMutatisMutandis: shouldExpand,
        isHoliday: caseInput.isHoliday,
      },
    );
    perRelationReports[rel.binding.relationId] = report;
    const objBindings = Object.freeze({ ...(rel.binding.objectBindings ?? {}) });

    for (const res of report.results) {
      if (!res.finalEffective) continue;
      const rule = ruleById.get(res.ruleId);
      if (!rule) continue;
      // v0.6 (P1-4): Apply post-modification effective ActionSpec BEFORE binding to concrete entities!
      const effectiveAbstractEffect = res.effectiveModification
        ? withReplacedPositionAction(rule.effect, res.effectiveModification.effectiveActionSpec)
        : rule.effect;
      const boundEffect = bindHohfeldPosition(effectiveAbstractEffect, rel.binding);
      const eff: InstantiatedRuleEffect = Object.freeze({
        relationId: rel.binding.relationId,
        ruleId: res.ruleId,
        articlePath: res.articlePath,
        title: res.title,
        abstractEffect: effectiveAbstractEffect,
        boundEffect,
        validityEffect: res.effectiveModification ? res.effectiveModification.effectiveValidity : rule.validityEffect,
        objectBindings: objBindings,
        computedValues: res.computedValues,
        temporalOutcome: res.temporalOutcome,
      });
      instantiatedEffects.push(eff);

      const actors = getPositionActors(boundEffect);
      pushMap(effectsByEntityMap, actors.primary, eff);
      if (actors.counterparty !== actors.primary) {
        pushMap(effectsByEntityMap, actors.counterparty, eff);
      }
      for (const objId of Object.values(objBindings)) {
        pushMap(effectsByObjectMap, objId, eff);
      }
    }
  }

  const crossRelationConflicts: CrossRelationConflict[] = [];
  for (let i = 0; i < instantiatedEffects.length; i++) {
    const effA = instantiatedEffects[i]!;
    for (let j = i + 1; j < instantiatedEffects.length; j++) {
      const effB = instantiatedEffects[j]!;
      if (effA.relationId === effB.relationId) continue;

      const scope = getSharedObjectScope(effA.objectBindings, effB.objectBindings);
      if (!scope.compatible) continue;

      const hohfeldConflict = checkHohfeldContradiction(effA.boundEffect, effB.boundEffect);
      if (hohfeldConflict) {
        crossRelationConflicts.push(
          Object.freeze({
            relationAId: effA.relationId,
            ruleAId: effA.ruleId,
            relationBId: effB.relationId,
            ruleBId: effB.ruleId,
            conflictType: hohfeldConflict,
            sharedObjectIds: Object.freeze(scope.sharedObjectIds),
            detail:
              `Cross-relation ${hohfeldConflict}: ${effA.relationId}/${effA.ruleId} vs ` +
              `${effB.relationId}/${effB.ruleId}`,
          }),
        );
        continue;
      }

      const actA = getPositionActors(effA.boundEffect);
      const actB = getPositionActors(effB.boundEffect);
      const samePair =
        (actA.primary === actB.primary && actA.counterparty === actB.counterparty) ||
        (actA.primary === actB.counterparty && actA.counterparty === actB.primary);
      const sameBaseAction =
        canonicalActionKey(getPositionAction(effA.boundEffect), false) ===
        canonicalActionKey(getPositionAction(effB.boundEffect), false);
      if (samePair && sameBaseAction) {
        const validityConflict = describeValidityIncompatibility(effA.validityEffect, effB.validityEffect);
        if (validityConflict) {
          crossRelationConflicts.push(
            Object.freeze({
              relationAId: effA.relationId,
              ruleAId: effA.ruleId,
              relationBId: effB.relationId,
              ruleBId: effB.ruleId,
              conflictType: "VALIDITY_LATTICE_CONFLICT",
              sharedObjectIds: Object.freeze(scope.sharedObjectIds),
              detail:
                `Cross-relation VALIDITY_LATTICE_CONFLICT: ${effA.relationId}/${effA.ruleId} vs ` +
                `${effB.relationId}/${effB.ruleId} (${validityConflict})`,
            }),
          );
        }
      }
    }
  }

  const effectsByEntity: Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>> = {};
  for (const [k, v] of effectsByEntityMap.entries()) {
    effectsByEntity[k] = Object.freeze(v);
  }
  const effectsByObject: Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>> = {};
  for (const [k, v] of effectsByObjectMap.entries()) {
    effectsByObject[k] = Object.freeze(v);
  }

  return Object.freeze({
    entities: Object.freeze([...caseInput.entities]),
    perRelationReports: Object.freeze(perRelationReports),
    instantiatedEffects: Object.freeze(instantiatedEffects),
    effectsByEntity: Object.freeze(effectsByEntity),
    effectsByObject: Object.freeze(effectsByObject),
    crossRelationConflicts: Object.freeze(crossRelationConflicts),
  });
}

const JUDICIAL_AUTHORITY_LEVELS: ReadonlySet<InterpretiveAuthorityLevel> = new Set([
  "supremeCourtEnBanc",
  "supremeCourtPanel",
  "constitutionalCourt",
  "lowerCourt",
]);

const JUDICIAL_REASONING_AUTHORITIES: ReadonlySet<ReasoningAuthority> = new Set([
  "judicialHolding",
  "judicialReasoning",
]);

const HEURISTIC_AGGREGATION_METHODS: ReadonlySet<AggregationMethod> = new Set([
  "countScorecard",
  "weightedThreshold",
  "deterministicThreshold",
]);

/** Recognizes Korean court case numbers (e.g., 2022다279795, 2020헌바123, 98도1234, 2023전합12). */
const KOREAN_CASE_NUMBER_PATTERN =
  /\d{2,4}(?:다|도|두|누|나|가합|가단|가소|헌바|헌마|헌가|헌라|헌사|스|마|자|재다|재도|전합)\d+/;

function hasCourtCaseCitation(citations: ReadonlyArray<string>): boolean {
  return citations.some((c) => KOREAN_CASE_NUMBER_PATTERN.test(c));
}

/**
 * v0.5 (P0-3): Anti-authority-laundering validator for Plane 2 `SlotResolution`s and static
 * `PluginSlotDeclaration`s. Guarantees that heuristic aggregation rules (e.g., factor counting
 * or arbitrary numeric thresholds) cannot borrow judicial or statutory authority.
 */
export function validateSlotResolution(resolution: {
  readonly slotId: string;
  readonly authority: InterpretiveAuthorityLevel;
  readonly factorAuthority: ReasoningAuthority;
  readonly aggregationAuthority: ReasoningAuthority;
  readonly aggregationMethod: AggregationMethod;
  readonly citations: ReadonlyArray<string>;
  readonly evaluatedFactors?: ReadonlyArray<{
    readonly name: string;
    readonly citation: string;
    readonly factorAuthority: ReasoningAuthority;
  }>;
}): ReadonlyArray<string> {
  const violations: string[] = [];

  // 1) Heuristic aggregation methods cannot claim judicialHolding or statutoryText as aggregationAuthority
  if (
    HEURISTIC_AGGREGATION_METHODS.has(resolution.aggregationMethod) &&
    (resolution.aggregationAuthority === "judicialHolding" ||
      resolution.aggregationAuthority === "statutoryText")
  ) {
    violations.push(
      `Slot ${resolution.slotId}: 휴리스틱 집계 방식(${resolution.aggregationMethod})에 ` +
        `'${resolution.aggregationAuthority}' 권위를 부여할 수 없습니다(Authority Laundering 금지).`,
    );
  }

  // 2) Top-level `authority` cannot claim judicial/statutory authority if aggregation is heuristic or modeling assumption
  if (
    (resolution.aggregationAuthority === "experimentalHeuristic" ||
      resolution.aggregationAuthority === "modelingAssumption") &&
    (JUDICIAL_AUTHORITY_LEVELS.has(resolution.authority) || resolution.authority === "statutoryText")
  ) {
    violations.push(
      `Slot ${resolution.slotId}: 집계 권위(${resolution.aggregationAuthority})가 사법·성문법 권위 미만인데 ` +
        `최종 authority를 '${resolution.authority}'로 격상할 수 없습니다(Authority Laundering 금지).`,
    );
  }

  // 3) Heuristic aggregation methods cannot claim judicial top-level authority
  if (
    HEURISTIC_AGGREGATION_METHODS.has(resolution.aggregationMethod) &&
    JUDICIAL_AUTHORITY_LEVELS.has(resolution.authority)
  ) {
    violations.push(
      `Slot ${resolution.slotId}: 휴리스틱 집계 방식(${resolution.aggregationMethod})에 ` +
        `사법부 판례 권위('${resolution.authority}')를 부여할 수 없습니다.`,
    );
  }

  // 4) Any claim of judicial authority must cite an actual Korean court case number
  const claimsJudicial =
    JUDICIAL_AUTHORITY_LEVELS.has(resolution.authority) ||
    JUDICIAL_REASONING_AUTHORITIES.has(resolution.factorAuthority) ||
    JUDICIAL_REASONING_AUTHORITIES.has(resolution.aggregationAuthority);
  if (claimsJudicial && !hasCourtCaseCitation(resolution.citations)) {
    violations.push(
      `Slot ${resolution.slotId}: 사법 판례 권위를 표기했으나 citations에 구체적 판결 사건번호가 없습니다.`,
    );
  }

  // 5) Per-factor citation check when individual factors claim judicial authority
  if (resolution.evaluatedFactors) {
    for (const f of resolution.evaluatedFactors) {
      if (
        JUDICIAL_REASONING_AUTHORITIES.has(f.factorAuthority) &&
        !KOREAN_CASE_NUMBER_PATTERN.test(f.citation)
      ) {
        violations.push(
          `Slot ${resolution.slotId} factor '${f.name}': '${f.factorAuthority}' 권위를 표기했으나 판결 사건번호 출처가 없습니다.`,
        );
      }
    }
  }

  return Object.freeze(violations);
}

/** Validates that a Plane 2 InterpretivePlugin respects Plane 1's Regime, ListNature & Anti-Authority-Laundering guards */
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
    const overlayClaimsJudicial =
      JUDICIAL_AUTHORITY_LEVELS.has(ov.authority) ||
      (ov.reasoningAuthority !== undefined && JUDICIAL_REASONING_AUTHORITIES.has(ov.reasoningAuthority));
    if (overlayClaimsJudicial && !KOREAN_CASE_NUMBER_PATTERN.test(ov.citation)) {
      violations.push(
        `Overlay ${ov.overlayId}: 사법 판례 권위(${ov.authority})를 표기했으나 citation에 구체적 판결 사건번호가 없습니다.`,
      );
    }
  }

  if (plugin.slotDeclarations) {
    for (const decl of plugin.slotDeclarations) {
      violations.push(...validateSlotResolution(decl));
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
 * v0.4/v0.5: Evaluates a `StatutePackage` with a Plane 2 `InterpretivePlugin` attached through the Port.
 * 1) Validates Plane 1 regime, listNature & static anti-authority-laundering guardrails.
 * 2) Resolves open `StatutorySlot`s via `plugin.resolveSlot(slot, facts)` unless overridden by `manualSlotInputs`,
 *    validating each runtime `SlotResolution` against anti-authority-laundering rules.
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
  const compatibilityViolations = [...validatePlane2PluginCompatibility(pkg, plugin)];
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
        const resViolations = validateSlotResolution(resolved);
        if (resViolations.length > 0) {
          compatibilityViolations.push(...resViolations);
          if (!options.allowIncompatiblePlugin) {
            throw new Error(
              `Plane 2 InterpretivePlugin '${plugin.pluginId}' violates Plane 1 authority integrity guardrails: ${resViolations.join("; ")}`,
            );
          }
        }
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
