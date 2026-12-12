import LexKernel.Semantics.Analysis

namespace LexKernel.SensitivityTests

private def c : Case :=
  {timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩, fact := fun _ => none, slot := fun _ => none}

private def slot (id : String) : ConditionExpr := .slot ⟨id,id,"A",.highProbability⟩
private def row (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨"source","1",⟨2024,1,1⟩,none,"test"⟩
  proponent := "A"
  pre := pre
  primary := .institution id ["subject"]

private def program (rs : List StatutoryRule) : Program :=
  { rules := rs, keys := rs.map (·.primary), tables := [] }

private def allInputs := (List.range 13).foldl
  (fun acc i => ConditionExpr.both acc (slot (toString i))) (slot "0")
private def root := row "root" (.guarded ["0"] (slot "relevant") (slot "fallback"))

-- Guard presence is evaluated after every open input is supplied.
#guard ((program [root,row "independent" allInputs]).analyze c 0).toOption.map Impact.critical ==
    some ["relevant"]

private def attacker := { row "attack" (slot "defense") with
  overrides := [⟨"root",.exclude,.lexSpecialis⟩] }

set_option maxHeartbeats 500000 in
example : ((program [root,attacker]).analyze c 0).toOption.map Impact.critical =
    some ["fallback","defense"] := by decide

set_option maxHeartbeats 500000 in
example : ((program [root,attacker]).analyze c 0).toOption =
    some (.branch "fallback" (.branch "defense" (.leaf .tFalse) (.leaf .tTrue))
      (.leaf .tFalse)) := by decide

#guard ((program [row "joint" allInputs]).analyze c 0).toOption.isNone

end LexKernel.SensitivityTests
