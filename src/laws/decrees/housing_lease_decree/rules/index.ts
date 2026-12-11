import type { SourceSpan, StatutoryRule } from "../../../../domain/index.ts";
import { buildArt10_11SuperPriorityRules } from "./art10_11_super_priority.ts";

export function buildHousingLeaseDecreeRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([...buildArt10_11SuperPriorityRules(span)]);
}
