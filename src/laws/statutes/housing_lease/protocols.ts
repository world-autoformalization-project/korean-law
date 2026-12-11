/**
 * 주택임대차보호법 절차·동시성 선언적 TemporalProtocolIR (v0.3 SSOT)
 *
 * 단일 소스(`TemporalProtocolIR`)에서
 *   1) 내장 BFS 모델 체커용 `ProtocolModel` (`compileProtocolIRToModel`, Gate 4)
 *   2) TLA+ TLC 정형 명세 `tla/generated/*.{tla,cfg}` (`projectToTlaPlus`, Gate 6/7)
 * 를 동시에 생성하여 TS ↔ TLA+ 드리프트 0%를 보장한다.
 */

import {
  compileProtocolIRToModel,
  type ProtocolModel,
  type TemporalProtocolIR,
} from "../../../domain/index.ts";

function buildOpposingPowerProtocolIR(
  mode: "current_law" | "amendment_immediate",
): TemporalProtocolIR {
  const isImmediate = mode === "amendment_immediate";
  return Object.freeze<TemporalProtocolIR>({
    moduleName: isImmediate ? "HousingLeaseAmendment" : "HousingLeaseProtocol",
    description: isImmediate
      ? "개정안: 인도·전입신고 접수 시점 즉시 대항력이 발생하여 사후 당일 근저당 경합 취약점이 해소되는지 검증"
      : "현행법: 인도·전입신고 익일 0시 대항력 발생과 당일 사후 근저당 설정 간 전세사기 Race Condition 탐색",
    sourceRuleIds: ["RULE-HL-3-1"],
    expectedOutcome: isImmediate ? "MUST_PASS" : "MUST_VIOLATE_INVARIANT",
    ...(isImmediate ? {} : { expectedViolatedInvariant: "NoJeonseFraudRace" }),
    variables: [
      { name: "day", kind: "intRange", min: 1, max: 3, initial: 1, comment: "현재 일자 (1..3)" },
      { name: "tenantRegisteredDay", kind: "intRange", min: -1, max: 3, initial: -1, comment: "임차인 인도+전입신고 완료일 (-1 = 미완료)" },
      { name: "mortgageDay", kind: "intRange", min: -1, max: 3, initial: -1, comment: "임대인 근저당 설정일 (-1 = 미설정)" },
      { name: "opposingActive", kind: "bool", initial: false, comment: "대항력 활성화 여부" },
      { name: "mortgageAfterTenant", kind: "bool", initial: false, comment: "임차인 전입신고 이후 근저당 설정 여부" },
      { name: "mortgageSenior", kind: "bool", initial: false, comment: "근저당이 임차인 대항력보다 선순위인지 여부" },
      { name: "done", kind: "bool", initial: false, comment: "시뮬레이션 종료 여부" },
    ],
    terminalCondition: { op: "var", name: "done" },
    transitions: [
      {
        name: isImmediate ? "TenantMoveInAndRegisterImmediate" : "TenantMoveInAndRegister",
        comment: isImmediate
          ? "개정안: 임차인 인도 + 전입신고 접수 시점 즉시 대항력 활성화"
          : "현행법: 임차인 인도 + 전입신고 완료 (대항력은 익일 0시 day+1 활성화)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            {
              op: "cmp",
              comparator: "=",
              left: { op: "var", name: "tenantRegisteredDay" },
              right: { op: "const", value: -1 },
            },
          ],
        },
        updates: isImmediate
          ? {
              tenantRegisteredDay: { op: "var", name: "day" },
              opposingActive: { op: "const", value: true },
            }
          : {
              tenantRegisteredDay: { op: "var", name: "day" },
            },
      },
      {
        name: "LandlordRegisterMortgage",
        comment: "임대인 근저당권 설정등기 완료 (당일 즉시 효력 발생)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            {
              op: "cmp",
              comparator: "=",
              left: { op: "var", name: "mortgageDay" },
              right: { op: "const", value: -1 },
            },
          ],
        },
        updates: {
          mortgageDay: { op: "var", name: "day" },
          mortgageAfterTenant: {
            op: "cmp",
            comparator: "#",
            left: { op: "var", name: "tenantRegisteredDay" },
            right: { op: "const", value: -1 },
          },
          mortgageSenior: { op: "not", arg: { op: "var", name: "opposingActive" } },
        },
      },
      {
        name: "AdvanceDay",
        comment: isImmediate ? "익일 경과" : "익일 0시 도래 (전입신고 익일 대항력 활성화)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            {
              op: "cmp",
              comparator: "<",
              left: { op: "var", name: "day" },
              right: { op: "const", value: 3 },
            },
          ],
        },
        updates: isImmediate
          ? {
              day: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
            }
          : {
              day: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
              opposingActive: {
                op: "or",
                args: [
                  { op: "var", name: "opposingActive" },
                  {
                    op: "and",
                    args: [
                      {
                        op: "cmp",
                        comparator: "#",
                        left: { op: "var", name: "tenantRegisteredDay" },
                        right: { op: "const", value: -1 },
                      },
                      {
                        op: "cmp",
                        comparator: ">=",
                        left: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
                        right: {
                          op: "add",
                          left: { op: "var", name: "tenantRegisteredDay" },
                          right: { op: "const", value: 1 },
                        },
                      },
                    ],
                  },
                ],
              },
            },
      },
      {
        name: "Finish",
        comment: "시뮬레이션 종료",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            {
              op: "cmp",
              comparator: "=",
              left: { op: "var", name: "day" },
              right: { op: "const", value: 3 },
            },
          ],
        },
        updates: {
          done: { op: "const", value: true },
        },
      },
    ],
    invariants: [
      {
        name: "NoJeonseFraudRace",
        description:
          "임차인이 잔금·인도·전입신고를 완료한 '이후'에 설정된 근저당은 임차인 대항력보다 선순위가 되어서는 안 된다.",
        expr: {
          op: "not",
          arg: {
            op: "and",
            args: [
              { op: "var", name: "mortgageAfterTenant" },
              { op: "var", name: "mortgageSenior" },
            ],
          },
        },
      },
    ],
  });
}

function buildAmendmentSequenceProtocolIR(
  mode: "post_completion_safety" | "partial_filing_gap",
): TemporalProtocolIR {
  const isGapCheck = mode === "partial_filing_gap";
  return Object.freeze<TemporalProtocolIR>({
    moduleName: isGapCheck ? "HousingLeaseAmendmentPartialFiling" : "HousingLeaseAmendment",
    description: isGapCheck
      ? "개정안 잔존 리스크 검증: 전입신고 선행 접수 후 주택 인도 완료 전 공백기에 설정된 근저당은 여전히 선순위가 되는지 탐색"
      : "개정안(비동어반복): 주택 인도와 전입신고 접수 시점·순번(day, seq)을 분리 모델링하여 양 요건 완료 이후 당일 설정 근저당이 선순위가 될 수 없음을 검증",
    sourceRuleIds: ["RULE-HL-3-1"],
    expectedOutcome: isGapCheck ? "MUST_VIOLATE_INVARIANT" : "MUST_PASS",
    ...(isGapCheck ? { expectedViolatedInvariant: "NoGapBeforeDeliveryRace" } : {}),
    variables: [
      { name: "day", kind: "intRange", min: 1, max: 2, initial: 1, comment: "현재 일자 (1..2)" },
      { name: "seq", kind: "intRange", min: 0, max: 3, initial: 0, comment: "단조 증가 법률행위 접수 순번 (0..3)" },
      { name: "deliverySeq", kind: "intRange", min: -1, max: 3, initial: -1, comment: "주택 인도 완료 순번 (-1 = 미완료)" },
      { name: "regSeq", kind: "intRange", min: -1, max: 3, initial: -1, comment: "전입신고 접수 순번 (-1 = 미접수)" },
      { name: "opposingEffDay", kind: "intRange", min: -1, max: 2, initial: -1, comment: "인도+전입 모두 완료되어 대항력이 발생한 일자 (-1 = 미발생)" },
      { name: "opposingEffSeq", kind: "intRange", min: -1, max: 3, initial: -1, comment: "인도+전입 모두 완료되어 대항력이 발생한 순번 (-1 = 미발생)" },
      { name: "mortgageEffDay", kind: "intRange", min: -1, max: 2, initial: -1, comment: "근저당권 설정등기 효력 발생 일자 (-1 = 미설정)" },
      { name: "mortgageEffSeq", kind: "intRange", min: -1, max: 3, initial: -1, comment: "근저당권 설정등기 접수 순번 (-1 = 미설정)" },
      { name: "mortgageFiledAfterCompletion", kind: "bool", initial: false, comment: "인도+전입 모두 완료된 이후 근저당이 접수되었는지 여부" },
      { name: "done", kind: "bool", initial: false, comment: "시뮬레이션 종료 여부" },
    ],
    terminalCondition: { op: "var", name: "done" },
    transitions: [
      {
        name: "TenantTakeDelivery",
        comment: "임차인 주택 인도 완료 (전입신고가 이미 접수된 경우 이 시점에 대항력 발생)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "deliverySeq" }, right: { op: "const", value: -1 } },
            { op: "cmp", comparator: "<", left: { op: "var", name: "seq" }, right: { op: "const", value: 3 } },
          ],
        },
        updates: {
          deliverySeq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          seq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          opposingEffDay: {
            op: "if",
            cond: { op: "cmp", comparator: "#", left: { op: "var", name: "regSeq" }, right: { op: "const", value: -1 } },
            thenExpr: { op: "var", name: "day" },
            elseExpr: { op: "var", name: "opposingEffDay" },
          },
          opposingEffSeq: {
            op: "if",
            cond: { op: "cmp", comparator: "#", left: { op: "var", name: "regSeq" }, right: { op: "const", value: -1 } },
            thenExpr: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
            elseExpr: { op: "var", name: "opposingEffSeq" },
          },
        },
      },
      {
        name: "TenantFileRegistration",
        comment: "임차인 전입신고 접수 (주택 인도가 이미 완료된 경우 이 시점에 대항력 발생)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "regSeq" }, right: { op: "const", value: -1 } },
            { op: "cmp", comparator: "<", left: { op: "var", name: "seq" }, right: { op: "const", value: 3 } },
          ],
        },
        updates: {
          regSeq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          seq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          opposingEffDay: {
            op: "if",
            cond: { op: "cmp", comparator: "#", left: { op: "var", name: "deliverySeq" }, right: { op: "const", value: -1 } },
            thenExpr: { op: "var", name: "day" },
            elseExpr: { op: "var", name: "opposingEffDay" },
          },
          opposingEffSeq: {
            op: "if",
            cond: { op: "cmp", comparator: "#", left: { op: "var", name: "deliverySeq" }, right: { op: "const", value: -1 } },
            thenExpr: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
            elseExpr: { op: "var", name: "opposingEffSeq" },
          },
        },
      },
      {
        name: "LandlordRegisterMortgage",
        comment: "임대인 근저당권 설정등기 접수 (접수 일자·순번 기록 — 우선순위는 타임스탬프 비교로 독립 판정)",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "mortgageEffSeq" }, right: { op: "const", value: -1 } },
            { op: "cmp", comparator: "<", left: { op: "var", name: "seq" }, right: { op: "const", value: 3 } },
          ],
        },
        updates: {
          mortgageEffDay: { op: "var", name: "day" },
          mortgageEffSeq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          seq: { op: "add", left: { op: "var", name: "seq" }, right: { op: "const", value: 1 } },
          mortgageFiledAfterCompletion: {
            op: "cmp",
            comparator: "#",
            left: { op: "var", name: "opposingEffSeq" },
            right: { op: "const", value: -1 },
          },
        },
      },
      {
        name: "AdvanceDay",
        comment: "익일 경과",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "<", left: { op: "var", name: "day" }, right: { op: "const", value: 2 } },
          ],
        },
        updates: {
          day: { op: "add", left: { op: "var", name: "day" }, right: { op: "const", value: 1 } },
        },
      },
      {
        name: "Finish",
        comment: "시뮬레이션 종료",
        guard: {
          op: "and",
          args: [
            { op: "not", arg: { op: "var", name: "done" } },
            { op: "cmp", comparator: "=", left: { op: "var", name: "day" }, right: { op: "const", value: 2 } },
          ],
        },
        updates: {
          done: { op: "const", value: true },
        },
      },
    ],
    invariants: isGapCheck
      ? [
          {
            name: "NoGapBeforeDeliveryRace",
            description:
              "잔존 취약점: 전입신고를 먼저 마쳤더라도 주택 인도가 완료되기 전에 근저당이 설정되면 근저당이 여전히 선순위가 된다.",
            expr: {
              op: "not",
              arg: {
                op: "and",
                args: [
                  { op: "cmp", comparator: "#", left: { op: "var", name: "regSeq" }, right: { op: "const", value: -1 } },
                  { op: "cmp", comparator: "#", left: { op: "var", name: "mortgageEffSeq" }, right: { op: "const", value: -1 } },
                  { op: "cmp", comparator: ">", left: { op: "var", name: "mortgageEffSeq" }, right: { op: "var", name: "regSeq" } },
                  {
                    op: "or",
                    args: [
                      { op: "cmp", comparator: "=", left: { op: "var", name: "deliverySeq" }, right: { op: "const", value: -1 } },
                      { op: "cmp", comparator: "<", left: { op: "var", name: "mortgageEffSeq" }, right: { op: "var", name: "deliverySeq" } },
                    ],
                  },
                ],
              },
            },
          },
        ]
      : [
          {
            name: "NoJeonseFraudRace",
            description:
              "인도와 전입신고가 모두 완료된 이후에 접수된 근저당은 (day, seq) 타임스탬프 비교상 대항력보다 선순위 또는 동순위가 될 수 없다.",
            expr: {
              op: "not",
              arg: {
                op: "and",
                args: [
                  { op: "var", name: "mortgageFiledAfterCompletion" },
                  {
                    op: "or",
                    args: [
                      { op: "cmp", comparator: "<", left: { op: "var", name: "mortgageEffDay" }, right: { op: "var", name: "opposingEffDay" } },
                      {
                        op: "and",
                        args: [
                          { op: "cmp", comparator: "=", left: { op: "var", name: "mortgageEffDay" }, right: { op: "var", name: "opposingEffDay" } },
                          { op: "cmp", comparator: "<=", left: { op: "var", name: "mortgageEffSeq" }, right: { op: "var", name: "opposingEffSeq" } },
                        ],
                      },
                    ],
                  },
                ],
              },
            },
          },
        ],
  });
}

export const currentLawRaceProtocolIR: TemporalProtocolIR = buildOpposingPowerProtocolIR("current_law");
export const amendedLawRaceProtocolIR: TemporalProtocolIR =
  buildAmendmentSequenceProtocolIR("post_completion_safety");
export const amendedLawPartialFilingGapIR: TemporalProtocolIR =
  buildAmendmentSequenceProtocolIR("partial_filing_gap");

export const renewalLifecycleProtocolIR: TemporalProtocolIR = Object.freeze<TemporalProtocolIR>({
  moduleName: "HousingLeaseRenewalLifecycle",
  description:
    "제6조·제6조의2·제6조의3 계약갱신요구권 1회 제한, 묵시적 갱신/갱신요구 후 3개월 해지 효력 발생 및 절차 교착 부재 검증",
  sourceRuleIds: ["RULE-HL-6-1", "RULE-HL-6-2", "RULE-HL-6_2-1", "RULE-HL-6_3-1", "RULE-HL-6_3-4"],
  expectedOutcome: "MUST_PASS",
  variables: [
    {
      name: "phase",
      kind: "enum",
      values: [
        "initial_term",
        "notice_window_6_to_2m",
        "renewed_implied",
        "renewed_demanded",
        "termination_pending",
        "terminated",
      ],
      initial: "initial_term",
      comment: "임대차 절차 단계",
    },
    {
      name: "renewalUsedCount",
      kind: "intRange",
      min: 0,
      max: 1,
      initial: 0,
      comment: "제6조의3 계약갱신요구권 사용 횟수 (최대 1회)",
    },
    {
      name: "monthsSinceTerminationNotice",
      kind: "intRange",
      min: 0,
      max: 3,
      initial: 0,
      comment: "제6조의2 해지 통지 후 경과 월수 (0..3)",
    },
  ],
  terminalCondition: {
    op: "cmp",
    comparator: "=",
    left: { op: "var", name: "phase" },
    right: { op: "const", value: "terminated" },
  },
  transitions: [
    {
      name: "EnterNoticeWindow",
      comment: "만료 6개월 전 ~ 2개월 전 통지 구간 진입",
      guard: {
        op: "cmp",
        comparator: "=",
        left: { op: "var", name: "phase" },
        right: { op: "const", value: "initial_term" },
      },
      updates: { phase: { op: "const", value: "notice_window_6_to_2m" } },
    },
    {
      name: "ImpliedRenewal",
      comment: "제6조 제1항: 쌍방 통지 없음 -> 묵시적 갱신",
      guard: {
        op: "cmp",
        comparator: "=",
        left: { op: "var", name: "phase" },
        right: { op: "const", value: "notice_window_6_to_2m" },
      },
      updates: { phase: { op: "const", value: "renewed_implied" } },
    },
    {
      name: "LandlordRefusesWithoutDemand",
      comment: "임차인 갱신요구 미행사 상태에서 임대인 갱신거절 -> 기간 만료 종료",
      guard: {
        op: "cmp",
        comparator: "=",
        left: { op: "var", name: "phase" },
        right: { op: "const", value: "notice_window_6_to_2m" },
      },
      updates: { phase: { op: "const", value: "terminated" } },
    },
    {
      name: "TenantExercisesRenewalRight",
      comment: "제6조의3 제1·2항: 임차인 계약갱신요구권 행사 (1회 한도)",
      guard: {
        op: "and",
        args: [
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "notice_window_6_to_2m" },
          },
          {
            op: "cmp",
            comparator: "<",
            left: { op: "var", name: "renewalUsedCount" },
            right: { op: "const", value: 1 },
          },
        ],
      },
      updates: {
        phase: { op: "const", value: "renewed_demanded" },
        renewalUsedCount: {
          op: "add",
          left: { op: "var", name: "renewalUsedCount" },
          right: { op: "const", value: 1 },
        },
      },
    },
    {
      name: "TenantSendsTerminationNotice",
      comment: "제6조의2 / 제6조의3 제4항 준용: 갱신 임대차 임차인 해지 통지",
      guard: {
        op: "or",
        args: [
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "renewed_implied" },
          },
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "renewed_demanded" },
          },
        ],
      },
      updates: {
        phase: { op: "const", value: "termination_pending" },
        monthsSinceTerminationNotice: { op: "const", value: 0 },
      },
    },
    {
      name: "RenewedTermExpiresNormally",
      comment: "갱신된 2년 존속기간 정상 만료",
      guard: {
        op: "or",
        args: [
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "renewed_implied" },
          },
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "renewed_demanded" },
          },
        ],
      },
      updates: { phase: { op: "const", value: "terminated" } },
    },
    {
      name: "WaitOneMonth",
      comment: "제6조의2 제2항: 해지 통지 도달 후 1개월 경과 (최대 3개월 대기)",
      guard: {
        op: "and",
        args: [
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "termination_pending" },
          },
          {
            op: "cmp",
            comparator: "<",
            left: { op: "var", name: "monthsSinceTerminationNotice" },
            right: { op: "const", value: 3 },
          },
        ],
      },
      updates: {
        monthsSinceTerminationNotice: {
          op: "add",
          left: { op: "var", name: "monthsSinceTerminationNotice" },
          right: { op: "const", value: 1 },
        },
      },
    },
    {
      name: "TerminationTakesEffectAfter3Months",
      comment: "제6조의2 제2항: 3개월 경과 시 해지 효력 발생",
      guard: {
        op: "and",
        args: [
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "phase" },
            right: { op: "const", value: "termination_pending" },
          },
          {
            op: "cmp",
            comparator: "=",
            left: { op: "var", name: "monthsSinceTerminationNotice" },
            right: { op: "const", value: 3 },
          },
        ],
      },
      updates: { phase: { op: "const", value: "terminated" } },
    },
  ],
  invariants: [
    {
      name: "RenewalUsedAtMostOnce",
      description: "제6조의3 제2항: 계약갱신요구권 행사 횟수는 1회를 초과할 수 없다.",
      expr: {
        op: "cmp",
        comparator: "<=",
        left: { op: "var", name: "renewalUsedCount" },
        right: { op: "const", value: 1 },
      },
    },
    {
      name: "TerminationWaitBounded",
      description: "제6조의2 제2항: 해지 통지 대기 기간은 3개월을 넘기지 않고 종결 가능해야 한다.",
      expr: {
        op: "cmp",
        comparator: "<=",
        left: { op: "var", name: "monthsSinceTerminationNotice" },
        right: { op: "const", value: 3 },
      },
    },
  ],
});

export const housingLeaseDeclarativeProtocols: ReadonlyArray<TemporalProtocolIR> = Object.freeze([
  currentLawRaceProtocolIR,
  amendedLawRaceProtocolIR,
  amendedLawPartialFilingGapIR,
  renewalLifecycleProtocolIR,
]);

export const currentLawRaceProtocol = compileProtocolIRToModel(currentLawRaceProtocolIR);
export const amendedLawRaceProtocol = compileProtocolIRToModel(amendedLawRaceProtocolIR);
export const amendedLawPartialFilingGapProtocol = compileProtocolIRToModel(amendedLawPartialFilingGapIR);
export const renewalLifecycleProtocol = compileProtocolIRToModel(renewalLifecycleProtocolIR);

export const housingLeaseProtocols: ReadonlyArray<ProtocolModel<any>> = Object.freeze([
  currentLawRaceProtocol,
  amendedLawRaceProtocol,
  amendedLawPartialFilingGapProtocol,
  renewalLifecycleProtocol,
]);
