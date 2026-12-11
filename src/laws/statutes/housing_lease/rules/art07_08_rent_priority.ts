/**
 * 주택임대차보호법 제7조(차임 등의 증감청구권), 제8조(보증금 중 일정액의 보호 — 시행령 위임 모법)
 * v0.3:
 *  - 제7조 제2항 5%(20분의 1) 원단위 절사 상한을 `ValueExpr` (`cmpExpr` + `quantitativeOutputs`)로 IR 내재화
 *  - 제7조 제2항 1년 제한을 민법 제157·160조 `temporal` + `TemporalEffect(afterPeriod)`로 모델링
 *  - 제8조 `ActionTerm`을 `RULE-HL-3_3-6`(제3조의3 제6항)과 정확히 일치시켜 Hohfeld Claim↔NoRight 대립 및 lexSpecialis 해소 실증
 */

import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "../slots.ts";

export function buildArt07_08RentPriorityRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-7-1",
      title: "차임·보증금 증액청구 1년 제한 및 5%(20분의 1) 상한",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-7-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: [],
      slots: [SLOTS.inappropriateRentArt7],
      coupledArticleJustification:
        "제7조 제1항(차임·보증금 증감청구권)과 제2항(1년 경과·20분의 1 상한)은 단일 증액 형성권의 요건과 정량 한도",
      preconditions: {
        op: "and",
        args: [
          {
            op: "slot",
            slotId: SLOTS.inappropriateRentArt7.slotId,
            label: SLOTS.inappropriateRentArt7.label,
          },
          {
            op: "or",
            args: [
              {
                op: "temporal",
                check: {
                  kind: "periodElapsed",
                  fromEventKey: "lastRentAgreementOrIncreaseDate",
                  amount: 1,
                  unit: "years",
                  excludeStartDay: true,
                  adjustHoliday: false,
                  inclusiveOfExpiryDay: false,
                },
                label: "계약 또는 직전 증액일로부터 1년 경과 (민법 제157·160조)",
              },
              {
                op: "cmp",
                key: "monthsSinceLastIncrease",
                comparator: ">=",
                value: 12,
                label: "직전 계약/증액 후 1년(12개월) 경과",
              },
            ],
          },
          {
            op: "or",
            args: [
              {
                op: "cmpExpr",
                left: { op: "factNum", key: "requestedRentWon", unit: "KRW", label: "증액 청구 차임·보증금" },
                comparator: "<=",
                right: {
                  op: "add",
                  label: "약정 금액 + 20분의 1(원단위 절사)",
                  args: [
                    { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
                    {
                      op: "divFloor",
                      numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
                      denominator: { op: "const", value: 20, unit: "SCALAR" },
                      label: "20분의 1 증액 한도",
                    },
                  ],
                },
                label: "증액 청구액이 약정액의 20분의 1(원단위 절사) 한도 이하",
              },
              {
                op: "cmp",
                key: "requestedIncreaseRatioPct",
                comparator: "<=",
                value: 5,
                label: "증액률 5%(20분의 1) 이하",
              },
            ],
          },
        ],
      },
      temporalEffect: {
        kind: "afterPeriod",
        anchorEventKey: "lastRentAgreementOrIncreaseDate",
        amount: 1,
        unit: "years",
        excludeStartDay: true,
        adjustHoliday: false,
        label: "계약 또는 직전 증액 후 1년 경과 시 증액청구 가능",
      },
      quantitativeOutputs: {
        maxRentIncreaseWon: {
          label: "제7조 제2항 최대 증액 가능액 (약정액의 20분의 1, 원단위 절사)",
          unit: "KRW",
          expr: {
            op: "divFloor",
            numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
            denominator: { op: "const", value: 20, unit: "SCALAR" },
            label: "20분의 1 증액 한도",
          },
        },
        maxRentAfterIncreaseWon: {
          label: "제7조 제2항 증액 후 최대 차임·보증금 (원단위 절사)",
          unit: "KRW",
          expr: {
            op: "add",
            label: "증액 후 최대 금액",
            args: [
              { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
              {
                op: "divFloor",
                numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
                denominator: { op: "const", value: 20, unit: "SCALAR" },
                label: "20분의 1 증액 한도",
              },
            ],
          },
        },
      },
      effect: {
        kind: "power",
        holder: "landlord",
        subject: "tenant",
        legalChange: actionTerm("increase_rent_within_5_percent_cap", "do", {
          verb: "increase_rent",
          object: "rent_or_deposit",
          qualifiers: { maxFractionDenominator: 20, waitYears: 1 },
          label: "5%(20분의 1) 한도 내 차임·보증금 증액 청구",
        }),
      },
      validityEffect: { kind: "valid" },
      interpretiveCommitments: [
        {
          id: "IC-HL-7-2-FLOOR-KRW",
          statutoryPhrase: "약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다",
          formalizationChoice: "원 단위 미만 버림(divFloor(currentRentWon, 20))을 상한으로 채택",
          rationale: "상한 '초과 금지' 문언에 부합하도록 올림으로 인한 1원 초과를 방지하는 정수 연산 선택",
          status: "modelingAssumption",
        },
      ],
      koreanSummaryTemplate:
        "차임·보증금 증액청구는 계약·증액 후 1년 경과 및 약정액의 20분의 1(5%, 원단위 절사) 한도 내에서만 가능하다.",
    },
    {
      id: "RULE-HL-8-1",
      title: "소액임차인 최우선변제권 (대통령령 위임 근거 조항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-8-1-3"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3-1"],
      slots: [],
      coupledArticleJustification:
        "제8조 제1항(소액임차인 최우선변제권)과 제3항(범위·기준 대통령령 위임 근거)은 단일 모법 수권 규범",
      preconditions: {
        op: "and",
        args: [
          {
            op: "fact",
            key: "hasOpposingPowerBeforeAuctionReg",
            label: "경매신청 등기 전 제3조 제1항 대항요건 구비",
          },
          {
            op: "fact",
            key: "withinDecreeSmallTenantThreshold",
            label: "대통령령 소액임차인 보증금 기준 충족",
          },
        ],
      },
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "auctionCourt",
        action: actionTerm("super_priority_deposit_repayment", "do", {
          verb: "claim_super_priority",
          object: "protected_deposit_amount",
          label: "제8조 소액임차인 최우선변제",
        }),
      },
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "경매신청 등기 전 대항요건을 갖춘 소액임차인은 다른 담보물권자보다 보증금 중 대통령령이 정한 일정액을 최우선 변제받을 권리가 있다(후속 임차인 배제는 제3조의3 제6항 lexSpecialis로 규율).",
    },
  ]);
}
