/**
 * 주택임대차보호법 제10조(편면적 강행규정)
 */

import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";

export function buildArt10MandatoryRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-10",
      title: "편면적 강행규정 (임차인 불리 약정 당연 무효)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-10"),
      delegatedFrom: null,
      mandatory: true,
      asymmetricProtection: { protectedParty: "tenant", invalidatesUnfavorableOnly: true },
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-CIVIL-618", reason: "mandatoryProvision" }],
      references: ["RULE-CIVIL-618"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "clauseViolatesHousingLeaseAct", label: "주택임대차보호법 위반 약정" },
          { op: "fact", key: "clauseUnfavorableToTenant", label: "임차인에게 불리한 약정" },
        ],
      },
      effect: {
        kind: "disability",
        bearer: "landlord",
        counterparty: "tenant",
        blockedChange: actionTerm("enforce_tenant_unfavorable_waiver", "do", {
          verb: "enforce_waiver",
          object: "tenant_unfavorable_clause",
          label: "임차인 불리 위법 특약 강제",
        }),
      },
      validityEffect: { kind: "void", reason: "주택임대차보호법 제10조 편면적 강행규정 위반" },
      koreanSummaryTemplate:
        "주택임대차보호법에 위반된 약정으로서 임차인에게 불리한 것은 당연 무효로 한다(임차인에게 유리한 약정은 유효).",
    },
  ]);
}
