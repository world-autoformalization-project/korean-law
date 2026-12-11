/**
 * 주택임대차보호법 제4조(임대차기간), 제6조(묵시적 갱신), 제6조의2(해지), 제6조의3(계약갱신요구권·준용·손해배상)
 * v0.3:
 *  - 제4조 제1항 / 제2항 분리 (`RULE-HL-4-1`, `RULE-HL-4-2`)
 *  - 제6조 제1항·제3항 / 제2항 분리 (`RULE-HL-6-1`, `RULE-HL-6-2`)
 *  - 제6조의2(`RULE-HL-6_2-1`) 순수 묵시적 갱신(`renewedByImpliedRenewal`) + 민법 제157·160조 3개월 경과 `temporal`
 *  - 제6조의3 제1·2항(`RULE-HL-6_3-1`) 유령 슬롯 제거 + 역법 6~2개월 전 윈도우
 *  - 제6조의3 제4항(`RULE-HL-6_3-4`) 제6조의2 준용 전담 규칙 -> `MutatisMutandisExpander` 자동 전개
 *  - 제6조의3 제5·6항(`RULE-HL-6_3-5`) 손해배상 3중 하한 `ValueExpr` IR 내재화
 */

import {
  actionTerm,
  institutionalFactKey,
  type SourceSpan,
  type StatutoryRule,
} from "../../../../domain/index.ts";
import { HOUSING_LEASE_SLOTS as SLOTS } from "../slots.ts";

const IMPLIED_LEASE_RENEWAL_KEY = institutionalFactKey("implied_lease_renewal", [
  "tenant",
  "landlord",
  "house",
]);

const IMPLIED_RENEWAL_CANONICAL_KEYS = [
  "landlordNotifiedIn6To2Months",
  "tenantNotifiedBefore2Months",
  "overdueRentMonths",
] as const;

export function buildArt04_06TermRenewalRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-4-1",
      title: "최단 존속기간 2년 간주 및 임차인 비대칭 유효 주장권 (제4조 제1항)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-4-1"),
      delegatedFrom: null,
      mandatory: true,
      asymmetricProtection: { protectedParty: "tenant", invalidatesUnfavorableOnly: true },
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-CIVIL-618"],
      slots: [],
      preconditions: {
        op: "cmp",
        key: "contractTermMonths",
        comparator: "<",
        value: 24,
        label: "약정 기간 2년 미만 또는 기간 미정",
      },
      exceptions: {
        op: "fact",
        key: "tenantClaimsShorterTermValid",
        label: "임차인이 2년 미만 기간의 유효함을 주장",
      },
      temporalEffect: {
        kind: "durationExtension",
        amount: 2,
        unit: "years",
        label: "약정 기간 2년 미만 또는 기간 미정 임대차의 2년 간주",
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "기간을 정하지 아니하거나 2년 미만으로 정한 임대차는 그 기간을 2년으로 본다",
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "landlord",
        protectedStatus: actionTerm("minimum_two_year_lease_term", "do", {
          verb: "guarantee_term",
          object: "two_year_minimum_lease",
          label: "최단 2년 임대차 존속기간 보장",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "2년 미만 또는 기간 미정 임대차는 2년으로 간주하되, 임차인은 2년 미만 약정의 유효를 주장할 수 있다.",
    },
    {
      id: "RULE-HL-4-2",
      title: "임대차 종료 후 보증금 반환까지 임대차관계 존속 간주 (제4조 제2항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-4-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-4-1"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseEnded", label: "임대차기간 만료·종료" },
          { op: "fact", key: "depositUnreturned", label: "보증금 미반환" },
        ],
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다",
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "landlord",
        protectedStatus: actionTerm("statutory_lease_continuation_until_deposit_return", "do", {
          verb: "continue_lease_relation",
          object: "until_deposit_return",
          label: "보증금 반환 시까지 임대차관계 존속",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "임대차기간이 끝난 경우에도 임차인이 보증금을 반환받을 때까지는 임대차관계가 존속되는 것으로 본다.",
    },
    {
      id: "RULE-HL-6-1",
      title: "묵시적 갱신 성립 및 2기 연체·현저한 위반 배제 (제6조 제1항·제3항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6-1-3"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-4-1"],
      slots: [SLOTS.materialBreachArt6],
      coupledArticleJustification:
        "제6조 제1항(묵시적 갱신 성립 요건)과 제3항(2기 차임 연체·현저한 의무 위반 적용 배제)은 단일 묵시적 갱신 규범의 구성요건과 예외",
      preconditions: {
        op: "and",
        args: [
          {
            op: "not",
            arg: {
              op: "fact",
              key: "landlordNotifiedIn6To2Months",
              label: "임대인 만료 6~2개월 전 거절·변경 통지",
            },
          },
          {
            op: "not",
            arg: {
              op: "fact",
              key: "tenantNotifiedBefore2Months",
              label: "임차인 만료 2개월 전 통지",
            },
          },
        ],
      },
      exceptions: {
        op: "or",
        args: [
          { op: "cmp", key: "overdueRentMonths", comparator: ">=", value: 2, label: "2기 차임 연체" },
          { op: "slot", slotId: SLOTS.materialBreachArt6.slotId, label: SLOTS.materialBreachArt6.label },
        ],
      },
      temporalEffect: {
        kind: "withinBackwardWindow",
        referenceEventKey: "leaseExpiryDate",
        startMonthsBefore: 6,
        endMonthsBefore: 2,
        label: "임대차기간 만료 6개월 전 ~ 2개월 전 갱신거절·조건변경 통지 기간",
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "전 임대차와 동일한 조건으로 다시 임대차한 것으로 본다",
      },
      conclusions: [IMPLIED_LEASE_RENEWAL_KEY],
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "landlord",
        action: actionTerm("implied_lease_renewal", "do", {
          verb: "renew_implied",
          object: "lease_same_terms",
          label: "전 임대차 동일 조건 묵시적 갱신",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "만료 6~2개월 전 임대인 통지 및 2개월 전 임차인 통지가 모두 없으면 전 임대차와 동일한 조건으로 묵시적 갱신된 것으로 본다.",
    },
    {
      id: "RULE-HL-6-2",
      title: "묵시적 갱신 임대차의 존속기간 2년 간주 (제6조 제2항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-6-1"],
      slots: [],
      preconditions: {
        op: "guardedFallback",
        label: "제6조 제1항 묵시적 갱신 성립 (정규 통지·연체 사실 존재 시 implied_lease_renewal 명제 우선, 미제공 시 직접 사실 보조)",
        canonicalKeys: [...IMPLIED_RENEWAL_CANONICAL_KEYS],
        disablePolicy: "anyPresentDisablesFallback",
        primary: {
          op: "judgment",
          key: IMPLIED_LEASE_RENEWAL_KEY,
          label: "제6조 제1항 묵시적 갱신 성립 명제(implied_lease_renewal)",
        },
        fallback: {
          op: "or",
          args: [
            {
              op: "judgment",
              key: IMPLIED_LEASE_RENEWAL_KEY,
              label: "제6조 제1항 묵시적 갱신 성립 명제(implied_lease_renewal)",
            },
            { op: "fact", key: "renewedByImpliedRenewal", label: "제6조 제1항에 따른 묵시적 갱신 성립" },
          ],
        },
      },
      temporalEffect: {
        kind: "durationExtension",
        amount: 2,
        unit: "years",
        label: "묵시적 갱신 임대차의 존속기간 2년 간주",
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "제1항의 경우 임대차의 존속기간은 2년으로 본다",
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "landlord",
        protectedStatus: actionTerm("implied_renewal_two_year_term", "do", {
          verb: "guarantee_term",
          object: "two_year_implied_renewal",
          label: "묵시적 갱신 2년 존속기간",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate: "제6조 제1항에 따라 묵시적으로 갱신된 임대차의 존속기간은 2년으로 본다.",
    },
    {
      id: "RULE-HL-6_2-1",
      title: "묵시적 갱신 후 임차인의 해지 통지권 (도달 후 3개월 경과 효력)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6_2-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-HL-6-2", reason: "notwithstandingClause", kind: "exclude" }],
      references: ["RULE-HL-6-1", "RULE-HL-6-2"],
      slots: [],
      coupledArticleJustification:
        "제6조의2 제1항(묵시적 갱신 임차인의 계약해지 통지권)과 제2항(도달 후 3개월 경과 효력 발생)은 단일 해지 형성권의 행사와 시간적 효력 발생 시점",
      preconditions: {
        op: "and",
        args: [
          {
            op: "guardedFallback",
            label: "제6조 제1항에 따른 묵시적 갱신 상태 (정규 통지·연체 사실 존재 시 implied_lease_renewal 명제 우선, 미제공 시 직접 사실 보조)",
            clauseId: "art6_1_implied_renewal",
            canonicalKeys: [...IMPLIED_RENEWAL_CANONICAL_KEYS],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "judgment",
              key: IMPLIED_LEASE_RENEWAL_KEY,
              label: "제6조 제1항 묵시적 갱신 성립 명제(implied_lease_renewal)",
              clauseId: "art6_1_implied_renewal_judgment",
            },
            fallback: {
              op: "or",
              args: [
                {
                  op: "judgment",
                  key: IMPLIED_LEASE_RENEWAL_KEY,
                  label: "제6조 제1항 묵시적 갱신 성립 명제(implied_lease_renewal)",
                  clauseId: "art6_1_implied_renewal_judgment",
                },
                {
                  op: "fact",
                  key: "renewedByImpliedRenewal",
                  label: "제6조 제1항에 따른 묵시적 갱신 상태",
                },
              ],
            },
          },
          {
            op: "fact",
            key: "tenantSentTerminationNotice",
            label: "임차인의 계약해지 통지 임대인 도달",
            clauseId: "termination_notice_sent",
          },
          {
            op: "temporal",
            check: {
              kind: "periodElapsed",
              fromEventKey: "terminationNoticeReceiptDate",
              amount: 3,
              unit: "months",
              excludeStartDay: true,
              adjustHoliday: false,
              inclusiveOfExpiryDay: false,
            },
            label: "임대인이 해지 통지를 받은 날부터 3개월 경과 (민법 제157·160조)",
            clauseId: "three_months_elapsed",
          },
        ],
      },
      temporalEffect: {
        kind: "afterPeriod",
        anchorEventKey: "terminationNoticeReceiptDate",
        amount: 3,
        unit: "months",
        excludeStartDay: true,
        adjustHoliday: false,
        label: "해지 통지 임대인 도달일로부터 3개월 경과 시 해지 효력 발생",
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "landlord",
        legalChange: actionTerm("terminate_renewed_lease_after_3_months", "do", {
          verb: "terminate_lease",
          object: "renewed_lease",
          qualifiers: { waitMonths: 3 },
          label: "갱신 임대차 3개월 경과 해지",
        }),
      },
      validityEffect: null,
      interpretiveCommitments: [
        {
          id: "IC-HL-6_2-CALENDAR-3M",
          statutoryPhrase: "통지를 받은 날부터 3개월이 지나면",
          formalizationChoice: "민법 제157조(초일 불산입)·제160조(역법 월 계산) 적용, 제161조 공휴일 연장 미적용",
          rationale: "90일 근사 대신 민법 일반 기간 계산 규정을 적용한 기저 형식화 선택",
          status: "settledStatutory",
        },
      ],
      koreanSummaryTemplate:
        "제6조 제1항에 따른 묵시적 갱신 시 같은 조 제2항에도 불구하고 임차인은 언제든지 해지 통지할 수 있으며, 임대인 도달 후 3개월 경과 시 효력이 발생한다.",
    },
    {
      id: "RULE-HL-6_3-1",
      title: "계약갱신요구권 (1회 한정 형성권 + 9개 한정열거 거절사유 단서)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6_3-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: "exhaustive",
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-HL-6-1", reason: "notwithstandingClause", kind: "exclude" }],
      references: ["RULE-HL-6-1", "RULE-HL-7-1"],
      slots: [SLOTS.actualResidenceArt6_3_8, SLOTS.seriousReasonArt6_3_9],
      coupledArticleJustification:
        "제6조의3 제1항(계약갱신요구권·9개 한정열거 거절사유)과 제2항(1회 행사 한도·2년 존속)은 단일 계약갱신 형성권의 요건과 행사 한도",
      preconditions: {
        op: "and",
        args: [
          {
            op: "guardedFallback",
            label: "임대차기간 만료 6~2개월 전 행사 기간 (정규 역법 일자 기준 우선, 미제공 시 잔여월수 보조)",
            canonicalKeys: ["leaseExpiryDate", "renewalDemandDate"],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "temporal",
              check: {
                kind: "withinBackwardMonthWindow",
                referenceExpiryEventKey: "leaseExpiryDate",
                eventKey: "renewalDemandDate",
                startMonthsBefore: 6,
                endMonthsBefore: 2,
              },
              label: "임대차기간 만료 6개월 전부터 2개월 전까지 기간 내 요구 (역법 역산)",
            },
            fallback: {
              op: "and",
              args: [
                { op: "cmp", key: "monthsBeforeExpiry", comparator: ">=", value: 2, label: "만료 2개월 전 이전" },
                { op: "cmp", key: "monthsBeforeExpiry", comparator: "<=", value: 6, label: "만료 6개월 전 이후" },
              ],
            },
          },
          { op: "cmp", key: "renewalUsedCount", comparator: "<", value: 1, label: "갱신요구권 미사용 (1회 한도)" },
          { op: "fact", key: "tenantDemandedRenewal", label: "임차인 계약갱신 요구 행사" },
        ],
      },
      exceptions: {
        op: "or",
        args: [
          { op: "cmp", key: "overdueRentMonths", comparator: ">=", value: 2, label: "1호: 2기 차임 연체" },
          { op: "fact", key: "fraudulentLease", label: "2호: 거짓·부정 임차" },
          { op: "fact", key: "agreedCompensation", label: "3호: 합의 상당 보상 제공" },
          { op: "fact", key: "unauthorizedSublease", label: "4호: 무단 전대" },
          { op: "fact", key: "grossNegligenceDamage", label: "5호: 고의·중과실 파손" },
          { op: "fact", key: "housingDestroyed", label: "6호: 목적물 멸실" },
          { op: "fact", key: "demolitionOrReconstruction", label: "7호: 적법 철거·재건축" },
          {
            op: "slot",
            slotId: SLOTS.actualResidenceArt6_3_8.slotId,
            label: SLOTS.actualResidenceArt6_3_8.label,
          },
          {
            op: "slot",
            slotId: SLOTS.seriousReasonArt6_3_9.slotId,
            label: SLOTS.seriousReasonArt6_3_9.label,
          },
        ],
      },
      temporalEffect: {
        kind: "withinBackwardWindow",
        referenceEventKey: "leaseExpiryDate",
        startMonthsBefore: 6,
        endMonthsBefore: 2,
        label: "임대차기간 만료 6개월 전 ~ 2개월 전 계약갱신요구 행사 기간",
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "landlord",
        legalChange: actionTerm("renew_lease_for_two_years_once", "do", {
          verb: "renew_lease",
          object: "two_year_renewal_once",
          qualifiers: { maxUses: 1, durationYears: 2 },
          label: "계약갱신요구권 1회 행사(2년 갱신)",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "제6조에도 불구하고 임차인은 만료 6~2개월 전 1회에 한해 계약갱신을 요구할 수 있으며, 임대인은 법정 1~9호 한정열거 거절사유 없이는 거절하지 못한다.",
    },
    {
      id: "RULE-HL-6_3-4",
      title: "계약갱신요구권 갱신 임대차의 해지에 관한 제6조의2 준용 (제6조의3 제4항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6_3-4"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: {
        targetRuleId: "RULE-HL-6_2-1",
        derivedRuleId: "RULE-HL-6_3-4-DERIVED",
        termSubstitutions: [
          { from: "제6조 제1항에 따른 묵시적 갱신", to: "제6조의3 제1항에 따른 계약갱신요구 갱신" },
          { from: "제6조 제2항", to: "제6조의3 제2항" },
          { from: "묵시적 갱신", to: "계약갱신요구 갱신" },
        ],
        factKeySubstitutions: [
          { from: "renewedByImpliedRenewal", to: "renewedByDemand" },
        ],
        overrideTargetSubstitutions: [
          { from: "RULE-HL-6-2", to: "RULE-HL-6_3-1" },
        ],
        excludedClauses: ["art6_1_implied_renewal_judgment"],
      },
      overrides: [],
      references: ["RULE-HL-6_3-1", "RULE-HL-6_2-1"],
      slots: [],
      preconditions: {
        op: "fact",
        key: "renewedByDemand",
        label: "제6조의3 제1항 계약갱신요구권 행사로 갱신된 임대차",
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "landlord",
        legalChange: actionTerm("invoke_art6_2_termination_mutatis_mutandis", "do", {
          verb: "invoke_mutatis_mutandis",
          object: "art6_2_termination_rule",
          label: "계약갱신요구 임대차에 제6조의2 해지 규정 준용",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "제6조의3 제1항에 따라 갱신되는 임대차의 해지에 관하여는 제6조의2를 준용한다(MutatisMutandisExpander로 파생 해지 규범 자동 전개).",
    },
    {
      id: "RULE-HL-6_3-5",
      title: "실거주 허위 거절 후 제3자 임대 시 법정 손해배상 책임 및 3중 하한 산정",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-6_3-5-6"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-6_3-1"],
      slots: [SLOTS.justCauseThirdPartyLeaseArt6_3_5],
      coupledArticleJustification:
        "제6조의3 제5항(실거주 허위 거절 후 제3자 임대 손해배상 책임)과 제6항(3중 하한 법정 산정 공식)은 단일 배상 규범의 책임 발생과 정량 산식",
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "refusedUnderActualResidence", label: "제6조의3 제1항 제8호 실거주 사유로 거절" },
          { op: "fact", key: "leasedToThirdPartyBefore2Years", label: "갱신되었을 2년 기간 만료 전 제3자 임대" },
        ],
      },
      exceptions: {
        op: "slot",
        slotId: SLOTS.justCauseThirdPartyLeaseArt6_3_5.slotId,
        label: SLOTS.justCauseThirdPartyLeaseArt6_3_5.label,
      },
      quantitativeOutputs: {
        statutoryDamagesWon: {
          label: "제6조의3 제6항 법정 손해배상액 (1·2·3호 중 최댓값)",
          unit: "KRW",
          expr: {
            op: "max",
            label: "제6조의3 제6항 3중 하한 최댓값",
            args: [
              {
                op: "mul",
                label: "1호: 거절 당시 환산월차임 3개월분",
                args: [
                  { op: "factNum", key: "monthlyConvertedRentWon", unit: "KRW", label: "거절 당시 환산월차임" },
                  { op: "const", value: 3, unit: "MONTHS", label: "3개월" },
                ],
              },
              {
                op: "mul",
                label: "2호: 제3자 임대 환산월차임 차액의 2년분",
                args: [
                  {
                    op: "max",
                    label: "환산월차임 차액(음수 0 클램프)",
                    args: [
                      { op: "const", value: 0, unit: "KRW" },
                      {
                        op: "factNum",
                        key: "thirdPartyMonthlyRentDiffWon",
                        unit: "KRW",
                        label: "제3자 임대 환산월차임 차액",
                      },
                    ],
                  },
                  { op: "const", value: 24, unit: "MONTHS", label: "2년(24개월)" },
                ],
              },
              {
                op: "max",
                label: "3호: 실제 손해액(음수 0 클램프)",
                args: [
                  { op: "const", value: 0, unit: "KRW" },
                  { op: "factNum", key: "actualDamagesWon", unit: "KRW", label: "임차인 실제 손해액" },
                ],
              },
            ],
          },
        },
      },
      effect: {
        kind: "duty",
        bearer: "landlord",
        beneficiary: "tenant",
        action: actionTerm("pay_statutory_max_three_formula_damages", "do", {
          verb: "pay_damages",
          object: "art6_3_6_statutory_damages",
          label: "실거주 허위 거절 법정 손해배상 지급",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "실거주 사유로 갱신 거절 후 2년 내 정당한 사유 없이 제3자에게 임대한 임대인은 3개월분 차임·차액 2년분·실제손해액 중 최댓값을 배상하여야 한다.",
    },
  ]);
}
