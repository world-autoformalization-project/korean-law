import LexKernel.Semantics.RefEvaluator
namespace LexKernel.LicensingTests
open Semantics
/-! ### CoreProgram Bundle: cross_domain_licensing — Non-Lease Administrative Licensing Cross-Domain CoreProgram Fixture (Zero Kernel Edits) -/

def coreProg_cross_domain_licensing_6 : CoreProgram := {
  rules := [
    {
      id          := "RULE-LIC-GRANT-EXAM"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.fact "passedQualificationExam" none none))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-GRANT-ACCREDITED"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.fact "accreditedByBoard" none none))
      exc         := none
      conclusions := [0]
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-EXAM-EXPIRED"
      rankLevel   := 5
      proponent   := "agency"
      pre         := (.atom (.fact "examValidityExpired" none none))
      exc         := none
      conclusions := []
      excludes    := [0]
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-DISQUALIFY"
      rankLevel   := 5
      proponent   := "agency"
      pre         := (.atom (.fact "hasStatutoryDisqualification" none none))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := [0]
    },
    {
      id          := "RULE-LIC-OPERATE"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.atom (.judgment 0))
      exc         := some (.atom (.slot "LIC-SLOT-5-SAFETY-DEFECT" .highProbability "agency" none))
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    },
    {
      id          := "RULE-LIC-REVOKE-NORM"
      rankLevel   := 5
      proponent   := "court"
      pre         := (.atom (.fact "examStatuteInvalidated" none none))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := [0]
      rebuts      := []
    },
    {
      id          := "RULE-LIC-AUDIT-VALID"
      rankLevel   := 5
      proponent   := "applicant"
      pre         := (.cAnd (.atom (.normValid 0)) (.atom (.fact "annualAuditWindowOpen" none none)))
      exc         := none
      conclusions := []
      excludes    := []
      invalidates := []
      rebuts      := []
    }
  ]
  judgments := [(Judgment.institution "licensed_operator" ["applicant", "facility"]).ir]
}

/-- XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION: 시험 경로가 exclude되더라도 공인 인증 대체 경로가 licensed_operator를 보존하며, 행정청 안전결함 unproven 시 L1 unknown / L2 true / L3 true 분리 -/
def coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tTrue
    | "annualAuditWindowOpen" => ApproxResult.ok .tTrue
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tTrue
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun
    | "LIC-SLOT-5-SAFETY-DEFECT" => ApproxResult.ok .tUnknown
    | _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun
    | "LIC-SLOT-5-SAFETY-DEFECT" => true
    | _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_MULTIPATH_PRESERVED_AND_L1_L2_L3_SEPARATION .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tUnknown, .tFalse, .tTrue] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tTrue] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tFalse, .tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tTrue] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue]) := by
  decide

/-- XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE: 안전결함 슬롯 미제출(undecided) 시 L1/L2 모두 unknown을 보존하되 L3 변론주의 종결에서만 RULE-LIC-OPERATE true -/
def coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tFalse
    | "annualAuditWindowOpen" => ApproxResult.ok .tFalse
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_UNDECIDED_SLOT_PLEADING_CLOSURE .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tUnknown, .tFalse, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tUnknown, .tFalse, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tTrue, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tTrue]) := by
  decide

/-- XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION: 법정 결격사유(rebut)가 시험·공인인증 양 경로 및 직접 전제(stipulated true)의 licensed_operator를 모두 반박 -/
def coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tTrue
    | "annualAuditWindowOpen" => ApproxResult.ok .tFalse
    | "examStatuteInvalidated" => ApproxResult.ok .tFalse
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tTrue
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun
    | 0 => some (ApproxResult.ok .tTrue)
    | _ => none
}

theorem core_conformance_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_REBUT_DEFEATS_ALL_PATHS_AND_STIPULATION .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tTrue, .tTrue, .tFalse, .tTrue, .tFalse, .tFalse, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse]) := by
  decide

/-- XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER: 시험 허가 규범 무효화(invalidate) 시 RULE-LIC-GRANT-EXAM과 normValid 소비 규범 RULE-LIC-AUDIT-VALID 모두 전 계층 false -/
def coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER : CaseEnv := {
  factVal := fun
    | "accreditedByBoard" => ApproxResult.ok .tFalse
    | "annualAuditWindowOpen" => ApproxResult.ok .tTrue
    | "examStatuteInvalidated" => ApproxResult.ok .tTrue
    | "examValidityExpired" => ApproxResult.ok .tFalse
    | "hasStatutoryDisqualification" => ApproxResult.ok .tFalse
    | "passedQualificationExam" => ApproxResult.ok .tTrue
    | _ => ApproxResult.ok .tUnknown
  factExplicitUnproven := fun _ => false
  slotVal := fun _ => ApproxResult.ok .tUnknown
  slotExplicitUnproven := fun _ => false
  stipulated := fun _ => none
}

theorem core_conformance_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER :
    let resL1 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .epistemic
    let resL2 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .adjudicative
    let resL3 := refEvalProgram coreProg_cross_domain_licensing_6 coreEnv_XDOM_LIC_INVALIDATE_BLOCKS_NORM_VALID_CONSUMER .pleadingClosure
    ([resL1.ruleTruth 0, resL1.ruleTruth 1, resL1.ruleTruth 2, resL1.ruleTruth 3, resL1.ruleTruth 4, resL1.ruleTruth 5, resL1.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL1.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL2.ruleTruth 0, resL2.ruleTruth 1, resL2.ruleTruth 2, resL2.ruleTruth 3, resL2.ruleTruth 4, resL2.ruleTruth 5, resL2.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL2.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse] ∧
     [resL3.ruleTruth 0, resL3.ruleTruth 1, resL3.ruleTruth 2, resL3.ruleTruth 3, resL3.ruleTruth 4, resL3.ruleTruth 5, resL3.ruleTruth 6] = [.tFalse, .tFalse, .tFalse, .tFalse, .tFalse, .tTrue, .tFalse] ∧
     [resL3.judgmentTruth coreProg_cross_domain_licensing_6 0] = [.tFalse]) := by
  decide

end LexKernel.LicensingTests
