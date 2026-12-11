import type { SourceSpan, StatutoryRule } from "../../../../domain/index.ts";
import { buildPart3Ch2Sec7LeaseRules } from "./part3_ch2_sec7_lease.ts";

export function buildCivilCodeRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([...buildPart3Ch2Sec7LeaseRules(span)]);
}
