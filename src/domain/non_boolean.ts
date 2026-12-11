/**
 * Domain Non-Boolean Jurisprudential Type System (3 Orthogonal Axes):
 *   Axis 1: LegalValidity Lattice (유효·무효·취소가능·유동적무효·상대효력·강제이행불가)
 *   Axis 2: EpistemicStatus & ProofStandard (간주·추정·입증책임 Non Liquet·증명도)
 *   Axis 3: StatutorySlot (불확정개념의 빈 인터페이스 — Plane 2에서 구현 주입)
 */

export type LegalValidity =
  | { readonly kind: "valid" }
  | { readonly kind: "notInvalidated"; readonly byRuleId: string; readonly note?: string }
  | { readonly kind: "void"; readonly reason: string }
  | { readonly kind: "voidable"; readonly holder: string; readonly deadlineRule?: string }
  | { readonly kind: "pendingVoid"; readonly cureCondition: string }
  | {
      readonly kind: "relativeValid";
      readonly interPartesValid: boolean;
      readonly opposableToThirdParty: boolean;
    }
  | { readonly kind: "unenforceable"; readonly reason: string };

export type ProofStandard =
  | "beyondReasonableDoubt"
  | "highProbability"
  | "primaFacie";

export const PROOF_STANDARD_LEVEL: Readonly<Record<ProofStandard, number>> = Object.freeze({
  primaFacie: 1,
  highProbability: 2,
  beyondReasonableDoubt: 3,
});

/** Returns true iff evidentiary proof standard `actual` satisfies statutory threshold `required`. */
export function meetsProofStandard(actual: ProofStandard, required: ProofStandard): boolean {
  return PROOF_STANDARD_LEVEL[actual] >= PROOF_STANDARD_LEVEL[required];
}

export type BurdenRole = "proponent" | "opponent";

/**
 * v0.5 (P1): Rosenberg / Korean civil procedure proposition classification for
 * objective burden-of-proof distribution (증명책임 분배 규범설).
 */
export type PropositionRole =
  | "constitutive" // 권리발생사실 (proponent bears burden)
  | "impeditive"   // 권리장애사실 (opponent bears burden)
  | "extinctive"   // 권리소멸사실 (opponent bears burden)
  | "inhibitive";  // 권리저지사실 (opponent bears burden)

export interface BurdenOfProofSpec {
  readonly bearer: string;
  readonly role: PropositionRole;
  readonly standard?: ProofStandard;
  readonly legalBasis?: string;
}

export function resolveBurdenRoleFromProposition(role: PropositionRole): BurdenRole {
  return role === "constitutive" ? "proponent" : "opponent";
}

export type EpistemicStatus =
  | { readonly kind: "proved"; readonly std: ProofStandard; readonly evidenceRef?: string }
  | { readonly kind: "disproved"; readonly std: ProofStandard; readonly evidenceRef?: string }
  | { readonly kind: "legalFiction"; readonly sourceRecordId: string; readonly statement: string }
  | {
      readonly kind: "presumed";
      readonly rebuttalBearer: string;
      readonly sourceRecordId: string;
      readonly statement: string;
    }
  | { readonly kind: "unproven"; readonly burdenBearer: string; readonly std: ProofStandard };

export type SlotInputMap = Readonly<Record<string, EpistemicStatus | "undecided">>;

export type SlotKind =
  | { readonly kind: "empiricalSlot"; readonly unit: string }
  | { readonly kind: "normativeSlot"; readonly burdenBearer: string }
  | { readonly kind: "discretionSlot"; readonly agency: string }
  | { readonly kind: "generalClauseSlot"; readonly clauseRef: string };

export interface StatutorySlot {
  readonly slotId: string;
  readonly label: string;
  readonly slotKind: SlotKind;
  readonly sourceRecordId: string;
  readonly proofStandard: ProofStandard;
}

export type Truth3 = "true" | "false" | "unknown";

export interface BurdenResolutionStep {
  readonly targetId: string;
  readonly targetKind: "slot" | "fact" | "cmp";
  readonly burdenBearer: string | null;
  readonly beneficiaryActor: string;
  readonly branch: "preconditions" | "exceptions";
  readonly negatedInBranch: boolean;
  readonly resolvedTo: boolean;
  readonly propositionRole?: PropositionRole;
  readonly occurrencePath?: string;
  readonly rationale: string;
}

export function isEpistemicStatus(value: unknown): value is EpistemicStatus {
  if (typeof value !== "object" || value === null || !("kind" in value)) return false;
  const k = (value as { kind?: unknown }).kind;
  return (
    k === "proved" ||
    k === "disproved" ||
    k === "legalFiction" ||
    k === "presumed" ||
    k === "unproven"
  );
}

export function isRebuttable(status: EpistemicStatus): boolean {
  return status.kind !== "legalFiction";
}

/**
 * Pure epistemic 3-valued truth mapping (Kleene K3):
 * - Preserves `unproven` (Non Liquet) as `"unknown"` rather than collapsing it to `false`.
 * - Enforces `requiredStd` when provided: a `proved` or `disproved` assertion whose proof standard
 *   falls below the statutory threshold (e.g., `primaFacie` against `highProbability` or
 *   `beyondReasonableDoubt`) remains `"unknown"` (Non Liquet).
 */
export function resolveEpistemic3Val(
  status: EpistemicStatus,
  requiredStd?: ProofStandard,
): Truth3 {
  switch (status.kind) {
    case "proved":
      if (requiredStd && !meetsProofStandard(status.std, requiredStd)) {
        return "unknown";
      }
      return "true";
    case "legalFiction":
    case "presumed":
      return "true";
    case "disproved":
      if (requiredStd && !meetsProofStandard(status.std, requiredStd)) {
        return "unknown";
      }
      return "false";
    case "unproven":
      return "unknown";
  }
}

/**
 * Legacy/procedural default when asserting party bears the burden of proof on a positive literal.
 * For general evaluation (including negated propositions and reversed burdens), use
 * `resolveEpistemic3Val` + `resolveUnprovenUnderBurden`.
 */
export function resolveEpistemicToBool(status: EpistemicStatus): boolean {
  switch (status.kind) {
    case "proved":
    case "legalFiction":
    case "presumed":
      return true;
    case "disproved":
    case "unproven":
      return false;
  }
}

/**
 * Resolves an `unproven` (Non Liquet) proposition against the party bearing the objective
 * burden of proof (`burdenBearer`).
 *
 * - If `burdenBearer === beneficiaryActor` (the party seeking rule activation bears the burden),
 *   Non Liquet resolves so the rule FAILS (raw literal = `effectiveNegated`).
 * - If `burdenBearer !== beneficiaryActor` (the opposing party bears the burden, e.g., proving
 *   an exception or proving a refusal notice in a negated precondition), Non Liquet resolves
 *   against the opponent so the rule SUCCEEDS (raw literal = `!effectiveNegated`).
 * - If `burdenBearer === null` (e.g., undecided empirical slot), defaults to failing the branch's
 *   asserting literal (`false`).
 */
export function resolveUnprovenUnderBurden(
  burdenBearer: string | null,
  beneficiaryActor: string,
  branch: "preconditions" | "exceptions",
  negatedInBranch: boolean,
  explicitRole?: BurdenRole,
): boolean {
  if (!burdenBearer && !explicitRole) return false;
  const wantsRuleActive =
    explicitRole !== undefined
      ? explicitRole === "proponent"
      : burdenBearer === "$proponent"
        ? true
        : burdenBearer === "$opponent"
          ? false
          : burdenBearer === beneficiaryActor;
  const effectiveNegated = (branch === "exceptions") !== negatedInBranch;
  return wantsRuleActive ? effectiveNegated : !effectiveNegated;
}

export function getSlotBurdenBearer(slot: StatutorySlot): string | null {
  return slot.slotKind.kind === "normativeSlot" ? slot.slotKind.burdenBearer : null;
}
