import LexKernel.Application.Evaluate

namespace LexKernel.HistoryTests

-- A reader can select an existing trace but cannot replace a current
-- result, swap the closure layer, or inject an unrelated fixed point.
example (a _b : HistoryEffects) : HistoryEffects := by
  fail_if_success exact {a with current := _b.current}
  exact a

example (a : EffectLayers) : EffectLayers := by
  fail_if_success exact {a with closure := a.epistemic}
  exact a

example (p : Program) (c : Case) (_foreign : Semantics.RefEvalResult) :
    Except String (List TransitionRecord) := by
  fail_if_success exact p.transitions c _foreign
  exact (p.effectsAt c .pleadingClosure).transitions

example (p : Program) (c : Case) (_foreign : Semantics.RefEvalResult) :
    List ObligationRecord := by
  fail_if_success exact p.obligations c _foreign
  exact (p.effectsAt c .pleadingClosure).obligations

example {p : Program} (a : Application.CheckedEffects p) (_c : Case) : Application.CheckedEffects p := by
  fail_if_success exact {a with input := _c}
  exact a

example {p : Program} (a : Application.DependencyTrace p) (_run : Application.CheckedEffects p) :
    Application.DependencyTrace p := by
  fail_if_success exact {a with execution := _run}
  exact a

private def jan : Date := ⟨2026,1,1⟩
private def feb : Date := ⟨2026,2,1⟩
private def mar : Date := ⟨2026,3,1⟩
private def apr : Date := ⟨2026,4,1⟩

private def spec : TransitionSpec :=
  ⟨"grant","A","B","asset","J","change","exercised","receipt",0,"status",none⟩

private def grant : StatutoryRule where
  id := "grant"
  title := "sample"
  source := ⟨"source","test",jan,none,"fixture"⟩
  proponent := "A"
  pre := .fact "authorized" "sample"
  primary := .position (.power "A" "B" {id := "change"})

private def change (event : String) (stop : Bool) : StatutoryRule :=
  let s := {spec with event}
  { grant with
    id := event
    pre := s.condition s.authorization "exercised"
    transition := some s
    terminatesState := stop
    anchor := event
    primary := .institution "state" ["asset"] }

private def input (date : Date) : Case :=
  {timeline := ⟨apr,fun k => if k == "receipt" then some feb else if k == "end" then some date else none⟩
   fact := fun k => if k == "authorized" || k == "exercised" then some (.flag true) else none
   slot := fun _ => none}

private def factDate (d : Date) (k : String) :=
  if ["authorized","exercised"].contains k then some d else none
private def filingDate (d : Date) (k : String) :=
  if ["receipt","end"].contains k then some d else none

private def run (rules : List StatutoryRule) (c := input mar) : Except String (Truth3 × Truth3) := do
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules}] c
  let rs ← (p.effectsAt c .pleadingClosure).transitions
  let some r := rs.find? (·.rule == "receipt") | throw "missing act"
  return (r.act.power,r.state c rs)

private def start := change "receipt" false

-- A request is not evidence of an exercise, a resulting state, or
-- the lawfulness of the act, even when these have Boolean encodings.
private def inquiryAlias (key : String) :=
  let s := {spec with lawful := some "lawful"}
  let request := {grant with
    id := "request", primary := .institution "question" []
    pre := .both (.fact key "request") (.slot (.legal "scope" "applies"))}
  (checkedRules [{
    lawPath := "test",title := "test",statuteId := "sample",
    rules := [grant,{start with transition := some s},request],
    inputs := [.assessmentContext "scope" key]}]).toOption.isSome

#guard inquiryAlias "hearing"
#guard !inquiryAlias spec.exercise
#guard !inquiryAlias spec.observed
#guard !inquiryAlias "lawful"

private def subject : Position := .liability "B" "A" {id := "change"}
private def bySubject (p : Position) := {start with
  pre := spec.condition (.supportedBy grant.id (.position p)) "exercised"}

#guard (run [grant,bySubject subject]).toOption == some (.tTrue,.tTrue)
#guard (run [{grant with primary := .position subject},start]).toOption == some (.tTrue,.tTrue)
#guard (run [grant,bySubject subject.opposite]).toOption.isNone
#guard (run [grant,bySubject (.liability "A" "B" {id := "change"})]).toOption.isNone
#guard (run [grant,bySubject (.liability "B" "A" {id := "change",refrain := true})]).toOption.isNone
#guard (run [grant,bySubject (.liability "B" "A" {id := "change",qualifiers := [("asset","other")]})]).toOption.isNone

private def stop := change "end" true
private def incomplete := {grant with source := {grant.source with startDate := mar}}
private def late := {incomplete with closedHistory := true}
private def expired := {grant with source := {grant.source with endDate := some mar}}

-- Absent history leaves a named path open even when another producer exists.
#guard (run [incomplete,start]).toOption == some (.tUnknown,.tUnknown)
#guard (run [incomplete,{grant with id := "other"},start]).toOption == some (.tUnknown,.tUnknown)
#guard (run [late,start]).toOption == some (.tFalse,.tUnknown)
#guard (run [grant,start] {input mar with evidenceFrom := factDate mar}).toOption ==
  some (.tUnknown,.tUnknown)
#guard (run [expired,start]).toOption == some (.tTrue,.tTrue)
#guard (run [grant,start,stop]).toOption == some (.tTrue,.tFalse)
#guard (run [stop,start,grant]).toOption == some (.tTrue,.tFalse)
#guard (run [grant,start,stop] (input feb)).toOption == some (.tTrue,.tUnknown)
#guard (run [grant,stop,start] (input feb)).toOption == some (.tTrue,.tUnknown)
#guard (run [grant,start,stop] (input jan)).toOption == some (.tTrue,.tTrue)

private def first := { change "end" false with
  primary := .position (.power "A" "B" {id := "advance"}) }
private def secondSpec := { spec with power := "end", act := "advance" }
private def second := { start with
  pre := secondSpec.condition secondSpec.authorization "exercised"
  transition := some secondSpec }
private def febGrant := {grant with closedHistory := true, source := {grant.source with startDate := feb}}

#guard (run [febGrant,first,second] (input jan)).toOption == some (.tFalse,.tUnknown)
#guard (run [second,first,febGrant] (input jan)).toOption == some (.tFalse,.tUnknown)
#guard (run [grant,first,second] (input jan)).toOption == some (.tTrue,.tTrue)

private def historicalConditions : Except String (List Judgment) := do
  let k := Judgment.institution "premise" []
  let now := {late with id := "now", primary := k}
  let conditional := {expired with pre := .judgment k}
  let c := {input mar with stipulations := [(k,.tTrue)]}
  let rules := [now,conditional,start]
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules}] c
  let layers := p.effectLayers c
  let run := layers.closure
  let some earlier := run.snapshot feb | throw "missing exercise"
  unless earlier.program.rules.any (·.id == expired.id) &&
      !run.current.program.rules.any (·.id == expired.id) && (run.snapshot jan).isNone do
    throw "mixed editions"
  -- Reuse the reader in different orders. Its historical dependencies
  -- belong to a particular node, even when the graph is shared.
  let (_,read) := p.historyTrace c run.layer
  let judgment := p.rules.length + p.keys.indexOf start.primary
  for prior in [run.prior,read] do
    unless (prior 1).stipulations == [k] && (prior 0).stipulations.isEmpty &&
        (prior judgment).stipulations == [k] && (prior 1).stipulations == [k] do
      throw "mixed historical dependencies"
  return Semantics.Justification.stipulationDependencies p c layers.decision
    run.compiled run.compiled.graph run.prior 1

#guard historicalConditions.toOption == some [.institution "premise" []]

-- Only a dormant branch declares the two proof questions. Their
-- presence can select a result without reading either proof value.
private def proof (id : String) : ConditionExpr := .slot (.proof ⟨id,id,"A",.highProbability⟩)
private def detail : ConditionExpr :=
  .guarded ["authorized"]
    (.guarded ["x","y","event"] grant.pre (.neg grant.pre))
    (.guarded ["z"] (proof "z")
      (.both (.both (proof "x") (proof "y")) (.temporal (.onOrBefore "event" "receipt"))))

private def selectorCase (given : List String) (event := false) : Case :=
  let c := input mar
  {c with
    slot := fun k => if given.contains k then some (.disproved .highProbability) else none
    timeline := {c.timeline with event := fun k =>
      if k == "event" && event then some jan else c.timeline.event k}}

private def selectionTest (c : Case) (expected : List String) (truth : Truth3)
    (past : Bool) : Except String Unit := do
  let source := if past then expired else grant
  let rule := {source with pre := detail}
  let rules := if past then [rule,start] else [rule]
  let a ← Application.assess [{lawPath := "test", title := "test", statuteId := "sample", rules}] c
  let some i := a.program.rules.findIdx? (·.id == (if past then start.id else rule.id))
    | throw "missing rule"
  let layers := a.execution.layers
  for h in [layers.epistemic,layers.adjudicative,layers.closure] do
    let reads := h.prior i
    unless h.result.ruleTruth i == truth && reads.guardSlots == expected && reads.slots.isEmpty do
      throw "incorrect selector or frozen evidence"
  let t := a.explanation.trace
  unless (t.inputs [i]).allSlots == expected && (t.proofSlotIds none).isEmpty &&
      (t.proofSlotIds (some fun _ => true)).isEmpty do throw "selector licensed a proof"

private def guardExamples : Except String Unit := do
  for past in [false,true] do
    for proc in [Procedure.civilPleading,.openRecord] do
      let sample := fun keys => {selectorCase keys with procedure := proc}
      selectionTest (sample []) [] .tFalse past
      selectionTest (sample ["z"]) [] .tFalse past
      selectionTest (sample ["x","z"]) ["x"] .tTrue past
      for keys in [["x"],["y"],["x","y"]] do selectionTest (sample keys) keys .tTrue past
      let dated := fun d k => if k == "x" then some d else none
      selectionTest {sample ["x"] with evidenceFrom := dated mar} ["x"] .tTrue past
      selectionTest {sample ["x"] with disclosed := dated ⟨2026,5,1⟩} [] .tFalse past
      selectionTest {selectorCase ["x","y"] true with procedure := proc} [] .tTrue past

#guard guardExamples.toOption.isSome

-- Independent support can discharge the value of a stipulation. It
-- cannot show that the detailed branch would have been selected.
private def stipulatedGuard (other : Bool) (keys : List String) : Except String Bool := do
  let k := grant.primary
  let selectors := if other then ["authorized","x"] else ["x"]
  let consumer := {grant with
    id := "consumer", primary := .institution "decision" []
    pre := .guarded selectors (.judgment k) (.both (proof "x") (.neg grant.pre))}
  let c := {selectorCase keys with stipulations := [(k,.tTrue)]}
  let a ← Application.assess [{
    lawPath := "test",title := "test",statuteId := "sample"
    rules := [grant,consumer],stipulable := [k]}] c
  let t := a.explanation.trace
  let reads := t.inputs [1]
  return t.decision.closure.ruleTruth 1 == .tTrue && reads.slots.isEmpty &&
    reads.allSlots == (if other then [] else keys) &&
    reads.allStipulations == (if other then [] else [k.canonical])

#guard [[],["x"]].all fun keys =>
  [false,true].all fun other => (stipulatedGuard other keys).toOption == some true

private def coverage : Except String Truth3 := do
  let tabled := {incomplete with
    id := "tabled", source := {late.source with id := "T"}, primary := .institution "present" []}
  let conditional := {grant with pre := .neg (.judgment tabled.primary)}
  let rules := [tabled,conditional,start]
  let tables : List BiTemporalTable := [⟨"schedule",[⟨"T",mar,none,[],[("fee",50)]⟩]⟩]
  let c := input mar
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules,tables}] c
  let some r := (← (p.effectsAt c .pleadingClosure).transitions).head? | throw "missing act"
  return r.act.power

#guard coverage.toOption == some .tUnknown

#guard (run [grant,start] {input mar with disclosed := factDate ⟨2026,5,1⟩}).toOption ==
  some (.tUnknown,.tUnknown)
#guard (run [grant,start] {input mar with recorded := filingDate ⟨2026,5,1⟩}).toOption ==
  some (.tUnknown,.tUnknown)

private def delayed : InstitutionalAct where
  scope := ⟨["A"],"asset","J",some jan,none⟩
  occurred := some jan
  knownFrom := some mar
  power := .tTrue
  exercise := .tTrue
  lawful := .tUnknown

example : delayed.effective ⟨feb,feb,"A","asset","J"⟩ = .tFalse ∧
    delayed.effective ⟨feb,mar,"A","asset","J"⟩ = .tTrue ∧
    History.holdsAt .tTrue [⟨none,false,.tUnknown⟩] = .tUnknown := by decide

-- The January act takes effect on March 2. A February termination
-- controls the interim state but does not cancel this future effect by default.
private def scheduled :=
  let s := {spec with afterMonths := 2}
  {start with transition := some s, pre := s.condition s.authorization "exercised"}
private def timeline (asOf : Date) (untilDate : Option Date := none) : Case :=
  {input feb with timeline := ⟨asOf,fun k =>
    if k == "receipt" then some jan else if k == "end" then some feb
    else if k == "until" then untilDate else none⟩}
private def state (rules : List StatutoryRule) (c : Case) :=
  (run (grant :: rules) c).toOption.map Prod.snd
private def replace := {stop with supersedes := [scheduled.id]}
#guard state [scheduled,stop] (timeline mar) == some .tFalse
#guard state [scheduled,stop] (timeline mar.next) == some .tTrue
#guard state [stop,scheduled] (timeline apr) == some .tTrue
#guard state [replace,scheduled] (timeline apr) == some .tFalse
#guard state [scheduled,replace] (timeline apr) == some .tFalse
#guard state [scheduled,replace] (input jan) == none

private def limited := {scheduled with effectiveUntil := some "until"}
#guard state [limited,stop] (timeline mar.next (some apr)) == some .tTrue
#guard state [limited,stop] (timeline apr (some apr)) == some .tFalse
#guard state [limited,stop] (timeline apr) == some .tUnknown
#guard state [limited,stop] (timeline apr (some feb)) == none
private def temporary := {replace with effectiveUntil := some "until"}
#guard state [scheduled,temporary] (timeline apr (some apr)) == some .tTrue
#guard state [scheduled,temporary] (timeline apr) == some .tUnknown
#guard state [scheduled,temporary] {timeline apr (some apr) with
  recorded := fun k => if k == "until" then some apr.next else none} == some .tUnknown

private def absent (c : Case) : Case :=
  {c with fact := fun k => if k == "status" then some (.flag false) else c.fact k}
private def permanent := {temporary with permanentSupersession := true}
#guard state [scheduled,permanent] (timeline apr (some apr)) == some .tUnknown
#guard state [permanent,scheduled] (absent (timeline apr.next (some apr))) == some .tFalse
#guard state [scheduled,permanent] (timeline apr (some feb.next)) == some .tTrue
#guard state [scheduled,permanent] (timeline apr) == some .tUnknown
#guard state [scheduled,{stop with permanentSupersession := true}] (timeline apr) == none

-- Only the specified contribution disappears. An independent later start survives.
private def independent := change "another" false
#guard state [scheduled,replace,independent] {timeline apr with timeline := ⟨apr,fun k =>
    if k == "another" then some mar else (timeline apr).timeline.event k⟩} == some .tTrue
#guard state [scheduled,{stop with supersedes := ["missing"]}] (timeline apr) == none
#guard state [scheduled,{stop with supersedes := [stop.id]}] (timeline apr) == none
#guard state [{scheduled with supersedes := [stop.id]},replace] (timeline apr) == none
#guard state [scheduled,{replace with rank := .contract}] (timeline apr) == none
#guard state [scheduled,{replace with primary := .institution "another" []}] (timeline apr) == none

-- Immediate exercises may need a complete set of prerequisites in addition
-- to the power path. The record includes an application date and a filing date.
private def immediate : StatutoryRule :=
  {grant with
    id := "immediate", exerciseAt := some "receipt", anchor := "receipt"
    primary := .institution "immediate" []
    pre := .both spec.authorization (.fact "exercised" "additional prerequisite")}

private def immediateCase (g : StatutoryRule) (c : Case) (act := immediate) :=
  (do
    let p ← buildProgram [{lawPath := "test",title := "test",statuteId := "sample",rules := [g,act]}] c
    let d := p.historyDecision c
    return (p.supportTruth d.closure act act.primary,(p.supportGaps c).map Prod.fst)
    : Except String (Truth3 × List String)).toOption

#guard immediateCase grant (input mar) == some (.tTrue,[])
#guard immediateCase expired (input mar) == some (.tTrue,[])
#guard immediateCase late (input mar) == some (.tFalse,[])
#guard immediateCase incomplete (input mar) == some (.tUnknown,[grant.id])
#guard immediateCase grant {input mar with disclosed := factDate mar} == some (.tTrue,[])
#guard immediateCase grant {input mar with recorded := filingDate mar} == some (.tTrue,[])
#guard immediateCase grant {input mar with recorded := filingDate apr.next} == some (.tUnknown,[])
private def afterExercise (key : String) :=
  {input mar with evidenceFrom := fun k => if k == key then some mar else none}
#guard immediateCase grant (afterExercise "authorized") == some (.tUnknown,[])
#guard immediateCase grant (afterExercise "exercised") == some (.tUnknown,[])

-- The actor is identified in the admitted record. Withholding a detail's
-- later value must not re-enable the summary route for an unidentified actor.
private def guardedAct := {immediate with
  pre := spec.authorization 그리고 .guarded ["alternate"]
    (사실 "alternate" "identified alternate was authorized")
    (사실 "exercised" "summary exercise")}
private def identified := {input mar with
  fact := fun k => if k == "alternate" then some (.flag false) else (input mar).fact k}
#guard immediateCase grant identified guardedAct == some (.tFalse,[])
private def datedActor (d : Date) (k : String) := if k == "alternate" then some d else none
#guard immediateCase grant {identified with evidenceFrom := datedActor mar} guardedAct == some (.tUnknown,[])
#guard immediateCase grant {identified with disclosed := datedActor mar} guardedAct == some (.tFalse,[])
#guard immediateCase grant {identified with disclosed := datedActor apr.next} guardedAct == some (.tTrue,[])
#guard immediateCase grant (input mar) guardedAct == some (.tTrue,[])
-- A date for an entirely absent actor cannot select a different route.
#guard (immediateCase grant (afterExercise "alternate") guardedAct).isNone
#guard immediateCase grant {input mar with
    fact := fun k => if k == "exercised" then some (.flag false) else (input mar).fact k} ==
  some (.tFalse,[])
#guard immediateCase grant {input mar with timeline := ⟨jan,(input mar).timeline.event⟩} ==
  some (.tFalse,[])
#guard immediateCase grant {input mar with timeline := ⟨feb,(input mar).timeline.event⟩} ==
  some (.tTrue,[])
#guard immediateCase grant (input mar) {immediate with pre := .either spec.authorization grant.pre} == none
#guard immediateCase grant (input mar) {immediate with transition := some spec} == none

-- An anchor selected today cannot backdate the exercise provision itself.
private def newAct := {immediate with anchor := "asOf",source := incomplete.source}
#guard immediateCase grant (input mar) newAct == some (.tUnknown,[])
#guard immediateCase grant (input mar) {newAct with closedHistory := true} == some (.tFalse,[])

-- Status can be triggered without anyone exercising a power. Later evidence
-- about the earlier day is relevant. Later eligibility is not retroactive.
private def triggered := {immediate with
  exerciseAt := none, establishedAt := some "receipt", anchor := "asOf"
  pre := .fact "authorized" "sample"}
#guard immediateCase grant (input mar) triggered == some (.tTrue,[])
#guard immediateCase grant (afterExercise "authorized") triggered == some (.tUnknown,[])
#guard immediateCase grant {input mar with disclosed := factDate mar} triggered == some (.tTrue,[])
#guard immediateCase grant {input mar with timeline := ⟨jan,(input mar).timeline.event⟩} triggered ==
  some (.tFalse,[])
#guard (immediateCase grant (input mar) {triggered with primary := grant.primary}).isNone
#guard (immediateCase grant (input mar) {immediate with establishedAt := some "end"}).isNone
#guard (immediateCase grant (input mar) {triggered with establishedAt := some "asOf"}).isNone

-- The contract date selects the text. Receipt on the exclusive end
-- date of that edition fixes the premises without selecting it again.
private def contractCase (asOf : Date) (contract := jan) :=
  {input mar with timeline := ⟨asOf,fun k =>
    if k == "contract" then some contract else (input mar).timeline.event k⟩}
private def savedEdition (r : StatutoryRule) :=
  {r with anchor := "contract", source := {r.source with endDate := some feb}}
#guard immediateCase grant (contractCase feb) (savedEdition immediate) == some (.tTrue,[])
#guard immediateCase grant (contractCase apr) (savedEdition immediate) == some (.tTrue,[])
#guard immediateCase grant (contractCase feb) (savedEdition triggered) == some (.tTrue,[])
#guard immediateCase grant (contractCase apr) (savedEdition triggered) == some (.tTrue,[])
#guard immediateCase grant (contractCase apr) {savedEdition triggered with closedHistory := true} ==
  some (.tTrue,[])
#guard immediateCase grant (contractCase apr feb) {savedEdition triggered with closedHistory := true} ==
  some (.tFalse,[])
#guard immediateCase grant {contractCase apr with evidenceFrom := factDate mar}
  (savedEdition triggered) == some (.tUnknown,[])

-- Today's second grant cannot support a first exercise at an earlier date.
private def succession (date : Date) (reverse : Bool) : Except String Truth3 := do
  let a := {immediate with
    primary := first.primary, exerciseAt := some "end", anchor := "end", id := "end"}
  let b := {immediate with pre := secondSpec.authorization}
  let rules := if reverse then [b,a,grant] else [grant,a,b]
  let c := input date
  let p ← buildProgram [{lawPath := "test",title := "test",statuteId := "sample",rules}] c
  return p.supportTruth (p.historyDecision c).closure b b.primary

#guard (succession jan false).toOption == some .tTrue
#guard (succession feb true).toOption == some .tTrue
#guard (succession mar true).toOption == some .tFalse
#guard (succession mar false).toOption == some .tFalse

-- A scheduled event may be used to compare dates, but may not select
-- a later edition to supply a power at an earlier exercise.
private def scheduledGrant := {late with anchor := "end"}
private def scheduledOpen := {incomplete with anchor := "end"}
private def sameDay := {input mar with timeline := ⟨feb,(input mar).timeline.event⟩}
#guard immediateCase scheduledGrant (input mar) == some (.tFalse,[])
#guard immediateCase scheduledOpen (input mar) == some (.tUnknown,[grant.id])
#guard immediateCase scheduledGrant sameDay == some (.tFalse,[])
#guard immediateCase scheduledOpen sameDay == some (.tUnknown,[grant.id])
#guard (run [scheduledGrant,start]).toOption == some (.tFalse,.tUnknown)
#guard (run [scheduledGrant,start] sameDay).toOption == some (.tFalse,.tUnknown)
private def scheduledComparison :=
  {grant with anchor := "end", pre := .temporal (.nextDay ["receipt"] (some "end"))}
#guard immediateCase scheduledComparison sameDay == some (.tTrue,[])
#guard immediateCase scheduledComparison (input mar) == some (.tTrue,[])

-- Matching only actor or participant membership mixes distinct legal relations.
private def otherStop (a b : String) : List StatutoryRule :=
  let g := {grant with id := "otherGrant", primary := .position (.power a b {id := "change"})}
  let s := {spec with power := g.id, event := "end", actor := a, recipient := b}
  [g,{stop with transition := some s, pre := s.condition s.authorization "exercised"}]

#guard (run ([grant,start] ++ otherStop "A" "C")).toOption == some (.tTrue,.tTrue)
#guard (run (otherStop "C" "A" ++ [grant,start])).toOption == some (.tTrue,.tTrue)
#guard (run ([grant,start] ++ otherStop "B" "A")).toOption == some (.tTrue,.tTrue)
#guard (run ([grant,start] ++ otherStop "A" "B")).toOption == some (.tTrue,.tFalse)
-- Even consistent-looking prior observations may not be shared across scopes.
private def observed := {input apr.next with
  fact := fun k => if k == "status" then some (.flag true) else (input apr.next).fact k}
#guard (run ([grant,start] ++ otherStop "A" "B") observed).toOption == some (.tTrue,.tTrue)
#guard (run ([grant,start] ++ otherStop "A" "C") observed).toOption == none

-- The first public judgment is true. A missing producer used to read
-- exactly that bit, while an invented claim borrowed an existing rule.
private def supportQueries (rules : List StatutoryRule) : Except String (List Truth3) := do
  let c := input mar
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules}] c
  let d := (p.historyDecision c).closure
  let unknown := {grant with id := "notInThisProgram"}
  let altered := {grant with primary := .institution "unrelated" []}
  let all := List.replicate (p.rules.length + p.keys.length + p.origins.length) true
  return [d.ruleTruth p.rules.length, p.supportTruth d grant grant.primary,
    p.supportTruth d unknown unknown.primary,p.supportTruth d altered altered.primary,
    p.supportTruth ⟨all,all⟩ grant grant.primary]

#guard (supportQueries [grant]).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse,.tTrue]
#guard (supportQueries [grant,start]).toOption == some [.tTrue,.tTrue,.tFalse,.tFalse,.tTrue]

-- A queried but missing grant has a private witness row. An independent
-- public producer and even a fabricated true witness cannot substitute.
private def alternateGrant := {grant with id := "anotherGrant"}
#guard (supportQueries [alternateGrant,expired,start]).toOption ==
  some [.tTrue,.tUnknown,.tFalse,.tFalse,.tUnknown]
#guard (supportQueries [alternateGrant,{expired with closedHistory := true},start]).toOption ==
  some [.tTrue,.tFalse,.tFalse,.tFalse,.tFalse]

-- The only power source expired in March. An unresolved factual objection
-- at the February exercise is closed solely by the civil policy.
private def layerState (c : Case) (g := expired) (act := start) :
    Except String (List (Truth3 × Truth3 × Truth3 × Truth3)) := do
  let p ← buildProgram [{lawPath := "test",title := "test",statuteId := "sample",rules := [g,act]}] c
  let layers := p.effectLayers c
  [layers.epistemic,layers.adjudicative,layers.closure].mapM fun e => do
    let [r] ← e.transitions | throw "expected transition"
    return (r.act.power,r.act.exercise,r.act.support,r.state c [r])

private def unsettled := {expired with exc := some (.fact "objection" "objection")}
private def undecided := (Truth3.tUnknown,Truth3.tTrue,Truth3.tUnknown,Truth3.tUnknown)
private def accepted := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tTrue)

#guard (layerState (input mar) unsettled).toOption == some [undecided,undecided,accepted]
#guard (layerState {input mar with procedure := .openRecord} unsettled).toOption ==
  some [undecided,undecided,undecided]

-- The actor bears the risk of failing to prove exercise. That denial
-- cannot establish that the state itself is absent.
private def charged := {start with pre := .both spec.authorization (.both
  (.fact spec.exercise "exercise" (some .highProbability) (some "A"))
  (.temporal (.elapsed spec.event 0)))}
private def weak := {input mar with
  fact := fun k => if k == "exercised" then some (.evidence (.proved .primaFacie)) else (input mar).fact k}
private def denied := (Truth3.tTrue,Truth3.tFalse,Truth3.tFalse,Truth3.tUnknown)
#guard (layerState weak expired charged).toOption ==
  some [(.tTrue,.tUnknown,.tUnknown,.tUnknown),denied,denied]
#guard (layerState {weak with evidenceFrom := fun k =>
  if k == "exercised" then some mar else none} expired charged).toOption ==
  some (List.replicate 3 (.tTrue,.tUnknown,.tUnknown,.tUnknown))

-- The grant existed in February, but the transition rule itself is only
-- covered from March. Its current text cannot resolve that historical gap.
private def laterText := {start with anchor := "asOf",source := incomplete.source}
#guard (layerState (input mar) grant laterText).toOption ==
  some (List.replicate 3 (.tUnknown,.tUnknown,.tUnknown,.tUnknown))
#guard (layerState (input mar) grant {laterText with closedHistory := true}).toOption ==
  some (List.replicate 3 (.tFalse,.tUnknown,.tFalse,.tUnknown))

-- Both the grant and the record-date effect rule expire on March 1.
-- The exercise was authorized on February 1 and its effect began on February 2.
private def oldEffect := {start with anchor := "asOf",source := expired.source}
private def saved := {oldEffect with transitionExpiry := some .survives}
private def ended := {oldEffect with transitionExpiry := some .terminates}
private def view (rs : List StatutoryRule) (c := input mar) :
    Except String (Truth3 × Truth3 × Truth3 × Truth3 × Truth3) := do
  let p ← buildProgram [{lawPath := "test",title := "test",statuteId := "sample",rules := rs}] c
  let rows ← (p.effectsAt c .pleadingClosure).transitions
  let some r := rows.find? (·.rule == start.id) | throw "no completed exercise"
  let some h := r.past | throw "expected prior edition"
  return (h.atOnset,h.beforeEnd,r.act.valid c.timeline.asOf,
    r.act.effective (r.query c.timeline.asOf),r.state c rows)

private def preserved := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tTrue)
private def uncertain := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tUnknown,Truth3.tUnknown)
private def cut := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tFalse,Truth3.tUnknown)
private def on (day : Date) := {input mar with timeline := ⟨day,(input mar).timeline.event⟩}
#guard (run [expired,oldEffect] (on feb.next)).toOption == some (.tTrue,.tTrue)
#guard (view [expired,saved] (on mar)).toOption == some preserved
#guard (view [expired,saved]).toOption == some preserved
#guard (view [expired,oldEffect]).toOption == some uncertain
#guard (view [expired,{saved with transitionExpiry := some .unresolved}]).toOption == some uncertain
#guard (view [expired,ended]).toOption == some cut
#guard (view [expired,{saved with effectiveUntil := some "end"}]).toOption == some cut
#guard (view [expired,{saved with effectiveUntil := some "missing"}]).toOption == some uncertain
#guard (run [expired,saved] (absent (input mar))).toOption.isNone
#guard (run [expired,ended] (absent (input mar))).toOption == some (.tTrue,.tFalse)
#guard (run [expired,{start with transitionExpiry := some .survives}]).toOption.isNone
#guard (run [{grant with transitionExpiry := some .survives},start]).toOption.isNone

-- An explicit later cancellation acts on the state, not on historical
-- validity. An unrelated participant's cancellation cannot be borrowed.
private def withdrawn := (Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tTrue,Truth3.tFalse)
#guard (view [grant,saved,stop]).toOption == some withdrawn
#guard (view [stop,saved,grant]).toOption == some withdrawn
#guard (view ([grant,saved] ++ otherStop "A" "C")).toOption == some preserved
private def withheldStop := {input mar with
  recorded := fun k => if k == "end" then some apr.next else none}
#guard (view [grant,saved,stop] withheldStop).toOption.any (fun x => x.2.2.2.2 == .tUnknown)

-- A replacement text has its own path even when it uses the same digest,
-- source ID, event and judgment. It cannot certify the first exercise.
private def replacement := {laterText with id := "new",closedHistory := true}
#guard (view [expired,saved,replacement]).toOption == some preserved
#guard (run [late,saved,replacement]).toOption == some (.tFalse,.tUnknown)
#guard (run [incomplete,saved,replacement]).toOption == some (.tUnknown,.tUnknown)
#guard (view [unsettled,saved] {input mar with procedure := .openRecord}).toOption ==
  some (.tUnknown,.tUnknown,.tUnknown,.tUnknown,.tUnknown)
#guard (layerState (input mar) unsettled saved).toOption == some [undecided,undecided,accepted]

-- An attack after onset but before repeal defeats continued support.
private def objection := {grant with
  id := "objection",source := {grant.source with startDate := feb.next.next}
  primary := .institution "objection" []
  overrides := [⟨saved.id,.invalidate,.lexSpecialis⟩]}
#guard (view [expired,saved,objection]).toOption == some (.tTrue,.tFalse,.tTrue,.tFalse,.tUnknown)
private def initialObjection := {objection with source := {grant.source with endDate := some feb.next.next}}
#guard (view [expired,saved,initialObjection]).toOption == some (.tFalse,.tTrue,.tTrue,.tFalse,.tUnknown)
#guard (view [expired,saved,{objection with overrides := [],rebuts := [saved.primary]}]).toOption ==
  some (.tTrue,.tFalse,.tTrue,.tFalse,.tUnknown)

-- A recorded exercise whose delay has not matured by the exclusive
-- boundary needs a separate rule. It cannot be promoted by a survival clause.
private def historyIds (r : StatutoryRule) (c := input mar) :
    Except String (List String × List String) := do
  let p ← buildProgram [{lawPath := "test",title := "test",statuteId := "sample",rules := [expired,r]}] c
  let rows ← (p.effectsAt c .pleadingClosure).transitions
  return (p.rules.map (·.id),rows.map (·.rule))
#guard (historyIds saved).toOption == some ([],[start.id])
#guard (historyIds {saved with source := {saved.source with endDate := some feb.next}}).toOption ==
  some ([],[])
#guard (historyIds {saved with transition := scheduled.transition,pre := scheduled.pre}).toOption ==
  some ([],[])
#guard (historyIds saved {input mar with recorded := filingDate apr.next}).toOption == some ([],[])

-- A client receives the prior source separately from current statutory support.
private def pastOutput (slice : List String) : Except String (List String) := do
  let laws : List StatutePackage :=
    [{lawPath := "test",title := "test",statuteId := "sample",rules := [expired,saved,alternateGrant]}]
  let j ← Application.evaluate laws (input mar) slice
  let rows ← (← j.getObjVal? "transitions").getArr?
  let some row := rows[0]? | return []
  let history ← row.getObjVal? "priorEdition"
  let fields := ["source","untilExclusive","sha256","onset","atOnset","beforeEnd","onExpiry"]
  let details ← fields.mapM fun k => do (← history.getObjVal? k).getStr?
  return (← (← row.getObjVal? "state").getStr?) :: details
#guard (pastOutput []).toOption ==
  some ["true","source",mar.iso,"fixture",feb.next.iso,"true","true","survives"]
#guard (pastOutput [alternateGrant.id]).toOption == some []
#guard (pastOutput [saved.id]).toOption.isNone

end LexKernel.HistoryTests
