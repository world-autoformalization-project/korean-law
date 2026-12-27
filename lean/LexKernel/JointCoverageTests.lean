import LexKernel.Semantics.Selection
import LexKernel.Semantics.Joint
import LexKernel.Semantics.Transitions

namespace LexKernel.Grounding.Joint.CoverageTests

private def who : Signature := ⟨"result",[⟨"who",.party⟩],by decide⟩
private def unrelated : Signature := ⟨"unused",[⟨"who",.party⟩],by decide⟩
private def profiles : List Profile := [⟨"profile",[who]⟩]
private def input (scope id : String) : Row := ⟨"profile",scope,[⟨"who",.party,id⟩]⟩
private def family (ids : List String) : Family :=
  {name := "profile", identity := "who", rules := ids}
private def standard : Join := fun _ _ _ => .ok [[{}]]

private def grant : StatutoryRule :=
  {id := "give", source := ⟨"rule","1",⟨2025,1,1⟩,none,"fixture"⟩, title := "fixture",
    proponent := "A", pre := .fact "demand" "demand", primary := who.template}
private def pkg (rules : List StatutoryRule) : StatutePackage :=
  {title := "fixture", lawPath := "test", statuteId := "test", rules}

private def raw : Case where
  timeline := ⟨⟨2026,4,1⟩,fun _ => none⟩
  slot _ := none
  fact k := if k == address "A" "demand" then some (.flag true) else some (.flag false)

private def count (packages : List StatutePackage) (ids : List String) : Except String (Nat × Nat) := do
  let (laws,rows) ← instantiate packages profiles [family ids] standard [input "A" "a"]
  let p ← buildProgram laws raw
  return ((rows.flatMap Instance.rules).length, p.rules.length)

-- The producer advertised by each row must have an actual copied rule.
#guard (count [pkg [grant]] ["give"]).toOption == some (1,1)
#guard (count [pkg [grant]] []).toOption.isNone
#guard (count [pkg [grant]] ["give","give"]).toOption.isNone
#guard (count [pkg [grant]] ["unknown"]).toOption.isNone

-- This ID exists after registry expansion but cannot be copied directly.
private def adapted := [pkg [
  {grant with pre := .clause "basis" grant.pre},
  {grant with id := "apply",mutatis := some ⟨"give","derived","basis",none⟩}]]
#guard (checkedRules adapted).toOption.any (·.any (·.id == "derived"))
#guard (count adapted ["derived"]).toOption.isNone
#guard (count adapted ["give","derived"]).toOption.isNone

-- Every submitted row must have a nonempty join with a witness.
#guard (instantiate [pkg [grant]] profiles [family ["give"]] standard []).toOption.isNone
#guard (instantiate [pkg [grant]] profiles [family ["give"]] standard
  [input "A" "a",input "A" "b"]).toOption.isNone

#guard (instantiate [pkg [grant]] profiles [family ["give"]] standard
  [input "A" "a",input "B" "a"]).toOption.isNone
#guard (instantiate [pkg [grant]] profiles [family ["give"]]
  (fun _ _ _ => .ok []) [input "A" "a"]).toOption.isNone
#guard (instantiate [pkg [grant]] profiles [family ["give"]]
  (fun _ _ _ => .ok [[{}],[]]) [input "A" "a"]).toOption.isNone

-- A missing optional source cannot serve as the scope of a conclusion.
private def mixed (valid : Bool) : Except String (Nat × List Truth3 × List Truth3) := do
  let (laws,_) ← instantiate [pkg [grant]]
    (if valid then profiles else [⟨"profile",[unrelated]⟩]) [family ["give"]]
    (if valid then standard else fun _ _ _ => .ok [[{absent := [who.template]}]]) [input "A" "a",input "B" "b"]
  let p ← buildProgram laws raw
  let d := (p.historyDecision raw).closure
  return (p.keys.length, (List.range p.rules.length).map d.ruleTruth,
    (List.range p.keys.length).map (fun j => d.ruleTruth (p.rules.length+j)))
#guard (mixed true).toOption == some (2,[.tTrue,.tFalse],[.tTrue,.tFalse])
#guard (mixed false).toOption.isNone

-- Neither a new scope nor a forged instance reusing an existing scope
-- can supply evidence from outside the submitted rows.
private def fabricated (reuseScope : Bool) : Except String (List Truth3) := do
  let scope := if reuseScope then "A" else "outside"
  let (laws,_) ← instantiate [pkg [grant]] profiles [family ["give"]]
    (fun _ row _ => .ok [[{
      imports := [{row with scope,keys := []}],
      owners := [("demand",some scope)]}]]) [input "A" "a"]
  let c := {raw with fact := fun k => some (.flag (k == (address "outside" "demand")))}
  let p ← buildProgram laws c
  return [(p.historyDecision c).closure.ruleTruth 0]
#guard (fabricated false).toOption.isNone
#guard (fabricated true).toOption.isNone

-- Importing a real predicate as a premise is supported. Treating that
-- predicate as the consumer's own conclusion would lose its row identity.
private def imported (overwrite : Bool) : Except String Truth3 := do
  let b := {grant with
    id := "read",pre := .judgment who.template,
    primary := if overwrite then who.template else unrelated.template}
  let other : Family := {name := "reader",identity := "who",rules := ["read"]}
  let rows := [input "A" "a",{input "B" "b" with profile := "reader"}]
  let join : Join := fun all _ id => do
    if id == "read" then return [[{imports := all.filter (·.profile == "profile")}]]
    return [[{}]]
  let (laws,_) ← instantiate [pkg [grant,b]] (profiles ++ [⟨"reader",[unrelated]⟩])
    [family ["give"],other] join rows
  let p ← buildProgram laws raw
  return (p.historyDecision raw).closure.ruleTruth 1

#guard (imported false).toOption == some .tTrue
#guard (imported true).toOption.isNone

-- The author may make a different commitment for each alternative.
private def notes : Except String (List String) := do
  let r := {grant with interpretiveCommitments := [{phrase := "law",choice := "x",rationale := "x"}]}
  let (laws,_) ← instantiate [pkg [r]] profiles [family ["give"]]
    (fun _ _ _ => .ok [[{commitments := [{phrase := "A",choice := "a",rationale := "a"}]},
      {commitments := [{phrase := "B",choice := "b",rationale := "b"}]}]]) [input "A" "a"]
  let p ← buildProgram laws raw
  return (p.rules.flatMap StatutoryRule.interpretiveCommitments).map Commitment.phrase
#guard notes.toOption == some ["law","A","B"]

end LexKernel.Grounding.Joint.CoverageTests
