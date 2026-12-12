import LexKernel.CompletionBoundary

/-! Bind columns to detached, burden-free fact observations of the core
    language. A name does not declare a slot or install a statutory rule. -/
namespace LexKernel.Completion
open Semantics ExpressiveBoundary

variable {n : Nat}

structure Names (n : Nat) where
  keys : List String
  arity : keys.length = n
  distinct : keys.Nodup
  nonblank : ∀ k ∈ keys, isBlankString k = false

def Names.check (n : Nat) (keys : List String) : Except String (Names n) := do
  if h : keys.length = n then
    if d : keys.Nodup then
      if ok : ∀ k ∈ keys, isBlankString k = false then return ⟨keys,h,d,ok⟩
      else throw "blank observation name"
    else throw "duplicate observation name"
  else throw "wrong number of observation names"

def Names.key (names : Names n) (i : Fin n) := names.keys.get (Fin.cast names.arity.symm i)

def Names.atom (names : Names n) (i : Fin n) : CoreCond := .atom (.fact (names.key i))

/-- Each coordinate reads one supplied fact, without a burden or a role.
    This remains true in either polarity of every layer. -/
theorem Names.reads (names : Names n) (prog : CoreProgram) (env : CaseEnv)
    (layer : EvalLayer) (who : String) (pos neg : List Bool) (i : Fin n) (b : Bool) :
    evalCondPolarity prog env layer who b pos neg (names.atom i) = env.factVal (names.key i) := by
  cases layer <;> simp [atom,evalCondPolarity,evalAtomPolarity]

/-- The same least extension, synthesized with application-chosen fact names. -/
def namedCondition (names : Names n) (worlds : List (Input n × Truth3))
    (_ : worlds ≠ []) (ok : obstruction worlds = none) : CoreCond :=
  let f := fun ρ => agreed (readings worlds ρ)
  let compatible := (representable_on_iff f).mp ((obstruction_none_iff worlds).mp ok)
  synthesize n (leastExtension f compatible) names.atom

theorem namedCondition_correct (names : Names n) (worlds : List (Input n × Truth3))
    (ne : worlds ≠ []) (ok : obstruction worlds = none) :
    (namedCondition names worlds ne ok).wf ∧
    ∀ (prog : CoreProgram) (env : CaseEnv) (layer : EvalLayer) (who : String)
      (pos neg : List Bool) (b : Bool) (ρ : Input n) (v : Truth3),
      (∀ i, env.factVal (names.key i) = .ok (ρ i)) →
      agreed (readings worlds ρ) = some v →
      evalCondPolarity prog env layer who b pos neg (namedCondition names worlds ne ok) = .ok v := by
  let f := fun ρ => agreed (readings worlds ρ)
  have compatible : Compatible f :=
    (representable_on_iff f).mp ((obstruction_none_iff worlds).mp ok)
  obtain ⟨mono,exactOn,_⟩ := extend compatible
  refine ⟨synthesize_wf _ names.atom (fun _ => trivial),?_⟩
  intro p e l who pos neg b ρ v inputs known
  have reads := fun i a => (names.reads p e l who pos neg i a).trans (inputs i)
  exact (synthesize_correct p e l who pos neg _ mono names.atom ρ reads b).trans
    (congrArg ApproxResult.ok (exactOn ρ v known))

#guard projection (0 : Fin 1) == .atom (.fact "x")
#guard (inputs (n := 1) (fun _ => .tTrue)).factVal "" == .ok .tUnknown
#guard (Names.check 1 [" "]).toOption.isNone
#guard (Names.check 2 ["same","same"]).toOption.isNone
#guard (Names.check 1 ["extra","name"]).toOption.isNone

private def directions : List (Input 2 × Truth3) := [
  (fun i => if i.val == 0 then .tTrue else .tFalse, .tTrue),
  (fun _ => .tFalse, .tFalse)]

private def test (increase : Truth3) := do
  let names ← (Names.check 2 ["increaseAssessment","reductionAssessment"]).toOption
  let c := namedCondition names directions (by intro h; contradiction) (by rfl)
  let env : CaseEnv := {
    factVal := fun k => .ok (if k == "increaseAssessment" then increase else .tUnknown)}
  return evalCondPolarity ⟨[],[]⟩ env .adjudicative "" true [] [] c

#guard test .tTrue == some (.ok .tTrue)
#guard test .tFalse == some (.ok .tFalse)
#guard test .tUnknown == some (.ok .tUnknown)

end LexKernel.Completion
