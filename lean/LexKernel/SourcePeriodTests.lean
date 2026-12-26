import LexKernel.Semantics.Occupancy
namespace LexKernel.SourcePeriodTests
open Grounding.Joint

private def before : Date := ⟨2026,1,10⟩
private def cutoff : Date := ⟨2026,2,10⟩
private def gap : Date := ⟨2026,2,1⟩
private def observer : StatutoryRule where
  id := address "case" "read"
  title := "observation"
  anchor := "contract"
  proponent := "party"
  pre := .both (.fact (address "case" "qualified") "qualified")
    (.cmp .eq (.count "list" ["included"]) (.const 0))
  roster := some {id := "list", classes := ["included"]}
  primary := .institution "empty" []
  source := ⟨"source","1",before,some gap,"hash"⟩

private def inventory : Occupancy :=
  ⟨"group","entry","entry","dated","person","seat","end","exit","exit","leave",
    "officer","office","roster",["A"],1,"inventory","read","qualified","included"⟩

private def row : Instance where
  profile := "inventory"
  scope := "case"
  object := "object"
  bindings := []
  rules := [observer.id]
  keys := []
  matter := []

private def input : Case where
  timeline := ⟨cutoff,fun k => if k == "contract" then some before else none⟩
  fact _ := none
  slot _ := none

private def pkg (r : StatutoryRule) : StatutePackage :=
  {lawPath := "test",title := "test",statuteId := "test",rules := [r]}

private def linked (r : StatutoryRule) (c := input) : Except String (Bool × Bool) := do
  let laws := [pkg r]
  let (result,_) ← Occupancy.derive inventory laws [row] c
  let p ← buildProgram laws result
  return (!result.rosters.isEmpty,!p.rules.isEmpty)

-- A case may reference a saved edition. Count, selection and injection have
-- to consult the same visible anchor in both directions.
private def later := {observer with source := {observer.source with startDate := gap, endDate := none}}
#guard (linked observer).toOption == some (true,true)
#guard (linked later).toOption == some (false,false)
private def withheld := {input with recorded := fun k => if k == "contract" then some cutoff.next else none}
#guard (linked observer withheld).toOption == some (false,false)
#guard (linked later withheld).toOption == some (true,true)
-- A record date on every key also assigns one to the observer's fact and roster.
#guard (linked observer {input with recorded := fun _ => some cutoff.next}).toOption.isNone
#guard (linked later {input with recorded := fun _ => some cutoff.next}).toOption.isNone

private def admitted (start : Date) (stop : Option Date) :=
  (checkedRules [pkg {observer with source := {observer.source with startDate := start,endDate := stop}}]).toOption.isSome
#guard !admitted ⟨2025,2,29⟩ none
#guard !admitted before (some ⟨2026,2,29⟩)
#guard !admitted cutoff (some before)
#guard admitted before (some before)
#guard admitted ⟨2024,2,29⟩ (some cutoff)
#guard !(observer.source.isEffectiveOn gap)
#guard observer.source.isEffectiveOn before

end LexKernel.SourcePeriodTests
