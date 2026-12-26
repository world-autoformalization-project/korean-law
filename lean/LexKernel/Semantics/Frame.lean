import LexKernel.Semantics.KernelTheorems

/-! Stable bounds and transport between well-formed WFS evaluations. -/
namespace LexKernel.Semantics

/-- A single record and evaluation layer, with all rule, public judgment
    and private support rows in the same index space. -/
structure Frame where
  core : CoreProgram
  env : CaseEnv
  layer : EvalLayer
  programWf : core.wf
  envWf : env.wf

namespace Frame

variable (s : Frame)

abbrev size := s.core.rules.length + s.core.judgments.length
abbrev step := stepProgram s.core s.env s.layer
abbrev eval := refEvalProgram s.core s.env s.layer
def close (up : Bool) (neg : List Bool) :=
  computeLfp s.size (fun pos => s.step up pos neg)

private theorem close_spec (up : Bool) {neg : List Bool} (hn : neg.length = s.size) :
    let f := fun x => s.step up x neg
    let y := s.close up neg
    y.length = s.size ∧ f y = y ∧
      ∀ x, x.length = s.size → stateLe s.size (f x) x → stateLe s.size y x :=
  computeLfp_spec _ _ (fun _ => length_stepProgram ..) fun _ _ ha hab =>
    stepProgram_mono _ s.programWf _ s.envWf
      _ _ ha hn hab (stateLe_refl _ _)

private theorem antitone (up : Bool) {a b : List Bool}
    (ha : a.length = s.size) (hb : b.length = s.size) (hle : stateLe s.size a b) :
    stateLe s.size (s.close up b) (s.close up a) := by
  obtain ⟨hy,fix,_⟩ := s.close_spec up ha
  apply (s.close_spec up hb).2.2 _ hy
  have h := stepProgram_mono _ s.programWf _
    s.envWf s.layer up hy ha (stateLe_refl s.size (s.close up a)) hle
  change s.step up (s.close up a) a = _ at fix
  change stateLe _ _ (s.step up (s.close up a) a) at h
  rw [fix] at h
  exact h

/-- A competing solution must justify both bounds from the empty positive
    state. Merely solving the one-step equations admits circular proofs. -/
structure Stable (r : RefEvalResult) : Prop where
  lo : r.lower.length = s.size
  hi : r.upper.length = s.size
  consistent : stateLe s.size r.lower r.upper
  lower : s.close false r.upper = r.lower
  upper : s.close true r.lower = r.upper

theorem stable : s.Stable s.eval := by
  obtain ⟨hl,hu,hc,fl,fu,_⟩ := aft_wfs_converges_and_consistent _
    s.programWf _ s.envWf s.layer
  exact ⟨hl,hu,hc,fl.symm,fu.symm⟩

/-- Includes every two-valued stable solution as the diagonal case. -/
theorem encloses {r : RefEvalResult} (h : s.Stable r) :
    stateLe s.size s.eval.lower r.lower ∧ stateLe s.size r.upper s.eval.upper := by
  have loop (fuel : Nat) (l u : List Bool) (hl : l.length = s.size) (hu : u.length = s.size)
      (al : stateLe s.size l r.lower) (au : stateLe s.size r.upper u) :
      let z := refWfsLoop s.core s.env s.layer fuel l u
      stateLe s.size z.1 r.lower ∧ stateLe s.size r.upper z.2 := by
    induction fuel generalizing l u with
    | zero => exact ⟨al,au⟩
    | succ n ih =>
      have low := s.antitone false h.hi hu au
      have high := s.antitone true hl h.lo al
      rw [h.lower] at low
      rw [h.upper] at high
      simp only [refWfsLoop]
      split
      · exact ⟨al,au⟩
      · exact ih _ _ (s.close_spec false hu).1 (s.close_spec true hl).1 low high
  exact loop (s.size+1) (allFalse _) (allTrue _) (length_mkBoolList ..) (length_mkBoolList ..)
    (stateLe_allFalse _ _) (stateLe_allTrue _ _)

/-- Every stable solution refines each coordinate of the computed pair. -/
theorem refines {r : RefEvalResult} (hr : s.Stable r) (j : Fin s.size) :
    (s.eval.ruleTruth j).infoLe (r.ruleTruth j) = true := by
  obtain ⟨lo,up⟩ := s.encloses hr
  have l := lo j j.isLt
  have u := up j j.isLt
  have ok := hr.consistent j j.isLt
  cases hl : getBool s.eval.lower j <;>
    cases hu : getBool s.eval.upper j <;>
    cases rl : getBool r.lower j <;>
    cases ru : getBool r.upper j <;>
    simp [hl,hu,rl,ru,RefEvalResult.ruleTruth,Truth3.infoLe] at l u ok ⊢

theorem definite {r : RefEvalResult} (hr : s.Stable r) (j : Fin s.size)
    (settled : s.eval.ruleTruth j ≠ .tUnknown) :
    r.ruleTruth j = s.eval.ruleTruth j := by
  have h := s.refines hr j
  cases a : s.eval.ruleTruth j <;> cases b : r.ruleTruth j <;>
    simp [a,b,Truth3.infoLe] at h settled ⊢

/-- Any excluded set whose complement survives one upper step without
    importing support from that set stays out, even as a possibility. -/
theorem unfounded {outside : List Bool} (len : outside.length = s.size)
    (h : stateLe s.size (s.step true outside s.eval.lower) outside)
    (i : Nat) (hi : i < s.size) (excluded : getBool outside i = false) :
    s.eval.ruleTruth i = .tFalse := by
  have sub := (s.close_spec true s.stable.lo).2.2 outside len h
  rw [s.stable.upper] at sub
  have absent : getBool s.eval.upper i = false := by
    cases he : getBool s.eval.upper i with
    | false => rfl
    | true => exact Bool.noConfusion ((sub i hi he).symm.trans excluded)
  unfold RefEvalResult.ruleTruth
  rw [absent]
  cases he : getBool s.eval.lower i with
  | false => rfl
  | true => exact Bool.noConfusion ((s.stable.consistent i hi he).symm.trans absent)

abbrev Bits := List Bool
abbrev Bounds := Bits × Bits

def initial : Bounds := (allFalse s.size,allTrue s.size)
def advance (b : Bounds) : Bounds := (s.close false b.2, s.close true b.1)
def bounds : Bounds := (s.eval.lower,s.eval.upper)

private def times {α : Type} (f : α → α) : Nat → α → α
  | 0,x => x
  | n+1,x => times f n (f x)

private theorem fixed {α : Type} (f : α → α) (x : α) (h : f x = x) (n : Nat) :
    times f n x = x := by
  induction n <;> simp [times, h, *]

private theorem extend {α : Type} (f : α → α) (x : α) (n m : Nat)
    (h : f (times f n x) = times f n x) :
    times f (m+n) x = times f n x := by
  induction n generalizing x with
  | zero => exact fixed f x h m
  | succ n ih => exact ih (f x) h

private theorem inner (f : Bits → Bits) (n : Nat) (x : Bits) :
    lfpLoop f n x = times f n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [lfpLoop,times]
    split
    · rename_i h
      have he := eq_of_beq h
      rw [he,fixed _ _ he]
    · exact ih _

private theorem outer (n : Nat) (x : Bounds) :
    refWfsLoop s.core s.env s.layer n x.1 x.2 = times s.advance n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [refWfsLoop,times]
    split
    · rename_i h
      have e : s.advance x = x := Prod.ext (eq_of_beq (Bool.and_eq_true _ _ |>.mp h).1)
        (eq_of_beq (Bool.and_eq_true _ _ |>.mp h).2)
      rw [e,fixed _ _ e]
    · exact ih (s.advance x)

private theorem inner_synced (u : Bool) (y : Bits) (hy : y.length = s.size) (extra : Nat) :
    times (fun x => s.step u x y) (extra+s.size) s.initial.1 = s.close u y := by
  let f := fun x => s.step u x y
  have spec := s.close_spec u hy
  have h : s.close u y = times f s.size s.initial.1 := inner f s.size _
  rw [extend,h]
  change f (times f s.size s.initial.1) = times f s.size s.initial.1
  rw [← h]
  exact spec.2.1

private theorem outer_synced (extra : Nat) :
    times s.advance (extra+(s.size+1)) s.initial = s.bounds := by
  have h : s.bounds = times s.advance (s.size+1) s.initial := s.outer (s.size+1) s.initial
  have e : s.advance s.bounds = s.bounds :=
    Prod.ext s.stable.lower s.stable.upper
  rw [extend,h]
  rw [← h,e]

private theorem related {α : Type} (r : α → α → Prop) (f g : α → α)
    (preserves : ∀ x y, r x y → r (f x) (g y)) (n : Nat)
    {x y : α} (h : r x y) : r (times f n x) (times g n y) := by
  induction n generalizing x y with
  | zero => exact h
  | succ n ih => exact ih (preserves _ _ h)

end Frame

open Frame

/-- A single relational obligation for every input to a consequence step.
    An unrelated internal bit does not need to be observable. -/
structure Simulation (a b : Frame) (R : Bits → Bits → Prop) : Prop where
  start : R a.initial.1 b.initial.1
  finish : R a.initial.2 b.initial.2
  shape : ∀ {x y}, R x y → x.length = a.size ∧ y.length = b.size
  step : ∀ u {x y m n}, R x y → R m n → R (a.step u x m) (b.step u y n)

namespace Simulation
variable {a b : Frame} {R : Bits → Bits → Prop} (h : Simulation a b R)
include h
theorem close (u : Bool) {x y : Bits} (hxy : R x y) :
    R (a.close u x) (b.close u y) := by
  have sync := related R (fun z => a.step u z x) (fun z => b.step u z y)
    (fun _ _ hp => h.step u hp hxy) (b.size + a.size) h.start
  rw [a.inner_synced u x (h.shape hxy).1, Nat.add_comm, b.inner_synced u y (h.shape hxy).2] at sync
  exact sync

/-- Different rule counts change both iteration budgets. Padding both
    loops up to a common bound is justified by the kernel fixed points. -/
theorem transport : R a.eval.lower b.eval.lower ∧ R a.eval.upper b.eval.upper := by
  let S := fun (x y : Bounds) => R x.1 y.1 ∧ R x.2 y.2
  have sync := related S a.advance b.advance
    (fun _ _ hp => ⟨h.close false hp.2,h.close true hp.1⟩)
    ((b.size+1)+(a.size+1)) (x := a.initial) (y := b.initial) ⟨h.start,h.finish⟩
  rw [a.outer_synced, Nat.add_comm (b.size+1), b.outer_synced] at sync
  exact sync

/-- A sequence of independently checked refactorings can be composed. -/
theorem compose {c : Frame} {S : Bits → Bits → Prop} (k : Simulation b c S) :
    Simulation a c (fun x z => ∃ y, R x y ∧ S y z) where
  start := ⟨_,h.start,k.start⟩
  finish := ⟨_,h.finish,k.finish⟩
  shape := by
    rintro _ _ ⟨_,x,y⟩
    exact ⟨(h.shape x).1,(k.shape y).2⟩
  step := by
    rintro u _ _ _ _ ⟨_,x,y⟩ ⟨_,w,z⟩
    exact ⟨_,h.step u x w,k.step u y z⟩

end Simulation

namespace Frame

/-- A closed view can drop or rename arbitrary rows, including private
    support. Its obligation concerns one step, not the final answers. -/
structure Projection (large small : Frame) where
  view : List Bool → List Bool
  length : ∀ x, x.length = large.size → (view x).length = small.size
  bot : view (allFalse large.size) = allFalse small.size
  top : view (allTrue large.size) = allTrue small.size
  commutes : ∀ up x y, x.length = large.size → y.length = large.size →
    view (large.step up x y) = small.step up (view x) (view y)

namespace Projection
variable {a b : Frame} (p : Projection a b)

theorem simulation : Simulation a b (fun x y => p.view x = y ∧ x.length = a.size) where
  start := ⟨p.bot,length_mkBoolList ..⟩
  finish := ⟨p.top,length_mkBoolList ..⟩
  shape := by
    rintro x y ⟨rfl,hx⟩
    exact ⟨hx,p.length x hx⟩
  step := by
    rintro u x y m n ⟨rfl,hx⟩ ⟨rfl,hm⟩
    exact ⟨p.commutes u x m hx hm,length_stepProgram ..⟩

theorem preserves : p.view a.eval.lower = b.eval.lower ∧ p.view a.eval.upper = b.eval.upper :=
  ⟨p.simulation.transport.1.1,p.simulation.transport.2.1⟩

end Projection
end Frame

end LexKernel.Semantics
