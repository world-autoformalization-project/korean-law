import LexKernel.Semantics.Observation

import LexKernel.Laws.Statutes.CriminalAct
import LexKernel.Semantics.StatutoryArguments

namespace LexKernel.ObservationTests
open Observation

private def shift : List Bool → Unit → Option (List Bool)
  | [], _ => none
  | _ :: xs, _ => some xs

private def first (xs : List Bool) := xs.head?

-- Neither current answers nor a single update separates these records.
#guard distinguish first shift [false,false,false] [false,false,true] [[],[()]] == none
#guard distinguish first shift [false,false,false] [false,false,true]
  [[],[()],[(),()]] == some [(),()]

-- Even a constant observation distinguishes refusal from acceptance.
#guard distinguish (fun _ => Truth3.tUnknown) shift [] [false] [[()]] == some [()]

open Semantics Semantics.Justification Semantics.StatutoryArguments
open Laws.Statutes.CriminalAct
private def record : Case where
  timeline := ⟨⟨2026,6,1⟩,fun k => if k == "criminalActDate" then some ⟨2026,4,1⟩ else none⟩
  fact k := if k == "criminalElementUnawarenessFound" then some (.flag false) else none
  slot _ := none
/-- The two records differ in age and purpose. The second package omits one
    producer as a hypothetical test of provenance, with no effect on the registry.
    A false result for the common judgment does not imply punishment. -/
private def run (age : Nat) (defense keep : Bool) : Except String (List Truth3) := do
  let c := { record with
    fact := fun k => if k == "completedAgeAtActYears" then some (.number age)
      else if k == "defendedOwnInterest" then some (.flag defense)
      else if k == "defendedAnotherInterest" then some (.flag false)
      else record.fact k
    slot := fun k => if k == presentAttackFacts.id then some (.proved .highProbability) else none
    assessment := fun k =>
      if k == presentAttack.id then some ⟨true, "제21조 제1항", "방위행위 당시 침해가 계속되고 있음"⟩
      else if k == unlawfulAttack.id then some ⟨true, "제21조 제1항", "침해를 허용할 근거가 없음"⟩
      else if k == reasonableDefense.id then some ⟨true, "제21조 제1항", "침해를 막는 데 필요한 범위의 방위임"⟩
      else none }
  let pkg := if keep then statute else {statute with rules := statute.rules.filter (·.id != RULE_CA_9.id)}
  let r ← resolveCase [pkg] c ⟨"test","test"⟩ {arguments := [], attacks := []}
  return [← r.lookup .epistemic RULE_CA_9.primary, ← r.status .epistemic RULE_CA_21_1.id]
-- Each pair gives the public duty to refrain and the adoption of Article 21(1).
#guard (run 13 false true).toOption == some [.tTrue, .tFalse]
#guard (run 18 true true).toOption == some [.tTrue, .tTrue]
#guard (run 13 false false).toOption == some [.tFalse, .tFalse]
#guard (run 18 true false).toOption == some [.tTrue, .tTrue]

private structure Situation where
  age : Nat
  defense : Bool
  keep : Bool := true

private def minor : Situation := ⟨13,false,true⟩
private def adult : Situation := ⟨18,true,true⟩
private def omitAge (s : Situation) (_ : Unit) : Option Situation :=
  some {s with keep := false}

private def duty (s : Situation) : Sum String (Option Truth3) :=
  match run s.age s.defense s.keep with
  | .ok answers => .inr answers.head?
  | .error e => .inl e

#guard distinguish duty omitAge minor adult [[]] == none
#guard distinguish duty omitAge minor adult [[],[()]] == some [()]

end LexKernel.ObservationTests
