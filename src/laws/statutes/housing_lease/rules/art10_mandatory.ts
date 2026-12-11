/**
 * 주택임대차보호법 제10조(편면적 강행규정)
 * v0.4:
 *  - 문제 1 수정: 민법 제618조(`RULE-CIVIL-618`) 임대차 계약 성립 전체를 억제하던 `overrides` 제거
 *    (제10조는 위반·불리한 개별 약정 부분만 무효화하며 계약 성립 자체를 소멸시키지 않음)
 *  - 문제 4 수정: 임차인에게 불리하지 않은 약정은 제10조에 의하여 무효가 되지 아니할 뿐,
 *    타 법령(민법 제103조·의사표시 하자 등)에 의한 무효·취소 가능성은 유보됨을 명시
 */

import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";

export function buildArt10MandatoryRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-10",
      title: "편면적 강행규정 (임차인 불리 위법 약정 부분 무효)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-10"),
      delegatedFrom: null,
      mandatory: true,
      asymmetricProtection: { protectedParty: "tenant", invalidatesUnfavorableOnly: true },
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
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
      validityEffect: { kind: "void", reason: "주택임대차보호법 제10조 편면적 강행규정 위반 약정 부분 무효" },
      koreanSummaryTemplate:
        "주택임대차보호법에 위반된 약정으로서 임차인에게 불리한 부분만 효력이 없다(임차인에게 불리하지 않은 약정은 제10조에 의하여 무효가 되지 아니하며, 타 법령상 무효·취소 사유는 별도 판단).",
    },
  ]);
}
