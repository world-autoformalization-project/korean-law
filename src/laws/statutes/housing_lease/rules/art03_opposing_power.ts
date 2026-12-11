/**
 * 주택임대차보호법 제3조(대항력), 제3조의2(보증금의 회수), 제3조의3(임차권등기명령)
 * v0.3:
 *  - 제3조 제1항: 수동 플래그 `nextDayZeroHourReached` 제거 -> `temporal` + `TemporalEffect(nextDayZeroHour)`
 *  - 제3조의3 제5항(`RULE-HL-3_3-5`, 기존 임차인 대항력 유지) vs 제6항(`RULE-HL-3_3-6`, 후속 임차인 제8조 배제) 1항=1원자규범 분리
 *  - 모든 호펠드 효과에 구조화된 `ActionTerm` 적용
 */

import { actionTerm, type SourceSpan, type StatutoryRule } from "../../../../domain/index.ts";

export function buildArt03OpposingPowerRules(
  span: (sourceRecordId: string) => SourceSpan,
): ReadonlyArray<StatutoryRule> {
  return Object.freeze([
    {
      id: "RULE-HL-3-1",
      title: "대항력 취득 (인도 + 전입신고 → 익일 0시 제3자 효력)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-3-1"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-CIVIL-618", reason: "lexSpecialis" }],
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
        "주택 인도와 전입신고(주민등록 간주)를 마친 그 다음 날 0시부터 등기 없이도 제3자에 대한 대항력이 생긴다.",
    },
    {
      id: "RULE-HL-3-4",
      title: "양수인의 임대인 지위 당연 승계 (간주)",
      rank: "statute",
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
          { op: "fact", key: "hasOpposingPower", label: "대항력 구비" },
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
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "대항력 있는 임차주택의 양수인은 임대인의 지위를 승계한 것으로 간주된다(반증 불가).",
    },
    {
      id: "RULE-HL-3_2-2",
      title: "확정일자부 우선변제권",
      rank: "statute",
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
          { op: "fact", key: "hasOpposingPower", label: "제3조 제1항 대항요건 구비" },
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
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "대항요건과 확정일자를 갖춘 임차인은 경매·공매 시 후순위권리자보다 우선하여 보증금을 변제받을 권리가 있다.",
    },
    {
      id: "RULE-HL-3_3-1",
      title: "임차권등기명령 신청권 (소명 기준)",
      rank: "statute",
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
        "제3조의3 제1항(임차권등기명령 신청권)과 제2항(신청 이유·원인사실 소명)은 단일 신청 권능의 불가분 절차 요건",
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseEnded", label: "임대차 종료" },
          { op: "fact", key: "depositUnreturned", label: "보증금 미반환" },
          { op: "fact", key: "causePrimaFacieShown", label: "신청 이유 및 원인 사실 소명 (PrimaFacie)" },
        ],
      },
      epistemicDevice: {
        kind: "primaFacieProof",
        statement: "신청 이유와 임차권등기의 원인이 된 사실을 소명하여야 한다",
      },
      effect: {
        kind: "power",
        holder: "tenant",
        subject: "court",
        legalChange: actionTerm("issue_leasehold_registration_order", "do", {
          verb: "issue_order",
          object: "leasehold_registration",
          label: "임차권등기명령 발령",
        }),
      },
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "임대차 종료 후 보증금을 돌려받지 못한 임차인은 원인 사실을 소명하여 관할 법원에 임차권등기명령을 신청할 수 있다.",
    },
    {
      id: "RULE-HL-3_3-5",
      title: "임차권등기 완료 기존 임차인의 대항력·우선변제권 유지 (제3조의3 제5항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-5"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [],
      references: ["RULE-HL-3_3-1", "RULE-HL-3-1", "RULE-HL-3_2-2"],
      slots: [],
      preconditions: {
        op: "and",
        args: [
          { op: "fact", key: "leaseholdRegistrationCompleted", label: "임차권등기명령 집행 완료" },
          { op: "fact", key: "isPriorRegisteredTenant", label: "임차권등기를 마친 기존 임차인" },
        ],
      },
      effect: {
        kind: "immunity",
        holder: "tenant",
        counterparty: "landlord",
        protectedStatus: actionTerm("preserve_opposing_and_priority_after_move_out", "do", {
          verb: "preserve_rights",
          object: "opposing_and_priority_power",
          label: "퇴거 후 기존 대항력·우선변제권 유지",
        }),
      },
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "임차권등기를 마친 기존 임차인은 퇴거하여 대항요건을 상실하더라도 이미 취득한 대항력과 우선변제권을 상실하지 아니한다.",
    },
    {
      id: "RULE-HL-3_3-6",
      title: "임차권등기 완료 주택의 후속 임차인 제8조 최우선변제권 배제 (제3조의3 제6항)",
      rank: "statute",
      regime: "protectiveTeleological",
      source: span("HL-ART-3_3-6"),
      delegatedFrom: null,
      mandatory: true,
      listNature: null,
      mutatisMutandis: null,
      overrides: [{ targetRuleId: "RULE-HL-8-1", reason: "lexSpecialis" }],
      references: ["RULE-HL-3_3-5", "RULE-HL-8-1"],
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
      validityEffect: { kind: "valid" },
      koreanSummaryTemplate:
        "임차권등기명령 집행에 따른 임차권등기가 끝난 주택을 그 이후에 임차한 후속 임차인은 제8조에 따른 최우선변제를 받을 권리가 없다.",
    },
  ]);
}
