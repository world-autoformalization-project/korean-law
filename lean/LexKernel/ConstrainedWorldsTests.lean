import LexKernel.ConstrainedWorlds
import LexKernel.Application.Evaluate
import LexKernel.Application.Allocation

namespace LexKernel.ConstrainedWorldsTests
open Completion Completion.Worlds Application Truth3

private def c : Case where
  timeline := ⟨⟨2026,4,1⟩,fun _ => none⟩
  fact := fun _ => none
  slot := fun _ => none
  procedure := .openRecord

private def finding := Judgment.institution "finding" []
private def x := ConditionExpr.slot (.proof ⟨"x","x","A",.highProbability⟩)
private def y := ConditionExpr.slot (.legal "y" "y")
private def rule : StatutoryRule where
  id := "focus"
  title := "focus"
  proponent := "A"
  source := ⟨"s","1",⟨2026,1,1⟩,none,"sample"⟩
  pre := .either x (.both y (.neg (.judgment finding)))
  primary := finding

private def prepare (r := rule) (raw := c) :=
  SlotAnalysis.prepareTrials
    [{lawPath := "test",statuteId := "test",title := "test",rules := [r],stipulable := [finding]}]
    raw r.id ["x","y"]

-- A contradictory base record must fail before computing the image.
private def duplicate := {c with stipulations := [(finding,tFalse),(finding,tTrue)]}
#guard (prepare rule duplicate).toOption.isNone
#guard (prepare rule {duplicate with stipulations := duplicate.stipulations.reverse}).toOption.isNone

-- Call the Lean entry points without JSON admission. A future observation
-- must be neither exposed by aggregation nor offered for replacement.
private def withheldRow := {c with
  fact := fun k => if k == "amount" then some (.number 12) else none
  slot := fun k => if k == "x" then some (.proved .highProbability) else none
  disclosed := fun k => if ["amount","x"].contains k then some ⟨2026,4,2⟩ else none}

private def request : Ports.SlotAnalysis.Query := ⟨rule.id,["x"],none,[],false⟩
#guard (prepare rule withheldRow).toOption.isNone
private def refused : Bool := match evaluate [{lawPath := "test",statuteId := "test",title := "test",rules := [rule]}]
    withheldRow [] none none (some request) with
  | .error e => e == "slot not visible at record cutoff: x"
  | _ => false

#guard refused
-- A distinct malformed input cannot compete with the visibility error.
-- A date on the absent legal answer is rejected during raw admission.
private def phantom := {withheldRow with disclosed := fun _ => some ⟨2026,4,2⟩}
private def phantomError : Bool := match buildProgram [{lawPath := "test",statuteId := "test",title := "test",rules := [rule]}] phantom with
  | .error e => e == "date without evidence: y"
  | _ => false
#guard phantomError

private def groups := claimGroups (some ⟨"participant","family","amount",[],[]⟩)
  [⟨"1","scope",[],withheldRow,[]⟩,⟨"2","scope",[],withheldRow,[]⟩] false
private def protectedTotals : Bool := match groups with
  | .ok [a,b] => [a,b].all fun g => g.total.isNone && g.possible.hi.isNone &&
      g.members.all fun m => (m.input.fact "amount").isNone
  | _ => false

#guard protectedTotals

-- x means in the middle band, y means in the unbounded upper tail.
-- Assignments are correlated by construction, across both slot channels.
private abbrev Bits := Fin 2 → Bool
private def cuts (i : Fin 2) := if i.val == 0 then 5 else 10^40
private def answers (b : Bits) : Bits := fun i =>
  if i.val == 0 then b 0 && !b 1 else b 1
private def observe (b : Bits) : Input 2 :=
  fun i => if answers b i then tTrue else tFalse
private def pair (a b : Truth3) : Input 2 := fun i => if i.val == 0 then a else b

private def log (allow : Bits → Bool) (r := rule) (raw := c) :=
  (prepare r raw).toOption.map fun run =>
    (Thresholds.keys cuts allow).map fun b =>
      (observe b,(run (answers b)).map fun o => o.epistemic.rule)

private def values (allow : Bits → Bool) (ρ : Input 2) (r := rule) (raw := c) :=
  (log allow r raw).map fun l => readings (accepted l) ρ

private def anyCase : Bits → Bool := fun _ => true
private def above : Bits → Bool := fun b => b 0
private def impossible : Bits → Bool := fun b => b 1 && !b 0
private def free := pair tUnknown tUnknown

#guard values anyCase free == some [tFalse,tTrue,tUnknown]
#guard values above free == some [tTrue,tUnknown]
#guard (values above free).map agreed == some (some tUnknown)
#guard values above (pair tUnknown tTrue) == some [tUnknown]
#guard values above (pair tUnknown tFalse) == some [tTrue]
#guard values anyCase (pair tTrue tTrue) == some []
#guard (log impossible).map List.length == some 0
#guard (values impossible free).map agreed == some none

-- Even though x is directly expressible, the table of partial observations
-- under the exclusive constraint forces opposite answers below (T,T).
private def direct := {rule with pre := .both x (.neg y)}
#guard values above free direct == some [tTrue,tFalse]
#guard (log above direct).any (fun l => (obstruction (accepted l)).isSome)

-- Satisfiable constraint, no successful case. Keep the cause.
private def contrary := {c with stipulations := [(finding,tFalse)]}
private def middle : Bits → Bool := fun b => b 0 && !b 1
private def reason : Except String Truth3 → String
  | .error e => e
  | .ok _ => ""
#guard (log middle direct contrary).any fun l =>
  (l.map fun row => reason row.2) ==
    ["stipulation contradicts established support"]
#guard (values middle free direct contrary).map agreed == some none
#guard values above free direct contrary == some [tFalse]

-- An invalid base cannot be turned into an empty log.
#guard (log impossible rule {c with disclosed := fun _ => some ⟨2027,1,1⟩}).isNone
private def resolved := {c with slot := fun k => if k == "x" then some (.proved .highProbability) else none}
#guard (prepare rule resolved).toOption.isNone

-- A coarser observation must retain both results, even at a single key.
#guard (log above).any fun l =>
  readings (accepted (l.map fun row => (free,row.2))) free == [tTrue,tUnknown]

-- No visible coordinates. A trial at zero alone would wrongly force true.
private def blank : Input 0 := fun _ => tUnknown
private def hidden : Worlds Nat 0 where
  allowed := fun _ => True
  observe := fun _ => blank
  trial := fun n => .ok (if n = 0 then tTrue else tUnknown)

private def image := hidden.tabulate (fun _ v => v != tFalse) (by
  intro σ v
  have empty : blank = σ := funext fun i => Fin.elim0 i
  cases v with
  | tTrue => exact ⟨fun _ => ⟨0,trivial,empty,rfl⟩,fun _ => rfl⟩
  | tUnknown => exact ⟨fun _ => ⟨1,trivial,empty,rfl⟩,fun _ => rfl⟩
  | tFalse =>
    constructor
    · intro h; contradiction
    · rintro ⟨n,_,_,eq⟩
      simp [hidden] at eq
      split at eq <;> contradiction)

#guard readings image.val blank == [tTrue,tUnknown]

example : ¬ hidden.Exact [(blank,tTrue)] := by
  intro h
  have bad := (h blank tUnknown).mpr ⟨1,trivial,rfl,rfl⟩
  simp at bad

-- Keep the rule and its public judgment in a single checked observation.
-- Both families hide the slot columns. The second includes a rebuttal of
-- the target when x holds and a separate ground for the judgment otherwise.
private def alternative := {direct with id := "other", pre := .neg x}
private def challenge := {direct with
  id := "challenge", pre := x,
  primary := .institution "challenge" [], rebuts := [finding]}

private abbrev Run := Bits → Except String SlotAnalysis.Observation
private def paired (run : Run) (b : Bits) : Except String (Input 2) :=
  (run (answers b)).map fun o => pair o.epistemic.rule o.epistemic.judgment

private def jointRows (run : Run) :=
  accepted ((Thresholds.keys cuts above).map fun b => (blank,paired run b))

private def family (run : Run) : Worlds Nat 0 (Input 2) :=
  ⟨fun z => above (Thresholds.key cuts z) = true, fun _ => blank,
   paired run ∘ Thresholds.key cuts⟩

private theorem jointExact (run : Run) : (family run).Exact (jointRows run) :=
  Thresholds.exact cuts above (fun _ => blank) (paired run)

private def bothTrue (v : Input 2) := v 0 == tTrue && v 1 == tTrue

example (run : Run) : realizes (jointRows run) blank bothTrue = true ↔
    ∃ w, (family run).allowed w ∧ Refines blank ((family run).observe w) ∧
      ∃ v, (family run).trial w = .ok v ∧ bothTrue v = true :=
  (jointExact run).realizes_iff blank bothTrue

example (run : Run) (i : Fin 2) :
    ((family run).project (· i)).Exact ((jointRows run).map fun (σ,v) => (σ,v i)) :=
  (jointExact run).project (· i)

private def comparePairs : Except String (List (List (Truth3 × Truth3))) := do
  let a ← prepare direct
  let b ← SlotAnalysis.prepareTrials
    [{lawPath := "test",statuteId := "test",title := "test",
      rules := [direct,alternative,challenge]}] c direct.id ["x","y"]
  let tuples := fun (run : Run) => (jointRows run).map fun (_,v) => (v 0,v 1)
  unless realizes (jointRows a) blank bothTrue && !realizes (jointRows b) blank bothTrue do
    throw "joint query lost its witness"
  return [tuples a,tuples b]

#guard comparePairs.toOption ==
  some [[(tTrue,tTrue),(tFalse,tFalse)],[(tTrue,tFalse),(tFalse,tTrue)]]

-- Losing every trial is distinct from succeeding with an unknown component.
#guard !realizes (jointRows (fun _ => .error "rejected")) blank (fun _ => true)
#guard (prepare rule).toOption.any fun run =>
  realizes (jointRows run) blank fun v => v 0 == tUnknown && v 1 == tUnknown

/-- Even exact sets of marginal readings cannot determine joint possibility. -/
example : ∃ a b : List (Truth3 × Truth3),
    (∀ v, v ∈ a.map Prod.fst ↔ v ∈ b.map Prod.fst) ∧
    (∀ v, v ∈ a.map Prod.snd ↔ v ∈ b.map Prod.snd) ∧
    (tTrue,tTrue) ∈ a ∧ (tTrue,tTrue) ∉ b := by
  refine ⟨[(tTrue,tTrue),(tFalse,tFalse)],[(tTrue,tFalse),(tFalse,tTrue)],?_,?_,by decide⟩
  · intro v; rfl
  · intro v; cases v <;> decide

end LexKernel.ConstrainedWorldsTests
