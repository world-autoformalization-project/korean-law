import LexKernel.Semantics.CausalComposition

/-! Synthetic exercises, branching dependencies and simultaneous changes. -/
namespace LexKernel.CausalComposition.Tests
open LocalEffects

private def day (n : Nat) : Date := ⟨2026,1,n⟩

private def grant : StatutoryRule where
  id := "grant"
  title := "fixture"
  source := ⟨"source","test",day 1,none,"fixture"⟩
  proponent := "A"
  pre := .fact "power" "power"
  primary := .position (.power "A" "B" {id := "permit"})

private def spec (key state : String) : TransitionSpec :=
  ⟨"grant","A","B","site","J","permit",key ++ "-done",key,0,state,none⟩

private def change (key state : String) (ends := false) : StatutoryRule :=
  let s := spec key state
  {grant with
    id := key,pre := s.condition s.authorization s.exercise,
    primary := .institution state ["site"],transition := some s,terminatesState := ends}

private def exercise (key : String) : StatutoryRule :=
  let s := spec key key
  {grant with
    id := key,pre := .both s.authorization (.fact s.exercise s.exercise),
    primary := .institution key ["site"],exerciseAt := some key}

private def law (xs : List StatutoryRule) : StatutePackage :=
  {statuteId := "sample",title := "fixture",lawPath := "fixture",rules := grant :: xs}

private def events (dates : List (String × Nat)) : Case where
  timeline := ⟨day 9,fun k => (dates.lookup k).map day⟩
  fact _ := none
  slot _ := none

private def input (dates : List (String × Nat)) : Case :=
  {events dates with fact := fun k =>
    if k == "power" || k.endsWith "-done" then some (.flag true) else none}

private def runCase (rows : List StatutoryRule) (c : Case) (needs : List Need)
    (target : String) (clock : Clock := {}) (initial : State := fun _ => .tFalse)
    (layer := Semantics.EvalLayer.adjudicative) : Option Truth3 :=
  (run [law rows] c needs target initial clock layer).toOption.map Result.answer

private def chain := [change "issue" "permit",exercise "inspect",exercise "publish",
  change "register" "registry",exercise "deliver"]
private def edges : List Need := [⟨"deliver","register",true⟩,⟨"register","inspect",true⟩,
  ⟨"register","publish",true⟩,⟨"inspect","issue",true⟩,⟨"publish","issue",true⟩]
private def schedule (d := 2) := input [("issue",d),("inspect",4),("publish",5),
  ("register",6),("deliver",8)]
private def result (c : Case) := runCase chain c edges "deliver"

#guard result (schedule 2) == some .tTrue
#guard runCase chain.reverse (schedule 2) edges.reverse "deliver" == some .tTrue
#guard result (schedule 4) == some .tFalse
#guard result (schedule 5) == some .tFalse
#guard result {schedule 2 with
  fact := fun k => if k == "inspect-done" then some (.flag false) else (schedule 2).fact k} == some .tFalse
#guard result {schedule 2 with
  fact := fun k => if k == "publish-done" then none else (schedule 2).fact k} == some .tUnknown

-- A later record, or evidence that only becomes applicable later, cannot
-- establish authority at the earlier exercise even if the state looks settled now.
private def delayed := {schedule 2 with
  disclosed := fun k => if k == "power" then some (day 3) else none}
#guard result delayed == some .tUnknown
#guard result {schedule 2 with
  evidenceFrom := fun k => if k == "power" then some (day 3) else none} == some .tUnknown
#guard result {schedule 2 with
  recorded := fun k => if k == "inspect" then some (day 7) else none} == some .tUnknown
#guard result {schedule 2 with
  fact := fun k => if k == "power" then some (.flag false) else (schedule 2).fact k} == some .tFalse
#guard runCase chain (schedule 2) [⟨"inspect","typo",false⟩] "inspect" == none

private def pair := [exercise "a",exercise "b"]
private def same := input [("a",3),("b",3)]
private def first : Clock := ⟨fun k => some (if k == "a" then 1 else 2),false⟩
private def together : Clock := ⟨fun _ => some 1,true⟩
private def ab : Need := ⟨"b","a",true⟩
private def ba : Need := ⟨"a","b",true⟩
private def sameDay (links : List Need) (clock : Clock := {}) :=
  runCase pair same links "b" clock
#guard sameDay [ab] == some .tUnknown
#guard sameDay [ab] first == some .tTrue
#guard runCase pair same [ba] "a" first == some .tFalse
#guard sameDay [ab] {together with joint := false} == some .tFalse
#guard sameDay [ab] together == some .tTrue
#guard sameDay [ab,ba] together == some .tFalse
#guard sameDay [ab,{ba with positive := false}] together == some .tUnknown
#guard sameDay [{ab with positive := false},{ba with positive := false}] together == some .tUnknown
#guard runCase pair same [ab,{ba with positive := false}] "b" together
  (fun _ => .tFalse) .pleadingClosure == some .tUnknown
#guard runCase pair (input [("a",4),("b",3)]) [ab] "b" together == some .tFalse

-- The exercise-day path and the consumer-day path are both necessary.
-- An exception after the consumer must not undo the earlier read.
private def withException := {exercise "a" with exc := some (.temporal (.elapsed "cut" 0))}
private def dated (cut : Nat) := input [("a",2),("b",5),("cut",cut)]
private def applyException (cut : Nat) (goal : String) :=
  runCase [withException,exercise "b"] (dated cut) [ab] goal
#guard applyException 2 "a" == some .tFalse
#guard applyException 2 "b" == some .tFalse
#guard applyException 5 "b" == some .tTrue
#guard applyException 5 "a" == some .tFalse
private def rebut := {grant with
  id := "rebut", pre := .temporal (.elapsed "cut" 0),
  primary := .institution "objection" ["site"], rebuts := [(exercise "a").primary]}
#guard runCase (rebut :: pair) (dated 2) [ab] "b" == some .tFalse
#guard runCase pair {dated 2 with disclosed := fun k => if k == "power" then some (day 3) else none}
  [ab] "b" == some .tUnknown

-- A bare support path cannot certify an effect's person, object or interval.
private def limited := {exercise "a" with
  scopedEffect := some ⟨["A"],"site","J","cut","a"⟩}
#guard runCase [limited,exercise "b"] (dated 8) [ab] "b" == none

-- Missing dates cannot turn a disproved exercise into a possible change.
private def undated := input [("b",5)]
private def disproved := {undated with
  fact := fun k => if k == "a-done" then some (.flag false) else undated.fact k}
#guard runCase [change "a" "permit"] undated [] "a" == some .tUnknown
#guard runCase [change "a" "permit"] disproved [] "a" == some .tFalse
#guard runCase [change "a" "permit" true] disproved [] "a" {} (fun _ => .tTrue) == some .tTrue

-- Two independent grounds, a same-day opposite change and a later read.
private def opposing := [change "grant-one" "permit",change "grant-two" "permit",
  change "revoke" "permit" true,exercise "inspect"]
private def dispute (a b r : Nat) (sign := true) :=
  runCase opposing (input [("grant-one",a),("grant-two",b),("revoke",r),("inspect",7)])
    [⟨"inspect","grant-one",sign⟩] "inspect"
#guard dispute 2 3 3 == some .tUnknown
#guard dispute 2 3 3 false == some .tUnknown
#guard dispute 2 3 4 == some .tFalse
#guard dispute 2 4 3 == some .tTrue
#guard dispute 2 3 8 == some .tTrue

-- An independent later ground can survive one blocked exercise. The
-- audit distinguishes the blocked path from the resulting state.
private def alternate := [change "first" "permit",change "other" "permit",exercise "notify"]
private def data := input [("first",2),("other",3),("notify",4)]
private def blocked : Need := ⟨"first","notify",true⟩
private def audited := do
  let r ← (run [law alternate] data [blocked] "first" (fun _ => .tFalse)).toOption
  return (r.answer,r.network.eval.ruleTruth 1,r.network.eval.ruleTruth 2)
#guard audited == some (.tTrue,.tFalse,.tTrue)
#guard runCase alternate data [blocked,blocked] "first" == some .tTrue
#guard runCase alternate {data with
  fact := fun k => if k == "other-done" then none else data.fact k} [blocked] "first" == some .tUnknown
#guard runCase alternate {data with
  fact := fun k => if k == "other-done" then some (.flag false) else data.fact k}
  [blocked] "first" {} (fun _ => .tTrue) == some .tTrue

-- No bypass through a hidden conventional judgment edge, external
-- stipulation, unlabelled transfer or independent state observation.
private def bypass := {exercise "b" with pre := .both (spec "b" "b").authorization (.judgment (exercise "a").primary)}
#guard runCase [exercise "a",bypass] same [] "b" == none
#guard runCase pair {same with stipulations := [(grant.primary,.tTrue)]} [] "b" == none
#guard runCase pair {same with derivedKeys := ["power"]} [] "b" == none
#guard runCase alternate {data with
  fact := fun k => if k == "permit" then some (.flag true) else data.fact k} [blocked] "first" == none

-- A private exercise may grant another power. The correlative liability
-- is the same normative ground and may not bypass an unmet causal need.
private def delegated : Position := .power "B" "C" {id := "collect"}
private def mandate : NormRef := ⟨⟨"delegated"⟩,.position delegated⟩
private def viaFamily (producer consumer : Position) : Except String (Truth3 × Truth3) := do
  let a := {exercise "a" with
    primary := .position delegated,
    norms := [{mandate with key := .position producer}]}
  let b := {exercise "b" with normPremises := [{mandate with key := .position consumer}]}
  let c := input [("a",2),("b",3),("c",4)]
  let r ← run [law [a,b,exercise "c"]] c [⟨"a","c",true⟩] "b" (fun _ => .tFalse)
  return (r.network.eval.ruleTruth 1,r.answer)

private def rejectsFamily (producer consumer : Position) :=
  match viaFamily producer consumer with
  | .error msg => msg == "unconstrained exercise dependency: b"
  | .ok _ => false
#guard rejectsFamily delegated delegated
#guard rejectsFamily delegated delegated.correlative
#guard rejectsFamily delegated.correlative delegated

-- The same conclusion from an independent family remains available.
private def independent :=
  let a := {exercise "a" with primary := .position delegated,norms := [mandate]}
  let extra := {grant with
    id := "other",primary := .position delegated,
    norms := [{mandate with id := ⟨"independent"⟩}]}
  let b := {exercise "b" with normPremises := [⟨⟨"independent"⟩,.position delegated.correlative⟩]}
  let c := input [("a",2),("b",3),("c",4)]
  runCase [a,b,exercise "c",extra] c [⟨"a","c",true⟩] "b"
#guard independent == some .tTrue

-- A stand-alone truth equation is no longer a certified computation.
example {laws c layer needs target initial clock}
    (r : Result laws c layer needs target initial clock) (_other : Case) (_goal : String) :
    Result laws c layer needs target initial clock := by
  fail_if_success exact ⟨[],⟨"unregistered",.tTrue,[]⟩,[]⟩
  fail_if_success exact (show Result laws _other layer needs target initial clock from r)
  fail_if_success exact (show Result laws c layer needs _goal initial clock from r)
  fail_if_success exact {r with toTrace := {r.toTrace with goal := ⟨"unregistered",.tTrue,[]⟩}}
  exact r

example {laws c layer needs target initial clock message}
    (failed : run laws c needs target initial clock layer = .error message) :
    ¬ Nonempty (Result laws c layer needs target initial clock) := by
  rintro ⟨r⟩
  rw [r.replay] at failed
  contradiction

#guard (run [] same [] "unregistered" (fun _ => .tTrue)).toOption.isNone
#guard (run [law pair] {same with timeline := {same.timeline with asOf := day 33}}
    [] "a" (fun _ => .tTrue)).toOption.isNone

end LexKernel.CausalComposition.Tests
