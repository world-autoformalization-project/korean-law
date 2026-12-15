import LexKernel.Semantics.Catalog

namespace LexKernel.CatalogTests

-- Replacing any of the coordinates requires a new checked computation.
example {a b : List StatutePackage} (x : Catalog a) (_y : Catalog b) : Catalog a := by
  fail_if_success exact _y
  fail_if_success exact {x with observations := _y.observations}
  fail_if_success exact {x with rules := []}
  exact x

example {a b : List StatutePackage} {raw other : Case} {ids more : List String}
    (s : Selection a raw ids) (_t : Selection b other more) : Selection a raw ids := by
  fail_if_success exact {s with program := _t.program}
  fail_if_success exact {s with input := other}
  fail_if_success exact {s with diagnostics := []}
  fail_if_success exact (show Selection a other ids from s)
  fail_if_success exact (show Selection b raw ids from s)
  fail_if_success exact (show Selection a raw more from s)
  exact s

private def day : Date := ⟨2026,5,1⟩
private def rule : StatutoryRule where
  id := "original"
  title := "original"
  source := ⟨"source","1",day,none,"sample"⟩
  proponent := "applicant"
  regime := .civilFlexible
  pre := .fact "specific" "specific"
  primary := .institution "result" []
private def later := {rule with id := "new",source := {rule.source with startDate := day.next}}
private def laws : List StatutePackage := [{
  lawPath := "example",statuteId := "example",title := "example",rules := [rule,later]
  inputs := [.redundant "duplicate" ["specific"] ["fallback"]]}]
private def input : Case where
  timeline := ⟨day,fun _ => none⟩
  fact := fun k => if ["specific","fallback"].contains k then some (.flag true) else none
  slot := fun _ => none
  disclosed := fun k => if k == "specific" then some day.next else none

private def selections : Except String Bool := do
  let catalog ← prepareCatalog laws
  let early ← catalog.select input
  let fresh := {input with timeline := ⟨day.next,fun _ => none⟩}
  let later ← catalog.select fresh
  let only ← catalog.select fresh ["new"]
  let first ← catalog.select input
  let malformed := {fresh with fact := fun k =>
    if k == "specific" then some (.number 1) else none}
  return early.diagnostics.isEmpty && !early.input.present "specific" &&
    early.program.rules.map (·.id) == ["original"] &&
    later.diagnostics == ["duplicate"] && later.input.present "specific" &&
    later.program.rules.length == 2 && only.program.rules.map (·.id) == ["new"] &&
    first.diagnostics.isEmpty && !first.input.present "specific" &&
    (catalog.select input ["new"]).toOption.isNone &&
    (catalog.select malformed).toOption.isNone

#guard selections.toOption == some true
#guard (prepareCatalog (laws ++ laws)).toOption.isNone

end LexKernel.CatalogTests
