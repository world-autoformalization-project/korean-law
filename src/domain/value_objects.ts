/**
 * Domain Value Objects — Dates, Provenance Spans, Kelsenian Ranks, Priority Reasons, Mutatis Mutandis.
 * Pure module: ZERO I/O, ZERO external side effects.
 */

export type IsoDate = `${number}-${number}-${number}`;

export type NormRank =
  | "constitution"
  | "statute"
  | "presidentialDecree"
  | "ministerialRule"
  | "localOrdinance"
  | "contract";

export const NORM_RANK_LEVEL: Readonly<Record<NormRank, number>> = Object.freeze({
  constitution: 6,
  statute: 5,
  presidentialDecree: 4,
  ministerialRule: 3,
  localOrdinance: 2,
  contract: 1,
});

/**
 * v0.4: Orthogonal functional classification of a legal norm
 * (kept orthogonal to defeasibility/overrides so a norm can be both `conduct` and defeasible).
 */
export type NormCategory = "conduct" | "constitutive" | "competence" | "evidentiary";

export type OverrideKind = "exclude" | "rebut" | "invalidate" | "modify";

export type OverrideReason =
  | "lexSuperior"
  | "lexSpecialis"
  | "lexPosterior"
  | "mandatoryProvision"
  | "notwithstandingClause";

export type InterpretationRegime =
  | "criminalStrict"
  | "taxStrict"
  | "civilFlexible"
  | "protectiveTeleological";

export type ListNature = "exhaustive" | "illustrative";

export interface SourceTextRecord {
  readonly id: string;
  readonly statuteId: string;
  readonly statuteTitle: string;
  readonly articlePath: string;
  readonly rank: NormRank;
  readonly effectiveFrom: IsoDate;
  readonly effectiveTo: IsoDate | null;
  readonly verbatimText: string;
  readonly verbatimHash: string;
}

export interface SourceSpan {
  readonly sourceRecordId: string;
  readonly statuteId: string;
  readonly articlePath: string;
  readonly effectiveFrom: IsoDate;
  readonly effectiveTo: IsoDate | null;
  readonly verbatimHash: string;
}

/**
 * Law-agnostic temporal anchor keys in `EventTimeline`.
 * Individual statutes may define domain-specific event keys via the open `(string & {})` extension.
 */
export type TemporalAnchorKey =
  | "asOf"
  | "contractDate"
  | "actDate"
  | "filingDate"
  | "noticeReceiptDate"
  | "effectiveEventDate"
  | "amendmentEffectiveDate"
  | (string & {});

export interface EventTimeline {
  readonly asOf: IsoDate;
  readonly events: Readonly<Record<string, IsoDate>>;
}

export interface MutatisMutandis {
  readonly targetRuleId: string;
  readonly termSubstitutions: ReadonlyArray<{ readonly from: string; readonly to: string }>;
  readonly factKeySubstitutions?: ReadonlyArray<{ readonly from: string; readonly to: string }>;
  readonly overrideTargetSubstitutions?: ReadonlyArray<{ readonly from: string; readonly to: string }>;
  readonly excludedClauses: ReadonlyArray<string>;
  readonly derivedRuleId?: string;
}

export interface DerivedRuleProvenance {
  readonly kind: "mutatisMutandis";
  readonly invokingRuleId: string;
  readonly targetRuleId: string;
  readonly appliedSubstitutions: ReadonlyArray<{ readonly from: string; readonly to: string }>;
  readonly excludedClauses: ReadonlyArray<string>;
}

export type InvalidationScope = "abInitio" | "prospective" | "interPartes";

export interface ActionTermModification {
  readonly actionId?: string;
  readonly polarity?: "do" | "refrain";
  readonly verb?: string;
  readonly object?: string;
  readonly qualifiersPatch?: Readonly<Record<string, string | number | boolean>>;
  readonly label?: string;
}

/**
 * v0.4: Explicit, traceable baseline interpretive commitment made while formalizing
 * statutory prose into Plane 1 Normative IR (e.g., "그 다음 날부터" -> 익일 0시,
 * "20분의 1" -> 원단위 절사). Replaces the epistemologically untenable claim of
 * "zero interpretation" with auditable interpretive transparency.
 */
export interface InterpretiveCommitment {
  readonly id: string;
  readonly statutoryPhrase: string;
  readonly formalizationChoice: string;
  readonly rationale: string;
  readonly status: "settledStatutory" | "modelingAssumption" | "openForPlane2";
}

/**
 * v0.5 (P0-2): Declarative package-level input consistency constraints.
 * Prevents redundant or contradictory fact/timeline encodings from silently bypassing
 * canonical statutory caps or calendar windows.
 */
export type InputConstraint =
  | {
      readonly kind: "redundantRatioCheck";
      readonly constraintId: string;
      readonly baseKey: string;
      readonly targetKey: string;
      readonly ratioPctKey: string;
      /** Maximum allowed discrepancy in percentage points (e.g., 0.5 for 0.5%p) */
      readonly tolerancePct: number;
      readonly label: string;
    }
  | {
      readonly kind: "canonicalVsCoarseGroup";
      readonly constraintId: string;
      readonly canonicalKeys: ReadonlyArray<string>;
      readonly coarseKeys: ReadonlyArray<string>;
      readonly severity: "warning" | "error";
      readonly label: string;
    }
  | {
      readonly kind: "nonNegativeNumeric";
      readonly constraintId: string;
      readonly keys: ReadonlyArray<string>;
      readonly label: string;
    };

export interface InputContradiction {
  readonly constraintId: string;
  readonly severity: "warning" | "error";
  readonly keys: ReadonlyArray<string>;
  readonly message: string;
}

export function isDateEffectiveOn(
  effectiveFrom: IsoDate,
  effectiveTo: IsoDate | null,
  asOf: IsoDate,
): boolean {
  if (asOf < effectiveFrom) return false;
  if (effectiveTo !== null && asOf >= effectiveTo) return false;
  return true;
}

export function doDateRangesOverlap(
  fromA: IsoDate,
  toA: IsoDate | null,
  fromB: IsoDate,
  toB: IsoDate | null,
): boolean {
  if (toA !== null && toA <= fromB) return false;
  if (toB !== null && toB <= fromA) return false;
  return true;
}

export function createEventTimeline(
  asOf: IsoDate,
  events: Readonly<Record<string, IsoDate>> = {},
): EventTimeline {
  return Object.freeze({ asOf, events: Object.freeze({ ...events }) });
}

export function normalizeTimeline(asOfOrTimeline: IsoDate | EventTimeline): EventTimeline {
  return typeof asOfOrTimeline === "string"
    ? createEventTimeline(asOfOrTimeline)
    : asOfOrTimeline;
}

export function resolveAnchorDate(
  timeline: EventTimeline,
  anchorKey?: string | null,
): IsoDate {
  if (!anchorKey || anchorKey === "asOf") return timeline.asOf;
  return timeline.events[anchorKey] ?? timeline.asOf;
}

export function createSourceSpan(rec: SourceTextRecord): SourceSpan {
  return Object.freeze({
    sourceRecordId: rec.id,
    statuteId: rec.statuteId,
    articlePath: rec.articlePath,
    effectiveFrom: rec.effectiveFrom,
    effectiveTo: rec.effectiveTo,
    verbatimHash: rec.verbatimHash,
  });
}
