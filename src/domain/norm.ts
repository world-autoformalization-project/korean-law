/**
 * Domain Aggregate Roots — StatutoryRule & StatutePackage (Plane 1 Pure Statutory Model).
 * v0.3: Adds `temporalAnchorKey`, `temporalEffect`, `quantitativeOutputs` (ValueExpr),
 * `derivedFrom` (Mutatis Mutandis provenance), `coupledArticleJustification`, and `BiTemporalTable`s.
 */

import {
  collectConditionTableRefs,
  collectRuleEffectiveRefs,
  collectSlotIds,
  type ConditionExpr,
} from "./condition.ts";
import type { HohfeldPosition } from "./hohfeld.ts";
import type { LegalValidity, StatutorySlot } from "./non_boolean.ts";
import type { TemporalEffect } from "./temporal_calc.ts";
import {
  collectValueExprRuleEffectiveRefs,
  collectValueExprSlotIds,
  collectValueExprTableRefs,
  type BiTemporalTable,
  type TableReferenceUsage,
  type ValueExpr,
  type ValueUnit,
} from "./value_expr.ts";
import type {
  ActionTermModification,
  DerivedRuleProvenance,
  InputConstraint,
  InterpretationRegime,
  InterpretiveCommitment,
  InvalidationScope,
  ListNature,
  MutatisMutandis,
  NormCategory,
  NormRank,
  OverrideKind,
  OverrideReason,
  SourceSpan,
  SourceTextRecord,
  TemporalAnchorKey,
} from "./value_objects.ts";

export interface QuantitativeOutputModification {
  readonly outputKey: string;
  readonly strategy: "replace" | "capMin" | "floorMax";
  readonly constantValue?: number;
  readonly expr?: ValueExpr;
  readonly rationale?: string;
}

export interface PreActivationModification {
  readonly additionalPreconditions?: ConditionExpr;
  readonly additionalExceptions?: ConditionExpr;
  /** Modifies declared `target.parameters` keys BEFORE WFS rule activation */
  readonly parameterMods?: ReadonlyArray<QuantitativeOutputModification>;
}

export interface PostActivationModification {
  readonly actionPatch?: ActionTermModification;
  /** Modifies declared `target.quantitativeOutputs` keys AFTER WFS rule activation */
  readonly quantitativeMods?: ReadonlyArray<QuantitativeOutputModification>;
  readonly validityOverride?: LegalValidity | null;
}

/**
 * v0.5/v0.6: Two-phase executable payload for `OverrideEdge` with `kind: "modify"`.
 * - `preActivation`: evaluated inside 3-valued WFS before target acceptance.
 * - `postActivation` (plus backward-compatible top-level aliases): evaluated after acceptance.
 */
export interface RuleModification {
  readonly preActivation?: PreActivationModification;
  readonly postActivation?: PostActivationModification;
  /** Backward-compatible v0.5 aliases for `postActivation` */
  readonly actionPatch?: ActionTermModification;
  readonly quantitativeMods?: ReadonlyArray<QuantitativeOutputModification>;
  readonly validityOverride?: LegalValidity | null;
  readonly note?: string;
}

export interface OverrideEdge {
  readonly targetRuleId: string;
  readonly reason: OverrideReason;
  /** v0.4: Semantic effect of the override (defaults to `"exclude"` if omitted) */
  readonly kind?: OverrideKind;
  /** v0.5 (P1): Executable modification payload when `kind === "modify"` */
  readonly modification?: RuleModification;
  /** v0.5 (P1): Temporal/personal scope of invalidation when `kind === "invalidate"` */
  readonly invalidationScope?: InvalidationScope;
}

export interface QuantitativeOutputSpec {
  readonly label: string;
  readonly unit: ValueUnit;
  readonly expr: ValueExpr;
}

export interface StatutoryRule {
  readonly id: string;
  readonly title: string;
  readonly rank: NormRank;
  /** v0.4: Orthogonal functional norm category (conduct / constitutive / competence / evidentiary) */
  readonly normCategory?: NormCategory;
  readonly regime: InterpretationRegime;
  readonly source: SourceSpan;
  readonly delegatedFrom: string | null;
  readonly mandatory: boolean;
  readonly asymmetricProtection?: {
    readonly protectedParty: string;
    readonly invalidatesUnfavorableOnly: boolean;
  };
  readonly listNature: ListNature | null;
  readonly mutatisMutandis: MutatisMutandis | null;
  readonly overrides: ReadonlyArray<OverrideEdge>;
  readonly references: ReadonlyArray<string>;
  readonly slots: ReadonlyArray<StatutorySlot>;
  readonly preconditions: ConditionExpr;
  readonly exceptions?: ConditionExpr;
  readonly epistemicDevice?: {
    readonly kind: "legalFiction" | "presumed" | "primaFacieProof";
    readonly statement: string;
    readonly rebuttalBearer?: string;
  };
  readonly effect: HohfeldPosition;
  /**
   * v0.5 (P1): Explicit procedural proponent party whose claim depends on this rule activating.
   * Overrides `getPositionBeneficiary(rule.effect)` when the effect holder is an adjudicatory organ
   * (e.g., `court` issuing an order requested by `tenant` in `RULE-HL-3_3-1-ORDER`).
   */
  readonly proponentParty?: string;
  readonly validityEffect: LegalValidity | null;
  readonly koreanSummaryTemplate: string;
  /** v0.3: Event key in EventTimeline governing Bi-Temporal applicability (defaults to "asOf") */
  readonly temporalAnchorKey?: TemporalAnchorKey;
  /** v0.3: 1st-class statutory temporal effect (nextDayZeroHour, Civil Code afterPeriod, backward window, etc.) */
  readonly temporalEffect?: TemporalEffect;
  /** v0.6 (P0-3): Named parameters referenced via `ValueExpr.op = "param"` and modifiable by `preActivation.parameterMods` */
  readonly parameters?: Readonly<Record<string, ValueExpr>>;
  /** v0.3: Declarative quantitative ValueExpr outputs bound directly to this statutory norm */
  readonly quantitativeOutputs?: Readonly<Record<string, QuantitativeOutputSpec>>;
  /** v0.3: Populated automatically by MutatisMutandisExpander for derived rules */
  readonly derivedFrom?: DerivedRuleProvenance;
  /** v0.3: Explicit justification when an inseparable atomic norm spans adjacent articles/paragraphs (e.g., Decree Art. 10-11 table) */
  readonly coupledArticleJustification?: string;
  /** v0.4: Explicit, auditable baseline interpretive commitments made during Plane 1 formalization */
  readonly interpretiveCommitments?: ReadonlyArray<InterpretiveCommitment>;
}

/**
 * v0.6 (P1-5): Law-agnostic cross-relation global constraint declarations evaluated inside
 * `evaluateMultiRelationCase` across all instantiated effects sharing `scopeObjectRole`.
 */
export type GlobalConstraintSpec =
  | {
      readonly kind: "proRataAggregateCap";
      readonly constraintId: string;
      readonly label: string;
      readonly sourceRecordId?: string;
      /** Object binding role scoping the shared resource (e.g., `"house"`, `"estate"`, `"bankruptcyPool"`) */
      readonly scopeObjectRole: string;
      /** Target rule IDs whose `amountOutputKey` allocations compete under the aggregate cap */
      readonly targetRuleIds: ReadonlyArray<string>;
      readonly amountOutputKey: string;
      /** Cap source: supply one of `capOutputKey`, `capExpr`, or `capConstant` */
      readonly capOutputKey?: string;
      readonly capExpr?: ValueExpr;
      readonly capConstant?: number;
      /** Policy when participating relations report differing caps on the same shared object (default: `"requireEqual"`) */
      readonly capAggregation?: "requireEqual" | "min";
      readonly rounding: "floor";
    }
  | {
      readonly kind: "exclusivityMutex";
      readonly constraintId: string;
      readonly label: string;
      readonly sourceRecordId?: string;
      readonly scopeObjectRole: string;
      readonly targetRuleIds: ReadonlyArray<string>;
      readonly maxActive: number;
    };

export interface StatutePackage {
  readonly lawSlug: string;
  readonly statuteId: string;
  readonly title: string;
  readonly regime: InterpretationRegime;
  readonly sourceTexts: ReadonlyArray<SourceTextRecord>;
  readonly rules: ReadonlyArray<StatutoryRule>;
  /** v0.3: Declarative Bi-Temporal statutory lookup tables (e.g., Decree Art. 10-11 brackets) */
  readonly tables?: ReadonlyArray<BiTemporalTable>;
  /** v0.5 (P0-2): Declarative input normalization & contradiction constraints */
  readonly inputConstraints?: ReadonlyArray<InputConstraint>;
  /** v0.6 (P1-5): Law-agnostic cross-relation global constraints (e.g., aggregate pro-rata caps, mutual exclusion) */
  readonly globalConstraints?: ReadonlyArray<GlobalConstraintSpec>;
}

/**
 * Canonical AST reference inventory for a single `StatutoryRule`.
 * Single Source of Truth shared by Gate 2 static validation (`validator.ts`) and
 * runtime authority taint propagation (`evaluator.ts`), guaranteeing that new AST
 * fields (e.g., `overrides[*].modification`) cannot be silently skipped in any consumer.
 */
export interface RuleAstReferences {
  /** Slots referenced in the rule's own `preconditions`, `exceptions`, `parameters`, `quantitativeOutputs` */
  readonly ownSlots: ReadonlySet<string>;
  /** `ruleEffective` targets referenced in the rule's own `preconditions`, `exceptions`, `parameters`, `quantitativeOutputs` */
  readonly ownRuleRefs: ReadonlySet<string>;
  /** Slots referenced inside `overrides[*].modification` (preActivation & postActivation), grouped by `targetRuleId` */
  readonly modSlotsByTarget: ReadonlyMap<string, ReadonlySet<string>>;
  /** `ruleEffective` targets referenced inside `overrides[*].modification`, grouped by `targetRuleId` */
  readonly modRuleRefsByTarget: ReadonlyMap<string, ReadonlySet<string>>;
  /** All Bi-Temporal table references across both own AST and override modification payloads */
  readonly tableRefs: ReadonlyArray<TableReferenceUsage>;
}

export function collectRuleAstReferences(rule: StatutoryRule): RuleAstReferences {
  const ownSlots = collectSlotIds(rule.preconditions);
  collectSlotIds(rule.exceptions, ownSlots);
  const ownRuleRefs = collectRuleEffectiveRefs(rule.preconditions);
  collectRuleEffectiveRefs(rule.exceptions, ownRuleRefs);
  const tableRefs: TableReferenceUsage[] = [
    ...collectConditionTableRefs(rule.preconditions),
    ...collectConditionTableRefs(rule.exceptions),
  ];

  if (rule.parameters) {
    for (const pExpr of Object.values(rule.parameters)) {
      collectValueExprSlotIds(pExpr, ownSlots);
      collectValueExprRuleEffectiveRefs(pExpr, ownRuleRefs);
      collectValueExprTableRefs(pExpr, tableRefs);
    }
  }
  if (rule.quantitativeOutputs) {
    for (const spec of Object.values(rule.quantitativeOutputs)) {
      collectValueExprSlotIds(spec.expr, ownSlots);
      collectValueExprRuleEffectiveRefs(spec.expr, ownRuleRefs);
      collectValueExprTableRefs(spec.expr, tableRefs);
    }
  }

  const modSlotsByTarget = new Map<string, Set<string>>();
  const modRuleRefsByTarget = new Map<string, Set<string>>();
  const addTargetSet = (map: Map<string, Set<string>>, targetId: string, values: ReadonlySet<string>): void => {
    if (values.size === 0) return;
    let bucket = map.get(targetId);
    if (!bucket) {
      bucket = new Set<string>();
      map.set(targetId, bucket);
    }
    for (const v of values) bucket.add(v);
  };

  for (const ov of rule.overrides) {
    const mod = ov.modification;
    if (!mod) continue;
    const mSlots = new Set<string>();
    const mRefs = new Set<string>();
    if (mod.preActivation?.additionalPreconditions) {
      collectSlotIds(mod.preActivation.additionalPreconditions, mSlots);
      collectRuleEffectiveRefs(mod.preActivation.additionalPreconditions, mRefs);
      tableRefs.push(...collectConditionTableRefs(mod.preActivation.additionalPreconditions));
    }
    if (mod.preActivation?.additionalExceptions) {
      collectSlotIds(mod.preActivation.additionalExceptions, mSlots);
      collectRuleEffectiveRefs(mod.preActivation.additionalExceptions, mRefs);
      tableRefs.push(...collectConditionTableRefs(mod.preActivation.additionalExceptions));
    }
    for (const pm of mod.preActivation?.parameterMods ?? []) {
      collectValueExprSlotIds(pm.expr, mSlots);
      collectValueExprRuleEffectiveRefs(pm.expr, mRefs);
      collectValueExprTableRefs(pm.expr, tableRefs);
    }
    for (const qm of [...(mod.postActivation?.quantitativeMods ?? []), ...(mod.quantitativeMods ?? [])]) {
      collectValueExprSlotIds(qm.expr, mSlots);
      collectValueExprRuleEffectiveRefs(qm.expr, mRefs);
      collectValueExprTableRefs(qm.expr, tableRefs);
    }
    addTargetSet(modSlotsByTarget, ov.targetRuleId, mSlots);
    addTargetSet(modRuleRefsByTarget, ov.targetRuleId, mRefs);
  }

  return Object.freeze({
    ownSlots,
    ownRuleRefs,
    modSlotsByTarget,
    modRuleRefsByTarget,
    tableRefs: Object.freeze(tableRefs),
  });
}
