/**
 * Domain Aggregate Roots — StatutoryRule & StatutePackage (Plane 1 Pure Statutory Model).
 * v0.3: Adds `temporalAnchorKey`, `temporalEffect`, `quantitativeOutputs` (ValueExpr),
 * `derivedFrom` (Mutatis Mutandis provenance), `coupledArticleJustification`, and `BiTemporalTable`s.
 */

import type { ConditionExpr } from "./condition.ts";
import type { HohfeldPosition } from "./hohfeld.ts";
import type { LegalValidity, StatutorySlot } from "./non_boolean.ts";
import type { TemporalEffect } from "./temporal_calc.ts";
import type { BiTemporalTable, ValueExpr, ValueUnit } from "./value_expr.ts";
import type {
  DerivedRuleProvenance,
  InputConstraint,
  InterpretationRegime,
  InterpretiveCommitment,
  ListNature,
  MutatisMutandis,
  NormCategory,
  NormRank,
  OverrideEdge,
  SourceSpan,
  SourceTextRecord,
  TemporalAnchorKey,
} from "./value_objects.ts";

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
  readonly validityEffect: LegalValidity | null;
  readonly koreanSummaryTemplate: string;
  /** v0.3: Event key in EventTimeline governing Bi-Temporal applicability (defaults to "asOf") */
  readonly temporalAnchorKey?: TemporalAnchorKey;
  /** v0.3: 1st-class statutory temporal effect (nextDayZeroHour, Civil Code afterPeriod, backward window, etc.) */
  readonly temporalEffect?: TemporalEffect;
  /** v0.3: Declarative quantitative ValueExpr outputs bound directly to this statutory norm */
  readonly quantitativeOutputs?: Readonly<Record<string, QuantitativeOutputSpec>>;
  /** v0.3: Populated automatically by MutatisMutandisExpander for derived rules */
  readonly derivedFrom?: DerivedRuleProvenance;
  /** v0.3: Explicit justification when an inseparable atomic norm spans adjacent articles/paragraphs (e.g., Decree Art. 10-11 table) */
  readonly coupledArticleJustification?: string;
  /** v0.4: Explicit, auditable baseline interpretive commitments made during Plane 1 formalization */
  readonly interpretiveCommitments?: ReadonlyArray<InterpretiveCommitment>;
}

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
}
