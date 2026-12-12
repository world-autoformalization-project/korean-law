import LexKernel.Laws.Registry
import LexKernel.Semantics.Transitions

namespace LexKernel.AdministrativeJudgmentTests
open Semantics Laws.Statutes AdministrativeBasicAct Administration.Judgments

/-- Give both proposed sanctions the same merits support. A later agency
    cannot rely on support alone for a ground bound by the earlier order. -/
private def merits : 규범 where
  id := "syntheticMerits"
  title := "synthetic merits"
  source := ⟨"test","test",⟨2026,5,12⟩,none,"test"⟩
  proponent := "agency"
  pre := 사실 "meritsEvidence" "fresh support"
  primary := .institution "laterConductSupported" ["vehicle"]

private def available : 규범 := {merits with
  id := "syntheticAvailable"
  pre := 판단 merits.primary 그리고 .neg (.supportedBy RULE_AL_30_1_CONFLICT.id conflict.template)
  primary := .institution "groundNotBlockedByPriorOrder" ["vehicle"]}

private def scenario (repeated covered agency : Bool) : Except String (List Truth3) := do
  let c : Case := {
    timeline := ⟨⟨2026,10,1⟩,fun
      | "dispositionDate" => some ⟨2026,6,1⟩
      | "adminJudgmentDate" => some ⟨2026,7,20⟩
      | "adminFinalDate" => some ⟨2026,8,20⟩
      | "adminLaterActDate" => some ⟨2026,9,4⟩
      | _ => none⟩
    fact := fun
      | "dispositionObserved" | "adminFinal" | "adminAnnuls" | "adminThirdParty"
      | "noAnnulment" | "noWithdrawal" | "noOtherExpiry" | "meritsEvidence"
      | "adminLaterAct" => some (.flag true)
      | "adminPartCovered" => some (.flag covered)
      | "adminAgencyIsParty" => some (.flag agency)
      | _ => none
    slot := fun k => if k == inconsistent.id || (k == overlap.id && repeated)
      then some (.proved .highProbability)
      else if [overlap.id,related.id,Administration.initialNullity.id].contains k
        then some (.disproved .highProbability) else none }
  let selected := [merits,available,RULE_ADMIN_15_RECORD,RULE_ADMIN_15,RULE_AL_29_1_CANCEL,
    RULE_AL_29_1,RULE_AL_30_1,RULE_AL_30_1_AT_ACT,RULE_AL_30_1_CONFLICT]
  let p ← buildProgram (Laws.registry ++ [{
    lawPath := "test",statuteId := "test",title := "test",rules := [merits,available]}]) c (selected.map (·.id))
  let d := (p.historyDecision c).epistemic
  return [merits,RULE_ADMIN_15,RULE_AL_29_1,RULE_AL_30_1,RULE_AL_30_1_CONFLICT,available].map
    fun r => p.supportTruth d r r.primary

-- Same vehicle and act type. Only the overlapping period conflicts.
#guard (scenario true true true).toOption == some [.tTrue,.tFalse,.tTrue,.tTrue,.tTrue,.tFalse]
#guard (scenario false true true).toOption == some [.tTrue,.tFalse,.tTrue,.tTrue,.tFalse,.tTrue]
-- Neither an untouched part nor an unrelated agency inherits a restriction.
#guard (scenario true false true).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse,.tFalse,.tTrue]
#guard (scenario true true false).toOption == some [.tTrue,.tFalse,.tTrue,.tFalse,.tFalse,.tTrue]

end LexKernel.AdministrativeJudgmentTests
