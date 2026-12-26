import LexKernel.Application.NormReview

/-! Synthetic grounds and decisions. Each application below is an explicit
    hypothesis about the reach of a review, not a rule of enacted law. -/
namespace LexKernel.PartialReviewTests
open Cessation Application

private def day (n : Nat) : Date := ⟨2026,1,n⟩
private def source : Source := ⟨"shared","1",day 1,none,"fixture"⟩
private def grant (id : String) : StatutoryRule :=
  let power := Judgment.position (.power "agency" "applicant" {id})
  { id, title := id, source, proponent := "agency", closedHistory := true
    pre := .fact "qualified" "qualified", primary := power, norms := [⟨⟨"power-" ++ id⟩,power⟩] }
private def left := grant "A"
private def right := grant "B"

-- Two paths from the same text support A. A different norm in the same
-- text supports B. Both paths to A must disappear together.
private def subject : StatutePackage where
  statuteId := "permit"
  lawPath := "permit"
  title := "fixture"
  rules := [left,{left with id := "second-A"},right]

private def row (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨id,id,day 1,none,"fixture"⟩
  proponent := "agency"
  pre := pre
  primary := .institution id []

private def issue (r : StatutoryRule) :=
  {row ("issue-" ++ r.id) (.both (.supportedBy r.id r.primary) (.fact "issued" "issued"))
    with exerciseAt := some "order"}
private def orderA := issue left
private def orderB := issue right
private def follow (r : StatutoryRule) :=
  row ("follow-" ++ r.id) (.supportedBy r.id r.primary)
private def remedy := {row "remedy" (.fact "requested" "requested") with
  exc := some (.supportedBy orderA.id orderA.primary)}
private def ruling := row "ruling" (.fact "determined" "determined")
private def proceedings : StatutePackage where
  statuteId := "proceedings"
  lawPath := "proceedings"
  title := "fixture"
  rules := [orderA,orderB,follow orderA,follow orderB,remedy,ruling]

private def record (event : String) (date : Date) (facts : List String) : Case where
  timeline := ⟨day 9,fun k => if k == event then some date else none⟩
  fact k := if facts.contains k then some (.flag true) else none
  slot _ := none

private def whole : Edition := ⟨⟨subject.statuteId,some source.id⟩,some source.startDate,none⟩
private def part (name : String) := {whole with norm := some ⟨"power-" ++ name⟩}
private def review (e : Edition) (n := 5) : ReviewRecord :=
  ⟨"review-" ++ toString n,e,record "boundary" (day n) ["determined"]⟩

private def effects (reviews : List ReviewRecord) (whenIssued : Nat) :
    Except String (List (Option Date) × List Truth3) := do
  let c := record "order" (day whenIssued) ["qualified","issued","requested"]
  let (laws,_) ← normReviews [subject,proceedings] [⟨ruling.id,.event "boundary"⟩]
    c.timeline.asOf reviews
  let some text := laws.head? | throw "missing text"
  let selected ← selectProgram laws c
  let p := selected.program
  let d ← checkedDecision selected
  let read := fun r => p.supportTruth d.closure r r.primary
  return (text.rules.map (·.source.endDate),
    [orderA,follow orderA,orderB,follow orderB,remedy].map read)

private def partialEnds := [some (day 5),some (day 5),none]
private def cut := review (part "A")

-- Keep the same rule IDs, start and article and change only the reviewed text.
private def replacement : StatutePackage :=
  let replace := fun (r : StatutoryRule) => {r with source := {r.source with sha256 := "replacement"}}
  {subject with rules := subject.rules.map replace}
private def paths : List Path := [⟨ruling.id,.event "boundary"⟩]
private def laws := [subject,proceedings]

example (f : ReviewedFinding laws paths (day 9)) (_other : ReviewRecord)
    (_outcome : Cessation.Finding) : ReviewedFinding laws paths (day 9) := by
  fail_if_success exact {f with record := _other}
  fail_if_success exact {f with finding := _outcome}
  fail_if_success exact {f with authority := ruling}
  fail_if_success have : ReviewedFinding [replacement,proceedings] paths (day 9) := f
  fail_if_success have : ReviewedFinding laws [⟨left.id,.inception⟩] (day 9) := f
  fail_if_success have : ReviewedFinding laws paths (day 8) := f
  exact f

example (f : ReviewedFinding laws paths (day 9)) : Except String (List StatutePackage) := by
  fail_if_success exact projectReviewed (laws := [replacement,proceedings]) [f]
  fail_if_success exact projectReviewed (laws := laws) (paths := paths) (asOf := day 9) [f.finding]
  exact projectReviewed [f]

example {c : Case} (a : Assessment laws c []) (_other : Case)
    (_isolated : Assessment laws c [ruling.id]) :
    Except String { o : Outcome // o.endDate.all Date.isValid = true } := by
  fail_if_success exact Assessment.resolveReview (c := _other) a paths whole
  fail_if_success exact _isolated.resolveReview paths whole
  exact a.resolveReview paths whole

private def cutoff (c : Case) : Option Date := do
  let f ← (reviewFinding laws paths (day 9) {cut with input := c}).toOption
  f.finding.outcome.endDate

#guard cutoff cut.input == some (day 5)
#guard cutoff (record "boundary" (day 2) []) == none
#guard cutoff (record "boundary" (day 2) ["determined"]) == some (day 2)
#guard cutoff {cut.input with recorded := fun k => if k == "boundary" then some (day 10) else none} == none
#guard cutoff (record "boundary" (day 0) ["determined"]) == none
#guard (normReview laws {cut.input with stipulations := [(ruling.primary,.tTrue)]}
  paths whole.target).toOption.isNone
#guard (reviewFinding laws [⟨"missing",.inception⟩] (day 9) cut).toOption.isNone

-- A borrowed authority still derives from the text under review.
private def borrowedReview : Bool :=
  let basis := {ruling with pre := .clause "basis" ruling.pre}
  let borrowing := {row "borrow" ruling.pre with
    source := source, mutatis := some ⟨ruling.id,"adapted","basis",none⟩}
  let corpus := [{subject with rules := [borrowing]},{proceedings with rules := [basis]}]
  match reviewFinding corpus [⟨"adapted",.inception⟩] (day 9) (review whole) with
  | .error msg => msg == "self-review requires independent authority"
  | .ok _ => false

#guard borrowedReview

-- A permitted independent authority may itself be an expanded path. The
-- audit must retain that path and the invoking source, not the model text.
private def independentAuthority : Bool :=
  let basis := {ruling with pre := .clause "basis" ruling.pre}
  let borrowing := {row "borrow" ruling.pre with
    mutatis := some ⟨ruling.id,"adapted","basis",none⟩}
  let corpus := [subject,{proceedings with rules := [borrowing,basis]}]
  match reviewFinding corpus [⟨"adapted",.inception⟩] (day 9) (review whole) with
  | .error _ => false
  | .ok f => f.authority.id == "adapted" && f.authority.derivedFrom == some ruling.id &&
      f.authority.source.id == borrowing.source.id && f.finding.outcome.producer == f.authority.id

#guard independentAuthority

-- The full assessment has already admitted both expressions of this
-- stipulated position. Review must not impose a second literal check.
private def correlativeAdmission : Bool :=
  match left.primary with
  | .position power =>
    let allowed := [{subject with stipulable := [left.primary]},proceedings]
    let c := {cut.input with stipulations := [(.position power.correlative,.tTrue)]}
    match assess allowed c with
    | .error _ => false
    | .ok a => (a.resolveReview paths whole).toOption.isSome
  | _ => false

#guard correlativeAdmission

-- The full-source default cannot express this distinction.
#guard (effects [review whole] 5).toOption ==
  some ([some (day 5),some (day 5),some (day 5)],List.replicate 5 .tUnknown)
#guard (effects [cut] 4).toOption == some (partialEnds,[.tTrue,.tTrue,.tTrue,.tTrue,.tFalse])
#guard (effects [cut] 5).toOption ==
  some (partialEnds,[.tUnknown,.tUnknown,.tTrue,.tTrue,.tUnknown])
#guard (effects [cut] 7).toOption == (effects [cut] 5).toOption
#guard (effects [review whole 7,cut,cut] 5).toOption ==
  some ([some (day 5),some (day 5),some (day 7)],[.tUnknown,.tUnknown,.tTrue,.tTrue,.tUnknown])
#guard (effects [cut,review whole 7] 7).toOption ==
  some ([some (day 5),some (day 5),some (day 7)],List.replicate 5 .tUnknown)

private def accepts (e : Edition) (sibling := right) :=
  (e.validate [{subject with rules := [left,sibling]}]).isOk

#guard !accepts (part "other")
#guard !accepts {whole with norm := some ⟨left.id⟩}
#guard !accepts {part "A" with fromDate := none}
#guard !accepts {part "A" with target := ⟨subject.statuteId,none⟩}
#guard !accepts (part "A") {right with source := {source with sha256 := "different"}}
#guard !accepts (part "A") {right with norms := []}
#guard !accepts (part "A") {right with additional := [left.primary]}
#guard !accepts (part "A") {right with norms := right.norms ++ left.norms}
#guard accepts whole {right with norms := []}

-- Naming A cannot bypass the bar on an authority reviewing its own text.
#guard (normReviews [subject] [⟨right.id,.event "boundary"⟩] (day 9)
  [{cut with input := record "boundary" (day 5) ["qualified"]}]).toOption.isNone
#guard (effects [{cut with input := record "boundary" (day 5) []}] 5).toOption.isNone

end LexKernel.PartialReviewTests
