import LexKernel.CivilReview

/-! Only the civil scope rules are statutory. Signed dispositions, priority
    warrants and the successor are hypotheses of these examples. -/
namespace LexKernel.CivilReviewTests
open Priority JudicialConflict CivilReview Laws.Statutes.CivilProcedureAct

private def issued : Date := ⟨2026,12,7⟩
private def deadline : Date := ⟨2026,12,21⟩
private def issue : Issue := ⟨"A","B","claim","J",issued,"act",.enforceability "payment"⟩
private def a : Candidate := ⟨"a",issue,true,issued,issued,"record a"⟩
private def b : Candidate := ⟨"b",issue,false,issued,issued,"record b"⟩
private def c : Candidate := {a with producer := "c"}
private def d : Candidate := {b with producer := "d"}

private def rule (name : String) (pre : ConditionExpr) (key : Judgment) : StatutoryRule where
  id := name
  title := "fixture"
  source := ⟨"fixture","fixture",issued,none,"fixture"⟩
  proponent := "A"
  pre := pre
  primary := key

private def disposition (r : Candidate) :=
  rule r.producer (.fact r.producer "signed disposition") (r.issue.finding r.affirmed)

private def prefer (x y : Candidate) :=
  let id := x.producer ++ y.producer
  rule id (.slot (.legal id "priority in this proceeding"))
    (priority x.issue x.producer y.producer)

private def grant := rule "grant" issue.premise (.institution "grant" [])
private def unlessGranted := {rule "unless" (.fact "ground" "ground") (.institution "unless" []) with
  exc := some issue.premise}

private def law (rules : List StatutoryRule) : List StatutePackage :=
  [{lawPath := "test",title := "test",statuteId := "test",rules}]

private def common (e : Candidate) (key : String) := observation e "" key
private def entries := [a,b,c,d]

private def trueKeys := "ground" :: entries.flatMap fun e =>
  [e.producer,common e "civilNoTimelyAppeal",common e "civilOtherFinalityRequirements",
    observation e "A" "civilNamedParty",observation e "B" "civilNamedParty"]
private def falseKeys := entries.map (common · "civilSetOffIssue")
private def deadlines := entries.map (common · "civilAppealLastDay")
private def scopeQuestions := entries.flatMap fun e => [common e sameIssue.id,common e operativePart.id]

private def raw : Case where
  timeline := ⟨deadline.next,fun k => if deadlines.contains k then some deadline else none⟩
  fact := fun k => if trueKeys.contains k then some (.flag true)
    else if falseKeys.contains k then some (.flag false) else none
  slot := fun k => if entries.any (fun e => common e orderText.id == k) then
    some (.proved .highProbability) else none
  assessment := fun k => if scopeQuestions.contains k then
    some ⟨true,"fixture","the operative part concerns the same disputed claim"⟩
    else if ["ab","ba","ac","cb","cd","da","bc"].contains k then
      some ⟨true,"hypothesis","the stated priority ground applies"⟩ else none

private def run (xs : List Candidate) (gs : List StatutoryRule) (input := raw) :=
  CivilReview.run ⟨false,false⟩ issue xs (law (xs.map disposition ++ gs)) (law [grant,unlessGranted]) input

private def check (xs : List Candidate) (gs : List StatutoryRule) (input := raw) :
    Option (Bool × List Truth3) := do
  let t ← (run xs gs input).toOption
  return (t.paths.conflict,[t.paths.answer,t.support grant.id grant.primary,
    t.support unlessGranted.id unlessGranted.primary])

private def unknown := [Truth3.tUnknown,.tUnknown,.tUnknown]
private def yes := [Truth3.tTrue,.tTrue,.tFalse]
private def no := [Truth3.tFalse,.tFalse,.tTrue]

#guard check [a,b] [] == some (true,unknown)
#guard check [a,b] [prefer a b] == some (true,yes)
#guard check [b,a] [prefer a b] == some (true,yes)
#guard check [a,b] [prefer b a] == some (true,no)
#guard check [a,b] [prefer a b,prefer b a] == some (true,unknown)
#guard check [a,b,c] [prefer a b,prefer b c,prefer c a] == some (true,unknown)
#guard check [a,b,c,d] [prefer a b,prefer c d] == some (true,yes)
#guard check [a,b,c,d] [prefer a b] == some (true,unknown)

private def indirect (input : Case) : Option Bool := do
  let t ← (run [a,b,c] [prefer a c,prefer c b] input).toOption
  return stronger t.paths.first.order "a" "b"

private def hidden (k : String) : Case := {raw with
  disclosed := fun s => if s == k then some deadline.next.next else none}

#guard indirect raw == some true
#guard indirect (hidden "c") == some false

private def authority := rule "authority" (.slot (.legal "ab" "authority in this proceeding"))
  (.institution "authority" ["a","b"])
private def derived := {prefer a b with
  pre := .both (.supportedBy authority.id authority.primary) (.fact "ground" "ground") }
#guard check [a,b] [authority,derived] == some (true,yes)
#guard check [a,b] [authority,derived] (hidden "ab") == some (true,unknown)

-- An unrecorded or unresolved c cannot convey priority via an ordinary
-- rule dependency that bypasses the graph's endpoint checks.
private def laterC := {c with recorded := deadline.next.next}
private def viaC := {prefer a b with pre := .supportedBy "cb" (prefer c b).primary}
#guard check [a,b,laterC] [prefer c b] == some (true,unknown)
#guard check [a,b,laterC] [prefer c b,viaC] == none
#guard check [a,b,c] [prefer c b,viaC] (hidden "c") == none
#guard check [a,b,laterC] [prefer c b,{viaC with pre := .judgment (prefer c b).primary}] == none
#guard check [a,b,laterC] [prefer c b,{viaC with pre := .normValid "cb"}] == none
#guard check [a,b,laterC] [{viaC with pre := .normValid "c"}] == none
private def comparisonNorm : NormRef := ⟨⟨"comparison"⟩,(prefer c b).primary⟩
#guard check [a,b,laterC] [{prefer c b with norms := [comparisonNorm]},
    {prefer a b with normPremises := [comparisonNorm]}] == none
#guard check [a,b,laterC] [{prefer c b with additional := [(prefer a b).primary]}] == none
#guard check [a,b,laterC] [prefer a b,{prefer c b with rebuts := [(prefer a b).primary]}] == none

private def rebut := {rule "rebut" (.fact "ground" "ground") (.institution "rebut" []) with
  rebuts := [(prefer a b).primary]}
#guard check [a,b] [prefer a b,rebut] == some (true,unknown)
#guard check [a,b] [prefer a b] (hidden "ab") == some (true,unknown)
#guard check [a,b] [prefer a b,prefer b a] (hidden "ba") == some (true,unknown)
#guard check [a,b] [prefer b a] (hidden "b") == some (false,unknown)
#guard check [a,b] [prefer a b] (hidden "b") == some (false,yes)
#guard check [a,b] [] (hidden (common b sameIssue.id)) == some (false,unknown)
#guard check [a,b] [] (hidden (common b "civilOtherFinalityRequirements")) == some (false,unknown)
#guard check [a,{b with recorded := deadline.next.next}] [prefer b a] == some (false,yes)
#guard check [a,{b with issue := {issue with opponent := "C"}}] [] == some (false,yes)
#guard check [a] [] {raw with timeline := {raw.timeline with asOf := deadline}} == some (false,unknown)

-- One prospective successor. A is a party, B needs an independent ground.
private def succession (day : Date) : Case := {raw with
  timeline := ⟨deadline.next,fun k =>
    if k == observation b "B" "civilSuccessionDate" then some day else raw.timeline.event k⟩
  fact := fun k =>
    if k == observation b "B" "civilNamedParty" then some (.flag false)
    else if k == common b "civilWithoutArgument" then some (.flag true)
    else raw.fact k
  assessment := fun k =>
    if k == observation b "B" successor.id then some ⟨true,"fixture","B qualifies as successor"⟩
    else if [custodian.id,beneficiary.id].any (fun s => k == observation b "B" s)
      then some ⟨false,"fixture","no independent personal basis"⟩ else raw.assessment k}

-- A weak proof cannot supply, or discharge, an unresolved legal assessment.
private def openAppeal : Case := {raw with
  timeline := ⟨deadline.next,fun k =>
    if k == common b "civilAppealDate" then some issued.next else raw.timeline.event k⟩}
private def undecidedScope (c : Case) (layer : Semantics.EvalLayer) : Option (List Truth3) := do
  let t ← (CivilReview.run ⟨false,false⟩ issue [a,b] (law [disposition a,disposition b])
    (law [grant,unlessGranted]) c layer).toOption
  return [t.paths.answer,t.support grant.id grant.primary,t.support unlessGranted.id unlessGranted.primary]

#guard [Semantics.EvalLayer.epistemic,.adjudicative,.pleadingClosure].all fun l =>
  undecidedScope openAppeal l == some unknown &&
    undecidedScope (hidden (common b sameIssue.id)) l == some unknown
#guard check [a,b] [] {openAppeal with
  slot := fun k => if k == common b admissibleAppeal.id then some (.proved .primaFacie)
    else raw.slot k} == none
#guard check [a,b] [] {raw with
  slot := fun k => if k == common b sameIssue.id then some (.proved .primaFacie)
    else raw.slot k} == none

#guard check [a,b] [prefer b a] (succession ⟨2026,12,6⟩) == some (false,yes)
#guard check [a,b] [prefer b a] (succession issued) == some (false,unknown)
#guard check [a,b] [prefer b a] (succession issued.next) == some (true,no)

private def offset (n : Int) : Case := {raw with
  fact := fun k =>
    if [common b "civilSetOffIssue",common b "civilSetOffDecided"].contains k then some (.flag true)
    else if k == common b "civilSetOffQueryWon" then some (.number n)
    else if k == common b "civilSetOffOpposedWon" then some (.number 100)
    else raw.fact k}

#guard check [a,b] [prefer b a] (offset 100) == some (true,no)
#guard check [a,b] [] (offset 100) == some (true,unknown)
#guard check [a,b] [] (offset 101) == some (true,unknown)
#guard check [a,b] [prefer b a] (offset 101) == some (true,unknown)
#guard check [a,b] [prefer a b] (offset 101) == some (true,yes)
#guard check [a,b] [prefer b a] (offset (-1)) == none
#guard check [a,b] [] (offset 0) == none

-- Both decisions cover the same requested prefix of the claim.
private def bothOffset (n : Int) : Case := {(offset n) with
  fact := fun k =>
    if [common a "civilSetOffIssue",common a "civilSetOffDecided"].contains k then some (.flag true)
    else if k == common a "civilSetOffOpposedWon" then some (.number 100)
    else (offset n).fact k}
#guard common a "civilSetOffQueryWon" == common b "civilSetOffQueryWon"
#guard common a "civilSetOffOpposedWon" != common b "civilSetOffOpposedWon"
#guard check [a,b] [] (bothOffset 100) == some (true,unknown)
#guard check [a,b] [] (bothOffset 101) == some (true,unknown)
#guard check [a,b] [] {(bothOffset 100) with
  disclosed := fun k => if k == queryAmount issue then some deadline.next.next else none} ==
    some (false,unknown)

private def portions (xs : List Candidate) (gs : List StatutoryRule) (input : Case)
    (limits : Limits := []) : Option (List (Option WonRange × Bool × Truth3) × List Truth3) := do
  let t ← (CivilReview.run ⟨false,false⟩ issue xs (law (xs.map disposition ++ gs))
    (law [grant,unlessGranted]) input (limits := limits)).toOption
  return (t.paths.parts.map fun p => (p.portion,p.conflict,p.answer),
    [t.paths.answer,t.support grant.id grant.primary,t.support unlessGranted.id unlessGranted.primary])

private def left : WonRange := ⟨0,100,by decide⟩
private def right : WonRange := ⟨100,101,by decide⟩
private def splitResult (v : Truth3) := some ([(some left,true,v),(some right,false,Truth3.tTrue)],unknown)
#guard portions [a,b] [] (offset 101) == splitResult .tUnknown
#guard portions [b,a] [prefer b a] (offset 101) == splitResult .tFalse
#guard portions [a,b] [prefer b a] (bothOffset 101) ==
  some ([(some left,true,.tFalse),(some right,false,.tUnknown)],unknown)

-- Non-overlapping holdings never conflict. A gap blocks either polarity.
private def ordinary : Case := {raw with
  fact := fun k => if k == queryAmount issue then some (.number 101) else raw.fact k}
#guard portions [a,b] [prefer b a] ordinary [("a",left),("b",right)] ==
  some ([(some left,false,.tTrue),(some right,false,.tFalse)],unknown)
#guard portions [a,c] [] ordinary [("a",left),("c",right)] ==
  some ([(some left,false,.tTrue),(some right,false,.tTrue)],yes)
#guard portions [b] [] ordinary [("b",right)] ==
  some ([(some left,false,.tUnknown),(some right,false,.tFalse)],unknown)
#guard portions [a,b] [prefer b a] (offset 101) [("b",right)] ==
  some ([(some left,false,.tTrue),(some right,false,.tTrue)],yes)
#guard portions [a,b] [] ordinary [("a",left),("a",right)] == none
#guard portions [a] [] ordinary [("b",left)] == none
#guard portions [a] [] raw [("a",left)] == none

-- The priority bridge through c exists only where c applies.
#guard portions [a,b,c] [prefer a c,prefer c b] ordinary [("c",left)] ==
  some ([(some left,true,.tTrue),(some right,true,.tUnknown)],unknown)
#guard portions [a,b] [] {(offset 101) with
  disclosed := fun k =>
    if k == common b "civilSetOffOpposedWon" then some deadline.next.next else none} ==
  some ([(some ⟨0,101,by decide⟩,false,.tUnknown)],unknown)
#guard portions [a,b] [] (offset 1000000000000) ==
  some ([(some left,true,.tUnknown),(some ⟨100,1000000000000,by decide⟩,false,.tTrue)],unknown)

private def impossible : Date := ⟨2027,2,30⟩
#guard check [a] [] {raw with timeline := ⟨⟨2027,3,5⟩,fun k =>
  if k == common a "civilAppealLastDay" then some impossible else none⟩} == none
#guard check [a,b] [] (succession impossible) == none
private def invalidDate (key k : String) := if k == key then some impossible else none

-- The record for b remains subject to validation even when its only
-- permitted won lies strictly beyond the query.
private def excluded (input : Case) := portions [a,b] [] input [("b",right)]
#guard excluded (offset 100) == some ([(some left,false,.tTrue)],yes)
#guard excluded {(offset 100) with timeline := ⟨raw.timeline.asOf,fun k =>
  if k == common b announced then some issued else raw.timeline.event k⟩} == none
#guard excluded {(offset 100) with
  recorded := invalidDate (common b "civilAppealLastDay")} == none
#guard excluded {(offset 100) with
  fact := fun k =>
    if k == observation b "B" successor.id then some (.flag true) else (offset 100).fact k} == none
#guard excluded {(offset 100) with
  fact := fun k =>
    if k == observation b "A" "civilNamedParty" then some (.number 1) else (offset 100).fact k} == none

#guard check [a] [] {raw with recorded := invalidDate (common a "civilAppealLastDay")} == none
#guard check [a] [] {raw with evidenceFrom := invalidDate (common a sameIssue.id)} == none
#guard check [a,b] [prefer a b] {raw with disclosed := invalidDate "ab"} == none
#guard check [a] [] {raw with
  timeline := ⟨deadline.next,fun k => if k == common a announced then some issued.next
    else raw.timeline.event k⟩} == none
#guard check [a] [prefer a b] == none
#guard check [a] [prefer a a] == none
#guard check [a,b] [] {raw with stipulations := [(priority issue "b" "a",.tTrue)]} == none
#guard check [a,b] [prefer a b] {raw with
  assessment := fun _ => some ⟨true,"","unsupported"⟩} == none

-- An open docket can contain another opponent. An open comparison
-- relation cannot exclude a reverse path, even with a direct warrant.
private def incomplete (coverage : Coverage) (xs : List Candidate) (gs : List StatutoryRule) := do
  let t ← (CivilReview.run coverage issue xs (law (xs.map disposition ++ gs))
    (law [grant,unlessGranted]) raw).toOption
  return [t.paths.answer,t.support grant.id grant.primary,
    t.support unlessGranted.id unlessGranted.primary]

#guard incomplete {} [a] [] == some unknown
#guard incomplete ⟨false,true⟩ [a] [] == some yes
#guard incomplete ⟨false,true⟩ [a,b] [prefer a b] == some unknown
#guard incomplete ⟨true,false⟩ [a,b] [prefer a b] == some unknown
#guard incomplete ⟨false,false⟩ [a,b] [prefer a b] == some yes

-- A custom callback can return a previous closed review. The official
-- open question cannot use that answer even with identical observations.
private def reopened := do
  let xs := [a,b]
  let before := law (xs.map disposition ++ [prefer a b])
  let after := law [grant,unlessGranted]
  let closed ← CivilReview.run ⟨false,false⟩ issue xs before after raw
  let custom ← JudicialConflict.runWith issue xs before after raw .pleadingClosure
    (fun _ => true) (fun _ _ _ => pure closed.paths) Review.answer
  let actual ← CivilReview.run ⟨true,false⟩ issue xs before after raw
  return (custom.support grant.id grant.primary,actual.paths.answer,actual.support grant.id grant.primary)

#guard reopened.toOption == some (.tTrue,.tUnknown,.tUnknown)

example {coverage i rs ps qs c layer limits} (r : CivilReview.Result coverage i rs ps qs c layer limits)
    (_custom : Reviewed Review Review.answer) (_coverage : Coverage) (_limits : Limits)
    (_entries : List Candidate) (_other : Case) :
    CivilReview.run coverage i rs ps qs c layer limits = .ok r := by
  fail_if_success have : CivilReview.Result coverage i rs ps qs c layer limits := _custom
  fail_if_success have : CivilReview.Result _coverage i rs ps qs c layer limits := r
  fail_if_success have : CivilReview.Result coverage i rs ps qs c layer _limits := r
  fail_if_success have : CivilReview.Result coverage i _entries ps qs c layer limits := r
  fail_if_success have : CivilReview.Result coverage i rs ps qs _other layer limits := r
  exact r.replay

end LexKernel.CivilReviewTests
