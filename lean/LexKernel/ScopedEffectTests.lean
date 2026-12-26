import LexKernel.Semantics.Selection
import LexKernel.Semantics.Compile
import LexKernel.Application.JointInput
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
  let binding ← (ProfileInput.mk p.name "S" row).certify [p]
  let (laws,record) ← specialize (some binding) (suite [grant,act]) c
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

-- Direct callers can no longer insert a foreign scope, substitution,
-- profile or party list without establishing its own resolution.
example {ps qs : List Profile} (x _y : Binding ps) (_other : Binding qs) : Binding ps := by
  fail_if_success exact _other
  fail_if_success exact {x with keys := _y.keys}
  fail_if_success exact {x with bindings := _y.bindings}
  fail_if_success exact {x with scope := "another"}
  fail_if_success exact {x with profile := "other"}
  exact x

private def registered : Profile := ⟨"example",[template]⟩
private def submitted : ProfileInput := ⟨registered.name,"S",row⟩
#guard (submitted.certify [registered]).isOk
#guard (submitted.certify []).toOption.isNone
#guard (submitted.certify [registered,registered]).toOption.isNone
#guard ({submitted with scope := ""}.certify [registered]).toOption.isNone
#guard ({submitted with bindings := row.reverse ++ row}.certify [registered]).toOption.isNone

private def rebind (r : ProfileInput) (equal : Bool) : Except String Bool := do
  let original ← submitted.certify [registered]
  let candidate ← r.certify [registered]
  return (original.keys == candidate.keys) == equal

#guard (rebind {submitted with scope := "another"} false).toOption == some true
#guard (rebind {submitted with bindings := row.reverse} true).toOption == some true
#guard (rebind {submitted with bindings := row.map fun a =>
    if a.id == "Y" then {a with id := "Z"} else a} false).toOption == some true

-- Matching role names are not enough. A selected effect cannot silently
-- keep placeholder persons or property when its field kinds do not match.
private def scopedTest (personKind objectKind : Kind) : Except String (Truth3 × Truth3) := do
  let sig : Signature := ⟨"effect",[⟨"person",personKind⟩,⟨"object",objectKind⟩],by change (["person","object"] : List String).Nodup; decide⟩
  let args := [Argument.mk "person" personKind "P",Argument.mk "object" objectKind "K"]
  let req : ProfileInput := ⟨"example","S",args⟩
  let row ← req.certify [⟨req.profile,[sig]⟩]
  let scopedRule := {base with
    additional := [sig.template]
    scopedEffect := some {spec with persons := ["person"],objectId := "object"}}
  let (packages,c) ← specialize (some row) (suite [scopedRule]) input
  let p ← buildProgram packages c
  let [rule] := p.rules | throw "missing effect rule"
  let some effect := rule.scopedEffect | throw "missing scoped effect"
  let applies := fun person obj => effect.applies c.timeline
    ((p.historyDecision c).closure.ruleTruth 0) ⟨feb,person,obj,"J"⟩
  return (applies "P" "K",applies "person" "object")

#guard (scopedTest .party .asset).toOption == some (.tTrue,.tFalse)
#guard (scopedTest .party .time).toOption.isNone
#guard (scopedTest .action .asset).toOption.isNone

-- A target may already occur only in its correlative presentation, in
-- either the declaration table or the case record.
private def aliasing (declaration stipulation : Bool) (homonym := false) : Except String Bool := do
  let sig : Signature := ⟨"performed",[⟨"task",.action⟩],by decide⟩
  let req : ProfileInput := ⟨"example","S",[⟨"task",.action,"X"⟩]⟩
  let other : Profile := ⟨"other",[{sig with name := "foreign"}]⟩
  let sub ← req.certify (⟨req.profile,[sig]⟩ :: if homonym then [other] else [])
  let claim : Position := .claim "P" "Q" {id := "pay", scopes := [⟨"office","task",true,none⟩]}
  let bound := claim.mapAction (bindAction req.scope req.bindings)
  let foreignKey := Judgment.position bound.correlative
  let views := if declaration || stipulation then [] else [Judgment.position claim.correlative]
  let producer := {base with additional := sig.template :: .position claim :: views}
  let laws := (suite [producer]).map fun m =>
    {m with stipulable := if declaration then [foreignKey] else []}
  let c := {input with stipulations := if stipulation then [(foreignKey,.tTrue)] else []}
  let (laws,_) ← specialize (some sub) laws c
  let [rule] := laws.flatMap StatutePackage.rules | throw "expected one rule"
  return rule.additional.contains (.position bound) &&
    (declaration || stipulation || rule.additional.contains foreignKey)

#guard (aliasing false false).toOption == some true
#guard (aliasing true false).toOption.isNone
#guard (aliasing false true).toOption.isNone
#guard (aliasing false false true).toOption.isNone

-- The same scope does not authorize changing the profile or its arguments.
example (req : Ports.Joint.Request) : Ports.Joint.Request := by
  fail_if_success exact {req with entries := []}
  exact req

example {laws profiles families join} (req : Ports.Joint.Request) (elsewhere : List ProfileInput)
    (checked : Grounding.Joint.Expansion laws profiles families join req.rows)
    (_foreign : Grounding.Joint.Expansion laws profiles families join elsewhere)
    (catalog : Catalog checked.laws) :
    Except String (Case × Json × Json) := by
  fail_if_success exact JointInput.decode req _foreign catalog
  fail_if_success exact JointInput.decode req {checked with laws := []} catalog
  fail_if_success exact JointInput.decode req {checked with rows := []} catalog
  exact JointInput.decode req checked catalog

private def sameJointRow (names : List String) : Except String Unit := do
  let j ← Json.parse r#"{"timeline":{"asOf":"2026-02-01"},"openWorld":false,"joint":[{"grounding":{"profile":"example","scope":"S","bindings":[{"role":"task","kind":"action","id":"X"}]}}]}"#
  let request ← Ports.Joint.parse j
  let signature : Signature := ⟨"performed",[⟨"task",.action⟩],by decide⟩
  let profile : Profile := ⟨"example",[signature]⟩
  let rule : StatutoryRule := {
    id := "action", title := "action", source := base.source
    proponent := "P", pre := .fact "done" "done", primary := signature.template }
  let family : Grounding.Joint.Family := {name := "example",identity := "task",rules := names}
  let checked ← Grounding.Joint.expand (suite [rule]) [profile] [family]
    (fun _ _ _ => .ok [[{}]]) request.rows
  discard (JointInput.decode request checked (← prepareCatalog checked.laws))

#guard (sameJointRow ["action"]).isOk
#guard !(sameJointRow []).isOk
#guard !(sameJointRow ["foreign"]).isOk

end BoundTransition

end LexKernel.ScopedEffectTests
