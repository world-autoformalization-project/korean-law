import LexKernel.Semantics.Decomposition

namespace LexKernel.CyclicCompositionTests
open CyclicComposition Semantics

private def node (name : String) : Judgment := .institution name []

private def rule (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  pre := pre
  title := id
  source := ⟨"example",id,⟨2020,1,1⟩,none,"test"⟩
  proponent := "party"
  primary := node id

private def pkg (r : StatutoryRule) : StatutePackage :=
  { lawPath := r.id, statuteId := r.id, title := r.id, rules := [r] }

private def input : Case where
  timeline := ⟨⟨2026,3,1⟩,fun k => if k == "exerciseDate" then some ⟨2026,1,1⟩ else none⟩
  fact k := if ["observed","exercise"].contains k then some (.flag true) else none
  slot _ := none

private def a := rule "a" (.judgment (node "b"))
private def b := rule "b" (.supportedBy "a" (node "a"))
private def seed := {rule "seed" (.fact "observed" "source") with primary := node "b"}
private def attack := {rule "attack" seed.pre with rebuts := [node "a"]}

private def inspect (rs : List StatutoryRule) (c := input) := do
  let j ← link (rs.map pkg) c
  let query := fun id => j.program.supportTruth j.decision.closure (rule id seed.pre) (node id)
  return (query "a",query "b")

-- No mutual bootstrap. Independently established public support can start
-- the cycle, but another producer cannot stand in for a rebutted path.
#guard (inspect [a,b]).toOption == some (.tFalse,.tFalse)
#guard (inspect [a,b,seed]).toOption == some (.tTrue,.tTrue)
#guard (inspect [seed,b,a]).toOption == some (.tTrue,.tTrue)
#guard (inspect [a,b,seed,attack]).toOption == some (.tFalse,.tFalse)
#guard (inspect [{a with pre := .neg a.pre},b]).toOption == some (.tUnknown,.tUnknown)
#guard (inspect [{a with pre := .neg a.pre},{b with pre := .neg b.pre}]).toOption ==
  some (.tUnknown,.tUnknown)
#guard (inspect [a,b,a]).toOption.isNone
#guard (inspect [b]).toOption.isNone
#guard (inspect [{a with pre := .neg (.judgment (node "missing"))}]).toOption.isNone
#guard (inspect [{a with pre := (Feedback.premise "paid")}]).toOption.isNone
#guard (inspect [{a with pre := .guarded ["@cycle/support/paid"] seed.pre seed.pre}]).toOption.isNone
#guard (inspect [{a with pre := .absent "@stage/principal"}]).toOption.isNone
#guard (inspect [{seed with anchor := "@cycle/support/paid"}]).toOption.isNone
#guard (inspect [{seed with pre := .temporal (.elapsed "@stage/principal" 1)}]).toOption.isNone
#guard (inspect [{seed with outputs := [("cap",.lookup "rates" "limit" "region" "@cycle/date")]}]).toOption.isNone
#guard (inspect [{a with pre := .slot (.proof ⟨"@cycle/hidden","hidden","party",.primaFacie⟩)}]).toOption.isNone
#guard (inspect [a,b] {input with stipulations := [(node "a",.tTrue)]}).toOption.isNone
#guard (inspect [a,b,seed] {input with disclosed := fun _ => some ⟨2026,4,1⟩}).toOption ==
  some (.tUnknown,.tUnknown)

section
open Semantics.Justification Semantics.StatutoryArguments

-- An argument requiring the a-path challenges the only independent seed
-- that can start the cycle. The enclosing theorem covers this mixed graph.
private def reading : Argument :=
  {id := "review", inference := "review", conclusion := node "reading"}
private def mixedCycle (enabled : Bool) := do
  let d : Dispute := {arguments := [reading],attacks := [⟨reading.id,.undercut seed.id⟩]}
  let w : Warrant := ⟨reading.id,a.id,a.primary,.challenge seed.id .literal .advantageous⟩
  let j ← link ([a,b,seed].map pkg) input
  let r ← j.resolveArguments ⟨"sample","hearing"⟩ d
    (if enabled then [w] else [])
  return (← r.status .pleadingClosure reading.id, ← r.support .pleadingClosure a.id a.primary,
    ← r.lookup .pleadingClosure b.primary)
#guard (mixedCycle true).toOption == some (.tUnknown,.tUnknown,.tUnknown)
#guard (mixedCycle false).toOption.isNone

-- Permission to supply b under an a-path cannot seed either path.
private def noSeed := do
  let arg := {reading with conclusion := b.primary}
  let w : Warrant := ⟨reading.id,a.id,a.primary,.supply b.primary .literal .advantageous⟩
  let r ← resolveCase ([a,b].map pkg) input ⟨"sample","hearing"⟩
    {arguments := [arg],attacks := []} [w]
  return (← r.status .pleadingClosure reading.id, ← r.lookup .pleadingClosure b.primary)
#guard noSeed.toOption == some (.tFalse,.tFalse)

end

-- The only warrant for b is the expired a. A second active producer
-- of the same proposition can settle a public query but not the path.
private def history (closed alternate : Bool) := do
  let expired := {a with
    source := {a.source with endDate := some ⟨2025,1,1⟩}
    closedHistory := closed}
  let other := {seed with primary := node "a"}
  let ordinary := rule "ordinary" (.judgment (node "a"))
  let negated := rule "negated" (.neg b.pre)
  let rs := [expired,b,ordinary,negated] ++ if alternate then [other] else []
  let j ← link (rs.map pkg) input
  let path := fun (r : StatutoryRule) => j.program.supportTruth j.decision.closure r r.primary
  return (path ordinary,path b,path negated)

#guard (history false false).toOption == some (.tUnknown,.tUnknown,.tUnknown)
#guard (history false true).toOption == some (.tTrue,.tUnknown,.tUnknown)
#guard (history true false).toOption == some (.tFalse,.tFalse,.tTrue)
#guard (history true true).toOption == some (.tTrue,.tFalse,.tTrue)

private def port : Composition.ClaimPort := ⟨"eligible","p","pool","principal","limit"⟩
private def eligible := {rule "eligible" (Feedback.premise "paid") with
  outputs := [("principal",.const 100),("limit",.const 100)]}
private def paid := rule "paid" (.cmp .gt port.award (.const 0))
private def feedback (x := eligible) (y := paid) : Feedback :=
  ⟨[pkg x],[pkg y],{claims := [port],openWorld := false},[y.id]⟩

private def first (f : Feedback) (x : f.Values) : Option Truth3 :=
  if h : 0 < f.sources.length then some (x ⟨0,h⟩) else none
private def trial (f : Feedback) (c : Case) (x : Truth3) :=
  (f.trial c (fun _ => x)).toOption.bind (first f)
private def table (f : Feedback) (c := input) : Option (Truth3 × Truth3 × Truth3) := do
  let s ← (f.solve c).toOption
  return (← first f s.value,← trial f c .tTrue,← trial f c .tFalse)

-- Two classical solutions. Choosing the positive solution would create
-- eligibility solely by assuming the award. The negative loop has none.
#guard table (feedback) == some (.tUnknown,.tTrue,.tFalse)
#guard table (feedback {eligible with pre := .neg (Feedback.premise "paid")}) ==
  some (.tUnknown,.tFalse,.tTrue)
#guard table (feedback {eligible with pre := .either seed.pre (Feedback.premise "paid")}) ==
  some (.tTrue,.tTrue,.tTrue)
#guard table (feedback {eligible with pre := .both (.neg seed.pre) (Feedback.premise "paid")}) ==
  some (.tFalse,.tFalse,.tFalse)

-- Civil closure of an unknown exception would otherwise assert payment.
#guard (table (feedback {eligible with pre := .neg (.judgment (node "missing"))})).isNone
private def exception := {eligible with pre := seed.pre, exc := some (Feedback.premise "paid")}
#guard trial (feedback exception) input .tUnknown == some .tUnknown
#guard trial (feedback exception) input .tTrue == some .tFalse
#guard table (feedback exception) == some (.tUnknown,.tFalse,.tTrue)
#guard table (feedback exception) {input with procedure := .openRecord} ==
  some (.tUnknown,.tFalse,.tTrue)

#guard (table (feedback {eligible with pre := .fact "@cycle/support/paid" "" (some .primaFacie)})).isNone
#guard (table (feedback {eligible with pre := .fact "@cycle/support/paid" "" none (some "party")})).isNone
private def forged := {input with fact := fun _ => some (.flag true)}
#guard (table (feedback) forged).isNone
#guard (trial (feedback) {input with derivedKeys := ["unrelated"]} .tTrue).isNone
#guard (inspect [a,b] {input with derivedKeys := ["unrelated"]}).toOption.isNone
-- A guessed fixed point is useful in a trial only. Neither the bound
-- record nor a plain observation may settle a one-way transfer.
private def direct (c : Case) :=
  let f := feedback
  Composition.run f.producers f.consumers c f.plan
#guard (direct ((feedback).bind input (fun _ => .tTrue))).toOption.isNone
#guard (direct forged).toOption.isNone
#guard (table (feedback) {input with disclosed := fun _ => some ⟨2027,1,1⟩}).isNone
#guard (table (feedback eligible {paid with pre := (Feedback.premise "paid")})).isNone
#guard (table (feedback {eligible with pre := .guarded ["@cycle/support/paid"] seed.pre seed.pre})).isNone
#guard (table {(feedback) with sources := ["missing"]}).isNone

private def spec : TransitionSpec :=
  ⟨"grant","party","other","item","J","power","exercise","exerciseDate",0,"prior",none⟩
private def grant := {rule "grant" (Feedback.premise "return") with
  primary := .position (.power "party" "other" {id := "power"})}
private def act := {rule "act" (spec.condition spec.authorization "exercise") with
  transition := some spec}
private def state : Composition.StatePort := ⟨"act","party","item","J"⟩
private def historical : Feedback :=
  ⟨[pkg grant,pkg act],[pkg (rule "return" state.premise)],{states := [state]},["return"]⟩

-- Even a hypothetical current grant cannot establish earlier authority.
#guard (link [pkg grant,pkg act] input).toOption.isNone
#guard table historical == some (.tUnknown,.tUnknown,.tUnknown)
-- Even zero months starts on the next day.
#guard table historical {input with timeline := ⟨⟨2026,1,1⟩,input.timeline.event⟩} ==
  some (.tUnknown,.tUnknown,.tUnknown)
private def independent := {grant with pre := .either seed.pre (Feedback.premise "return")}
#guard table {historical with producers := [pkg independent,pkg act]} ==
  some (.tTrue,.tTrue,.tTrue)

-- Neither procedure may settle an exception from a later return edge.
private def disputed := {grant with pre := seed.pre, exc := some (Feedback.premise "return")}
private def past := {historical with producers := [pkg disputed,pkg act]}
#guard table past == some (.tUnknown,.tUnknown,.tUnknown)
#guard table past {input with procedure := .openRecord} == some (.tUnknown,.tUnknown,.tUnknown)

-- Two different support paths for the same public judgment. The claims
-- compete for one cap. A second pass is needed to propagate the seed.
private def otherPort : Composition.ClaimPort := ⟨"other","q","pool","principal","limit"⟩
private def twin (seeded neg : Bool) : Feedback :=
  let incoming := Feedback.premise "second"
  let firstRule := {eligible with pre := if seeded then .either seed.pre incoming else incoming}
  let otherRule := {eligible with
    id := "other"
    primary := node "other"
    pre := if neg then .neg (Feedback.premise "paid") else Feedback.premise "paid"}
  let second := {paid with id := "second", pre := .cmp .gt otherPort.award (.const 0)}
  ⟨[pkg firstRule,pkg otherRule],[pkg paid,pkg second],
    {claims := [port,otherPort],openWorld := false},["paid","second"]⟩

private def values (f : Feedback) (limit := 729) :=
  (f.solve input limit).toOption.map fun s => (Array.ofFn s.value).toList
#guard values (twin false false) == some [.tUnknown,.tUnknown]
#guard values (twin false true) == some [.tUnknown,.tUnknown]
#guard values (twin true false) == some [.tTrue,.tTrue]
#guard values (twin true true) == some [.tTrue,.tFalse]
#guard values {(twin true true) with sources := ["second","paid"]} == some [.tFalse,.tTrue]
#guard (values (twin true false) 8).isNone
#guard values (twin true false) 9 == some [.tTrue,.tTrue]
#guard (values {(twin true true) with sources := ["paid","paid"]}).isNone
#guard (values {(twin true true) with sources := ["paid"]}).isNone
#guard (values {(twin true true) with sources := []}).isNone

-- Three edges combine historical state with competing claims. The state
-- supplies the seed for one claim, which in turn excludes the second.
private def mixed : Feedback :=
  let t := twin false true
  let firstRule := {eligible with pre := .either (Feedback.premise "return") (Feedback.premise "second")}
  {t with
    producers := [pkg firstRule,pkg independent,pkg act] ++ t.producers.tail
    consumers := t.consumers ++ historical.consumers
    plan := {t.plan with states := [state]}
    sources := t.sources ++ ["return"]}
#guard values mixed == some [.tTrue,.tFalse,.tTrue]
#guard values {mixed with sources := ["return","second","paid"]} == some [.tTrue,.tFalse,.tTrue]
#guard (values mixed 26).isNone
#guard values mixed 27 == some [.tTrue,.tFalse,.tTrue]
#guard (values {mixed with sources := ["paid","second","unknown"]}).isNone
#guard (values {mixed with sources := ["paid","second","return","return"]}).isNone

-- Mutually negative support through a civil exception remains open.
private def disputedPair : Feedback :=
  let t := twin false true
  {t with producers := pkg {exception with exc := some (Feedback.premise "second")} :: t.producers.tail}
#guard values disputedPair == some [.tUnknown,.tUnknown]

-- A complete derivation can require exactly n strict refinements. Earlier
-- act, then first payment, then second payment. Order is a presentation choice.
private def chain := {mixed with
  producers := mixed.producers.dropLast ++ [pkg {eligible with
    id := "other"
    primary := node "other"
    pre := Feedback.premise "paid"}]}
#guard values chain == some [.tTrue,.tTrue,.tTrue]
#guard (values {(feedback) with sources := List.replicate 10000 "paid"}).isNone

-- Exactly the same dependency equations a = b, b = a. Each stage port
-- is a one-won, closed, singleton claim with no competition, so checking
-- that the award is positive transmits the input truth value unchanged.
private def samePair (withSeed : Bool) : Feedback :=
  let right := {otherPort with scope := "right"}
  let unitClaim := {eligible with outputs := [("principal",.const 1),("limit",.const 1)]}
  let copyA := {unitClaim with pre := Feedback.premise "a"}
  let copyB := {unitClaim with
    id := right.producer, primary := node right.producer
    pre := Feedback.premise "b"}
  let readB := ConditionExpr.cmp .gt right.award (.const 0)
  let readA := ConditionExpr.cmp .gt port.award (.const 0)
  ⟨[pkg copyA,pkg copyB],
    [pkg (rule "a" readB),pkg (rule "b" (if withSeed then .either seed.pre readA else readA))],
    {claims := [port,right],openWorld := false},["a","b"]⟩

private def answers := [Truth3.tUnknown,.tTrue,.tFalse]
#guard answers.all fun x => answers.all fun y =>
  let f := samePair false
  ((f.trial input (fun i => if i.val == 0 then x else y)).toOption.map
    fun v => (Array.ofFn v).toList) == some [y,x]

-- Certify the support projection of the small real pair independently.
-- The test enumerates the tiny reference table to construct a witness.
-- The local solver itself gets only that proof (erased) and two singleton lists.
private abbrev PairIndex := (samePair false).Index
private def otherIndex (i : PairIndex) : PairIndex :=
  if i.val == 0 then ⟨1,by decide⟩ else ⟨0,by decide⟩

private def coords (x y : Truth3) : (samePair false).Values :=
  fun i => if i.val = 0 then x else y

private def swapOK (x y : Truth3) : Bool :=
  match (samePair false).trial input (coords x y) with
  | .ok v => decide (∀ i, v i = coords x y (otherIndex i))
  | .error _ => false

private theorem swaps (h : (answers.all fun x => answers.all (swapOK x)) = true)
    (z : (samePair false).Values) :
    (samePair false).trial input z = .ok (fun i => z (otherIndex i)) := by
  let a : PairIndex := ⟨0,by decide⟩
  let b : PairIndex := ⟨1,by decide⟩
  have covers (t : Truth3) : t ∈ answers := by cases t <;> simp [answers]
  have ok := List.all_eq_true.mp (List.all_eq_true.mp h _ (covers (z a))) _ (covers (z b))
  have eq : coords (z a) (z b) = z := by
    funext i
    have hi : i.val < 2 := i.isLt
    by_cases zero : i.val = 0
    · rw [coords, if_pos zero]
      exact congrArg z (show a = i from Fin.ext zero.symm)
    · have one : i.val = 1 := by omega
      rw [coords, if_neg zero]
      exact congrArg z (show b = i from Fin.ext one.symm)
  unfold swapOK at ok
  rw [eq] at ok
  cases he : (samePair false).trial input z with
  | error e => simp [he] at ok
  | ok v =>
    simp only [he,decide_eq_true_eq] at ok
    exact congrArg Except.ok (funext ok)

private def sparse (budget : Nat) : Option (List Truth3) := do
  if h : (answers.all fun x => answers.all (swapOK x)) = true then
    have localProof : (samePair false).Local input (fun i => [otherIndex i]) := by
      intro i x y hx z same
      rw [swaps h] at hx
      cases hx
      exact ⟨_,swaps h z,(same _ (List.mem_singleton_self _)).symm⟩
    let s ← ((samePair false).solveLocal input _ localProof budget).toOption
    return (Array.ofFn s.value).toList
  none

#guard sparse 6 == some [.tUnknown,.tUnknown]
#guard (sparse 5).isNone
#guard (values (samePair false) 6).isNone

private def directPair (withSeed split : Bool) := do
  let rhs := ConditionExpr.judgment (node "a")
  let copy := rule "b" (if withSeed then .either seed.pre rhs else rhs)
  let whole := {(pkg a) with rules := [a,copy]}
  let j ← link (if split then Repartition.splitAt whole 1 else [whole]) input
  return [j.program.supportTruth j.decision.closure a a.primary,
    j.program.supportTruth j.decision.closure copy copy.primary]

#guard (directPair false false).toOption == some [.tFalse,.tFalse]
#guard (directPair false true).toOption == (directPair false false).toOption
#guard values (samePair false) == some [.tUnknown,.tUnknown]
#guard (directPair true false).toOption == some [.tTrue,.tTrue]
#guard (directPair true true).toOption == (directPair true false).toOption
#guard values (samePair true) == (directPair true true).toOption

-- Splitting changes package boundaries, including at 0 and past the end.
-- No cyclicity or success premise is required for this equality.
example (c : Case) (n : Nat) :
    let whole := {(pkg a) with rules := [a,b,seed,attack]}
    (buildProgram [whole] c).map (·.historyDecision c.atRecord) =
      (buildProgram (Repartition.splitAt whole n) c).map (·.historyDecision c.atRecord) := by
  intro whole
  simpa using (Repartition.split [] [] whole n).evaluate c

-- One unary solution whose bottom input is already fixed. Its invariant
-- checks the only nontrivial refinements (unknown to true or false).
-- Reuse that proof to run the table-free solver on the exact same record.
private theorem unary (f : Feedback) (c : Case) (one : f.sources.length = 1)
    (s : f.Solution c) (bottom : ∀ i, s.value i = .tUnknown) : f.Monotone c := by
  intro x y h z sub
  let i : Fin f.sources.length := ⟨0, by omega⟩
  have same (j : Fin f.sources.length) : j = i := Fin.ext (by omega)
  by_cases eq : x i = .tUnknown
  · have hx : x = s.value := by funext j; rw [same j,eq,bottom]
    subst x
    rw [s.fixed] at h
    cases h
    exact s.invariant z sub
  · have e : z = x := by
      funext j
      rw [same j]
      have hv := sub i
      cases a : x i <;> cases b : z i <;> simp [a,b,Truth3.infoLe] at hv eq ⊢
    subst z
    exact ⟨y,h,fun j => by cases y j <;> rfl⟩

private def reuse (f : Feedback) : Option (List Truth3) := do
  let ref ← (f.solve input).toOption
  if one : f.sources.length = 1 then
    if bottom : ∀ i, ref.value i = .tUnknown then
      let fast ← (f.solveMonotone input (unary f input one ref bottom)).toOption
      return (Array.ofFn fast.value).toList
  none

#guard reuse (feedback) == some [.tUnknown]
#guard reuse (feedback {eligible with pre := .neg (Feedback.premise "paid")}) == some [.tUnknown]
#guard reuse (feedback exception) == some [.tUnknown]

end LexKernel.CyclicCompositionTests
