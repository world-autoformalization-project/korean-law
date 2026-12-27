import LexKernel.Semantics.StatutoryArguments

namespace LexKernel.InquiryOccurrenceTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def day (n : Nat) : Date := ⟨2026,1,n⟩
private def row (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨id,id,day 1,none,"fixture"⟩
  proponent := "agency"
  pre := pre
  primary := .institution id []
private def a := row "question" (.slot (Slot.legal "assessment" "answer"))
private def b := {row "future" (.fact "independent" "independent") with
  anchor := "scheduled", source := ⟨"later","later",day 10,none,"fixture"⟩
  primary := a.primary}
private def issue := {row "status" (.judgment a.primary) with establishedAt := some "today"}
private def pending := row "scope" (.fact "hearing" "hearing")
private def source := row "warrant" (.fact "issued" "issued")
private def corpus : List StatutePackage :=
  [{statuteId := "service",lawPath := "service",title := "test",
    inputs := [.assessmentContext "assessment" "hearing"]
    rules := [b,a,issue,pending,source]}]
private def record : Case where
  timeline := ⟨day 9,fun k => if k == "today" then some (day 9)
    else if k == "scheduled" then some (day 10) else none⟩
  fact k := if k == "issued" then some (.flag true)
    else if k == "independent" then some (.flag false) else none
  slot _ := none
private def ctx : Context := ⟨"license","hearing"⟩
private def argument : Argument := {id := "test", inference := "grounds", conclusion := a.primary}
private def w : Warrant := ⟨argument.id,source.id,source.primary,.supply a.primary .literal .advantageous⟩
private def test (add : Bool) : Except String (List Truth3) := do
  let d : Dispute := {arguments := if add then [argument] else [], attacks := []}
  let r ← resolveCase corpus record ctx d (if add then [w] else [])
  return [← r.lookup .adjudicative a.primary,← r.lookup .adjudicative issue.primary]

-- The full projection includes the independent future text. A status
-- fixed today cannot borrow that text's authority to bypass the hearing.
#guard (test false).toOption == some [.tUnknown,.tUnknown]
#guard (test true).toOption == some [.tTrue,.tUnknown]

end LexKernel.InquiryOccurrenceTests