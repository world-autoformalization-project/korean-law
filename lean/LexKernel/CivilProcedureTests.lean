import LexKernel.Semantics.Selection
import LexKernel.Laws.Statutes.CivilProcedureAct
import LexKernel.Semantics.Transitions

namespace LexKernel.CivilProcedureTests
open Laws.Statutes.CivilProcedureAct Semantics

/-- Bound the actual output expression of the registered rule. -/
theorem set_off_limit (c : Case) (ts : List BiTemporalTable) (asked opposed : Int)
    (req : c.fact "civilSetOffQueryWon" = some (.number asked))
    (defence : c.fact "civilSetOffOpposedWon" = some (.number opposed)) :
    ∃ n, n ≤ asked ∧ n ≤ opposed ∧
      ((RULE_CIVPROC_216_2.outputs.lookup "civilSetOffCoveredWon").map
        (·.eval c ts)) = some (amount n) := by
  refine ⟨intMin asked opposed, intMin_le_left .., intMin_le_right .., ?_⟩
  change some ((ValueExpr.least (.input "civilSetOffQueryWon") (.input "civilSetOffOpposedWon")
    : Money).eval c ts) = _
  simp only [ValueExpr.eval,req,defence]
  rfl

/-- Hypothetical later dispute. Both cases have the same grounds to
    contradict the earlier result. Only one can rely on them. -/
private def merits := Judgment.institution "hypotheticalContraryMerits" ["claim"]
private def contrary : StatutoryRule := {
  id := "fresh", title := "fresh", source := ⟨"example","test",⟨2026,10,2⟩,none,"test"⟩
  proponent := "challenger"
  pre := .fact "contraryEvidence" "the fresh record supports the opposite conclusion"
  primary := merits }
private def revisit := {contrary with
  id := "revisit", pre := .judgment merits 그리고 .neg (판단 Concepts.binding.template)
  primary := .institution "contraryFindingAvailable" ["claim"]}

private def scenario (day : Nat) (provisional : Bool) : Except String (List Truth3) := do
  let c : Case := {
    timeline := ⟨⟨2026,12,day⟩,fun
      | "civilJudgmentDate" => some ⟨2026,12,7⟩
      | "civilAppealLastDay" => some ⟨2026,12,21⟩
      | _ => none⟩
    fact := fun
      | "contraryEvidence" | "civilNoTimelyAppeal" | "civilOtherFinalityRequirements"
      | "civilNamedParty" => some (.flag true)
      | "civilSetOffIssue" => some (.flag false)
      | "civilProvisionalEnforcement" => some (.flag provisional)
      | _ => none
    slot := fun k => if k == orderText.id then some (.proved .highProbability) else none
    assessment := fun k => if [operativePart.id,sameIssue.id].contains k then
      some ⟨true,"fixture","same claim and dispositive ruling"⟩ else none }
  let p ← buildProgram [statute,{
    lawPath := "test",statuteId := "test",title := "test",
    rules := [contrary,revisit]}] c
  let d := (p.historyDecision c).closure
  return [contrary,RULE_CIVPROC_216_BIND,revisit].map fun r => p.supportTruth d r r.primary

#guard (scenario 21 false).toOption == some [.tTrue,.tFalse,.tTrue]
#guard (scenario 21 true).toOption == some [.tTrue,.tFalse,.tTrue]
#guard (scenario 22 true).toOption == some [.tTrue,.tTrue,.tFalse]

-- Excluding one timing witness must not be repaired by its counterpart.
private def isolate (target : String) : Except String (List Truth3) := do
  let denial := {contrary with overrides := [⟨target,.exclude,.lexSpecialis⟩]}
  let c : Case := {
    timeline := ⟨⟨2026,12,22⟩,fun
      | "civilJudgmentDate" => some ⟨2026,12,7⟩
      | "civilAppealLastDay" => some ⟨2026,12,21⟩
      | _ => none⟩
    fact := fun
      | "civilSetOffIssue" | "civilNamedParty" | "civilEarlierSuccessionEstablished" => some (.flag false)
      | "contraryEvidence" | "civilNoTimelyAppeal" | "civilOtherFinalityRequirements"
      | "civilProvisionalEnforcement" | "civilSuccessionOccurred" | "civilWithoutArgument"
      | "civilSuccessionNotStated" => some (.flag true)
      | _ => none
    slot := fun k => if k == orderText.id then some (.proved .highProbability) else none
    assessment := fun k => if [operativePart.id,sameIssue.id,successor.id].contains k then
      some ⟨true,"fixture","same claim and successor"⟩
      else if [custodian.id,beneficiary.id].contains k then
        some ⟨false,"fixture","no independent personal basis"⟩ else none }
  let p ← buildProgram [statute,{
    lawPath := "test",statuteId := "test",title := "test",rules := [denial]}] c
  let d := (p.historyDecision c).closure
  return [RULE_CIVPROC_216_BIND,RULE_CIVPROC_218_4].map fun r => p.supportTruth d r r.primary

#guard (isolate RULE_CIVPROC_218_2.id).toOption == some [.tFalse,.tTrue]
-- Excluding the provision that invokes the timing rule defeats the
-- adapted route alone, just like excluding its generated path directly.
#guard (isolate RULE_CIVPROC_218_4_2.id).toOption == some [.tTrue,.tFalse]
#guard (isolate "RULE-CIVPROC-218-4-2-APPLIED").toOption == some [.tTrue,.tFalse]

end LexKernel.CivilProcedureTests
