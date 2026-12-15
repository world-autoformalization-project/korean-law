import LexKernel.Application.Evaluate

namespace LexKernel.CompletionTests
open Lean Completion Application

private def c : Case where
  timeline := ⟨⟨2026,4,1⟩, fun k => if k == "act" then some ⟨2026,2,1⟩ else none⟩
  fact := fun _ => none
  slot := fun _ => none
  procedure := .openRecord

private def s := ConditionExpr.slot (.proof ⟨"x","x","A",.highProbability⟩)
private def conclusion := Judgment.institution "finding" []
private def base : StatutoryRule where
  id := "focus"
  title := "focus"
  proponent := "A"
  source := ⟨"s","1",⟨2026,1,1⟩,none,"sample"⟩
  pre := s
  primary := conclusion

private def assess (r : StatutoryRule) (others : List StatutoryRule := []) (input := c)
    (rows : Option (List Assignment) := none) : Except String Json := do
  let laws : List StatutePackage := [{
    lawPath := "test",statuteId := "test",title := "test",
    rules := r :: others,stipulable := [conclusion]}]
  let p ← buildProgram laws input
  SlotAnalysis.analyze laws p input (← checkedDecision p input) ⟨r.id,["x"],rows,[],true⟩

private def field (j : Except String Json) (path : List String) : Option Json :=
  j.toOption.bind fun v => path.foldlM (fun a key => (a.getObjVal? key).toOption) v

private def values (j : Except String Json) (key := "rule") :=
  field j ["summary","epistemic",key,"values"]

-- A residual negative cycle survives even when its enabling slot is resolved.
private def cyclic := assess { base with pre := .both s (.neg (.judgment conclusion)) }
#guard values cyclic == some (toJson ["false","unknown"])
#guard field cyclic ["summary","epistemic","rule","common"] == some (.str "unknown")

-- Presence can change the selected branch. Agreement is not refinement of
-- the original record, even in the epistemic layer.
private def guardChange := assess {base with
  pre := .guarded ["x"] (.both s (.neg s)) (.fact "fallback" "fallback")} [] {c with fact := fun k => if k == "fallback" || k == "y" then some (.flag true) else none}
#guard field guardChange ["current","epistemic","rule"] == some (.str "true")
#guard values guardChange == some (toJson ["false"])

-- Recompilation at the event can read an expired producer. Do not backdate
-- the stronger replacement of an explicitly later, weaker observation.
private def old := {base with source := {base.source with endDate := some ⟨2026,3,1⟩}}
private def frozen := {base with
  id := "later", establishedAt := some "act",
  pre := .judgment conclusion, primary := .institution "later" []}
#guard values (assess frozen [old]) == some (toJson ["false","true"])
#guard values (assess frozen [old] {c with
  slot := fun k => if k == "x" then some (.proved .primaFacie) else none,
  evidenceFrom := fun k => if k == "x" then some ⟨2026,3,1⟩ else none}) ==
  some (toJson ["unknown"])

-- A different producer can keep the public result fixed as the named
-- path changes. Conversely an attack can remove support from an active rule.
private def constant := {base with id := "other", pre := ConditionExpr.fact "y" "y"}
private def yes := {c with fact := fun k => if k == "fallback" || k == "y" then some (.flag true) else none}
#guard values (assess base [constant] yes) "support" == some (toJson ["false","true"])
#guard values (assess base [constant] yes) "judgment" == some (toJson ["true"])
private def attack := {base with
  id := "challenge", primary := .institution "challenge" [],
  rebuts := [conclusion]}
#guard values (assess constant [attack] yes) == some (toJson ["true"])
#guard values (assess constant [attack] yes) "support" == some (toJson ["true","false"])

-- The rejected positive assignment remains a visible error. An entirely
-- rejected family gives no common value, even for the negative conclusion.
private def stipulated := {c with stipulations := [(conclusion,.tFalse)]}
#guard field (assess base [] stipulated) ["accepted"] == some (toJson 1)
private def invalid := assess base [] stipulated (some [[("x",true)]])
#guard field invalid ["summary","epistemic","rule","common"] == some .null
#guard field invalid ["summary","epistemic","rule","expressionCheck","status"] ==
  some (.str "noAcceptedRows")
#guard (do
  let rows ← field invalid ["rows"]
  let row ← (rows.getArr?).toOption.bind (·[0]?)
  (row.getObjVal? "error").toOption) == some (.str "stipulation contradicts established support")
#guard (assess base [] c (some [[("y",true)]])).toOption.isNone

end LexKernel.CompletionTests
