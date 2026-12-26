import LexKernel.Semantics.Declarations
import LexKernel.Ports.CaseInput

namespace LexKernel.IdentityTests
open Lean

private def rule : StatutoryRule where
  id := "r"
  title := "test"
  source := ⟨"source","1",⟨2026,1,1⟩,none,"hash"⟩
  pre := .fact "k" "question"
  proponent := "P"
  primary := .institution "p" []

private def law : StatutePackage where
  lawPath := "test"
  statuteId := "test"
  title := "test"
  rules := [rule]

private def accepts (k : Judgment) := (checkedRules [{law with rules := [{rule with primary := k}]}]).toOption.isSome

#guard accepts (.institution "성립" [])
#guard !accepts (.institution "" [])
#guard !accepts (.institution "p" ["\u034F"])
#guard !accepts (.position (.claim "A" "" {id := "pay"}))
#guard !accepts (.position (.duty "" "A" {id := "pay"}))
#guard !accepts (.position (.power "P" "Q" {id := ""}))
#guard !accepts (.position (.liability "Q" "P" {id := "k", qualifiers := [("x","\u200B")]}))
#guard !accepts (.position (.privilege "P" "Q" {id := "k",scopes := [⟨"role","\u115F",false,none⟩]}))
#guard !accepts (.validity "" .valid)
#guard !accepts (.validity "act" (.pendingVoid "\u200B"))
#guard accepts (.validity "act" (.pendingVoid "approval"))
#guard !accepts (.finding "x" (.enforceability "\u3164") true)
#guard (checkedRules [{law with rules := [{rule with proponent := "\u200B"}]}]).toOption.isNone
#guard (checkedRules [{law with stipulable := [.institution "\u180E" []]}]).toOption.isNone
#guard (checkedRules [{law with rules := [{rule with rebuts := [.validity "" .void]}]}]).toOption.isNone

private def report (s : String) := Ports.parseEvidence (.mkObj [
  ("kind",.str "unproven"),("std",.str "highProbability"),("burdenBearer",.str s)])
#guard ["\u0000\u0085","\u00A0\u1160","\u2800\uFE0F","\u3164","\uFFF0"].all fun s =>
  (report s).toOption.isNone && (normalizeBearer (some s)).isNone &&
    (checkSlotSchema [.proof ⟨"k","질문",s,.primaFacie⟩]).toOption.isNone &&
    (checkSlotSchema [.legal "k" s]).toOption.isNone

-- Do not collapse distinct but similarly displayed identifiers.
#guard normalizeBearer (some "당사자\u200D") == some "당사자\u200D"
#guard normalizeBearer (some "당사자\u200D") != normalizeBearer (some "당사자")

end LexKernel.IdentityTests
