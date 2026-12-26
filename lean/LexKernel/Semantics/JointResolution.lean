import LexKernel.Semantics.StatutoryArguments
import LexKernel.Semantics.CyclicComposition

namespace LexKernel
open Semantics

private theorem constantAnd {v : Truth3} {body : CoreCond} (h : body.wf) :
    ((CoreCond.cConst (.ok v)).cAnd body).wf :=
  ⟨⟨.inl rfl,h⟩,.inl rfl⟩

/-- Freezing authority and exercise changes two premises into K₃ constants.
    The delay is lowered by the ordinary compiler and the exception survives. -/
theorem Program.historyLayer_wf (p : Program) (c : Case) (l : EvalLayer) :
    (p.historyLayer c l).wf := by
  let q := p.historyPremises c l
  intro row member
  change row ∈ (if _ then q.compile c.atRecord l else _ : CoreProgram).rules at member
  split at member
  · exact q.compile_wf _ _ row member
  simp only [List.mem_map] at member
  obtain ⟨⟨base,r⟩,inZip,rfl⟩ := member
  have hw := q.compile_wf c.atRecord l base (List.of_mem_zip inZip).1
  simp only
  split
  · exact ⟨.inl rfl, hw.2⟩
  · exact ⟨constantAnd (constantAnd (q.lower_wf c.atRecord l r.proponent false _)),hw.2⟩
  · exact hw

end LexKernel

namespace LexKernel.Semantics.StatutoryArguments
open Justification CyclicComposition

private theorem success {α β : Type} (x : Except String α) (f : α → β) (y : β)
    (h : (do return f (← x)) = (.ok y : Except String β)) : ∃ z, f z = y := by
  cases x with
  | error _ => contradiction
  | ok z => exact ⟨z,Except.ok.inj h⟩

def operativeLayer (c : Case) : EvalLayer :=
  if c.atRecord.procedure == .civilPleading then .pleadingClosure else .adjudicative

theorem closure_eq {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve s ctx d ws = .ok r) :
    r.decision.closure = refEvalProgram r.program
      ((withPremises s.program d).environment c.atRecord) (operativeLayer c) := by
  unfold resolve at h
  obtain ⟨z,rfl⟩ := success _ _ _ h
  obtain ⟨_,_,_,_,procedure,_⟩ := c
  cases procedure <;> rfl

/-- The same compiled rows and case environment are used for both rule
    acceptance and argument status. No caller-supplied convergence premise. -/
def Resolution.operative (r : Resolution) (p : Program) (c : Case) (hw : r.program.wf) : Frame :=
  ⟨r.program,p.environment c.atRecord,operativeLayer c,hw,p.environment_wf c.atRecord⟩

/-- The operative decision is itself a stable pair. Its true rows are true
    in every stable pair. No competing pair can revive its false rows. -/
def Resolution.Sound (r : Resolution) (p : Program) (c : Case) : Prop :=
  ∃ hw : r.program.wf,
    let f := r.operative p c hw
    f.Stable r.decision.closure ∧
    ∀ other, f.Stable other →
      stateLe f.size r.decision.closure.lower other.lower ∧
      stateLe f.size other.upper r.decision.closure.upper

theorem resolve_sound {laws c slice} (s : UnstipulatedProgram laws c slice) (ctx : Context) (d : Dispute)
    (ws : List Warrant) (r : Resolution) (h : resolve s ctx d ws = .ok r) :
    r.Sound (withPremises s.program d) c := by
  have hw := resolution_wf s ctx d ws r h ((withPremises s.program d).historyLayer_wf c.atRecord)
  let f := r.operative (withPremises s.program d) c hw
  have same : r.decision.closure = f.eval := closure_eq s ctx d ws r h
  refine ⟨hw, ?_⟩
  rw [same]
  exact ⟨f.stable,fun _ => f.encloses⟩

/-- When all public questions already have coordinates, soundness is
    stated directly over the original statutory selection. -/
theorem resolve_sound_selected {laws c slice} (s : UnstipulatedProgram laws c slice)
    (ctx : Context) (d : Dispute) (ws : List Warrant) (r : Resolution)
    (h : resolve s ctx d ws = .ok r) (known : extraPremises s.program d = []) :
    r.Sound s.program c := by
  simpa only [withPremises_unchanged s.program d known] using resolve_sound s ctx d ws r h

/-- Includes public judgments and producer-specific paths via their offsets
    in the combined graph. Unresolved coordinates may still be refined. -/
theorem Resolution.Sound.definite {p : Program} {c : Case} {r : Resolution} (h : r.Sound p c)
    {wf : r.program.wf} {other : RefEvalResult} (stable : (r.operative p c wf).Stable other)
    (i : Nat) (hi : i < r.program.rules.length + r.program.judgments.length)
    (settled : r.decision.closure.ruleTruth i ≠ .tUnknown) :
    other.ruleTruth i = r.decision.closure.ruleTruth i := by
  obtain ⟨_,_,bounds⟩ := h
  obtain ⟨lo,up⟩ := bounds other stable
  have lower := lo i hi
  have upper := up i hi
  have ok := stable.consistent i hi
  cases hl : getBool r.decision.closure.lower i <;>
    cases hu : getBool r.decision.closure.upper i <;>
    simp only [RefEvalResult.ruleTruth,hl,hu] at settled ⊢
  · have h1 : getBool other.upper i = false := by
      cases a : getBool other.upper i <;> simp_all
    have h2 : getBool other.lower i = false := by
      cases a : getBool other.lower i <;> simp_all
    rw [h1,h2]
  · contradiction
  · contradiction
  · rw [lower hl,ok (lower hl)]

/-- End-to-end form, including source selection and declaration checks on
    the original record. The selected statutory program is the witness. -/
theorem resolveCase_sound (laws : List StatutePackage) (c : Case) (ctx : Context)
    (d : Dispute) (ws : List Warrant) (r : Resolution)
    (h : resolveCase laws c ctx d ws = .ok r) :
    ∃ p, buildProgram laws c = .ok p ∧ r.Sound (withPremises p d) c := by
  unfold resolveCase at h
  cases hs : selectUnstipulated laws c with
  | error _ => rw [hs] at h; contradiction
  | ok s =>
    rw [hs] at h
    exact ⟨s.program,s.built,resolve_sound s ctx d ws r h⟩

end LexKernel.Semantics.StatutoryArguments

namespace LexKernel.CyclicComposition.Joint
open Semantics Semantics.StatutoryArguments
open Semantics.Justification (Context Dispute)

variable {packages : List StatutePackage} {raw : Case} (j : Joint packages raw)

/-- Use after link. The linked declarations and original record cannot be
    replaced by a second selection or a different case during resolution. -/
def resolveArguments (ctx : Context) (d : Dispute) (ws : List Warrant := []) :
    Except String Resolution :=
  resolve j.toUnstipulatedProgram ctx d ws

theorem arguments_sound (ctx : Context) (d : Dispute) (ws : List Warrant) (r : Resolution)
    (h : j.resolveArguments ctx d ws = .ok r) : r.Sound (withPremises j.program d) raw :=
  resolve_sound j.toUnstipulatedProgram ctx d ws r h

end LexKernel.CyclicComposition.Joint
