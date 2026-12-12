import LexKernel.Semantics.CompiledSafety
import LexKernel.Semantics.Analysis

namespace LexKernel.SensitivityTests

private def c : Case :=
  {timeline := ⟨⟨2026,1,1⟩,fun _ => none⟩, fact := fun _ => none, slot := fun _ => none}

private def slot (id : String) : ConditionExpr := .slot ⟨id,id,"A",.highProbability⟩
private def row (id : String) (pre : ConditionExpr) : StatutoryRule where
  id := id
  title := id
  source := ⟨"source","1",⟨2024,1,1⟩,none,"test"⟩
  proponent := "A"
  pre := pre
  primary := .institution id ["subject"]

private def program (rs : List StatutoryRule) : Program :=
  { rules := rs, keys := rs.map (·.primary), tables := [] }

private def allInputs := (List.range 13).foldl
  (fun acc i => ConditionExpr.both acc (slot (toString i))) (slot "0")
private def root := row "root" (.guarded ["0"] (slot "relevant") (slot "fallback"))

-- Guard presence is evaluated after every open input is supplied.
#guard ((program [root,row "independent" allInputs]).analyze c 0).toOption.map Impact.critical ==
    some ["relevant"]

private def attacker := { row "attack" (slot "defense") with
  overrides := [⟨"root",.exclude,.lexSpecialis⟩] }

open Semantics

private def p := program [root,attacker]

-- All open slots are supplied, but only these two are reachable from root.
private def supply (fallback defense : Bool) : Case :=
  let value (b : Bool) : EpistemicStatus String :=
    if b then .proved .beyondReasonableDoubt else .disproved .beyondReasonableDoubt
  { c with slot := fun k =>
      if k == "defense" then some (value defense)
      else if k == "fallback" then some (value fallback)
      else if (p.openSlots c).contains k then some (.proved .beyondReasonableDoubt) else c.slot k }

-- The guard key "0" is absent from every completion of this program.
private def compiled := p.compile c .pleadingClosure

-- Only the two rule bits of the opposite bound can defeat a rule here.
-- Leave all judgment bits and the entire positive bound arbitrary.
private theorem ruleBits (fallback defense u : Bool) (a b : List Bool) :
    let step := stepProgram compiled (p.environment (supply fallback defense)) .pleadingClosure u a b
    getBool step 0 = (fallback && !getBool b 1) ∧ getBool step 1 = defense := by
  rcases b with _ | ⟨_ | _, _ | ⟨_ | _, _⟩⟩ <;> cases u <;>
    cases fallback <;> cases defense <;> exact ⟨rfl, rfl⟩

private def result (fallback defense : Bool) :=
  refEvalProgram compiled (p.environment (supply fallback defense)) .pleadingClosure

-- Apply the step equations at the actual alternating fixed point.
private theorem leaf (fallback defense : Bool) :
    (result fallback defense).ruleTruth 0 =
    if fallback && !defense then .tTrue else .tFalse := by
  let r := result fallback defense
  let env := p.environment (supply fallback defense)
  have fixed : stepProgram compiled env .pleadingClosure false r.lower r.upper = r.lower ∧
      stepProgram compiled env .pleadingClosure true r.upper r.lower = r.upper :=
    (p.compiled_convergence (supply fallback defense) .pleadingClosure).2
  have l := ruleBits fallback defense false r.lower r.upper
  have h := ruleBits fallback defense true r.upper r.lower
  dsimp only at l h
  rw [fixed.1] at l
  rw [fixed.2] at h
  change r.ruleTruth 0 = _
  rw [RefEvalResult.ruleTruth, l.1, h.1, l.2, h.2]
  cases fallback <;> cases defense <;> rfl

private def branch (k : String) (a b : Impact) : Impact :=
  if a == b then a else .branch k a b

private theorem impact : ((program [root,attacker]).analyze c 0).toOption =
    some (.branch "fallback" (.branch "defense" (.leaf .tFalse) (.leaf .tTrue))
      (.leaf .tFalse)) := by
  -- Definitional equality checks the exact search keys, order and completions.
  let run := fun x y => Impact.leaf ((result x y).ruleTruth 0)
  change some (branch "fallback" (branch "defense" (run true true) (run true false))
    (branch "defense" (run false true) (run false false))) = _
  simp only [run, leaf]
  decide

example : ((program [root,attacker]).analyze c 0).toOption.map Impact.critical =
    some ["fallback","defense"] := by
  rw [impact]
  decide

#guard ((program [row "joint" allInputs]).analyze c 0).toOption.isNone

end LexKernel.SensitivityTests
