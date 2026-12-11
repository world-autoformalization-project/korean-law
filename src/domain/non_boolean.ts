/**
 * Domain Non-Boolean Jurisprudential Type System (3 Orthogonal Axes):
 *   Axis 1: LegalValidity Lattice (유효·무효·취소가능·유동적무효·상대효력·강제이행불가)
 *   Axis 2: EpistemicStatus & ProofStandard (간주·추정·입증책임 Non Liquet·증명도)
 *   Axis 3: StatutorySlot (불확정개념의 빈 인터페이스 — Plane 2에서 구현 주입)
 */

export type LegalValidity =
  | { readonly kind: "valid" }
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

export function isRebuttable(status: EpistemicStatus): boolean {
  return status.kind !== "legalFiction";
}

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

export function getSlotBurdenBearer(slot: StatutorySlot): string | null {
  return slot.slotKind.kind === "normativeSlot" ? slot.slotKind.burdenBearer : null;
}
