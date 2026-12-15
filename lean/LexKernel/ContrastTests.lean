import LexKernel.Semantics.StatutoryArguments

/-! A named alternative may challenge one necessary premise. It cannot
    supply a fresh public route, including on exhaustive enumerations. -/
namespace LexKernel.ContrastTests
open Semantics Justification StatutoryArguments

private def always : ConditionExpr := .cmp (u := .scalar) .eq (.const 1) (.const 1)
private def before := Judgment.finding "notice" (.opposability "tenant") true
private def after := Judgment.finding "notice" (.opposability "tenant") false
private def target : StatutoryRule where
  id := "target"
  title := "consequence of notice"
  source := ⟨"source","1",⟨2026,1,1⟩,none,"sample"⟩
  proponent := "applicant"
  regime := .civilFlexible
  pre := .clause "issue" (.judgment before)
  primary := .institution "consequence" []

private def authority := {target with id := "original", pre := always, primary := before}
private def rival := {target with id := "rival", pre := .fact "later" "contrary evidence", primary := after}
private def listed := {target with enumeration := some .exhaustive}
private def examples := {target with enumeration := some .illustrative}
private def other := {examples with id := "other", pre := always}
private def contrast : Contrast :=
  ⟨"issue", "The claim concerns the same notice, recipient and assessment date."⟩
private def arg : Argument := {
  id := "proposal", inference := "method", conclusion := .institution "objection" []
  premises := [after]}

private def run (r : StatutoryRule) (later : Option Bool := some true)
    (basis : Option Contrast := some contrast) (op := InterpretiveOp.eContrario)
    (a := arg) (attack := true) (source := rival) (extra : List StatutoryRule := [])
    (more : List Argument := []) : Option (Truth3 × Truth3) := do
  let record : Case := {
    timeline := ⟨⟨2026,2,1⟩,fun _ => none⟩
    fact := fun k => if k == "later" then later.map Fact.flag else none
    slot := fun _ => none }
  let laws : List StatutePackage := [{
    lawPath := "fixture",statuteId := "fixture",title := "fixture"
    rules := authority :: rival :: r :: extra}]
  let a := if attack then a else {a with conclusion := r.primary}
  let dispute : Dispute := {
    arguments := a :: more
    attacks := if attack then [⟨a.id,.inference r.id⟩] else [] }
  let permission : Permission :=
    if attack then .challenge r.id op .advantageous basis
    else .supply r.primary op .advantageous
  let w : Warrant := ⟨a.id,source.id,source.primary,permission⟩
  let result ← (resolveCase laws record ⟨"test","decision"⟩ dispute [w]).toOption
  return (← (result.status .epistemic r.id).toOption,
    ← (result.lookup .epistemic r.primary).toOption)

-- The same path, public finding and route remain separate.
#guard run target == some (.tFalse,.tFalse)
#guard run target (some false) == some (.tTrue,.tTrue)
#guard run target none == some (.tUnknown,.tUnknown)
#guard run target (extra := [other]) == some (.tFalse,.tTrue)
#guard run listed == run target
#guard (run examples).isNone
#guard (run {target with regime := .literalOnly}).isNone
#guard (run target (basis := none)).isNone
#guard (run listed (basis := none)).isNone
#guard (run target (op := .literal)).isNone
#guard (run examples (basis := none) (op := .literal)).isSome

-- An exclusion is not an affirmative ground for either outcome.
#guard (run target (attack := false)).isNone
#guard (run listed (attack := false)).isNone
#guard (run examples (attack := false)).isNone
#guard (run examples (attack := false) (op := .literal)).isSome

-- No bare hypothesis, substitution of the original premise, or unrelated
-- statutory warrant can replace the required support.
#guard (run target (a := {arg with premises := []})).isNone
#guard (run target (source := authority)).isNone
#guard (run target (source := authority) (a := {arg with premises := [before]})).isNone
#guard (run target (source := target) (a := {arg with premises := [target.primary]})).isNone
#guard (run target (some false) (more := [{arg with
  id := "assume",premises := [],conclusion := after}])).isNone
#guard run target (some false) (extra := [{rival with id := "also",pre := always}]) ==
  some (.tTrue,.tTrue)

-- The issue is mandatory, uniquely located and signed. Positive and
-- negative formulations are allowed only when the keys correspond.
#guard (run target (basis := some {contrast with clause := "unknown"})).isNone
#guard (run target (basis := some {contrast with rationale := "\u200b"})).isNone
#guard (run {target with exc := some target.pre}).isNone
#guard (run {target with pre := always,exc := some target.pre}).isNone
#guard (run {target with pre := .guarded ["later"] always target.pre}).isNone
#guard (run {target with pre := .either always target.pre}).isNone
#guard (run {target with pre := .neg target.pre}).isNone
#guard (run {target with pre := .clause "issue" (.judgment after)}).isNone
#guard (run {target with pre := .both always target.pre}).isSome
#guard (run {target with pre := .clause "issue" (.neg (.judgment after))}).isSome
#guard (run {target with pre := .clause "issue" (.judgment (.finding "notice" (.opposability "another") true))}).isNone

private def owed : Position := .duty "tenant" "owner" { id := "pay" }
private def withPosition (q : Position) : Bool :=
  let key := Judgment.position q
  let r := {target with pre := .clause "issue" (.judgment (.position owed))}
  admitsChallenge r {arg with premises := [key]} .eContrario .advantageous
    (some contrast) rival.id key

#guard withPosition owed.opposite
#guard withPosition owed.opposite.correlative
#guard !(withPosition owed.correlative)
#guard !(withPosition (.duty "tenant" "owner" { id := "pay", refrain := true }))

end LexKernel.ContrastTests
