import LexKernel.Application.Evaluate

namespace LexKernel.CycleDiagnosticsTests
open Semantics Application Lean

private def source : Source := ⟨"source","1",⟨2026,1,1⟩,none,"fixture"⟩
private def claim := Judgment.position (.claim "A" "B" {id := "pay"})
private def opposite := Judgment.position (.noRight "A" "B" {id := "pay"})
private def rule (id : String) (pre : ConditionExpr) (primary : Judgment) : StatutoryRule :=
  {id,title := id,source := {source with id},proponent := "A",pre,primary}
private def trial (input : Option Bool) : Case :=
  {timeline := ⟨source.startDate,fun _ => none⟩,fact := fun _ => input.map Fact.flag,slot := fun _ => none}

-- A weaker rebuttal has no effect against the sole stronger producer.
-- Once the fact is supplied both contrary conclusions may be established.
private def run (rebut : Bool) (input : Option Bool := none) : Json := Id.run do
  let high := {rule "high" (.fact "input" "input") claim with rank := NormRank.constitution}
  let low := {rule "low" (.judgment claim) opposite with rebuts := if rebut then [claim] else []}
  let laws : List StatutePackage :=
    [{statuteId := "trial",lawPath := "trial",title := "example",rules := [high,low]}]
  return ((evaluate laws (trial input)).toOption).getD .null

private def field (j : Json) (k : String) := Ports.optional j k
#guard field (run true) "convergence" == .str "UNRESOLVED"
#guard field (run false) "convergence" == field (run true) "convergence"
#guard field (run false) "normativeConflicts" == field (run true) "normativeConflicts"
#guard field (field (field (run true) "cycleDiagnostics") "structural") "legacyStatus" ==
  .str "ODD_CYCLE_UNDECIDED"
#guard field (run true (some true)) "convergence" == .str "CONVERGED"
#guard (do
  let rows ← (field (run true (some true)) "normativeConflicts").getArr?.toOption
  return field (← rows[0]?) "pleadingClosure") == some (Json.str "true")

private def u := CoreCond.atom (.fact "input" none none)
private def j := CoreCond.atom (.judgment 0)
private def t := CoreCond.cConst (.ok .tTrue)
private def f := CoreCond.cConst (.ok .tFalse)
private def row (pre : CoreCond) : CoreRule := ⟨"r",1,"A",pre,none,[0],[],[],[]⟩
private def diagnose (r : CoreRule) : CycleDiagnostics :=
  let p := CoreProgram.mk [r] [.measure "j" []]
  let env : CaseEnv := {factVal := fun _ => .ok .tUnknown}
  diagnoseCycles p env .pleadingClosure (refEvalProgram p env .pleadingClosure)

private def blocked := diagnose (row (u.cOr (f.cAnd j.cNot)))
#guard blocked.structural.status == .oddNegative
#guard blocked.status == .unresolved
#guard !blocked.witnesses.any (·.negative)
#guard (diagnose (row u)).structural.inputs.isEmpty
#guard (diagnose (row j.cNot)).status == .oddNegative
#guard (diagnose {row t with excludes := [0]}).witnesses == [⟨0,0,true,true,true⟩]
#guard (diagnose {row t with invalidates := [0]}).status == .oddNegative
#guard (diagnose (row j)).status == .decided
private def recursion := diagnose (row (u.cOr j))
#guard recursion.positive && recursion.structural.positive
#guard recursion.status == .unresolved
#guard recursion.witnesses.contains ⟨1,0,false,true,false⟩
#guard (diagnose (row (u.cOr (f.cAnd j)))).positive == false

namespace SeparateBounds

-- Local sensitivity is not joint realizability. Either completion
-- of x resolves the circuit the same way. With x unknown each negative
-- edge occurs at only one of the two bounds.
private def x := CoreCond.atom (.fact "x" none none)
private def j := CoreCond.atom (.judgment 0)
private def k := CoreCond.atom (.judgment 1)
private def a : CoreRule := ⟨"A",1,"A",x.cOr k.cNot,none,[0],[],[],[]⟩
private def b : CoreRule := ⟨"B",1,"B",x.cAnd j.cNot,none,[1],[],[],[]⟩
private def p : CoreProgram := ⟨[a,b],[.measure "j" [],.measure "k" []]⟩

private def probe (v : Truth3) :=
  let env : CaseEnv := {factVal := fun _ => .ok v}
  let r := refEvalProgram p env .pleadingClosure
  let q := diagnoseCycles p env .pleadingClosure r
  (q.status,r.lower,r.upper,q.witnesses.filter (·.negative))

#guard probe .tFalse == probe .tTrue
#guard probe .tUnknown == (.evenNegative,List.replicate 4 false,List.replicate 4 true,
  [⟨2,1,true,false,true⟩,⟨3,0,true,true,false⟩])

end SeparateBounds

open Semantics.Justification in
example {d _other : Dispute} {ctx _ctx : Context} {l _layer : EvalLayer}
    (r : Resolution d ctx l) (_s : Resolution d ctx l) : Resolution d ctx l := by
  fail_if_success have _ : Resolution _other ctx l := r
  fail_if_success have _ : Resolution d _ctx l := r
  fail_if_success have _ : Resolution d ctx _layer := r
  fail_if_success exact { r with program := _s.program }
  fail_if_success exact { r with result := _s.result }
  exact r

end LexKernel.CycleDiagnosticsTests
