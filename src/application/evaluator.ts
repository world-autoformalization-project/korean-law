/**
 * Application Service: Pure Statutory Evaluator, Kleene K3 3-Valued Logic,
 * Burden-Aware Non Liquet Resolver, Dispositive Cut-Set Analyzer,
 * Multi-Anchor Bi-Temporal Resolver, ValueExpr Quantitative Evaluator,
 * Dung Grounded Extension Defeasible Override Resolver & Plane 2 Compatibility Checker (Gate 3).
 *
 * Pure Application Layer: ZERO I/O.
 */

import {
  APPROX_INT_TOP,
  NORM_RANK_LEVEL,
  allowEContrario,
  allowInterpretiveOp,
  approxDefinitelyErr,
  approxIntExact,
  approxMayErr,
  approxOk,
  bindHohfeldPosition,
  canonicalActionKey,
  canonicalJudgmentKey,
  checkHohfeldContradiction,
  collectMissingFactKeys,
  collectRuleAstReferences,
  collectSlotIds,
  collectValueExprParamKeys,
  collectValueExprSlotIds,
  conclusionSpecToKey,
  createEventTimeline,
  evalConditionExpr3Val,
  evalConditionExprProcedural,
  evalValueExpr,
  evaluateRuleBaseParameters,
  evaluateTemporalEffect,
  getPositionAction,
  getPositionActors,
  getPositionBeneficiary,
  getSlotBurdenBearer,
  isCanonicalInputPresent,
  isDateEffectiveOn,
  judgmentKeyMatchesRebut,
  judgmentValuePresence,
  juralPositionKey,
  k3And,
  k3Not,
  normalizeActionTerm,
  normalizeTimeline,
  resolveAnchorDate,
  resolveEpistemic3Val,
  withReplacedPositionAction,
  type ActionSpec,
  type ApproxInt,
  type ApproxResult,
  type BiTemporalTable,
  type BurdenResolutionStep,
  type ConditionExpr,
  type DerivedRuleProvenance,
  type EntityId,
  type EpistemicStatus,
  type EvalConditionOptions,
  type EventTimeline,
  type FactMap,
  type HohfeldPosition,
  type HolidayPredicate,
  type InputContradiction,
  type InvalidationScope,
  type IsoDate,
  type JudgmentState,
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
  type StipulatedJudgmentInput,
  type TemporalEffectOutcome,
  type Truth3,
  type ValueEvalResult,
  type ValueEvalStatus,
  type ValueUnit,
} from "../domain/index.ts";
import {
  REASONING_AUTHORITY_RANK,
  isSourceTierAuthorityCompatible,
  minReasoningAuthority,
  type AggregationMethod,
  type ExecutionMode,
  type InterpretivePlugin,
  type ReasoningAuthority,
  type SlotResolution,
  type SourceTier,
} from "../ports/index.ts";
import {
  describeValidityIncompatibility,
  detectRuntimeConflicts,
  type NormativeConflict,
  type NormativeConflictType,
} from "./conflict_detector.ts";
import { expandRulesMutatisMutandis } from "./expander.ts";
import {
  evaluateGlobalConstraints,
  type GlobalConstraintAdjustment,
  type GlobalConstraintIntervalBound,
  type GlobalConstraintResult,
  type GlobalConstraintViolation,
  type RelationCapEvalContext,
} from "./global_constraints.ts";
import {
  solveJudgmentWFS,
  solveJudgmentWFSForLayer,
} from "./judgment_wfs.ts";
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
  /** v0.7 (S1): Exact AFT `BigInt` interval bound `[lo, hi]` when `status === "unknown"` due to partial information */
  readonly interval?: ApproxInt;
  /** v0.7 (S1): True when an interval-bounded result admits an error realization (`ApproxResult.canErr`) */
  readonly canErr?: boolean;
  /** v0.7 (S1): Diagnostic error reasons when `canErr === true` */
  readonly possibleErrors?: ReadonlyArray<string>;
  readonly matchedTableRecordIds: ReadonlyArray<string>;
  readonly unknownDependencies: ReadonlyArray<string>;
  readonly error?: string;
}

export interface EvaluateRuleOptions extends EvalConditionOptions {
  /** v0.7 (S2): Layer-1 isolated judgment truths for `evalRuleK3` (blocks Epistemic Laundering) */
  readonly epistemicJudgmentTruths?: ReadonlyMap<string, Truth3>;
  /** v0.7 (S2): Layer-2 isolated judgment truths for `evalRuleAdjudicativePerOccurrence` */
  readonly adjudicativeJudgmentTruths?: ReadonlyMap<string, Truth3>;
  /** v0.7 (S2): Layer-1 isolated `actValidity` kind truths */
  readonly epistemicActValidityTruths?: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
  /** v0.7 (S2): Layer-2 isolated `actValidity` kind truths */
  readonly adjudicativeActValidityTruths?: ReadonlyMap<string, Readonly<Partial<Record<LegalValidity["kind"], Truth3>>>>;
}

export interface EvaluatePackageOptions {
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  readonly externalRules?: ReadonlyArray<StatutoryRule>;
  /** Automatically expand `mutatisMutandis` declarations into derived rules (default: true) */
  readonly expandMutatisMutandis?: boolean;
  readonly isHoliday?: HolidayPredicate;
  /** v0.5 (P0-2): When true, throw if `validateCaseInputs` finds any `severity === "error"` contradiction */
  readonly rejectContradictoryInputs?: boolean;
  /** v0.7 (S2): Caller-supplied stipulated judgments (guarded by `canonicalGuardKeys`) */
  readonly stipulatedJudgments?: ReadonlyArray<StipulatedJudgmentInput>;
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
  /** v0.7 (S2): Canonical keys of declared `rule.conclusions` definitively rebutted at L3 */
  readonly rebuttedConclusions?: ReadonlyArray<string>;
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
  /** v0.6 (P1-6): Lowest reasoning authority transitively influencing this rule when evaluated with a Plane 2 plugin */
  readonly effectiveAuthorityCeiling?: ReasoningAuthority;
  /** v0.6 (P1-6): True iff `effectiveAuthorityCeiling <= modelingAssumption` (direct or transitive heuristic taint) */
  readonly heuristicDependent?: boolean;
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
  /** v0.6: Per-rule 5-mode `NormDependency` truth map computed by 3-valued Van Gelder WFS */
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.7 (S1A): Resolved pre-activation parameters per rule (incl. `UNDECIDED` targets) */
  readonly resolvedParametersByRule?: ReadonlyMap<string, Readonly<Record<string, ValueEvalResult>>>;
  /** v0.7 (S1A): Active (`IN`) modifiers targeting `IN` rules */
  readonly activeModifiersByRule?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): Active (`IN`) modifiers targeting `UNDECIDED` rules */
  readonly activeModifiersForUndecided?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): `UNDECIDED` (`may`) modifiers targeting `IN` or `UNDECIDED` rules */
  readonly undecidedModifiersByRule?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S2): Converged 3-layer Typed Judgment states (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`) */
  readonly judgments?: ReadonlyMap<string, JudgmentState>;
  /** v0.7 (S2): Deterministically sorted list of converged Typed Judgments */
  readonly judgmentList?: ReadonlyArray<JudgmentState>;
  /** v0.7 (S6): Converged per-layer 3-valued rule acceptance truths (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`) */
  readonly layerRuleTruths?: {
    readonly epistemic: ReadonlyMap<string, Truth3>;
    readonly adjudicative: ReadonlyMap<string, Truth3>;
    readonly pleadingClosure: ReadonlyMap<string, Truth3>;
  };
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
  readonly undecidedRuleIds: ReadonlyArray<string>;
  readonly ruleDependencyTruths?: ReadonlyMap<string, Readonly<Record<NormDependency, Truth3>>>;
  /** v0.7 (S1A): Resolved pre-activation parameters per rule (incl. `UNDECIDED` targets) */
  readonly resolvedParametersByRule?: ReadonlyMap<string, Readonly<Record<string, ValueEvalResult>>>;
  /** v0.7 (S1A): Active (`IN`) modifiers targeting `IN` rules */
  readonly activeModifiersByRule?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): Active (`IN`) modifiers targeting `UNDECIDED` rules */
  readonly activeModifiersForUndecided?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S1A): `UNDECIDED` (`may`) modifiers targeting `IN` or `UNDECIDED` rules */
  readonly undecidedModifiersByRule?: ReadonlyMap<string, ReadonlyArray<ActiveModifierAttachment>>;
  /** v0.7 (S2): Converged 3-layer Typed Judgment states (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`) */
  readonly judgments?: ReadonlyMap<string, JudgmentState>;
  /** v0.7 (S2): Deterministically sorted list of converged Typed Judgments */
  readonly judgmentList?: ReadonlyArray<JudgmentState>;
  /** v0.7 (S6): Converged per-layer 3-valued rule acceptance truths (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`) */
  readonly layerRuleTruths?: {
    readonly epistemic: ReadonlyMap<string, Truth3>;
    readonly adjudicative: ReadonlyMap<string, Truth3>;
    readonly pleadingClosure: ReadonlyMap<string, Truth3>;
  };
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

  // Evaluate unmodified base statutory parameters in dependency order (cycle-safe DFS matching Lean 1:1)
  const baseStatutoryParams: Readonly<Record<string, ValueEvalResult>> | undefined = rule.parameters
    ? evaluateRuleBaseParameters(rule.parameters, {
        facts,
        timeline,
        tables: options.tables ?? [],
        slotAssignment: pureK3Slots,
        isHoliday: options.isHoliday,
        effectiveRuleIds: options.effectiveRuleIds,
        undecidedRuleIds: options.undecidedRuleIds,
        ruleDependencyTruths: options.ruleDependencyTruths,
        judgmentTruths: options.judgmentTruths,
        actValidityTruths: options.actValidityTruths,
      })
    : undefined;
  const resolvedParameters = options.resolvedParameters ?? baseStatutoryParams;

  const evalOpts: EvaluateRuleOptions = {
    timeline,
    tables: options.tables ?? [],
    isHoliday: options.isHoliday,
    effectiveRuleIds: options.effectiveRuleIds,
    undecidedRuleIds: options.undecidedRuleIds,
    ruleDependencyTruths: options.ruleDependencyTruths,
    judgmentTruths: options.judgmentTruths,
    actValidityTruths: options.actValidityTruths,
    resolvedParameters,
    rawSlotInputs: slotInputs,
    slotsById,
  };

  // Both Layer 1 (`epistemicTruth`) and Layer 2 (`adjudicativeTruth`) evaluate on the EXACT same
  // effective rule & resolved parameters, with strictly isolated per-layer `judgmentTruths`
  // (preventing Epistemic Laundering across Typed Judgment premises!).
  const epistemicOpts: EvaluateRuleOptions = {
    ...evalOpts,
    ...(options.epistemicJudgmentTruths ? { judgmentTruths: options.epistemicJudgmentTruths } : {}),
    ...(options.epistemicActValidityTruths ? { actValidityTruths: options.epistemicActValidityTruths } : {}),
  };
  const adjudicativeOpts: EvaluateRuleOptions = {
    ...evalOpts,
    ...(options.adjudicativeJudgmentTruths ? { judgmentTruths: options.adjudicativeJudgmentTruths } : {}),
    ...(options.adjudicativeActValidityTruths ? { actValidityTruths: options.adjudicativeActValidityTruths } : {}),
  };
  const epistemicTruth = evalRuleK3(rule, facts, pureK3Slots, epistemicOpts);

  // 2) Per-occurrence non-mutating adjudicative (L2) + procedural closure (L3) evaluation
  const burdenTrace: BurdenResolutionStep[] = [];
  const adjRes = evalRuleAdjudicativePerOccurrence(
    rule,
    facts,
    pureK3Slots,
    proponentActor,
    slotsById,
    slotInputs,
    adjudicativeOpts,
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
        judgmentTruths: evalOpts.judgmentTruths,
        actValidityTruths: evalOpts.actValidityTruths,
        resolvedParameters,
      });
      computedValues[key] = Object.freeze({
        label: spec.label,
        unit: spec.unit,
        status: res.status,
        value: res.value,
        ...(res.approx?.val ? { interval: res.approx.val } : {}),
        ...(res.approx?.canErr ? { canErr: true } : {}),
        ...(res.approx?.canErr && res.approx.errReasons && res.approx.errReasons.length > 0
          ? { possibleErrors: res.approx.errReasons }
          : {}),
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

  // 3) Quantitative output modifications via shared priority-safe helper (preserves exact AFT `.approx` intervals & `canErr`)
  const baseValueMap: Record<string, ValueEvalResult> = {};
  for (const [k, cv] of Object.entries(baseResult.computedValues)) {
    let reconstructedApprox: ApproxResult<ApproxInt> | undefined;
    if (cv.status === "error" && cv.error !== "SAFE_INT_OVERFLOW") {
      reconstructedApprox = approxDefinitelyErr([cv.error ?? "VALUE_EXPR_ERROR"]);
    } else if (cv.interval) {
      reconstructedApprox = cv.canErr
        ? approxMayErr(cv.interval, cv.possibleErrors ?? (cv.error ? [cv.error] : []))
        : approxOk(cv.interval);
    } else if (cv.status === "known" && cv.value !== null && Number.isSafeInteger(cv.value)) {
      reconstructedApprox = approxOk(approxIntExact(cv.value));
    }
    baseValueMap[k] = {
      status: cv.status,
      ok: cv.status === "known",
      value: cv.value,
      matchedTableRecordIds: cv.matchedTableRecordIds,
      unknownDependencies: cv.unknownDependencies,
      ...(cv.error ? { error: cv.error } : {}),
      ...(reconstructedApprox ? { approx: reconstructedApprox } : {}),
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
      label: cv.label,
      unit: cv.unit,
      status: updated.status,
      value: updated.value,
      ...(updated.approx?.val ? { interval: updated.approx.val } : {}),
      ...(updated.approx?.canErr ? { canErr: true } : {}),
      ...(updated.approx?.canErr && updated.approx.errReasons && updated.approx.errReasons.length > 0
        ? { possibleErrors: updated.approx.errReasons }
        : {}),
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
 * Canonical rule-resolution pipeline shared by `evaluatePackageDetailed` and `evaluatePackageWithPlugin`:
 * expands `mutatisMutandis` (when enabled) and applies Bi-Temporal `isDateEffectiveOn` filtering
 * against each rule's `temporalAnchorKey`, ensuring Plane 1 and Plane 2 evaluation can never drift.
 */
function resolveEffectiveRules(
  pkg: StatutePackage,
  timeline: EventTimeline,
  options: EvaluatePackageOptions = {},
): ReadonlyArray<StatutoryRule> {
  const shouldExpand = options.expandMutatisMutandis ?? true;
  const candidateRules = shouldExpand
    ? expandRulesMutatisMutandis(pkg.rules, options.externalRules ?? []).expandedRules
    : pkg.rules;

  return candidateRules.filter((r) => {
    const anchorDate = resolveAnchorDate(timeline, r.temporalAnchorKey);
    return isDateEffectiveOn(r.source.effectiveFrom, r.source.effectiveTo, anchorDate);
  });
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
  const effectiveRules = resolveEffectiveRules(pkg, timeline, options);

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

  // 1) Converge layer-isolated L1 Epistemic bounds (`C`) and L3 `wfs` (`A, P, E`) to a mutual fixed point:
  //    - Zero L3 -> L1 Epistemic Laundering via `op: "judgment"` or L3-defeated guards.
  //    - Exact agreement even when rules chain `legalEffectObtained -> conditionsSatisfied`.
  let epistemicLayer = solveJudgmentWFSForLayer(prepared, "epistemic", baseEvalOpts, {
    stipulatedJudgments: options.stipulatedJudgments,
    rawFacts: facts,
  });
  let wfs = solveWellFoundedPackage(
    prepared,
    baseEvalOpts,
    options.stipulatedJudgments,
    facts,
    { lowerC: epistemicLayer.lowerBodies, upperC: epistemicLayer.upperBodies },
  );
  const maxCrossPasses = Math.max(2, prepared.length + 2);
  let crossConverged = false;
  for (let pass = 0; pass < maxCrossPasses; pass++) {
    const nextEpistemic = solveJudgmentWFSForLayer(prepared, "epistemic", baseEvalOpts, {
      stipulatedJudgments: options.stipulatedJudgments,
      rawFacts: facts,
      externalRuleDependencyTruths: wfs.ruleDependencyTruths,
    });
    const sameLower =
      nextEpistemic.lowerBodies.size === epistemicLayer.lowerBodies.size &&
      [...nextEpistemic.lowerBodies].every((id) => epistemicLayer.lowerBodies.has(id));
    const sameUpper =
      nextEpistemic.upperBodies.size === epistemicLayer.upperBodies.size &&
      [...nextEpistemic.upperBodies].every((id) => epistemicLayer.upperBodies.has(id));
    if (sameLower && sameUpper) {
      epistemicLayer = nextEpistemic;
      crossConverged = true;
      break;
    }
    epistemicLayer = nextEpistemic;
    wfs = solveWellFoundedPackage(
      prepared,
      baseEvalOpts,
      options.stipulatedJudgments,
      facts,
      { lowerC: epistemicLayer.lowerBodies, upperC: epistemicLayer.upperBodies },
    );
  }
  if (!crossConverged) {
    // Pathological `E <-> C` negative feedback fallback: widen `epistemicBounds` to conservative hull
    const widenedLower = new Set<string>();
    const widenedUpper = new Set<string>(epistemicLayer.upperBodies);
    const checkEp = solveJudgmentWFSForLayer(prepared, "epistemic", baseEvalOpts, {
      stipulatedJudgments: options.stipulatedJudgments,
      rawFacts: facts,
      externalRuleDependencyTruths: wfs.ruleDependencyTruths,
    });
    for (const id of epistemicLayer.lowerBodies) {
      if (checkEp.lowerBodies.has(id)) widenedLower.add(id);
    }
    for (const id of checkEp.upperBodies) widenedUpper.add(id);
    wfs = solveWellFoundedPackage(
      prepared,
      baseEvalOpts,
      options.stipulatedJudgments,
      facts,
      { lowerC: widenedLower, upperC: widenedUpper },
    );
  }

  // 2) Parametric 3-layer Judgment-WFS (`epistemic ⊑_p adjudicative ⊑_p pleadingClosure`)
  //    using the converged `wfs.ruleDependencyTruths` (100% aligned across `C`, `P`, `A`, `E`).
  const judgmentWfs = solveJudgmentWFS(prepared, baseEvalOpts, {
    stipulatedJudgments: options.stipulatedJudgments,
    rawFacts: facts,
    externalRuleDependencyTruths: wfs.ruleDependencyTruths,
  });

  const syncedRuleDependencyTruths = wfs.ruleDependencyTruths;

  const finalEvalOptsBase: EvaluateRuleOptions = {
    ...baseEvalOpts,
    effectiveRuleIds: wfs.inSet,
    undecidedRuleIds: wfs.undecidedSet,
    ruleDependencyTruths: syncedRuleDependencyTruths,
    judgmentTruths: judgmentWfs.pleadingClosure.judgmentTruths,
    epistemicJudgmentTruths: judgmentWfs.epistemic.judgmentTruths,
    adjudicativeJudgmentTruths: judgmentWfs.adjudicative.judgmentTruths,
    actValidityTruths: judgmentWfs.pleadingClosure.actValidityTruths,
    epistemicActValidityTruths: judgmentWfs.epistemic.actValidityTruths,
    adjudicativeActValidityTruths: judgmentWfs.adjudicative.actValidityTruths,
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
    const rBase = evaluateRule(effectiveRuleForEval, facts, slotInputs, ruleEvalOpts);
    // Guarantee L1/L2 truths come strictly from layer-isolated Judgment-WFS (never tainted by L3 preActivation mods!)
    // Collect rebutted conclusions across BOTH declared `rule.conclusions` AND implicit `juralPosition(rule.effect)`.
    const rebuttedConclusions: string[] = [];
    const checkedConclKeys = new Set<string>();
    const checkRebuttedCk = (ck: string): void => {
      if (checkedConclKeys.has(ck)) return;
      checkedConclKeys.add(ck);
      const jState = judgmentWfs.judgments.get(ck);
      if (jState?.derivations.some((d) => d.derivingRuleId === rule.id && d.defeatStatus === "rebutted")) {
        rebuttedConclusions.push(ck);
      }
    };
    for (const spec of rule.conclusions ?? []) {
      checkRebuttedCk(canonicalJudgmentKey(conclusionSpecToKey(spec)));
    }
    checkRebuttedCk(canonicalJudgmentKey(juralPositionKey(rule.effect)));
    const r: RuleEvaluationResult = {
      ...rBase,
      epistemicTruth: judgmentWfs.epistemic.bodyRuleTruths.get(rule.id) ?? rBase.epistemicTruth,
      adjudicativeTruth: judgmentWfs.adjudicative.bodyRuleTruths.get(rule.id) ?? rBase.adjudicativeTruth,
      ...(rebuttedConclusions.length > 0
        ? { rebuttedConclusions: Object.freeze(rebuttedConclusions) }
        : {}),
    };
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
    ruleDependencyTruths: syncedRuleDependencyTruths,
    resolvedParametersByRule: wfs.resolvedParametersByRule,
    activeModifiersByRule: wfs.activeModifiers,
    activeModifiersForUndecided: wfs.activeModifiersForUndecided,
    undecidedModifiersByRule: wfs.undecidedModifiersByRule,
    judgments: judgmentWfs.judgments,
    judgmentList: judgmentWfs.judgmentList,
    layerRuleTruths: Object.freeze({
      epistemic: judgmentWfs.epistemic.ruleTruths,
      adjudicative: judgmentWfs.adjudicative.ruleTruths,
      pleadingClosure: judgmentWfs.pleadingClosure.ruleTruths,
    }),
    inputContradictions: Object.freeze([...inputContradictions, ...judgmentWfs.stipulationWarnings]),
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
  options: {
    readonly expandMutatisMutandis?: boolean;
    readonly isHoliday?: HolidayPredicate;
    readonly stipulatedJudgments?: ReadonlyArray<StipulatedJudgmentInput>;
  } = {},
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
    stipulatedJudgments: options.stipulatedJudgments,
  });
  const results = pkgReport.results;

  const ruleById = new Map(expansion.expandedRules.map((r) => [r.id, r]));
  // v0.6 (P1-4) + v0.7 (S2): Run runtime conflict detection on POST-MODIFICATION effective effects & validities,
  // excluding rules whose implicit `juralPosition(rule.effect)` was definitively rebutted!
  const finalEffectiveRules = results
    .filter((r) => {
      if (!r.finalEffective) return false;
      const base = ruleById.get(r.ruleId);
      if (!base) return false;
      const effCk = canonicalJudgmentKey(juralPositionKey(base.effect));
      return !(r.rebuttedConclusions?.includes(effCk) ?? false);
    })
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
    undecidedRuleIds: pkgReport.undecidedRuleIds,
    ruleDependencyTruths: pkgReport.ruleDependencyTruths,
    resolvedParametersByRule: pkgReport.resolvedParametersByRule,
    activeModifiersByRule: pkgReport.activeModifiersByRule,
    activeModifiersForUndecided: pkgReport.activeModifiersForUndecided,
    undecidedModifiersByRule: pkgReport.undecidedModifiersByRule,
    judgments: pkgReport.judgments,
    judgmentList: pkgReport.judgmentList,
    layerRuleTruths: pkgReport.layerRuleTruths,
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
  /** v0.7 (S1): Per-object world completeness (`"closed"` default vs `"open"` allowing unseen participants) */
  readonly objectScopeCompleteness?: Readonly<Record<EntityId, "closed" | "open">>;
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

export type {
  GlobalConstraintAdjustment,
  GlobalConstraintIntervalBound,
  GlobalConstraintResult,
  GlobalConstraintViolation,
} from "./global_constraints.ts";

export interface MultiRelationEvaluationReport {
  readonly entities: ReadonlyArray<LegalEntity>;
  /**
   * Per-relation individual WFS evaluation reports **prior to** cross-relation `GlobalConstraintSpec`
   * adjustments. Post-constraint adjusted `computedValues` live on `instantiatedEffects`,
   * `effectsByEntity`, and `effectsByObject`.
   */
  readonly perRelationReports: Readonly<Record<string, LegalSystemEvaluationReport>>;
  /** v0.7 (S2): Per-relation converged 3-layer Typed Judgment maps */
  readonly judgmentsByRelation: Readonly<Record<string, ReadonlyMap<string, JudgmentState>>>;
  readonly instantiatedEffects: ReadonlyArray<InstantiatedRuleEffect>;
  readonly effectsByEntity: Readonly<Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>>>;
  readonly effectsByObject: Readonly<Record<EntityId, ReadonlyArray<InstantiatedRuleEffect>>>;
  readonly crossRelationConflicts: ReadonlyArray<CrossRelationConflict>;
  /** v0.6 (P1-5): Cross-relation global constraint evaluation outcomes (e.g., pro-rata caps, mutexes) */
  readonly globalConstraintResults: ReadonlyArray<GlobalConstraintResult>;
  /** v0.6 (P1-5): Cross-relation global constraint violations (cap disagreement, unknown deps, mutex breach, errors) */
  readonly globalConstraintViolations: ReadonlyArray<GlobalConstraintViolation>;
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
  const judgmentsByRelation: Record<string, ReadonlyMap<string, JudgmentState>> = {};
  const relationContexts = new Map<string, RelationCapEvalContext>();
  const allTables = packages.flatMap((p) => p.tables ?? []);
  const allSlotsById = new Map<string, StatutorySlot>();
  for (const r of expansion.expandedRules) {
    for (const s of r.slots) {
      if (!allSlotsById.has(s.slotId)) allSlotsById.set(s.slotId, s);
    }
  }
  const baselineEffects: InstantiatedRuleEffect[] = [];
  const possibleBaselineEffects: InstantiatedRuleEffect[] = [];

  for (const rel of caseInput.relations) {
    const relTimeline = normalizeTimeline(rel.timeline ?? defaultTl);
    const relSlotInputs = rel.slotInputs ?? {};
    const report = evaluateLegalSystem(
      packages,
      relTimeline,
      rel.facts,
      relSlotInputs,
      {
        expandMutatisMutandis: shouldExpand,
        isHoliday: caseInput.isHoliday,
      },
    );
    perRelationReports[rel.binding.relationId] = report;
    judgmentsByRelation[rel.binding.relationId] = report.judgments ?? new Map();

    // Build complete relation-scoped evaluation context for `capExpr` (slotAssignment + WFS rule states)
    const slotAssignment: Record<string, Truth3> = {};
    for (const [slotId, slot] of allSlotsById.entries()) {
      const inp = relSlotInputs[slotId] ?? "undecided";
      slotAssignment[slotId] = inp === "undecided" ? "unknown" : resolveEpistemic3Val(inp, slot.proofStandard);
    }
    const relEffectiveRuleIds = new Set(report.results.filter((r) => r.finalEffective).map((r) => r.ruleId));
    const relUndecidedRuleIds = new Set(report.undecidedRuleIds);
    relationContexts.set(rel.binding.relationId, {
      facts: rel.facts,
      timeline: relTimeline,
      slotAssignment,
      effectiveRuleIds: relEffectiveRuleIds,
      undecidedRuleIds: relUndecidedRuleIds,
      ruleDependencyTruths: report.ruleDependencyTruths,
    });

    const objBindings = Object.freeze({ ...(rel.binding.objectBindings ?? {}) });

    const collectAllPostQuantMods = (att: ActiveModifierAttachment) => {
      const mod = att.edge.modification;
      if (!mod) return [];
      return [
        ...(mod.postActivation?.quantitativeMods ?? []),
        ...(mod.quantitativeMods ?? []),
      ];
    };

    const widenForUndecidedModifiers = (
      rule: StatutoryRule,
      baseComputed: Readonly<Record<string, ComputedValueResult>>,
    ): Readonly<Record<string, ComputedValueResult>> => {
      const undMods = report.undecidedModifiersByRule?.get(rule.id);
      if (!undMods || undMods.length === 0) return baseComputed;
      const affectedKeys = new Set<string>();
      const undecidedParamKeys = new Set<string>();
      const modRuleIds = new Set<string>();
      for (const att of undMods) {
        const mod = att.edge.modification;
        if (!mod) continue;
        if (mod.preActivation?.parameterMods && mod.preActivation.parameterMods.length > 0) {
          for (const pm of mod.preActivation.parameterMods) {
            undecidedParamKeys.add(pm.outputKey);
          }
          modRuleIds.add(att.modifierRule.id);
        }
        const postQ = collectAllPostQuantMods(att);
        if (postQ.length > 0) {
          for (const qm of postQ) {
            affectedKeys.add(qm.outputKey);
            modRuleIds.add(att.modifierRule.id);
          }
        }
      }
      if (undecidedParamKeys.size > 0) {
        if (rule.quantitativeOutputs) {
          for (const [k, spec] of Object.entries(rule.quantitativeOutputs)) {
            const usedParams = collectValueExprParamKeys(spec.expr);
            for (const pk of usedParams) {
              if (undecidedParamKeys.has(pk)) {
                affectedKeys.add(k);
                break;
              }
            }
          }
        }
        // Round 2 HIGH-1a: Also scan active (`IN`) modifiers targeting this rule whose `quantitativeMods`
        // transitively read any `param(pk)` modified by an `UNDECIDED` `preActivation` modifier!
        const activeModsOnRule = [
          ...(report.activeModifiersByRule?.get(rule.id) ?? []),
          ...(report.activeModifiersForUndecided?.get(rule.id) ?? []),
        ];
        for (const att of activeModsOnRule) {
          for (const qm of collectAllPostQuantMods(att)) {
            if (!qm.expr) continue;
            const usedParams = collectValueExprParamKeys(qm.expr);
            for (const pk of usedParams) {
              if (undecidedParamKeys.has(pk)) {
                affectedKeys.add(qm.outputKey);
                break;
              }
            }
          }
        }
      }
      if (affectedKeys.size === 0) return baseComputed;
      const next: Record<string, ComputedValueResult> = { ...baseComputed };
      const sortedModIds = [...modRuleIds].sort();
      const possibleErrors = Object.freeze(sortedModIds.map((id) => `UNDECIDED_MODIFIER:${id}`));
      const deps = Object.freeze(sortedModIds.map((id) => `undecidedModifier:${id}`));
      for (const [k, v] of Object.entries(baseComputed)) {
        if (!affectedKeys.has(k)) continue;
        // Round 2 HIGH-1b: Signed ValueExpr outputs widen to `APPROX_INT_TOP` (`[-∞, +∞]`), never `[0n, +∞)`!
        next[k] = Object.freeze<ComputedValueResult>({
          label: v.label,
          unit: v.unit,
          status: "unknown",
          value: null,
          interval: APPROX_INT_TOP,
          canErr: true,
          possibleErrors,
          matchedTableRecordIds: v.matchedTableRecordIds,
          unknownDependencies: Object.freeze([...new Set([...v.unknownDependencies, ...deps])].sort()),
        });
      }
      return Object.freeze(next);
    };

    for (const res of report.results) {
      const rule = ruleById.get(res.ruleId);
      if (!rule) continue;

      // v0.7 (S2): Exclude any producer rule whose implicit `juralPosition(rule.effect)` OR any
      // explicitly declared conclusion was definitively rebutted so a rebutted claimant never steals pro-rata share.
      if ((res.rebuttedConclusions?.length ?? 0) > 0) continue;

      if (res.finalEffective) {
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
          computedValues: widenForUndecidedModifiers(rule, res.computedValues),
          temporalOutcome: res.temporalOutcome,
        });
        baselineEffects.push(eff);
      } else if (
        res.overrideStatus === "EPISTEMICALLY_UNDECIDED" ||
        res.overrideStatus === "CYCLE_UNDECIDED"
      ) {
        // v0.7 (S1A): Collect `UNDECIDED` (`may \ must`) competing participants using the EXACT same
        // WFS `resolvedParametersByRule` (incl. IN `preActivation.parameterMods`) + IN `postActivation`
        // `applyQuantitativeModificationsToMap` pipeline (never violating CE6 on individual `evaluateRule`).
        const resolvedParams =
          report.resolvedParametersByRule?.get(rule.id) ??
          (rule.parameters
            ? (() => {
                const out: Record<string, ValueEvalResult> = {};
                for (const [k, expr] of Object.entries(rule.parameters)) {
                  out[k] = evalValueExpr(expr, {
                    facts: rel.facts,
                    timeline: relTimeline,
                    tables: allTables,
                    slotAssignment,
                    isHoliday: caseInput.isHoliday,
                    effectiveRuleIds: relEffectiveRuleIds,
                    undecidedRuleIds: relUndecidedRuleIds,
                    ruleDependencyTruths: report.ruleDependencyTruths,
                    judgmentTruths: report.judgments
                      ? new Map([...report.judgments.entries()].map(([k, v]) => [k, judgmentValuePresence(v.pleadingClosure).val ?? "unknown"]))
                      : undefined,
                  });
                }
                return Object.freeze(out);
              })()
            : undefined);

        const relJudgmentTruths = report.judgments
          ? new Map(
              [...report.judgments.entries()].map(([k, v]) => [
                k,
                judgmentValuePresence(v.pleadingClosure).val ?? ("unknown" as Truth3),
              ]),
            )
          : undefined;
        const rawQuantMap: Record<string, ValueEvalResult> = {};
        if (rule.quantitativeOutputs) {
          for (const [key, spec] of Object.entries(rule.quantitativeOutputs)) {
            rawQuantMap[key] = evalValueExpr(spec.expr, {
              facts: rel.facts,
              timeline: relTimeline,
              tables: allTables,
              slotAssignment,
              isHoliday: caseInput.isHoliday,
              effectiveRuleIds: relEffectiveRuleIds,
              undecidedRuleIds: relUndecidedRuleIds,
              ruleDependencyTruths: report.ruleDependencyTruths,
              judgmentTruths: relJudgmentTruths,
              resolvedParameters: resolvedParams,
            });
          }
        }

        const activeModsForUnd = [...(report.activeModifiersForUndecided?.get(rule.id) ?? [])].sort(
          compareAttachmentPriority,
        );
        const finalQuantMap =
          activeModsForUnd.length > 0 && rule.quantitativeOutputs
            ? applyQuantitativeModificationsToMap(
                rule.id,
                rawQuantMap,
                activeModsForUnd,
                collectAllPostQuantMods,
                rel.facts,
                slotAssignment,
                {
                  timeline: relTimeline,
                  tables: allTables,
                  isHoliday: caseInput.isHoliday,
                  effectiveRuleIds: relEffectiveRuleIds,
                  undecidedRuleIds: relUndecidedRuleIds,
                  ruleDependencyTruths: report.ruleDependencyTruths,
                  judgmentTruths: relJudgmentTruths,
                  resolvedParameters: resolvedParams,
                },
                "quantConflict",
              ).values
            : rawQuantMap;

        const specComputed: Record<string, ComputedValueResult> = {};
        if (rule.quantitativeOutputs) {
          for (const [key, spec] of Object.entries(rule.quantitativeOutputs)) {
            const valRes = finalQuantMap[key]!;
            specComputed[key] = Object.freeze({
              label: spec.label,
              unit: spec.unit,
              status: valRes.status,
              value: valRes.value,
              ...(valRes.approx?.val ? { interval: valRes.approx.val } : {}),
              ...(valRes.approx?.canErr ? { canErr: true } : {}),
              ...(valRes.approx?.canErr && valRes.approx.errReasons && valRes.approx.errReasons.length > 0
                ? { possibleErrors: valRes.approx.errReasons }
                : {}),
              matchedTableRecordIds: valRes.matchedTableRecordIds,
              unknownDependencies: valRes.unknownDependencies,
              ...(valRes.error ? { error: valRes.error } : {}),
            });
          }
        }
        const boundEffect = bindHohfeldPosition(rule.effect, rel.binding);
        possibleBaselineEffects.push(
          Object.freeze({
            relationId: rel.binding.relationId,
            ruleId: res.ruleId,
            articlePath: res.articlePath,
            title: res.title,
            abstractEffect: rule.effect,
            boundEffect,
            validityEffect: rule.validityEffect,
            objectBindings: objBindings,
            computedValues: widenForUndecidedModifiers(rule, Object.freeze(specComputed)),
            temporalOutcome: res.temporalOutcome,
          }),
        );
      }
    }
  }

  // v0.6 (P1-5) + v0.7 (S1): Evaluate law-agnostic GlobalConstraintSpecs over `(must, may, openWorld)`
  const allGlobalConstraints = packages.flatMap((p) => p.globalConstraints ?? []);
  const {
    effects: instantiatedEffects,
    results: globalConstraintResults,
    violations: globalConstraintViolations,
  } = evaluateGlobalConstraints({
    specs: allGlobalConstraints,
    baselineEffects,
    possibleBaselineEffects,
    objectScopeCompleteness: caseInput.objectScopeCompleteness,
    relationContexts,
    tables: allTables,
    isHoliday: caseInput.isHoliday,
  });

  // Index post-constraint effects into effectsByEntity & effectsByObject so every view stays 100% synchronized!
  const effectsByEntityMap = new Map<EntityId, InstantiatedRuleEffect[]>();
  const effectsByObjectMap = new Map<EntityId, InstantiatedRuleEffect[]>();
  const pushMap = (map: Map<EntityId, InstantiatedRuleEffect[]>, id: EntityId, eff: InstantiatedRuleEffect): void => {
    const list = map.get(id);
    if (list) list.push(eff);
    else map.set(id, [eff]);
  };
  for (const eff of instantiatedEffects) {
    const actors = getPositionActors(eff.boundEffect);
    pushMap(effectsByEntityMap, actors.primary, eff);
    if (actors.counterparty !== actors.primary) {
      pushMap(effectsByEntityMap, actors.counterparty, eff);
    }
    for (const objId of Object.values(eff.objectBindings)) {
      pushMap(effectsByObjectMap, objId, eff);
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
    judgmentsByRelation: Object.freeze(judgmentsByRelation),
    instantiatedEffects: Object.freeze(instantiatedEffects),
    effectsByEntity: Object.freeze(effectsByEntity),
    effectsByObject: Object.freeze(effectsByObject),
    crossRelationConflicts: Object.freeze(crossRelationConflicts),
    globalConstraintResults: Object.freeze(globalConstraintResults),
    globalConstraintViolations: Object.freeze(globalConstraintViolations),
  });
}

const JUDICIAL_SOURCE_TIERS: ReadonlySet<SourceTier> = new Set([
  "supremeCourtEnBanc",
  "constitutionalCourt",
  "supremeCourtPanel",
  "lowerCourt",
]);

const STRICT_SOURCE_TIERS: ReadonlySet<SourceTier> = new Set([
  "statute",
  "supremeCourtEnBanc",
  "constitutionalCourt",
  "supremeCourtPanel",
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

const HEURISTIC_ALLOWED_SOURCE_TIERS: ReadonlySet<SourceTier> = new Set([
  "pluginInternal",
  "scholarlyCommentary",
]);

/** Recognizes Korean court case numbers (e.g., 2022다279795, 2020헌바123, 98도1234, 2023전합12). */
const KOREAN_CASE_NUMBER_PATTERN =
  /\d{2,4}(?:다|도|두|누|나|가합|가단|가소|헌바|헌마|헌가|헌라|헌사|스|마|자|재다|재도|전합)\d+/;

function hasCourtCaseCitation(citations: ReadonlyArray<string>): boolean {
  return citations.some((c) => KOREAN_CASE_NUMBER_PATTERN.test(c));
}

/**
 * v0.5/v0.6 (P0-3, P1-6): Anti-authority-laundering validator over the two non-overlapping axes
 * `SourceTier` (WHO) × `ReasoningAuthority` (HOW) for Plane 2 `SlotResolution`s and `PluginSlotDeclaration`s.
 */
export function validateSlotResolution(resolution: {
  readonly slotId: string;
  readonly sourceTier: SourceTier;
  readonly factorAuthority: ReasoningAuthority;
  readonly aggregationAuthority: ReasoningAuthority;
  readonly effectiveAuthority: ReasoningAuthority;
  readonly aggregationMethod: AggregationMethod;
  readonly citations: ReadonlyArray<string>;
  readonly evaluatedFactors?: ReadonlyArray<{
    readonly name: string;
    readonly citation: string;
    readonly factorAuthority: ReasoningAuthority;
  }>;
}): ReadonlyArray<string> {
  const violations: string[] = [];

  // 1) Per-factor ceiling invariant: factorAuthority <= min(f.factorAuthority for f in evaluatedFactors)
  let boundedFactorAuthority: ReasoningAuthority = resolution.factorAuthority;
  if (resolution.evaluatedFactors && resolution.evaluatedFactors.length > 0) {
    let minEvaluatedFactorAuth: ReasoningAuthority = "statutoryText";
    for (const f of resolution.evaluatedFactors) {
      minEvaluatedFactorAuth = minReasoningAuthority(minEvaluatedFactorAuth, f.factorAuthority);
    }
    if (REASONING_AUTHORITY_RANK[resolution.factorAuthority] > REASONING_AUTHORITY_RANK[minEvaluatedFactorAuth]) {
      violations.push(
        `Slot ${resolution.slotId}: factorAuthority('${resolution.factorAuthority}')가 ` +
          `평가된 개별 요소(evaluatedFactors)의 최저 권위('${minEvaluatedFactorAuth}')를 초과합니다(Authority Laundering 금지).`,
      );
    }
    boundedFactorAuthority = minReasoningAuthority(boundedFactorAuthority, minEvaluatedFactorAuth);
  }

  // 2) Top-level ceiling invariant: effectiveAuthority <= min(boundedFactorAuthority, aggregationAuthority)
  const expectedCeiling = minReasoningAuthority(
    boundedFactorAuthority,
    resolution.aggregationAuthority,
  );
  if (REASONING_AUTHORITY_RANK[resolution.effectiveAuthority] > REASONING_AUTHORITY_RANK[expectedCeiling]) {
    violations.push(
      `Slot ${resolution.slotId}: effectiveAuthority('${resolution.effectiveAuthority}')가 ` +
        `허용 상한 min(factorAuthority='${boundedFactorAuthority}', aggregationAuthority='${resolution.aggregationAuthority}')='${expectedCeiling}'를 초과합니다(Authority Laundering 금지).`,
    );
  }

  // 3) Canonical cross-axis matrix: SourceTier (WHO) must be compatible with aggregationAuthority & effectiveAuthority (HOW)
  if (!isSourceTierAuthorityCompatible(resolution.sourceTier, resolution.aggregationAuthority)) {
    violations.push(
      `Slot ${resolution.slotId}: 출처 등급 '${resolution.sourceTier}'와 집계 권위 '${resolution.aggregationAuthority}'의 교차 축 조합은 허용되지 않습니다(Authority Laundering 금지).`,
    );
  }
  if (!isSourceTierAuthorityCompatible(resolution.sourceTier, resolution.effectiveAuthority)) {
    violations.push(
      `Slot ${resolution.slotId}: 출처 등급 '${resolution.sourceTier}'와 유효 권위 '${resolution.effectiveAuthority}'의 교차 축 조합은 허용되지 않습니다(Authority Laundering 금지).`,
    );
  }

  // 4) Heuristic aggregation methods MUST use modelingAssumption/experimentalHeuristic and pluginInternal/scholarlyCommentary sourceTier
  if (HEURISTIC_AGGREGATION_METHODS.has(resolution.aggregationMethod)) {
    if (
      resolution.aggregationAuthority !== "modelingAssumption" &&
      resolution.aggregationAuthority !== "experimentalHeuristic"
    ) {
      violations.push(
        `Slot ${resolution.slotId}: 휴리스틱 집계 방식(${resolution.aggregationMethod})에 ` +
          `'${resolution.aggregationAuthority}' 권위를 부여할 수 없습니다(Authority Laundering 금지).`,
      );
    }
    if (!HEURISTIC_ALLOWED_SOURCE_TIERS.has(resolution.sourceTier)) {
      violations.push(
        `Slot ${resolution.slotId}: 휴리스틱 집계 방식(${resolution.aggregationMethod})에 ` +
          `출처 등급 '${resolution.sourceTier}'를 부여할 수 없습니다(pluginInternal/scholarlyCommentary만 허용; Authority Laundering 금지).`,
      );
    }
  }

  // 5) Any claim of judicial SourceTier or judicial ReasoningAuthority must cite a Korean court case number
  const claimsJudicial =
    JUDICIAL_SOURCE_TIERS.has(resolution.sourceTier) ||
    JUDICIAL_REASONING_AUTHORITIES.has(resolution.factorAuthority) ||
    JUDICIAL_REASONING_AUTHORITIES.has(resolution.aggregationAuthority) ||
    JUDICIAL_REASONING_AUTHORITIES.has(resolution.effectiveAuthority);
  if (claimsJudicial && !hasCourtCaseCitation(resolution.citations)) {
    violations.push(
      `Slot ${resolution.slotId}: 사법 판례 권위를 표기했으나 citations에 구체적 판결 사건번호가 없습니다.`,
    );
  }

  // 6) Per-factor citation check when individual factors claim judicial authority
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
    if (!isSourceTierAuthorityCompatible(ov.sourceTier, ov.reasoningAuthority)) {
      violations.push(
        `Overlay ${ov.overlayId}: 출처 등급 '${ov.sourceTier}'와 추론 권위 '${ov.reasoningAuthority}'의 교차 축 조합은 허용되지 않습니다(Authority Laundering 금지).`,
      );
    }
    const overlayClaimsJudicial =
      JUDICIAL_SOURCE_TIERS.has(ov.sourceTier) ||
      JUDICIAL_REASONING_AUTHORITIES.has(ov.reasoningAuthority);
    if (overlayClaimsJudicial && !KOREAN_CASE_NUMBER_PATTERN.test(ov.citation)) {
      violations.push(
        `Overlay ${ov.overlayId}: 사법 판례 권위(${ov.sourceTier}/${ov.reasoningAuthority})를 표기했으나 citation에 구체적 판결 사건번호가 없습니다.`,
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

export interface DowngradedSlotRecord {
  readonly slotId: string;
  readonly executionMode: ExecutionMode;
  readonly sourceTier: SourceTier;
  readonly effectiveAuthority: ReasoningAuthority;
  readonly aggregationMethod: AggregationMethod;
  readonly reason: string;
}

export interface PluginEvaluationReport {
  readonly pluginId: string;
  readonly pluginVersion: string;
  readonly executionMode: ExecutionMode;
  readonly compatibilityViolations: ReadonlyArray<string>;
  readonly slotResolutions: ReadonlyArray<SlotResolution>;
  /** v0.6 (P1-6): Plugin resolutions downgraded to `"undecided"` under the active `executionMode` */
  readonly downgradedSlots: ReadonlyArray<DowngradedSlotRecord>;
  readonly downgradedSlotIds: ReadonlyArray<string>;
  readonly results: ReadonlyArray<RuleEvaluationResult>;
  /** v0.7 (S2): Converged Typed Judgments with lossless per-derivation `authorityCeiling` */
  readonly judgments?: ReadonlyMap<string, JudgmentState>;
}

/**
 * Checks whether a validated Plane 2 `SlotResolution` is admissible under `executionMode`
 * per `docs/semantics/burden-of-proof.md` Section 3.
 */
export function isSlotResolutionAdmissible(
  resolution: SlotResolution,
  mode: ExecutionMode,
): { readonly admissible: boolean; readonly reason?: string } {
  if (mode === "exploratory") {
    return { admissible: true };
  }
  if (
    resolution.aggregationMethod !== "directRule" &&
    resolution.aggregationMethod !== "manualAdjudication"
  ) {
    return {
      admissible: false,
      reason: `${mode} 모드에서는 집계 방식 '${resolution.aggregationMethod}'을 허용하지 않습니다(directRule/manualAdjudication만 허용).`,
    };
  }
  if (mode === "strict") {
    if (
      resolution.effectiveAuthority !== "statutoryText" &&
      resolution.effectiveAuthority !== "judicialHolding"
    ) {
      return {
        admissible: false,
        reason: `strict 모드에서는 effectiveAuthority '${resolution.effectiveAuthority}'를 허용하지 않습니다(statutoryText/judicialHolding만 허용).`,
      };
    }
    if (!STRICT_SOURCE_TIERS.has(resolution.sourceTier)) {
      return {
        admissible: false,
        reason: `strict 모드에서는 sourceTier '${resolution.sourceTier}'를 허용하지 않습니다.`,
      };
    }
    return { admissible: true };
  }
  // mode === "interpretive"
  if (REASONING_AUTHORITY_RANK[resolution.effectiveAuthority] < REASONING_AUTHORITY_RANK.scholarlyDoctrine) {
    return {
      admissible: false,
      reason: `interpretive 모드에서는 effectiveAuthority '${resolution.effectiveAuthority}'를 허용하지 않습니다(scholarlyDoctrine 이상만 허용).`,
    };
  }
  if (resolution.sourceTier === "pluginInternal") {
    return {
      admissible: false,
      reason: "interpretive 모드에서는 pluginInternal 출처를 허용하지 않습니다.",
    };
  }
  return { admissible: true };
}

function maxReasoningAuthority(a: ReasoningAuthority, b: ReasoningAuthority): ReasoningAuthority {
  return REASONING_AUTHORITY_RANK[a] >= REASONING_AUTHORITY_RANK[b] ? a : b;
}

/**
 * Computes transitive authority taint propagation (`effectiveAuthorityCeiling` & `heuristicDependent`)
 * across ALL AST slot usages, `ruleEffective` dependencies, `op: "judgment"` premises, `rebuts`,
 * `override`/`modify` edges, and `overrides[*].modification` (`preActivation` & `postActivation`)
 * payloads using the canonical domain `collectRuleAstReferences` extractor (Single Source of Truth with Gate 2).
 *
 * Preserves untainted alternative statutory paths for Typed Judgments (`MAX` across active derivations)
 * while propagating taint from single heuristic producers and heuristic rebutters (anti-Authority-Laundering).
 */
function propagateAuthorityCeilings(
  rules: ReadonlyArray<StatutoryRule>,
  acceptedSlotAuthority: ReadonlyMap<string, ReasoningAuthority>,
  judgments?: ReadonlyMap<string, JudgmentState>,
  ruleResults?: ReadonlyArray<RuleEvaluationResult>,
  facts?: FactMap,
  timeline?: EventTimeline,
): ReadonlyMap<string, ReasoningAuthority> {
  const ceilingByRule = new Map<string, ReasoningAuthority>();
  const ruleById = new Map(rules.map((r) => [r.id, r]));
  const ruleResultById = new Map((ruleResults ?? []).map((r) => [r.ruleId, r]));
  const ruleIds = new Set(rules.map((r) => r.id));
  const astRefsByRule = new Map(rules.map((r) => [r.id, collectRuleAstReferences(r)]));

  for (const rule of rules) {
    ceilingByRule.set(rule.id, "statutoryText");
  }

  const taintRule = (ruleId: string, auth: ReasoningAuthority): void => {
    const cur = ceilingByRule.get(ruleId);
    if (!cur) return;
    ceilingByRule.set(ruleId, minReasoningAuthority(cur, auth));
  };

  // Build static producer & rebutter index per canonical JudgmentKey (including `actValidity` kind metadata)
  const producersByJudgment = new Map<
    string,
    Array<{ readonly ruleId: string; readonly validityKind?: LegalValidity["kind"] }>
  >();
  const rebuttersByJudgment = new Map<string, Set<string>>();
  const trackedJudgmentKeys = new Map<string, JudgmentState["key"]>();
  const addMapSet = (map: Map<string, Set<string>>, k: string, v: string): void => {
    let bucket = map.get(k);
    if (!bucket) {
      bucket = new Set<string>();
      map.set(k, bucket);
    }
    bucket.add(v);
  };
  const addProdEntry = (ck: string, ruleId: string, validityKind?: LegalValidity["kind"]): void => {
    let list = producersByJudgment.get(ck);
    if (!list) {
      list = [];
      producersByJudgment.set(ck, list);
    }
    if (!list.some((x) => x.ruleId === ruleId && x.validityKind === validityKind)) {
      list.push({ ruleId, ...(validityKind !== undefined ? { validityKind } : {}) });
    }
  };

  if (judgments) {
    for (const [ck, jState] of judgments.entries()) {
      trackedJudgmentKeys.set(ck, jState.key);
    }
  }
  for (const rule of rules) {
    for (const spec of rule.conclusions ?? []) {
      const k = conclusionSpecToKey(spec);
      const ck = canonicalJudgmentKey(k);
      trackedJudgmentKeys.set(ck, k);
      addProdEntry(ck, rule.id, spec.kind === "actValidity" ? spec.validity.kind : undefined);
    }
    const effKey = juralPositionKey(rule.effect);
    const effCk = canonicalJudgmentKey(effKey);
    trackedJudgmentKeys.set(effCk, effKey);
    addProdEntry(effCk, rule.id);
  }
  for (const [ck, key] of trackedJudgmentKeys.entries()) {
    for (const rule of rules) {
      const targets = [
        ...(rule.rebuts ?? []),
        ...rule.overrides
          .filter((ov) => ov.kind === "rebut" && ov.targetJudgmentKey !== undefined)
          .map((ov) => ov.targetJudgmentKey!),
      ];
      if (targets.some((t) => judgmentKeyMatchesRebut(key, t))) {
        addMapSet(rebuttersByJudgment, ck, rule.id);
      }
    }
  }

  // Seed direct slot taint from both own AST and `overrides[*].modification` payloads onto targets
  const edges: Array<{ readonly from: string; readonly to: string }> = [];
  const judgmentConsumerEdges: Array<{
    readonly judgmentCk: string;
    readonly expectedValidityKind?: LegalValidity["kind"];
    readonly to: string;
  }> = [];
  for (const rule of rules) {
    const astRefs = astRefsByRule.get(rule.id)!;
    for (const sid of astRefs.ownSlots) {
      const slotAuth = acceptedSlotAuthority.get(sid);
      if (slotAuth) taintRule(rule.id, slotAuth);
    }
    for (const [targetId, modSlots] of astRefs.modSlotsByTarget.entries()) {
      if (!ruleIds.has(targetId)) continue;
      for (const sid of modSlots) {
        const slotAuth = acceptedSlotAuthority.get(sid);
        if (slotAuth) taintRule(targetId, slotAuth);
      }
    }
    for (const srcId of astRefs.ownRuleRefs) {
      if (ruleIds.has(srcId)) edges.push({ from: srcId, to: rule.id });
    }
    for (const [targetId, modRefs] of astRefs.modRuleRefsByTarget.entries()) {
      if (!ruleIds.has(targetId)) continue;
      for (const srcId of modRefs) {
        if (ruleIds.has(srcId)) edges.push({ from: srcId, to: targetId });
      }
    }
    for (const jOcc of astRefs.ownJudgmentOccurrences) {
      judgmentConsumerEdges.push({
        judgmentCk: jOcc.canonicalKey,
        ...(jOcc.expectedValidityKind !== undefined
          ? { expectedValidityKind: jOcc.expectedValidityKind }
          : {}),
        to: rule.id,
      });
    }
    for (const [targetId, modJOccs] of astRefs.modJudgmentOccurrencesByTarget.entries()) {
      if (!ruleIds.has(targetId)) continue;
      for (const jOcc of modJOccs) {
        judgmentConsumerEdges.push({
          judgmentCk: jOcc.canonicalKey,
          ...(jOcc.expectedValidityKind !== undefined
            ? { expectedValidityKind: jOcc.expectedValidityKind }
            : {}),
          to: targetId,
        });
      }
    }
    for (const ov of rule.overrides) {
      if (ruleIds.has(ov.targetRuleId)) {
        edges.push({ from: rule.id, to: ov.targetRuleId });
      }
    }
  }

  const producerMatchesValidityKind = (
    ck: string,
    ruleId: string,
    expectedValidityKind?: LegalValidity["kind"],
  ): boolean => {
    if (expectedValidityKind === undefined) return true;
    const entries = producersByJudgment.get(ck) ?? [];
    return entries.some((e) => e.ruleId === ruleId && e.validityKind === expectedValidityKind);
  };

  // Pre-check whether a rebutter is statically blocked purely by non-slot statutory facts (so inactive statutory rebutters do not over-taint).
  const isRebutterBlockedByPureFacts = (rebRule: StatutoryRule): boolean => {
    if (!facts) return false;
    const preNoSlots = evalConditionExpr3Val(rebRule.preconditions, facts, {}, { timeline });
    return preNoSlots === "false";
  };

  const computeJudgmentEffectiveAuth = (
    ck: string,
    expectedValidityKind?: LegalValidity["kind"],
  ): ReasoningAuthority => {
    const jState = judgments?.get(ck);
    const matchingProdIds = (producersByJudgment.get(ck) ?? [])
      .filter((e) => expectedValidityKind === undefined || e.validityKind === expectedValidityKind)
      .map((e) => e.ruleId);

    let supportAuth: ReasoningAuthority = "statutoryText";
    let minActiveProducerRank = Infinity;

    if (jState) {
      const matchingDerivs = jState.derivations.filter((d) =>
        producerMatchesValidityKind(ck, d.derivingRuleId, expectedValidityKind),
      );
      const layers: ReadonlyArray<"epistemic" | "adjudicative" | "pleadingClosure"> = [
        "epistemic",
        "adjudicative",
        "pleadingClosure",
      ];
      // Prevent L3-only statutory activation from masking L1/L2 heuristic dependence:
      // for every layer where at least one matching derivation is `"active"`, compute MAX authority
      // across that layer's active derivations, then take MIN across all active layers!
      let sawAnyActiveLayer = false;
      for (const layer of layers) {
        const layerActive = matchingDerivs.filter(
          (d) => (d.defeatStatusByLayer?.[layer] ?? d.defeatStatus) === "active",
        );
        if (layerActive.length === 0) continue;
        sawAnyActiveLayer = true;
        let bestInLayer: ReasoningAuthority =
          ceilingByRule.get(layerActive[0]!.derivingRuleId) ?? "statutoryText";
        for (const d of layerActive) {
          const rObj = ruleById.get(d.derivingRuleId);
          if (rObj) minActiveProducerRank = Math.min(minActiveProducerRank, NORM_RANK_LEVEL[rObj.rank]);
          bestInLayer = maxReasoningAuthority(
            bestInLayer,
            ceilingByRule.get(d.derivingRuleId) ?? "statutoryText",
          );
        }
        supportAuth = minReasoningAuthority(supportAuth, bestInLayer);
      }

      if (!sawAnyActiveLayer) {
        for (const pid of matchingProdIds) {
          supportAuth = minReasoningAuthority(supportAuth, ceilingByRule.get(pid) ?? "statutoryText");
        }
      }
    } else {
      for (const pid of matchingProdIds) {
        supportAuth = minReasoningAuthority(supportAuth, ceilingByRule.get(pid) ?? "statutoryText");
      }
    }

    // Rebutter taint: propagate ONLY from rank-eligible rebutters that actually fired, stayed UNDECIDED,
    // or were suppressed by a non-statutory plugin slot (never over-taint from rank-inferior or statically fact-false rebutters).
    let rebutterAuth: ReasoningAuthority = "statutoryText";
    const activeRebutterSet = new Set(jState?.rebuttedBy ?? []);
    const staticRebs = rebuttersByJudgment.get(ck) ?? new Set<string>();
    const minEligibleRank = Number.isFinite(minActiveProducerRank) ? minActiveProducerRank : 0;

    for (const rid of staticRebs) {
      const rebRule = ruleById.get(rid);
      if (rebRule && NORM_RANK_LEVEL[rebRule.rank] < minEligibleRank) continue;
      const rebRes = ruleResultById.get(rid);
      const isActive = activeRebutterSet.has(rid);
      const isUndecided =
        rebRes?.overrideStatus === "EPISTEMICALLY_UNDECIDED" ||
        rebRes?.overrideStatus === "CYCLE_UNDECIDED";
      const rebAuth = ceilingByRule.get(rid) ?? "statutoryText";
      const suppressedByHeuristicSlot =
        REASONING_AUTHORITY_RANK[rebAuth] < REASONING_AUTHORITY_RANK.statutoryText &&
        rebRule !== undefined &&
        !isRebutterBlockedByPureFacts(rebRule);
      if (isActive || isUndecided || suppressedByHeuristicSlot) {
        rebutterAuth = minReasoningAuthority(rebutterAuth, rebAuth);
      }
    }

    return minReasoningAuthority(supportAuth, rebutterAuth);
  };

  // Fixed-point least-authority propagation (finite monotone lattice of height 6 -> converges in <= |R| passes)
  let changed = true;
  while (changed) {
    changed = false;
    for (const e of edges) {
      const srcAuth = ceilingByRule.get(e.from)!;
      const dstAuth = ceilingByRule.get(e.to)!;
      const next = minReasoningAuthority(dstAuth, srcAuth);
      if (next !== dstAuth) {
        ceilingByRule.set(e.to, next);
        changed = true;
      }
    }
    for (const je of judgmentConsumerEdges) {
      const jAuth = computeJudgmentEffectiveAuth(je.judgmentCk, je.expectedValidityKind);
      const dstAuth = ceilingByRule.get(je.to)!;
      const next = minReasoningAuthority(dstAuth, jAuth);
      if (next !== dstAuth) {
        ceilingByRule.set(je.to, next);
        changed = true;
      }
    }
  }

  return ceilingByRule;
}

/**
 * v0.4/v0.5/v0.6: Evaluates a `StatutePackage` with a Plane 2 `InterpretivePlugin` attached through the Port.
 * 1) Validates Plane 1 regime, listNature & static anti-authority-laundering guardrails.
 * 2) Resolves open `StatutorySlot`s on Bi-Temporally effective rules (via canonical `resolveEffectiveRules`)
 *    unless overridden by `manualSlotInputs`, validating each runtime `SlotResolution` against
 *    anti-authority-laundering rules and slot-ID binding (`resolved.slotId === slot.slotId`).
 * 3) Enforces `executionMode` (default `"strict"`, fail-closed): inadmissible resolutions are downgraded
 *    to `"undecided"` (remaining `"unknown"` in Layer 1 & Layer 2) and recorded in `downgradedSlots`.
 * 4) Propagates `effectiveAuthorityCeiling` & `heuristicDependent` transitively across `ruleEffective`,
 *    `override`/`modify` edges, and `ov.modification` payloads onto every `RuleEvaluationResult`.
 */
export function evaluatePackageWithPlugin(
  pkg: StatutePackage,
  asOfOrTimeline: IsoDate | EventTimeline,
  facts: FactMap,
  plugin: InterpretivePlugin,
  manualSlotInputs: SlotInputMap = {},
  options: EvaluatePackageOptions & {
    readonly allowIncompatiblePlugin?: boolean;
    readonly executionMode?: ExecutionMode;
  } = {},
): PluginEvaluationReport {
  const executionMode: ExecutionMode = options.executionMode ?? "strict";
  const compatibilityViolations = [...validatePlane2PluginCompatibility(pkg, plugin)];
  if (compatibilityViolations.length > 0 && !options.allowIncompatiblePlugin) {
    throw new Error(
      `Plane 2 InterpretivePlugin '${plugin.pluginId}' violates Plane 1 regime guardrails: ${compatibilityViolations.join("; ")}`,
    );
  }

  const timeline = normalizeTimeline(asOfOrTimeline);
  const effectiveRules = resolveEffectiveRules(pkg, timeline, options);

  const mergedSlots: Record<string, EpistemicStatus | "undecided"> = { ...manualSlotInputs };
  const slotResolutions: SlotResolution[] = [];
  const downgradedSlots: DowngradedSlotRecord[] = [];
  const acceptedSlotAuthority = new Map<string, ReasoningAuthority>();
  const seenSlots = new Set<string>();

  for (const rule of effectiveRules) {
    for (const slot of rule.slots) {
      if (seenSlots.has(slot.slotId)) continue;
      seenSlots.add(slot.slotId);
      if (manualSlotInputs[slot.slotId] !== undefined) continue;
      const resolved = plugin.resolveSlot(slot, facts);
      if (resolved) {
        const resViolations = [...validateSlotResolution(resolved)];
        if (resolved.slotId !== slot.slotId) {
          resViolations.push(
            `Slot ${slot.slotId}: 플러그인이 요청된 슬롯 ID('${slot.slotId}')와 다른 slotId('${resolved.slotId}')를 반환했습니다(Slot Spoofing 금지).`,
          );
        }
        if (resViolations.length > 0) {
          compatibilityViolations.push(...resViolations);
          if (!options.allowIncompatiblePlugin) {
            throw new Error(
              `Plane 2 InterpretivePlugin '${plugin.pluginId}' violates Plane 1 authority integrity guardrails: ${resViolations.join("; ")}`,
            );
          }
        }
        slotResolutions.push(resolved);
        const adm = isSlotResolutionAdmissible(resolved, executionMode);
        if (adm.admissible) {
          mergedSlots[slot.slotId] = resolved.resolvedStatus;
          acceptedSlotAuthority.set(slot.slotId, resolved.effectiveAuthority);
        } else {
          // Fail-closed downgrade: keep slot `"undecided"` (stays `"unknown"` in L1/L2), keyed by canonical `slot.slotId`
          mergedSlots[slot.slotId] = "undecided";
          downgradedSlots.push(
            Object.freeze({
              slotId: slot.slotId,
              executionMode,
              sourceTier: resolved.sourceTier,
              effectiveAuthority: resolved.effectiveAuthority,
              aggregationMethod: resolved.aggregationMethod,
              reason: adm.reason ?? `${executionMode} 모드에서 허용되지 않는 슬롯 해소 결과`,
            }),
          );
        }
      }
    }
  }

  const detailedReport = evaluatePackageDetailed(pkg, timeline, facts, mergedSlots, options);
  const ceilingByRule = propagateAuthorityCeilings(
    effectiveRules,
    acceptedSlotAuthority,
    detailedReport.judgments,
    detailedReport.results,
    facts,
    timeline,
  );
  const results = detailedReport.results.map((r) => {
    const ceiling = ceilingByRule.get(r.ruleId) ?? "statutoryText";
    return Object.freeze({
      ...r,
      effectiveAuthorityCeiling: ceiling,
      heuristicDependent:
        REASONING_AUTHORITY_RANK[ceiling] <= REASONING_AUTHORITY_RANK.modelingAssumption,
    });
  });

  // Enrich Judgment DerivationRef authorityCeiling losslessly (preserves un-tainted statutory paths!)
  const enrichedJudgments = new Map<string, JudgmentState>();
  for (const [ck, jState] of detailedReport.judgments ?? []) {
    enrichedJudgments.set(
      ck,
      Object.freeze({
        ...jState,
        derivations: Object.freeze(
          jState.derivations.map((d) =>
            Object.freeze({
              ...d,
              authorityCeiling: ceilingByRule.get(d.derivingRuleId) ?? d.authorityCeiling,
            }),
          ),
        ),
      }),
    );
  }

  return Object.freeze({
    pluginId: plugin.pluginId,
    pluginVersion: plugin.version,
    executionMode,
    compatibilityViolations: Object.freeze(compatibilityViolations),
    slotResolutions: Object.freeze(slotResolutions),
    downgradedSlots: Object.freeze(downgradedSlots),
    downgradedSlotIds: Object.freeze(downgradedSlots.map((d) => d.slotId)),
    results: Object.freeze(results),
    judgments: enrichedJudgments,
  });
}
