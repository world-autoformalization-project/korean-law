import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile
import LexKernel.Application.Evaluate
import LexKernel.NormativeIR.Profile
import LexKernel.Semantics.Composition
import LexKernel.Semantics.Specialize

namespace LexKernel.ScopedEffectTests
open Application Lean Ports

private def spec : ScopedEffectSpec := ⟨["A","B"],"record","J","start","receipt"⟩
private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def view : EffectQuery := ⟨feb,"A","record","J"⟩
private def record (cutoff : Date) : EventTimeline :=
  ⟨cutoff,fun k => if k == "start" then some jan else if k == "receipt" then some mar else none⟩

example :
    spec.applies (record feb) .tTrue view = .tFalse ∧
    spec.applies (record mar) .tTrue view = .tTrue ∧
    spec.applies (record mar) .tTrue {view with legalDate := jan, person := "B"} = .tTrue ∧
    spec.applies (record mar) .tTrue {view with person := "C"} = .tFalse ∧
    spec.applies (record mar) .tTrue {view with objectId := "other"} = .tFalse ∧
    spec.applies (record mar) .tTrue {view with jurisdiction := "K"} = .tFalse ∧
    spec.applies (record mar) .tUnknown view = .tUnknown ∧
    spec.applies ⟨mar,fun _ => none⟩ .tTrue view = .tUnknown := by decide

theorem unsupported_path_never_applies (s : ScopedEffectSpec) (t : EventTimeline) (q : EffectQuery) :
    s.applies t .tFalse q = .tFalse := by
  have stop (x : Truth3) : k3And2 .tFalse x = .tFalse := by cases x <;> rfl
  simp [ScopedEffectSpec.applies, k3And, stop]

private def base : StatutoryRule where
  id := "base"
  title := "sample"
  source := ⟨"src","sample",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .fact "ready" "ready"
  primary := .validity "record" .void
  additional := [.institution "other" []]
  scopedEffect := some spec

private def rebut := {base with
  id := "attack", scopedEffect := none
  primary := .institution "attack" [], additional := [], rebuts := [base.primary]}

private def suite (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test", title := "sample", statuteId := "sample", rules}]

private def input : Case :=
  {timeline := record mar, fact := fun k => if k == "ready" then some (.flag true) else none,
   slot := fun _ => none}

private def projection (rules : List StatutoryRule) : Except String (String × String × String) := do
  let result ← evaluate (suite rules) input [] none (some view)
  let r ← (← result.getObjVal? "rules").getObjVal? "base"
  let effect ← r.getObjVal? "scopedEffect"
  return (← string r "pleadingClosure", ← string effect "support", ← string effect "applies")

#guard (projection [base]).toOption == some ("true","true","true")
#guard (projection [base,rebut]).toOption == some ("true","false","false")
#guard (checkedRules (suite [{base with scopedEffect := some {spec with persons := []}}])).toOption.isNone
#guard (checkedRules (suite [{base with scopedEffect := some {spec with beginsEvent := "asOf"}}])).toOption.isNone
#guard (evaluate (suite [base]) input [] none (some {view with legalDate := ⟨2027,1,1⟩})).toOption.isNone

namespace BoundTransition
open Grounding Composition

private def template : Signature :=
  ⟨"closed",[⟨"sender",.party⟩,⟨"receiver",.party⟩,⟨"item",.contract⟩],by decide⟩
private def row : List Argument :=
  [⟨"receiver",.party,"Y"⟩,⟨"item",.contract,"K"⟩,⟨"sender",.party,"X"⟩]
private def t : TransitionSpec :=
  ⟨"grant","sender","receiver","item","J","cancel","exercise","receipt",0,"prior",none⟩
private def grant : StatutoryRule :=
  {base with
    id := t.power, primary := .position (.power t.actor t.recipient {id := t.act})
    additional := [], scopedEffect := none}
private def act : StatutoryRule :=
  {grant with
    id := "act",primary := template.template,transition := some t
    pre := t.condition t.authorization "exercise"}

private def observe (actor objectId : String) : Except String (Bool × Truth3) := do
  let p : Profile := ⟨"example",[template]⟩
  let c := {input with
    timeline := ⟨mar,fun k => if k == "receipt" then some jan else none⟩
    fact := fun k => if ["exercise","ready"].contains k then some (.flag true) else none}
  let (laws,record) ← specialize (← p.bind "S" row) (suite [grant,act]) c (some ("S",row))
  let port : StatePort := ⟨"act",actor,objectId,"J"⟩
  let consumer := {grant with id := "read",primary := .institution "read" [],pre := port.premise}
  let result ← Composition.run laws (suite [consumer]) record {states := [port]}
  let [seen] := result.records | throw "expected one transition"
  let other := {seen with identity := {seen.identity with recipient := "Z"}}
  return (seen.spec.actor == "sender" && seen.act.scope.persons == ["X","Y"] &&
    seen.act.scope.objectId == "K" && !seen.sameState other, result.closure.ruleTruth 0)

#guard (observe "X" "K").toOption == some (true,.tTrue)
#guard (observe "sender" "item").toOption.isNone
#guard (observe "Y" "K").toOption.isNone
#guard (observe "X" "other").toOption.isNone

private def wrongRow (binding : Option (String × List Argument)) : Bool :=
  let p : Profile := ⟨"example",[template]⟩
  (do
    let pairs ← p.bind "S" row
    specialize pairs (suite [grant,act]) input binding).toOption.isNone

#guard wrongRow none
#guard wrongRow (some ("another",row))
#guard wrongRow (some ("S",row.map fun a => if a.id == "Y" then {a with id := "Z"} else a))
#guard wrongRow (some ("S",row.reverse ++ row))
end BoundTransition

end LexKernel.ScopedEffectTests
