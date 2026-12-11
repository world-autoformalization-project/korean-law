/**
 * 주택임대차보호법 제7조(차임 등의 증감청구권), 제8조(보증금 중 일정액의 보호 — 시행령 위임 모법)
 * v0.4:
 *  - 문제 6 수정: 제7조를 증액청구권(`RULE-HL-7-1`, 1년 제한 + 법률 5% 및 시·도 조례 하향 상한 `ValueExpr`)과
 *    감액청구권(`RULE-HL-7-1-REDUCE`, 1년·5% 제한 미적용)으로 분리
 *  - 문제 4 수정: 일반 권능·청구권 규범의 `validityEffect`를 `null`로 정정
 */

import {
  actionTerm,
  institutionalFactKey,
  type SourceSpan,
  type StatutoryRule,
  type ValueExpr,
} from "../../../../domain/index.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "../slots.ts";

/**
 * 제7조 제2항 본문(20분의 1, 원단위 절사) 및 단서(시·도 조례 하향 상한, bps 단위) 통합 최대 증액 한도 수식.
 * `localOrdinanceCapBps`가 주어지면 `min(5% 법정 상한, 조례 상한)`을 적용하여 법률 본문 범위 초과를 원천 차단한다.
 */
const EFFECTIVE_MAX_RENT_INCREASE_EXPR: ValueExpr = {
  op: "if",
  label: "시·도 조례 하향 상한 지정 시 min(법정 5%, 조례 상한), 미제정(null) 확정 시 법정 5%, 미입력(undefined) 시 K3 unknown",
  condition: {
    op: "cmp",
    key: "localOrdinanceCapBps",
    comparator: "!=",
    value: null,
    label: "관할 시·도 조례 증액 상한(bps) 제정 여부 (null = 미제정 확정, 0 = 동결 조례)",
  },
  thenExpr: {
    op: "min",
    label: "법정 5%(20분의 1)와 시·도 조례 상한 중 낮은 금액",
    args: [
      {
        op: "divFloor",
        numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
        denominator: { op: "const", value: 20, unit: "SCALAR" },
        label: "법정 20분의 1 증액 한도",
      },
      {
        op: "divFloor",
        numerator: {
          op: "mul",
          label: "현재 약정액 × 시·도 조례 상한(bps)",
          args: [
            { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
            { op: "factNum", key: "localOrdinanceCapBps", unit: "RATIO_BPS", label: "시·도 조례 증액 상한(bps)" },
          ],
        },
        denominator: { op: "const", value: 10000, unit: "SCALAR" },
        label: "시·도 조례 증액 상한(원단위 절사)",
      },
    ],
  },
  elseExpr: {
    op: "divFloor",
    numerator: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
    denominator: { op: "const", value: 20, unit: "SCALAR" },
    label: "법정 20분의 1 증액 한도",
  },
};

/**
 * 제7조 제2항 본문(500 bps = 5%) 및 단서(시·도 조례 하향 상한, bps 단위) 통합 최대 증액 비율(bps) 수식.
 * `guardedFallback` 보조 비율 경로에서도 시·도 조례 상한 우회를 원천 차단한다.
 */
const EFFECTIVE_MAX_CAP_BPS_EXPR: ValueExpr = {
  op: "if",
  label: "시·도 조례 하향 상한 지정 시 min(500bps, 조례 상한), 미제정(null) 시 500bps, 미입력(undefined) 시 K3 unknown",
  condition: {
    op: "cmp",
    key: "localOrdinanceCapBps",
    comparator: "!=",
    value: null,
    label: "관할 시·도 조례 증액 상한(bps) 제정 여부",
  },
  thenExpr: {
    op: "min",
    label: "법정 500bps와 시·도 조례 상한(bps) 중 낮은 비율",
    args: [
      { op: "const", value: 500, unit: "RATIO_BPS", label: "법정 5%(500bps) 상한" },
      { op: "factNum", key: "localOrdinanceCapBps", unit: "RATIO_BPS", label: "시·도 조례 증액 상한(bps)" },
    ],
  },
  elseExpr: { op: "const", value: 500, unit: "RATIO_BPS", label: "법정 5%(500bps) 상한" },
};

export function buildArt07_08RentPriorityRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-7-1",
      title: "차임·보증금 증액청구권 (1년 제한 · 5% 법정 상한 및 시·도 조례 하향 상한)",
      rank: "statute",
      normCategory: "competence",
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
        "제7조 제1항(증액청구권·1년 제한)과 제2항(20분의 1 법정 상한 및 시·도 조례 하향 상한)은 단일 증액 형성권의 요건과 정량 한도",
      preconditions: {
        op: "and",
        args: [
          {
            op: "slot",
            slotId: SLOTS.inappropriateRentArt7.slotId,
            label: SLOTS.inappropriateRentArt7.label,
          },
          {
            op: "guardedFallback",
            label: "계약 또는 직전 증액 후 1년 경과 (정규 일자 기준 우선, 미제공 시 경과월수 보조)",
            canonicalKeys: ["lastRentAgreementOrIncreaseDate"],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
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
            fallback: {
              op: "cmp",
              key: "monthsSinceLastIncrease",
              comparator: ">=",
              value: 12,
              label: "직전 계약/증액 후 1년(12개월) 경과",
            },
          },
          {
            op: "guardedFallback",
            label: "증액 상한 준수 (정규 원화 금액 기준 우선, 미제공 시 조례 반영 bps 비율 보조)",
            canonicalKeys: ["currentRentWon", "requestedRentWon"],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "and",
              args: [
                {
                  op: "cmpExpr",
                  left: { op: "factNum", key: "requestedRentWon", unit: "KRW", label: "증액 청구 차임·보증금" },
                  comparator: ">=",
                  right: { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
                  label: "증액 청구액이 현재 약정액 이상 (감액 청구와 구분)",
                },
                {
                  op: "cmpExpr",
                  left: { op: "factNum", key: "requestedRentWon", unit: "KRW", label: "증액 청구 차임·보증금" },
                  comparator: "<=",
                  right: {
                    op: "add",
                    label: "약정 금액 + 유효 증액 상한(법정 5% 또는 시·도 조례 하향 상한)",
                    args: [
                      { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
                      EFFECTIVE_MAX_RENT_INCREASE_EXPR,
                    ],
                  },
                  label: "증액 청구액이 법정 20분의 1(또는 시·도 조례 하향 상한) 이하",
                },
              ],
            },
            fallback: {
              op: "and",
              args: [
                {
                  op: "cmp",
                  key: "requestedIncreaseRatioPct",
                  comparator: ">=",
                  value: 0,
                  label: "증액률 0% 이상 (감액 청구와 구분)",
                },
                {
                  op: "cmpExpr",
                  left: {
                    op: "mul",
                    label: "증액 요청률(%) × 100 (bps 환산)",
                    args: [
                      { op: "factNum", key: "requestedIncreaseRatioPct", unit: "SCALAR", label: "증액 요청률(%)" },
                      { op: "const", value: 100, unit: "SCALAR", label: "bps 환산 계수" },
                    ],
                  },
                  comparator: "<=",
                  right: EFFECTIVE_MAX_CAP_BPS_EXPR,
                  label: "증액 요청률(bps)이 법정 5%(500bps) 및 시·도 조례 하향 상한 이하",
                },
              ],
            },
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
          label: "제7조 제2항 최대 증액 가능액 (법정 5% 및 시·도 조례 상한 중 최소, 원단위 절사)",
          unit: "KRW",
          expr: EFFECTIVE_MAX_RENT_INCREASE_EXPR,
        },
        maxRentAfterIncreaseWon: {
          label: "제7조 제2항 증액 후 최대 차임·보증금 (원단위 절사)",
          unit: "KRW",
          expr: {
            op: "add",
            label: "증액 후 최대 금액",
            args: [
              { op: "factNum", key: "currentRentWon", unit: "KRW", label: "현재 약정 차임·보증금" },
              EFFECTIVE_MAX_RENT_INCREASE_EXPR,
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
          label: "5%(또는 시·도 조례 하향 상한) 한도 내 차임·보증금 증액 청구",
        }),
      },
      validityEffect: null,
      interpretiveCommitments: [
        {
          id: "IC-HL-7-2-FLOOR-KRW",
          statutoryPhrase: "약정한 차임이나 보증금의 20분의 1의 금액을 초과하지 못한다",
          formalizationChoice: "원 단위 미만 버림(divFloor)을 상한으로 채택하고, 시·도 조례 상한(bps)이 있으면 법정 5% 범위 내에서 하향 캡 적용",
          rationale: "상한 '초과 금지' 문언과 제2항 단서('본문의 범위에서 조례로 달리 정할 수 있다')를 정수 연산으로 정확히 반영",
          status: "modelingAssumption",
        },
      ],
      koreanSummaryTemplate:
        "차임·보증금 증액청구는 계약·증액 후 1년 경과 및 약정액의 20분의 1(또는 시·도 조례가 정한 더 낮은 상한, 원단위 절사) 한도 내에서만 가능하다.",
    },
    {
      id: "RULE-HL-7-1-REDUCE",
      title: "차임·보증금 감액청구권 (제7조 제1항 — 1년·5% 제한 미적용)",
      rank: "statute",
      normCategory: "competence",
      regime: "protectiveTeleological",
      source: span("HL-ART-7-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-7-1"],
      slots: [SLOTS.inappropriateRentArt7],
      coupledArticleJustification:
        "제7조 제1항 전단의 양당사자 증감청구권 중 제1항 후단(1년 제한)과 제2항(5% 상한)이 적용되지 않는 감액청구권을 증액청구권과 분리 모델링",
      preconditions: {
        op: "and",
        args: [
          {
            op: "slot",
            slotId: SLOTS.inappropriateRentArt7.slotId,
            label: SLOTS.inappropriateRentArt7.label,
          },
          { op: "fact", key: "requestingRentReduction", label: "장래 차임·보증금 감액 청구 의사표시" },
        ],
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "landlord",
        legalChange: actionTerm("reduce_rent_or_deposit", "do", {
          verb: "reduce_rent",
          object: "rent_or_deposit",
          label: "장래 차임·보증금 감액 청구",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "약정한 차임이나 보증금이 조세·공과금·경제사정 변동으로 적절하지 아니하게 된 때에는 임차인은 1년 기간 제한이나 5% 한도 없이 장래에 대하여 감액을 청구할 수 있다.",
    },
    {
      id: "RULE-HL-8-1",
      title: "소액임차인 최우선변제권 (대통령령 위임 근거 조항)",
      rank: "statute",
      normCategory: "conduct",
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
      conclusions: [institutionalFactKey("super_priority_eligible", ["tenant", "house"])],
      validityEffect: null,
      koreanSummaryTemplate:
        "경매신청 등기 전 대항요건을 갖춘 소액임차인은 다른 담보물권자보다 보증금 중 대통령령이 정한 일정액을 최우선 변제받을 권리가 있다(후속 임차인 배제는 제3조의3 제6항 lexSpecialis로 규율).",
    },
  ]);
}
