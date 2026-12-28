import LexKernel.Semantics.StatutoryArguments

namespace LexKernel.ArgumentEvidenceTests
open Semantics Semantics.Justification Semantics.StatutoryArguments

private def ctx : Context := ⟨"evidence","hearing"⟩
private def objection : Argument :=
  {id := "objection", inference := "ground", conclusion := .institution "review" []}
private def day : Date := ⟨2026,4,2⟩
private def raw : Case where
  timeline := ⟨day,fun k => if k == "past" then some day.previous else none⟩
  fact k := if k == "flag" then some (.flag false) else none
  slot _ := none

private def basis : StatutoryRule where
  id := "basis"
  title := "fixture"
  source := ⟨"src","1",⟨2025,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .temporal (.dayLE (.event "past") .asOf 1)
  primary := .institution "gate" []

private def target := {basis with
  id := "target", pre := .fact "flag" "flag", primary := .validity "act" .valid}
private def inactive := {basis with
  id := "older", source := {basis.source with endDate := some day}
  pre := .both (.fact "hearing" "request")
    (.both (.fact "former" "former") (.slot (.legal "assessment" "question")))}
private def contexts : List InputConstraint := [.assessmentContext "assessment" "hearing"]
private def trial (refs : List EvidenceRef) (c := raw) (challenge := false) (slice := false)
    : Except String (List Truth3) := do
  let selected := if challenge then {target with pre := .neg target.pre} else target
  let laws : List StatutePackage := [{
    lawPath := "test", title := "trial", statuteId := "trial",
    rules := [basis,selected,inactive], inputs := .nonnegative "amounts" ["amount"] :: contexts}]
  let a := {objection with
    evidenceReferences := refs
    conclusion := if challenge then .validity "act" .void else target.primary}
  let d : Dispute := {
    arguments := [a]
    attacks := if challenge then [⟨a.id,.inference target.id⟩] else []
    burdens := refs.eraseDups.map fun k => ⟨ctx,k,"party",some .highProbability⟩}
  let w : Warrant := ⟨a.id,basis.id,basis.primary,
    if challenge then .challenge target.id .literal .advantageous
    else .supply target.primary .literal .advantageous⟩
  let observe {ids : List String} (r : StatutoryArguments.Resolution laws c ids ctx d [w]) :
      Except String (List Truth3) := do
    return [← r.status .epistemic target.id, ← r.lookup .epistemic target.primary,
      ← r.status .epistemic a.id, ← r.status .adjudicative a.id]
  if slice then
    let s ← selectUnstipulated laws c [basis.id,target.id]
    observe (← resolve s ctx d [w])
  else observe (← resolveCase laws c ctx d [w])

-- Reading a fact as a slot could formerly add a statutory route or
-- challenge the opposite result without ever proving the declared fact.
private def proof (key : String) (e : EpistemicStatus String := .proved .highProbability) :=
  {raw with slot := fun k => if k == key then some e else none}

#guard (trial [.fact "flag"]).toOption == some [.tFalse,.tFalse,.tFalse,.tFalse]
#guard (trial [.fact "flag"] raw true).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse]
#guard [true,false].all fun challenge =>
  (trial [.slot "flag"] (proof "flag") challenge).toOption.isNone &&
  (trial [.fact "flag"] (proof "flag") challenge).toOption.isNone
#guard [true,false].all fun slice =>
  [EvidenceRef.slot "former",.fact "assessment",.slot "assessment",.slot "amount",
    .fact "amount",.fact "asOf",.slot "asOf",.fact "past",.fact " ",.slot ""].all fun ref =>
      (trial [ref] raw false slice).toOption.isNone
#guard (trial [.fact "claim",.slot "claim"]).toOption.isNone
#guard (trial [.slot "claim"] {raw with derivedKeys := ["claim"]}).toOption.isNone

-- A request cannot prove an allegation or defeat an unrelated rule.
-- The reservation survives slicing even when the question has expired.
private def hearing (challenge slice : Bool) : Bool :=
  match raw.withInquiries (Inquiry.fromInputs contexts) (.only ["assessment"]) with
  | .error _ => false
  | .ok c =>
    (trial [.fact "flag"] c challenge slice).toOption.isSome &&
    match trial [.fact "hearing"] c challenge slice with
    | .error message => message == "inquiry context is not evidence"
    | .ok _ => false
#guard [true,false].all fun challenge => [true,false].all (hearing challenge)

-- Fresh, disjoint evidence is permitted. Visibility and the argument's
-- burden are still assessed independently after validating the raw record.
private def fresh := proof "fresh"
private def later (c : Case) :=
  {c with disclosed := fun k => if k == "fresh" then some day.next else none}

#guard (trial [.slot "fresh"] fresh).toOption == some [.tFalse,.tTrue,.tTrue,.tTrue]
#guard (trial [.slot "fresh"] fresh true).toOption == some [.tFalse,.tFalse,.tTrue,.tTrue]
#guard (trial [.slot "fresh"] (later fresh)).toOption == some [.tFalse,.tUnknown,.tUnknown,.tUnknown]
#guard (trial [.slot "fresh"] (proof "fresh" (.unproven "party" .primaFacie))).toOption ==
  some [.tFalse,.tUnknown,.tUnknown,.tFalse]
#guard (trial [.fact "fresh"] (later fresh)).toOption.isNone
example (_mode : Attribution) : Case := by
  fail_if_success exact proof "fresh" _mode
  exact raw

#guard [EpistemicStatus.unproven "" .primaFacie].all fun e =>
  (trial [.slot "fresh"] (later (proof "fresh" e))).toOption.isNone &&
  (trial [.fact "fresh"] (later {raw with
    fact := fun k => if k == "fresh" then some (.evidence e) else raw.fact k})).toOption.isNone

end LexKernel.ArgumentEvidenceTests
