import LexKernel.Application.Evaluate

/-! Legal attributions cannot stand in for an observed proposition. -/
namespace LexKernel.AttributionTests
open Application Ports Lean


private def base : StatutoryRule where
  id := "origin"
  title := "fixture"
  proponent := "A"
  source := ⟨"origin","1",⟨2025,1,1⟩,none,"fixture"⟩
  pre := .fact "ground" "ground"
  exc := some (.fact "contrary" "exception")
  primary := .institution "status" []
  additional := [.institution "other" []]

private def laws (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "fixture",statuteId := "fixture",title := "fixture",rules}]

private def record (ground contrary : Bool) : Case where
  timeline := ⟨⟨2026,4,10⟩,fun _ => none⟩
  fact k := if k == "ground" then some (.flag ground) else
    if k == "contrary" then some (.flag contrary) else none
  slot _ := none

-- Declaring the mode of a conclusion does not prove its conditions.
private def observed (mode : Attribution) (ground contrary rebut : Bool) :
    Except String (Json × Json × Json) := do
  let source := {base with attribution := mode}
  let attacker := {base with
    id := "other", primary := .institution "objection" [], additional := []
    pre := .fact "ground" "ground", exc := none, rebuts := [source.primary]}
  let report ← evaluate (laws (source :: if rebut then [attacker] else [])) (record ground contrary)
  let r ← (← report.getObjVal? "rules").getObjVal? source.id
  return (optional r "pleadingClosure",optional r "fiction",optional r "presumption")

#guard (checkedRules (laws [{base with attribution := .presumption}])).isOk
#guard (checkedRules (laws [{base with attribution := .presumption,exc := none}])).toOption.isNone
#guard (checkedRules (laws [{base with attribution := .legalFiction " "}])).toOption.isNone
#guard (observed .ordinary true false false).toOption == some (.str "true",.null,.null)
#guard (observed .presumption true false false).toOption == some (.str "true",.null,.str "exception")
#guard (observed (.legalFiction "effect") true false false).toOption ==
  some (.str "true",.str "effect",.null)
#guard [Attribution.presumption,.legalFiction "effect"].all fun mode =>
  (observed mode false false false).toOption == some (.str "false",.null,.null) &&
  (observed mode true true false).toOption == some (.str "false",.null,.null) &&
  (observed mode true false true).toOption == some (.str "true",.null,.null)

-- A different primary cannot silently retain a former amount, attribution,
-- direction of attack, or effective date. An explicitly stated effect survives.
private def changed : StatutoryRule :=
  let old := {base with
    attribution := .legalFiction "only for the original conclusion"
    additional := [.institution "related" []]
    outputs := [("cap",.const 100)], establishedAt := some "created"
    scopedEffect := some ⟨["a"],"thing","local","start","act"⟩
    rebuts := [.institution "contrary" []], authorizes := ["scope"] }
  old.replaceOutcome {primary := .institution "new" []} none

#guard changed.outputs.isEmpty && changed.additional.isEmpty &&
  changed.establishedAt.isNone && changed.rebuts.isEmpty &&
  changed.scopedEffect.isNone && changed.attribution == .ordinary &&
  changed.exc.isNone && changed.authorizes.isEmpty
#guard (changed.replaceOutcome {
    primary := base.primary, attribution := .presumption
    outputs := [("newLimit",.const 40)] } base.exc).counterproof.isSome
#guard (changed.replaceOutcome {
    primary := base.primary, attribution := .presumption } none).checkAttribution.toOption.isNone

end LexKernel.AttributionTests
