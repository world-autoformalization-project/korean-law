/**
 * 민법 제3편 채권 → 제2장 계약 → 제7절 임대차 (제618조)
 */

import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";

export function buildPart3Ch2Sec7LeaseRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-CIVIL-618",
      title: "민법 일반 임대차의 의의 및 성립 효력",
      rank: "statute",
      regime: "civilFlexible",
      source: span("CIVIL-ART-618"),
      delegatedFrom: null,
      mandatory: false,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "agreedUseAndProfit", label: "목적물 사용·수익 약정" },
          { op: "fact", key: "agreedRentPayment", label: "차임 지급 약정" },
        ],
      },
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "landlord",
        action: actionTerm("use_and_profit_leased_property", "do", {
          verb: "allow_use_and_profit",
          object: "leased_property",
          label: "목적물 사용·수익",
        }),
      },
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate: "목적물 사용·수익과 차임 지급 약정이 있으면 일반 임대차 효력이 발생한다.",
    },
  ]);
}
