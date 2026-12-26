import LexKernel.Semantics.JointResolution

/-! Changes of package boundary and changes of evaluation semantics are
    separate questions. Repartition is syntactic, the feedback criterion
    compares two different classes of solutions. -/
namespace LexKernel.CyclicComposition
open Semantics

/-- The five ordered declaration streams read by buildProgram, including
    those read during expansion and diagnostics. Labels and file locations
    have no role in this theorem about the Lean evaluator. -/
structure Repartition (a b : List StatutePackage) : Prop where
  rules : a.flatMap StatutePackage.rules = b.flatMap StatutePackage.rules
  inputs : a.flatMap StatutePackage.inputs = b.flatMap StatutePackage.inputs
  tables : a.flatMap StatutePackage.tables = b.flatMap StatutePackage.tables
  premises : a.flatMap StatutePackage.stipulable = b.flatMap StatutePackage.stipulable
  caps : a.flatMap StatutePackage.aggregateCaps = b.flatMap StatutePackage.aggregateCaps

namespace Repartition

/-- A concrete split inside a package list. Only the rules move to the
    second fragment. Shared declarations occur exactly once. -/
def splitAt (p : StatutePackage) (n : Nat) : List StatutePackage :=
  [{p with rules := p.rules.take n},
   {p with
     rules := p.rules.drop n, inputs := [], tables := [], aggregateCaps := []
     mutexes := [], stipulable := []}]

theorem split (before after : List StatutePackage) (p : StatutePackage) (n : Nat) :
    Repartition (before ++ p :: after) (before ++ splitAt p n ++ after) := by
  constructor <;> simp [splitAt,List.flatMap_append,List.append_assoc]
  rw [← List.append_assoc,List.take_append_drop]

variable {a b : List StatutePackage} (h : Repartition a b)
include h

private theorem checked : linkDeclarations a = linkDeclarations b := by
  simp only [linkDeclarations,checkRuleStructure,h.rules,h.caps,h.premises,h.inputs,h.tables]

private theorem diagnostics (c : Case) :
    inputDiagnostics a c = inputDiagnostics b c := by
  simp only [inputDiagnostics,h.inputs,h.tables]

/-- Equality includes rejection and diagnostics. No assumption of acyclic
    references, available editions, or successful expansion is required. -/
theorem build (c : Case) (slice : List String := []) :
    buildProgram a c slice = buildProgram b c slice := by
  simp only [buildProgram,selectInput,Internal.selectUnlinked,h.checked,h.diagnostics,h.tables,h.premises,Inquiry.groups,h.inputs]

theorem evaluate (c : Case) :
    (buildProgram a c).map (·.historyDecision c.atRecord) =
    (buildProgram b c).map (·.historyDecision c.atRecord) := by
  rw [h.build]

theorem joint {c : Case} (x : Joint a c) (y : Joint b c) :
    x.decision = y.decision := by
  have he : x.program = y.program :=
    Except.ok.inj (x.built.symm.trans ((h.build c).trans y.built))
  rw [Joint.decision,Joint.decision,he]

theorem arguments (c : Case) (ctx : Justification.Context) (d : Justification.Dispute)
    (ws : List StatutoryArguments.Warrant) :
    StatutoryArguments.resolveCase a c ctx d ws =
    StatutoryArguments.resolveCase b c ctx d ws := by
  unfold StatutoryArguments.resolveCase selectUnstipulated
  split
  · split <;> rename_i x hx <;> split <;> rename_i y hy
    all_goals
      have same := hx.symm.trans ((h.build c).trans hy)
      cases same <;> first
        | rfl
        | apply StatutoryArguments.resolve_congr
          · rfl
          · exact h.rules
          · exact h.inputs
  · rfl

/-- A boundary may move *inside* either stage without moving any rule
    across the allocation or state transfer itself. -/
theorem transfer {u v : List StatutePackage} (second : Repartition u v)
    (c : Case) (plan : Composition.Plan) :
    Composition.run a u c plan = Composition.run b v c plan := by
  exact Composition.run_congr (fun x => h.build x) (fun x => second.build x)
    h.rules second.rules c plan

theorem trial {u v : List StatutePackage} (second : Repartition u v)
    (c : Case) (plan : Composition.Plan) (sources : List String)
    (x : Fin sources.length → Truth3) :
    (Feedback.mk a u plan sources).trial c x = (Feedback.mk b v plan sources).trial c x := by
  simp only [Feedback.trial,h.transfer second]
  rfl

theorem feedback {u v : List StatutePackage} (second : Repartition u v)
    {c : Case} {plan : Composition.Plan} {sources : List String}
    (x : (Feedback.mk a u plan sources).Solution c)
    (y : (Feedback.mk b v plan sources).Solution c) :
    x.value = y.value := by
  have xy := x.least y.value ((h.trial second c plan sources y.value).trans y.fixed)
  have yx := y.least x.value ((h.trial second c plan sources x.value).symm.trans x.fixed)
  exact Feedback.Below.antisymm xy yx

end Repartition

end LexKernel.CyclicComposition

namespace LexKernel.Semantics.Frame
open CyclicComposition
variable (p : Frame) {n : Nat}

/-- A rule, public judgment or private path offset in the joint WFS. A
    bounded index prevents an absent row from silently reading as false. -/
def read (rows : Fin n → Fin p.size) (r : RefEvalResult) : Fin n → Truth3 :=
  fun i => r.ruleTruth (rows i).val

theorem read_encloses (rows : Fin n → Fin p.size) {r : RefEvalResult} (hr : p.Stable r) :
    Feedback.Below (p.read rows p.eval) (p.read rows r) := by
  intro i
  let j := rows i
  obtain ⟨lo,up⟩ := p.encloses hr
  have l := lo j j.isLt
  have u := up j j.isLt
  have ok := hr.consistent j j.isLt
  change (p.eval.ruleTruth j).infoLe (r.ruleTruth j) = true
  cases hl : getBool p.eval.lower j <;>
    cases hu : getBool p.eval.upper j <;>
    cases rl : getBool r.lower j <;>
    cases ru : getBool r.upper j <;>
    simp [hl,hu,rl,ru,RefEvalResult.ruleTruth,Truth3.infoLe] at l u ok ⊢

end LexKernel.Semantics.Frame

namespace LexKernel.CyclicComposition
open Semantics

namespace Feedback.Solution
variable {f : Feedback} {c : Case} (s : f.Solution c) (p : Frame)
    (rows : Fin f.sources.length → Fin p.size)

/-- If the WFS answers satisfy the transfer equations, every definite
    feedback answer agrees with WFS. The converse needs a stable extension. -/
theorem conservative (closed : f.trial c (p.read rows p.eval) = .ok (p.read rows p.eval)) :
    Below s.value (p.read rows p.eval) :=
  s.least _ closed

/-- Sufficient conditions for changing from joint WFS to a transfer
    boundary. Neither equality of dependency graphs nor monotonicity alone
    ensures that a fixed assignment can be justified by a stable pair. -/
theorem agreesWithWfs
    (closed : f.trial c (p.read rows p.eval) = .ok (p.read rows p.eval))
    (lift : ∀ x, f.trial c x = .ok x → ∃ r, p.Stable r ∧ p.read rows r = x) :
    s.value = p.read rows p.eval := by
  have a := s.conservative p rows closed
  obtain ⟨r,hr,hx⟩ := lift s.value s.fixed
  have b := p.read_encloses rows hr
  rw [hx] at b
  exact Below.antisymm a b

end Feedback.Solution

end LexKernel.CyclicComposition
