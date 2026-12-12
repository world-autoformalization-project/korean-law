import LexKernel.Semantics.Justification

namespace LexKernel.HistoryTests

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

private def run (rules : List StatutoryRule) (c := input mar) : Except String (Truth3 × Truth3) := do
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules}] c
  let rs ← p.transitions c (p.historyDecision c).closure
  let some r := rs.find? (·.rule == "receipt") | throw "missing act"
  return (r.act.power,r.state c rs)

private def start := change "receipt" false
private def stop := change "end" true
private def incomplete := {grant with source := {grant.source with startDate := mar}}
private def late := {incomplete with closedHistory := true}
private def expired := {grant with source := {grant.source with endDate := some mar}}

-- Absent history leaves a named path open even when another producer exists.
#guard (run [incomplete,start]).toOption == some (.tUnknown,.tUnknown)
#guard (run [incomplete,{grant with id := "other"},start]).toOption == some (.tUnknown,.tUnknown)
#guard (run [late,start]).toOption == some (.tFalse,.tUnknown)
#guard (run [grant,start] {input mar with evidenceFrom := fun _ => some mar}).toOption ==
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
  let (compiled,history) := p.historyTrace c .pleadingClosure
  return Semantics.Justification.stipulationDependencies p c (p.historyDecision c)
    compiled compiled.graph history 1

#guard historicalConditions.toOption == some [.institution "premise" []]

private def coverage : Except String Truth3 := do
  let tabled := {incomplete with
    id := "tabled", source := {late.source with id := "T"}, primary := .institution "present" []}
  let conditional := {grant with pre := .neg (.judgment tabled.primary)}
  let rules := [tabled,conditional,start]
  let tables : List BiTemporalTable := [⟨"schedule",[⟨"T",mar,none,[],[("fee",50)]⟩]⟩]
  let c := input mar
  let p ← buildProgram [{lawPath := "test", title := "test", statuteId := "sample", rules,tables}] c
  let some r := (← p.transitions c (p.historyDecision c).closure).head? | throw "missing act"
  return r.act.power

#guard coverage.toOption == some .tUnknown

#guard (run [grant,start] {input mar with disclosed := fun _ => some ⟨2026,5,1⟩}).toOption ==
  some (.tUnknown,.tUnknown)
#guard (run [grant,start] {input mar with recorded := fun _ => some ⟨2026,5,1⟩}).toOption ==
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

end LexKernel.HistoryTests
