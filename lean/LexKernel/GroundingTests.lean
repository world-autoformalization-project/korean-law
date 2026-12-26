import LexKernel.Semantics.Compile
import LexKernel.Semantics.Selection
import LexKernel.Semantics.Grounding

/-! Two contracts with the same parties and property in one program.
    Names and thresholds in this fixture are synthetic. -/
namespace LexKernel.GroundingTests
open Grounding

private def ended : Signature :=
  ⟨"ended", [⟨"agreement",.contract⟩,⟨"holder",.party⟩,⟨"other",.party⟩,
    ⟨"subject",.asset⟩,⟨"exercise",.action⟩,⟨"when",.time⟩], by decide⟩

private def termination (id : Entity .contract) : Judgment :=
  (ended.bind (id,⟨"A"⟩,⟨"B"⟩,⟨"parcel"⟩,⟨"notice"⟩,⟨"day"⟩,())).ground

private def contractA : Entity .contract := ⟨"one"⟩
private def contractB : Entity .contract := ⟨"two"⟩

private def one (role : String) {kind : Kind} (x : Entity kind) : Judgment :=
  (Atom.mk "held" [arg role x]).ground

example : one "subject" (⟨"A"⟩ : Entity .asset) ≠ one "subject" (⟨"A"⟩ : Entity .party) := by decide
example : one "subject" (⟨"A"⟩ : Entity .action) ≠ one "subject" (⟨"A"⟩ : Entity .right) := by decide
example : one "holder" contractA ≠ one "other" contractA := by decide
example : one "holder" (⟨"A|B"⟩ : Entity .party) ≠ one "holder|A" (⟨"B"⟩ : Entity .party) := by decide

private def contracts (rows : List (Entity .contract)) (isOpen := false) :=
  keyed {rows,openWorld := isOpen} id

#guard (contracts [contractA,contractA]).toOption.isNone
#guard (contracts [⟨" "⟩]).toOption.isNone
#guard (contracts [contractA,contractB]).toOption.isSome
#guard ((contracts [contractA] true).bind Keyed.domain).toOption.isNone

private def parties (rows : List (String × Truth3)) :=
  keyed (k := .party) { rows, membership := (·.2) } (fun x => ⟨x.1⟩)

#guard (parties [("A",.tTrue),("A",.tFalse)]).toOption.isNone
#guard (parties [("A",.tTrue),("B",.tTrue)]).toOption.isSome
#guard ((parties [("A",.tUnknown)]).bind Keyed.domain).toOption.isNone

private def included (id : String) : Except String Unit := do
  let all ← parties [("A",.tTrue),("B",.tFalse)]
  let part ← parties [(id,.tTrue)]
  part.checkSubset all

#guard (included "A").toOption.isSome
#guard (included "B").toOption.isNone

private def row (id : String) (pre : ConditionExpr) (primary : Judgment) : StatutoryRule where
  id := id
  title := "fixture"
  source := ⟨"source","article",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "holder"
  pre := pre
  primary := primary

#guard ((contracts [contractA,contractB]).bind fun r =>
  r.instantiate (fun x _ => row "alias" (.fact "flag" "test") (termination x))).toOption.isNone

private def run (rules : List StatutoryRule) (c : Case) : Except String (List Truth3) := do
  let pkg : StatutePackage := {
    lawPath := "fixture", title := "fixture", statuteId := "fixture", rules }
  let p ← buildProgram [pkg] c
  let result := (p.decideCase c).closure
  return (List.range p.rules.length).map result.ruleTruth

private def observed : Case where
  timeline := ⟨⟨2026,4,1⟩,fun _ => none⟩
  fact := fun k => if k == "first" then some (.flag true) else none
  slot := fun _ => none

private def exercise (second : Option Bool) (xs : List (Entity .contract)) :
    Except String (List Truth3) := do
  let rel ← contracts xs
  let query := fun id _ => ConditionExpr.judgment (termination id)
  let anyEnd ← rel.quantify .someMember query
  let allEnd ← rel.quantify .every query
  let c := {observed with fact := fun k => if k == "second" then second.map Fact.flag else observed.fact k}
  let domain ← contracts [contractA,contractB]
  let producers ← domain.instantiate fun id _ =>
    let fact := if id == contractA then "first" else "second"
    row id.id (.fact fact "notice") (termination id)
  run (producers ++ [
       row "any" anyEnd (.institution "anyEnd" []),
       row "all" allEnd (.institution "allEnd" []),
       row "onlyB" (.judgment (termination contractB)) (.institution "releaseB" [])]) c

#guard (exercise (some false) [contractA,contractB]).toOption ==
  some [.tTrue,.tFalse,.tTrue,.tFalse,.tFalse]
#guard (exercise none [contractA,contractB]).toOption ==
  some [.tTrue,.tUnknown,.tTrue,.tUnknown,.tUnknown]
#guard (exercise (some true) [contractA,contractB]).toOption ==
  some [.tTrue,.tTrue,.tTrue,.tTrue,.tTrue]
#guard (exercise (some false) []).toOption == some [.tTrue,.tFalse,.tFalse,.tTrue,.tFalse]

private def body : RosterSpec := ⟨"board",["yes","no","absent"],[],[]⟩
private def majority : Ratio := ⟨1,2,by decide,by decide,true⟩
private def twoThirds : Ratio := ⟨2,3,by decide,by decide,false⟩

#guard (majority.condition body ["yes","no"] ["absent"]).toOption.isNone
#guard (majority.condition body ["yes","no"] ["yes","yes"]).toOption.isNone
#guard (majority.condition body [] []).toOption.isNone

private def vote (rows : List Member) (spec := body) : Except String (List Truth3) := do
  let present := ["yes","no"]
  let thresholds := [(majority,present),(majority,spec.classes),(twoThirds,present)]
  let rules ← (thresholds.zip (List.range thresholds.length)).mapM fun ((ratio,pop),i) => do
    let pre ← ratio.condition spec pop ["yes"]
    let proposal := row (toString i) pre (one "motion" (⟨toString i⟩ : Entity .action))
    return {proposal with roster := some spec}
  run rules {observed with rosters := [(spec.id,rosterOf rows false)]}

private def yes : Member := ⟨"a","yes",.tTrue⟩
private def no : Member := ⟨"b","no",.tTrue⟩
private def absent : Member := ⟨"c","absent",.tTrue⟩
private def secondYes : Member := ⟨"d","yes",.tTrue⟩

#guard ((fromRoster .party (rosterOf [yes,{no with included := .tFalse}] false)).bind
  Keyed.domain).toOption.map List.length == some 1
#guard (fromRoster .party (rosterOf [yes,{no with id := yes.id}] false)).toOption.isNone
#guard (vote []).toOption == some [.tFalse,.tFalse,.tFalse]
#guard (vote [yes,yes]).toOption.isNone
#guard (vote [yes,no,absent,secondYes]).toOption == some [.tTrue,.tFalse,.tTrue]
#guard (vote [yes,no,{secondYes with included := .tUnknown}]).toOption ==
  some [.tUnknown,.tUnknown,.tUnknown]
#guard (vote [yes,no,absent] {body with weights := [("yes",2),("no",1),("absent",1)]}).toOption ==
  some [.tTrue,.tFalse,.tTrue]

/- One known yes, one possible yes and no other voters. Comparing
    independent intervals 2×[1,2] > [1,2] would lose the majority. -/
#guard (vote [yes,{secondYes with included := .tUnknown}]).toOption ==
  some [.tTrue,.tTrue,.tTrue]

-- The unbound view keeps the original role names. Concrete identity also
-- depends on the role sorts and on every attached entity.
private def holds : Signature := ⟨"holds",[⟨"owner",.party⟩,⟨"subject",.asset⟩],by decide⟩
private def otherSort : Signature := ⟨"holds",[⟨"owner",.party⟩,⟨"subject",.right⟩],by decide⟩
private def principal := arg "owner" (⟨"same"⟩ : Entity .party)
private def parcel := arg "subject" (⟨"same"⟩ : Entity .asset)

example : holds.template = Judgment.institution "holds" ["owner","subject"] := rfl
example : holds.template = otherSort.template := rfl
example : holds.ground (⟨"same"⟩,⟨"same"⟩,()) ≠ otherSort.ground (⟨"same"⟩,⟨"same"⟩,()) :=
  fun h => (by decide : holds.fields ≠ otherSort.fields)
    (congrArg Signature.fields (Signature.same_signature _ _ _ _ h))

#guard (holds.instantiate [parcel,principal]).toOption ==
  some (holds.ground (⟨"same"⟩,⟨"same"⟩,()))
#guard (holds.instantiate [principal,parcel]).toOption == (holds.instantiate [parcel,principal]).toOption
#guard (holds.instantiate [parcel,principal,principal]).toOption.isNone
#guard (holds.instantiate [parcel]).toOption.isNone
#guard (holds.instantiate [principal,principal]).toOption.isNone
#guard (holds.instantiate [principal,{parcel with role := "elsewhere"}]).toOption.isNone
#guard (holds.instantiate [principal,{parcel with id := " "}]).toOption.isNone
#guard (otherSort.instantiate [principal,parcel]).toOption.isNone

end LexKernel.GroundingTests
