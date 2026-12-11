import type { SourceSpan, StatutoryRule } from "../../../../domain/index.ts";
import { buildArt03OpposingPowerRules } from "./art03_opposing_power.ts";
import { buildArt04_06TermRenewalRules } from "./art04_06_term_renewal.ts";
import { buildArt07_08RentPriorityRules } from "./art07_08_rent_priority.ts";
import { buildArt10MandatoryRules } from "./art10_mandatory.ts";

export function buildHousingLeaseRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    ...buildArt03OpposingPowerRules(span),
    ...buildArt04_06TermRenewalRules(span),
    ...buildArt07_08RentPriorityRules(span),
    ...buildArt10MandatoryRules(span),
  ]);
}
