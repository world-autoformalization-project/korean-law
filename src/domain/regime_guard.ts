/**
 * Domain Korean Interpretation Regime & ListNature Guardrails (K1, K3).
 */

import type { InterpretationRegime, ListNature } from "./value_objects.ts";

export type InterpretiveOp =
  | "literal"
  | "analogy"
  | "teleologicalReduction"
  | "eContrario";

export type EffectDirection = "advantageous" | "disadvantageous";

export function allowInterpretiveOp(
  regime: InterpretationRegime,
  op: InterpretiveOp,
  dir: EffectDirection,
): boolean {
  if (op === "literal") return true;
  if (regime === "criminalStrict") {
    if ((op === "analogy" || op === "teleologicalReduction") && dir === "disadvantageous") {
      return false;
    }
    return true;
  }
  if (regime === "taxStrict") {
    if (op === "analogy") return false;
    if (op === "teleologicalReduction" && dir === "disadvantageous") return false;
    return true;
  }
  return true;
}

export function allowEContrario(listNature: ListNature): boolean {
  return listNature === "exhaustive";
}
