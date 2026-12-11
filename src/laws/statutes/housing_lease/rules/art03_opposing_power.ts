/**
 * 주택임대차보호법 제3조(대항력), 제3조의2(보증금의 회수), 제3조의3(임차권등기명령)
 * v0.4:
 *  - 문제 1 수정: 제3조 제1항(`RULE-HL-3-1`)에서 민법 제618조(`RULE-CIVIL-618`) 억제 override 제거 (누적 적용)
 *  - 문제 2 수정: 제3조의3 제5항을 본문(`RULE-HL-3_3-5-ACQUIRE`, 신규 취득)과 단서(`RULE-HL-3_3-5-PRESERVE`, 기존 유지)로 분리
 *  - 문제 7 수정: 제3조의3 제1·2항을 임차인 절차적 신청권(`RULE-HL-3_3-1-APPLY`)과 법원 발령 권한(`RULE-HL-3_3-1-ORDER`)으로 분리
 *  - 문제 4 수정: 일반 권리·의무·권능 규범의 `validityEffect`를 `null`(타 법령 효력 불간섭)로 정정
 */

import {
  actionTerm,
  institutionalFactKey,
  type SourceSpan,
  type StatutoryRule,
} from "../../../../domain/index.ts";

export const HL_JUDGMENT_OPPOSING_POWER = institutionalFactKey("opposing_power", ["tenant", "house"]);
export const HL_JUDGMENT_PRIORITY_QUALIFICATION = institutionalFactKey(
  "priority_repayment_qualification",
  ["tenant", "house"],
);
export const HL_JUDGMENT_SUPER_PRIORITY_ELIGIBLE = institutionalFactKey(
  "super_priority_eligible",
  ["tenant", "house"],
);

export function buildArt03OpposingPowerRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-3-1",
      title: "대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-3-1"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-CIVIL-618"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "housingDelivered", label: "주택 인도 완료" },
          { op: "fact", key: "residentRegistrationFiled", label: "전입신고 완료 (주민등록 간주)" },
          {
            op: "temporal",
            check: {
              kind: "nextDayZeroHourReached",
              requiredEventKeys: ["housingDeliveryDate", "residentRegistrationDate"],
            },
            label: "주택 인도일·전입신고일 중 늦은 날의 익일 0시 도래 (제3조 제1항)",
          },
        ],
      },
      temporalEffect: {
        kind: "nextDayZeroHour",
        anchorEventKeys: ["housingDeliveryDate", "residentRegistrationDate"],
        label: "주택 인도·전입신고 완료 익일 0시부터 제3자 대항력 발생 (민법 제161조 미적용)",
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "전입신고를 한 때에 주민등록이 된 것으로 본다",
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "thirdParty",
        protectedStatus: actionTerm("opposing_power_against_third_party", "do", {
          verb: "assert_opposing_power",
          object: "leasehold_against_third_party",
          label: "제3자에 대한 임차권 대항력",
        }),
      },
      conclusions: [HL_JUDGMENT_OPPOSING_POWER],
      validityEffect: { kind: "relativeValid", interPartesValid: true, opposableToThirdParty: true },
      interpretiveCommitments: [
        {
          id: "IC-HL-3-1-NEXT-DAY-ZERO",
          statutoryPhrase: "그 다음 날부터 제삼자에 대하여 효력이 생긴다",
          formalizationChoice: "주택 인도일과 전입신고일 중 늦은 날의 익일 0시 효력 발생(민법 제161조 공휴일 연장 미적용)",
          rationale: "대항력 발생 시점을 일자 경계(익일 0시)로 확정하여 당일 설정 담보물권과의 시간 경합을 모델링하기 위한 기저 형식화 선택",
          status: "settledStatutory",
        },
      ],
      koreanSummaryTemplate:
        "주택 인도와 전입신고(주민등록 간주)를 마친 그 다음 날 0시부터 등기 없이도 제3자에 대한 대항력이 생긴다(민법 제618조 임대차 성립과 누적 적용).",
    },
    {
      id: "RULE-HL-3-4",
      title: "양수인의 임대인 지위 당연 승계 (간주)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-3-4"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3-1"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          {
            op: "guardedFallback",
            canonicalKeys: [
              "housingDelivered",
              "residentRegistrationFiled",
              "housingDeliveryDate",
              "residentRegistrationDate",
              "leaseholdRegistrationCompleted",
            ],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "judgment",
              key: HL_JUDGMENT_OPPOSING_POWER,
              label: "임차권 대항력 구비 (법정 제도적 사실 — 제3조·제3조의3·민법 제621조 등 경로 무관)",
            },
            fallback: {
              op: "or",
              args: [
                {
                  op: "judgment",
                  key: HL_JUDGMENT_OPPOSING_POWER,
                  label: "임차권 대항력 구비 (직접 지정 명제 또는 타 법령 경로)",
                },
                { op: "fact", key: "hasOpposingPower", label: "대항력 구비" },
              ],
            },
            label: "임차권 대항력 구비 (정규 대항요건 입력 존재 시 거친 불리언 우회 차단)",
          },
          { op: "fact", key: "ownershipTransferred", label: "임차주택 양도" },
        ],
      },
      epistemicDevice: {
        kind: "legalFiction",
        statement: "임차주택의 양수인은 임대인의 지위를 승계한 것으로 본다",
      },
      effect: {
        kind: "duty",
        bearer: "transferee",
        beneficiary: "tenant",
        action: actionTerm("assume_landlord_position_and_return_deposit", "do", {
          verb: "assume_and_return",
          object: "landlord_position_and_deposit",
          label: "임대인 지위 승계 및 보증금 반환",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "대항력 있는 임차주택의 양수인은 임대인의 지위를 승계한 것으로 간주된다(반증 불가).",
    },
    {
      id: "RULE-HL-3_2-2",
      title: "확정일자부 우선변제권",
      rank: "statute",
      normCategory: "conduct",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_2-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3-1"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          {
            op: "guardedFallback",
            canonicalKeys: [
              "housingDelivered",
              "residentRegistrationFiled",
              "housingDeliveryDate",
              "residentRegistrationDate",
              "leaseholdRegistrationCompleted",
            ],
            disablePolicy: "anyPresentDisablesFallback",
            primary: {
              op: "judgment",
              key: HL_JUDGMENT_OPPOSING_POWER,
              label: "임차권 대항력 구비 (법정 제도적 사실 — 제3조·제3조의3·민법 제621조 등 경로 무관)",
            },
            fallback: {
              op: "or",
              args: [
                {
                  op: "judgment",
                  key: HL_JUDGMENT_OPPOSING_POWER,
                  label: "임차권 대항력 구비 (직접 지정 명제 또는 타 법령 경로)",
                },
                { op: "fact", key: "hasOpposingPower", label: "제3조 제1항 대항요건 구비" },
              ],
            },
            label: "제3조 제1항 대항요건 구비 (정규 대항요건 입력 존재 시 거친 불리언 우회 차단)",
          },
          { op: "fact", key: "hasFixedDate", label: "임대차계약증서 확정일자 구비" },
          { op: "fact", key: "auctionOrPublicSale", label: "경매 또는 공매 개시" },
        ],
      },
      effect: {
        kind: "claim",
        holder: "tenant",
        counterparty: "auctionCourt",
        action: actionTerm("priority_deposit_repayment_over_junior_creditors", "do", {
          verb: "repay_priority",
          object: "lease_deposit",
          label: "후순위권리자 우선 보증금 변제",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "대항요건과 확정일자를 갖춘 임차인은 경매·공매 시 후순위권리자보다 우선하여 보증금을 변제받을 권리가 있다.",
    },
    {
      id: "RULE-HL-3_3-1-APPLY",
      title: "임차인의 임차권등기명령 신청권 (절차 개시 권능 · 소명 기준)",
      rank: "statute",
      normCategory: "competence",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3-1", "RULE-HL-3_2-2"],
      slots: [],
      coupledArticleJustification:
        "제3조의3 제1항(임차인의 신청권)과 제2항(신청 이유·원인사실 소명 요건)은 단일 절차적 신청 권능의 불가분 요건",
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseEnded", label: "임대차 종료" },
          { op: "fact", key: "depositUnreturned", label: "보증금 미반환" },
          {
            op: "fact",
            key: "causePrimaFacieShown",
            requiredProofStandard: "primaFacie",
            burdenOfProof: {
              bearer: "tenant",
              role: "constitutive",
              standard: "primaFacie",
              legalBasis: "주택임대차보호법 제3조의3 제2항",
            },
            label: "신청 이유 및 원인 사실 소명 (PrimaFacie)",
          },
        ],
      },
      epistemicDevice: {
        kind: "primaFacieProof",
        statement: "신청의 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다",
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "court",
        legalChange: actionTerm("initiate_leasehold_registration_proceeding", "do", {
          verb: "apply_order",
          object: "leasehold_registration_proceeding",
          label: "임차권등기명령 절차 개시 신청",
        }),
      },
      validityEffect: null,
      koreanSummaryTemplate:
        "임대차 종료 후 보증금을 반환받지 못한 임차인은 신청 이유와 원인 사실을 소명하여 관할 법원에 임차권등기명령 절차를 개시·신청할 수 있다.",
    },
    {
      id: "RULE-HL-3_3-1-ORDER",
      title: "관할 법원의 임차권등기명령 발령 권한 (제3조의3 제1·2항)",
      rank: "statute",
      normCategory: "competence",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-1-2"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3_3-1-APPLY"],
      slots: [],
      coupledArticleJustification:
        "제3조의3 제1·2항에 따른 임차인의 적법한 신청과 소명 확인 시 관할 법원이 가지는 재판·발령 권한을 임차인의 신청권과 분리 모델링",
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseholdRegApplicationFiled", label: "임차인의 임차권등기명령 신청 접수" },
          {
            op: "fact",
            key: "causePrimaFacieShown",
            requiredProofStandard: "primaFacie",
            burdenOfProof: {
              bearer: "tenant",
              role: "constitutive",
              standard: "primaFacie",
              legalBasis: "주택임대차보호법 제3조의3 제2항",
            },
            label: "신청 이유 및 원인 사실 소명 확인 (PrimaFacie)",
          },
        ],
      },
      epistemicDevice: {
        kind: "primaFacieProof",
        statement: "신청의 이유와 임차권등기의 원인이 된 사실이 소명된 경우 법원이 임차권등기명령을 발령한다",
      },
      effect: {
        kind: "power",
        holder: "court",
        subject: "landlord",
        legalChange: actionTerm("issue_leasehold_registration_order", "do", {
          verb: "issue_order",
          object: "leasehold_registration",
          label: "임차권등기명령 발령",
        }),
      },
      proponentParty: "tenant",
      validityEffect: null,
      koreanSummaryTemplate:
        "임차인의 적법한 신청과 원인 사실의 소명이 있는 경우 관할 법원은 임대인에 대하여 임차권등기명령을 발령할 권한을 가진다.",
    },
    {
      id: "RULE-HL-3_3-5-ACQUIRE",
      title: "임차권등기 완료에 따른 대항력·우선변제권 신규 취득 (제3조의3 제5항 본문)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-5"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3_3-1-ORDER", "RULE-HL-3-1", "RULE-HL-3_2-2"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseholdRegistrationCompleted", label: "임차권등기명령 집행에 따른 임차권등기 완료" },
          {
            op: "not",
            arg: {
              op: "fact",
              key: "isPriorRegisteredTenant",
              label: "임차권등기 이전 대항력·우선변제권 기취득 여부",
            },
          },
        ],
      },
      exceptions: {
        op: "fact",
        key: "subsequentToLeaseholdRegOrder",
        label: "임차권등기 완료 이후 해당 주택을 임차한 후속 임차인",
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "thirdParty",
        protectedStatus: actionTerm("acquire_opposing_and_priority_via_registration", "do", {
          verb: "acquire_rights",
          object: "opposing_and_priority_power",
          label: "임차권등기 완료에 따른 대항력·우선변제권 신규 취득",
        }),
      },
      conclusions: [HL_JUDGMENT_OPPOSING_POWER, HL_JUDGMENT_PRIORITY_QUALIFICATION],
      validityEffect: { kind: "relativeValid", interPartesValid: true, opposableToThirdParty: true },
      koreanSummaryTemplate:
        "기존에 대항력이나 우선변제권이 없었던 임차인도 임차권등기명령 집행에 따른 임차권등기를 마치면 대항력과 우선변제권을 새로이 취득한다.",
    },
    {
      id: "RULE-HL-3_3-5-PRESERVE",
      title: "임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항 단서)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-5"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3_3-1-ORDER", "RULE-HL-3-1", "RULE-HL-3_2-2"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseholdRegistrationCompleted", label: "임차권등기명령 집행 완료" },
          { op: "fact", key: "isPriorRegisteredTenant", label: "임차권등기 이전 이미 대항력·우선변제권을 취득한 임차인" },
        ],
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "thirdParty",
        protectedStatus: actionTerm("preserve_opposing_and_priority_after_move_out", "do", {
          verb: "preserve_rights",
          object: "opposing_and_priority_power",
          label: "퇴거 후 기존 대항력·우선변제권 유지",
        }),
      },
      conclusions: [HL_JUDGMENT_OPPOSING_POWER, HL_JUDGMENT_PRIORITY_QUALIFICATION],
      validityEffect: null,
      koreanSummaryTemplate:
        "임차권등기 이전에 이미 대항력이나 우선변제권을 취득한 임차인은 등기 완료 후 퇴거하여 대항요건을 상실하더라도 이미 취득한 대항력과 우선변제권을 상실하지 아니한다.",
    },
    {
      id: "RULE-HL-3_3-6",
      title: "임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)",
      rank: "statute",
      normCategory: "constitutive",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-6"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-HL-8-1", reason: "lexSpecialis", kind: "exclude" }],
      references: ["RULE-HL-3_3-5-ACQUIRE", "RULE-HL-3_3-5-PRESERVE", "RULE-HL-8-1"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseholdRegistrationCompleted", label: "임차권등기명령 집행 완료 주택" },
          { op: "fact", key: "subsequentToLeaseholdRegOrder", label: "임차권등기 완료 이후 임차한 후속 임차인" },
        ],
      },
      effect: {
        kind: "noRight",
        bearer: "tenant",
        counterparty: "auctionCourt",
        action: actionTerm("super_priority_deposit_repayment", "do", {
          verb: "claim_super_priority",
          object: "protected_deposit_amount",
          label: "제8조 소액임차인 최우선변제",
        }),
      },
      rebuts: [HL_JUDGMENT_SUPER_PRIORITY_ELIGIBLE],
      validityEffect: null,
      koreanSummaryTemplate:
        "임차권등기명령 집행에 따른 임차권등기가 끝난 주택을 그 이후에 임차한 후속 임차인은 제8조에 따른 최우선변제를 받을 권리가 없다.",
    },
  ]);
}
