import LexKernel.Semantics.JudicialConflict

/-! Synthetic examples. Priority and finality are fixture assumptions. -/
namespace LexKernel.JudicialConflictTests
open JudicialConflict

private def day : Date := ⟨2026,1,1⟩
private def issue : Issue := ⟨"A","B","part-1","J",day,"agreement",.enforceability "payment"⟩
private def yes : Ruling := ⟨"affirm",issue,true,day,day,day,"certification A",0⟩
private def no : Ruling := ⟨"deny",issue,false,day,day,day,"certification B",0⟩

private def rule (r : Ruling) : StatutoryRule where
  id := r.producer
  title := "fixture"
  source := ⟨"source","fixture",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "A"
  pre := .fact r.producer r.producer
  primary := r.issue.finding r.affirmed

private def law (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test",title := "test",statuteId := "test",rules}]

private def raw : Case where
  timeline := ⟨day.next,fun _ => none⟩
  fact := fun k => if [yes.producer,no.producer].contains k then some (.flag true) else none
  slot := fun _ => none
  procedure := .civilPleading

private def grant := {rule yes with id := "grant",pre := issue.premise,primary := .institution "grant" []}
private def follow := {grant with
  id := "follow",pre := .supportedBy grant.id grant.primary,primary := .institution "follow" []}
private def exception := {rule yes with
  id := "unless",exc := some issue.premise,primary := .institution "unless" []}
private def old := {grant with
  pre := .both (.judgment (issue.finding true)) (.supportedBy yes.producer (issue.finding true))}

/-- Original counterexample. A raw path consumer succeeds although the
    retrospective finding is open. Neither side lost its support. -/
private def unscoped : Except String (List Truth3) := do
  let p ← buildProgram (law [rule yes,rule no,old]) raw
  let h := p.effectsAt raw .pleadingClosure
  return [h.finding issue.act issue.question,p.supportTruth h.result (rule yes) (issue.finding true),
    p.supportTruth h.result (rule no) (issue.finding false),p.supportTruth h.result old old.primary]

#guard unscoped.toOption == some [.tUnknown,.tTrue,.tTrue,.tTrue]

private def evaluate (entries : List Ruling) (c := raw) (query := issue) :
    Option (Bool × Nat × List Truth3) := do
  let successors := [grant,follow,exception].map (fun r =>
    if r.id == grant.id then {r with pre := query.premise}
    else if r.id == exception.id then {r with exc := some query.premise} else r)
  let r ← (JudicialConflict.run query entries (law (entries.map rule)) (law successors) c).toOption
  return (conflict r.paths,r.paths.length,
    resolve r.paths :: successors.map (fun x => r.support x.id x.primary))

private def openAnswer := [Truth3.tUnknown,.tUnknown,.tUnknown,.tUnknown]
private def positive := [Truth3.tTrue,.tTrue,.tTrue,.tFalse]
private def negative := [Truth3.tFalse,.tFalse,.tFalse,.tTrue]

#guard evaluate [yes,no] == some (true,2,openAnswer)
#guard evaluate [no,yes] == some (true,2,openAnswer)
#guard evaluate [{yes with rank := 1},no] == some (true,2,positive)
#guard evaluate [yes,{no with rank := 1}] == some (true,2,negative)
#guard evaluate [{yes with rank := 1},{no with rank := 1}] == some (true,2,openAnswer)
#guard evaluate [no] == some (false,1,negative)

-- Scope is additional to the unscoped .finding key. Even a stronger
-- judgment on a different part cannot settle the selected part.
private def separate (other : Issue) :=
  let entries := [yes,{no with issue := other, rank := 9}]
  evaluate entries == some (false,1,positive) &&
    evaluate entries raw other == some (false,1,negative)

#guard separate {issue with objectId := "part-2"}
#guard separate {issue with claimant := "B",opponent := "A"}
#guard separate {issue with jurisdiction := "J2"}
#guard separate {issue with reference := day.next}
#guard separate {issue with question := .opposability "B"}
#guard separate {issue with act := "other"}

private def later := {no with recorded := day.next.next}
#guard evaluate [yes,later] == some (false,1,positive)
#guard evaluate [yes,later] {raw with timeline := ⟨day.next.next,fun _ => none⟩} ==
  some (true,2,openAnswer)
#guard evaluate [yes,{no with finalOn := day.next.next}] == some (false,1,positive)

-- An unresolved producer can still matter. A lower rank cannot displace
-- an established answer. No recorded support gives no answer.
private def hidden := {raw with
  disclosed := fun k => if k == no.producer then some day.next.next else none}
#guard evaluate [yes,no] hidden == some (false,2,openAnswer)
#guard evaluate [yes,{no with rank := 2}] hidden == some (false,2,openAnswer)
#guard evaluate [{yes with rank := 1},no] hidden == some (false,2,positive)
#guard evaluate [later] == some (false,0,openAnswer)
#guard evaluate [yes,no] {raw with fact := fun k => (raw.fact k).map fun _ => .flag (k == yes.producer)} ==
  some (false,2,positive)
#guard evaluate [yes,no] {raw with fact := fun k => (raw.fact k).map fun _ => .flag false} ==
  some (false,2,[.tUnknown,.tUnknown,.tUnknown,.tFalse])

private def rejected (entries : List Ruling) (c := raw) (target := grant) :=
  (JudicialConflict.run issue entries (law [rule yes,rule no]) (law [target]) c).toOption.isNone

#guard rejected [yes]
#guard rejected [yes,yes,no]
#guard rejected [yes,{no with basis := ""}]
#guard rejected [yes,no] raw old
#guard rejected [yes,no] raw {grant with pre := .absent issue.address}
#guard rejected [yes,no] raw {grant with pre := {issue with objectId := "other"}.premise}
#guard rejected [yes,no] {raw with fact := fun _ => some (.flag true)}
#guard rejected [yes,no] {raw with derivedKeys := [issue.address]}
#guard rejected [yes,no] {raw with derivedKeys := ["unrelated"]}
#guard rejected [yes,no] {raw with recorded := fun _ => some day.next.next}
#guard rejected [yes,no] raw {grant with pre := .fact issue.address "forged" (some .highProbability)}

-- Issuance is distinct from finality and the record cutoff. A rule first
-- available at finality cannot grant an earlier judicial act its support.
private def finalToday := {yes with finalOn := day.next, recorded := day.next}
private def dated (r : StatutoryRule) (c := raw) (entry := finalToday) :
    Option (Truth3 × Truth3) := do
  let result ← (JudicialConflict.run issue [entry] (law [r]) (law [grant]) c .epistemic).toOption
  return (resolve result.paths,result.support grant.id grant.primary)

private def openPath := some (Truth3.tUnknown,Truth3.tUnknown)
private def accepted := some (Truth3.tTrue,Truth3.tTrue)
private def tomorrow := {rule yes with source := {(rule yes).source with startDate := day.next}}
private def expired := {rule yes with source := {(rule yes).source with endDate := some day.next}}
#guard dated tomorrow == openPath
#guard dated tomorrow raw {finalToday with issuedOn := day.next} == accepted
#guard dated expired == accepted
#guard dated expired raw {finalToday with issuedOn := day.next} == openPath
#guard rejected [{yes with issuedOn := day.next},no]
#guard rejected [{yes with issuedOn := ⟨2025,2,30⟩},no]
#guard rejected [{yes with issuedOn := day.next, finalOn := day.next},no]
private def scheduled (key : String) :=
  {raw with timeline := ⟨day.next,fun k => if k == key then some day.next.next else none⟩}
#guard rejected [yes,no] (scheduled "asOf")
#guard dated {tomorrow with anchor := "scheduled"} (scheduled "scheduled") == none
#guard dated {rule yes with pre := .temporal (.window "scheduled" "scheduled" 0 0)}
  (scheduled "scheduled") == openPath

-- A fact already true at issuance can be proved by newly available evidence.
-- The same evidence cannot establish a fact that only began after issuance.
private def dateOf (d : Date) (k : String) := if k == yes.producer then some d else none
#guard dated (rule yes) {raw with disclosed := dateOf day.next} == accepted
#guard dated (rule yes) {raw with disclosed := dateOf day.next.next} == openPath
#guard dated (rule yes) {raw with evidenceFrom := dateOf day.next} == openPath
#guard dated (rule yes) {raw with evidenceFrom := dateOf day, disclosed := dateOf day.next} == accepted

private def temporalRule := {rule yes with pre := .temporal (.window "proof" "proof" 0 0)}
private def evidence (recorded : Date) := {raw with
  timeline := ⟨day.next,fun k => if k == "proof" then some day else none⟩
  recorded := fun k => if k == "proof" then some recorded else none}
#guard dated temporalRule (evidence day.next) == accepted
#guard dated temporalRule (evidence day.next.next) == openPath

-- Two dates in one case use distinct fixed points.
#guard evaluate [yes,{no with issuedOn := day.next, finalOn := day.next, recorded := day.next}]
    {raw with evidenceFrom := dateOf day.next} == some (false,2,openAnswer)

-- A custom callback can assert a ruling before finality. The dedicated
-- review must leave both its conclusion and the successor open.
private def premature := do
  let entry := {yes with finalOn := day.next.next}
  let before := law [rule entry]
  let after := law [grant]
  let custom ← runWith issue [entry.candidate] before after raw .pleadingClosure
    (fun _ => false) (fun _ _ _ => pure [Path.mk entry .tTrue]) resolve
  let actual ← JudicialConflict.run issue [entry] before after raw
  let later ← JudicialConflict.run issue [entry] before after (raw.withCutoff entry.finalOn)
  return (custom.support grant.id grant.primary,resolve actual.paths,
    actual.support grant.id grant.primary,later.support grant.id grant.primary)

#guard premature.toOption == some (.tTrue,.tUnknown,.tUnknown,.tTrue)

example {i rs ps qs c layer} (r : JudicialConflict.Result i rs ps qs c layer)
    (_custom : Reviewed (List Path) resolve) (_other : Case) (_scope : Issue)
    (_entries : List Ruling) (_laws : List StatutePackage) (_layer : Semantics.EvalLayer) :
    JudicialConflict.run i rs ps qs c layer = .ok r := by
  fail_if_success have : JudicialConflict.Result i rs ps qs c layer := _custom
  fail_if_success have : JudicialConflict.Result i rs ps qs c layer := {r with toReviewed := _custom}
  fail_if_success have : JudicialConflict.Result i rs ps qs _other layer := r
  fail_if_success have : JudicialConflict.Result _scope rs ps qs c layer := r
  fail_if_success have : JudicialConflict.Result i _entries ps qs c layer := r
  fail_if_success have : JudicialConflict.Result i rs _laws qs c layer := r
  fail_if_success have : JudicialConflict.Result i rs ps _laws c layer := r
  fail_if_success have : JudicialConflict.Result i rs ps qs c _layer := r
  exact r.replay

end LexKernel.JudicialConflictTests
