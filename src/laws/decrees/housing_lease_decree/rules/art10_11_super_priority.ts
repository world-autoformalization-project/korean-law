/**
 * 주택임대차보호법 시행령 제10조·제11조 (모법 제8조 제3항 위임)
 * v0.3: 수동 불리언 플래그 및 calculators.ts 이중구현을 완전 제거하고,
 *       `temporalAnchorKey: "earliestMortgageDate"` + `BiTemporalTable` + `ValueExpr`를 IR에 내재화한다.
 */

import {
  actionTerm,
  institutionalFactKey,
  type ConditionExpr,
  type QuantitativeOutputSpec,
  type SourceSpan,
  type StatutoryRule,
} from "../../../../domain/index.ts";
import { SUPER_PRIORITY_TABLE_ID } from "../brackets.ts";

function buildDecreePreconditions(): ConditionExpr {
  return {
    op: "and",
    args: [
      {
        op: "fact",
        key: "hasOpposingPowerBeforeAuctionReg",
        label: "경매신청 등기 전 제3조 제1항 대항요건 구비",
      },
      {
        op: "cmpExpr",
        left: { op: "factNum", key: "depositWon", unit: "KRW", label: "임차 보증금" },
        comparator: "<=",
        right: {
          op: "tableLookup",
          tableId: SUPER_PRIORITY_TABLE_ID,
          matchFactKeys: { region: "region" },
          valueColumn: "maxDepositWon",
          temporalAnchorKey: "earliestMortgageDate",
          label: "시행령 제11조 지역별 소액임차인 보증금 상한",
        },
        label: "보증금이 최선순위 담보물권 설정일 기준 지역별 소액임차인 상한 이하",
      },
    ],
  };
}

function buildDecreeQuantitativeOutputs(): Readonly<Record<string, QuantitativeOutputSpec>> {
  return Object.freeze({
    maxDepositThresholdWon: {
      label: "시행령 제11조 소액임차인 보증금 상한",
      unit: "KRW",
      expr: {
        op: "tableLookup",
        tableId: SUPER_PRIORITY_TABLE_ID,
        matchFactKeys: { region: "region" },
        valueColumn: "maxDepositWon",
        temporalAnchorKey: "earliestMortgageDate",
        label: "지역별 보증금 상한",
      },
    },
    maxProtectedCapWon: {
      label: "시행령 제10조 제1항 지역별 최우선변제금 상한",
      unit: "KRW",
      expr: {
        op: "tableLookup",
        tableId: SUPER_PRIORITY_TABLE_ID,
        matchFactKeys: { region: "region" },
        valueColumn: "maxProtectedWon",
        temporalAnchorKey: "earliestMortgageDate",
        label: "지역별 최우선변제금 상한",
      },
    },
    halfHouseValueCapWon: {
      label: "시행령 제10조 제2항 주택가액 2분의 1 상한",
      unit: "KRW",
      expr: {
        op: "divFloor",
        numerator: { op: "factNum", key: "houseValueWon", unit: "KRW", label: "주택가액" },
        denominator: { op: "const", value: 2, unit: "SCALAR" },
        label: "주택가액의 2분의 1",
      },
    },
    protectedAmountWon: {
      label: "최종 최우선변제 인정액 (min(보증금, 지역 상한, 주택가액 1/2))",
      unit: "KRW",
      expr: {
        op: "min",
        label: "최우선변제 인정액",
        args: [
          { op: "factNum", key: "depositWon", unit: "KRW", label: "임차 보증금" },
          {
            op: "tableLookup",
            tableId: SUPER_PRIORITY_TABLE_ID,
            matchFactKeys: { region: "region" },
            valueColumn: "maxProtectedWon",
            temporalAnchorKey: "earliestMortgageDate",
            label: "지역별 최우선변제금 상한",
          },
          {
            op: "divFloor",
            numerator: { op: "factNum", key: "houseValueWon", unit: "KRW", label: "주택가액" },
            denominator: { op: "const", value: 2, unit: "SCALAR" },
            label: "주택가액의 2분의 1",
          },
        ],
      },
    },
  });
}

export function buildArt10_11SuperPriorityRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  const preconditions = buildDecreePreconditions();
  const quantitativeOutputs = buildDecreeQuantitativeOutputs();
  const exceptions: ConditionExpr = {
    op: "fact",
    key: "subsequentToLeaseholdRegOrder",
    label: "제3조의3 제6항 임차권등기 완료 주택 후속 임차인 배제",
  };
  const coupledJustification =
    "시행령 제10조(보증금 중 일정액·주택가액 1/2 상한)와 제11조(소액임차인 보증금 범위)는 단일 최우선변제 정량 기준표의 불가분 결합 규범";

  return Object.freeze([
    {
      id: "RULE-HL-DEC-10-11-2023",
      title: "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2023.2.21. 시행)",
      rank: "presidentialDecree",
      regime: "protectiveTeleological",
      source: span("HL-DEC-10-11-2023"),
      delegatedFrom: "RULE-HL-8-1",
      mandatory: true,
      listNature: "exhaustive",
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-HL-DEC-10-11-2021", reason: "lexPosterior" }],
      references: ["RULE-HL-8-1"],
      slots: [],
      temporalAnchorKey: "earliestMortgageDate",
      coupledArticleJustification: coupledJustification,
      preconditions,
      exceptions,
      quantitativeOutputs,
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "auctionCourt",
        action: actionTerm("super_priority_decree_protected_amount", "do", {
          verb: "receive_protected_amount",
          object: "decree_super_priority_amount",
          qualifiers: { decreeVersion: "2023-02-21" },
          label: "2023.2.21. 시행령 기준 최우선변제금 수령",
        }),
      },
      conclusions: [institutionalFactKey("super_priority_eligible", ["tenant", "house"])],
      validityEffect: null,
      koreanSummaryTemplate:
        "최선순위 담보물권 설정일이 2023.2.21. 이후인 경우 서울 1.65억/5,500만 등 지역별 한도와 주택가액 1/2 상한 내에서 최우선변제금을 인정한다.",
    },
    {
      id: "RULE-HL-DEC-10-11-2021",
      title: "시행령 소액임차인 범위·최우선변제금 및 주택가액 1/2 상한 (2021.5.11.~2023.2.20. 기준)",
      rank: "presidentialDecree",
      regime: "protectiveTeleological",
      source: span("HL-DEC-10-11-2021"),
      delegatedFrom: "RULE-HL-8-1",
      mandatory: true,
      listNature: "exhaustive",
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-8-1"],
      slots: [],
      temporalAnchorKey: "earliestMortgageDate",
      coupledArticleJustification: coupledJustification,
      preconditions,
      exceptions,
      quantitativeOutputs,
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "auctionCourt",
        action: actionTerm("super_priority_decree_protected_amount", "do", {
          verb: "receive_protected_amount",
          object: "decree_super_priority_amount",
          qualifiers: { decreeVersion: "2021-05-11" },
          label: "2021.5.11. 시행령 기준 최우선변제금 수령",
        }),
      },
      conclusions: [institutionalFactKey("super_priority_eligible", ["tenant", "house"])],
      validityEffect: null,
      koreanSummaryTemplate:
        "최선순위 담보물권 설정일이 2021.5.11.~2023.2.20.인 경우 서울 1.5억/5,000만 등 당시 시행령 기준과 주택가액 1/2 상한을 적용한다.",
    },
  ]);
}
