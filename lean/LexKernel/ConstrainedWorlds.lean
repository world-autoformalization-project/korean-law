import LexKernel.CompletionBoundary

/-! Quantify over cases without enumerating their domain. Only the observation
    and the selected result enter the table. Several results at one observation
    are allowed, including a residual unknown. -/
namespace LexKernel.Completion
open Semantics Truth3

structure Worlds (W : Type) (n : Nat) (V : Type := Truth3) where
  allowed : W → Prop
  observe : W → Input n
  trial : W → Except String V

namespace Worlds
variable {W V : Type} {n : Nat}

section Joint
variable (m : Worlds W n V)

/-- An exact image needs both a witness for each retained pair and coverage
    of every successful case. The error channel is not a fourth truth value. -/
def Exact (rows : List (Input n × V)) : Prop :=
  ∀ σ v, (σ,v) ∈ rows ↔ ∃ w, m.allowed w ∧ m.observe w = σ ∧ m.trial w = .ok v

def Possible (ρ : Input n) (v : V) : Prop :=
  ∃ w, m.allowed w ∧ Refines ρ (m.observe w) ∧ m.trial w = .ok v

/-- An alternative to constructing representatives. The solver must justify
    both answers to every satisfiability query, even at an unknown result. -/
def tabulateWith (values : List V) (cover : ∀ v, v ∈ values)
    (sat : Input n → V → Bool)
    (spec : ∀ σ v, sat σ v = true ↔ ∃ w, m.allowed w ∧ m.observe w = σ ∧ m.trial w = .ok v) :
    {rows // m.Exact rows} :=
  ⟨(profiles n).flatMap (fun σ =>
    (values.filter (sat σ)).map fun v => (σ,v)),by
    intro σ v
    rw [← spec]
    simp [List.mem_flatMap,mem_profiles,cover]⟩

/-- Test a property on a whole output from a single trial. -/
def realizes (rows : List (Input n × V)) (ρ : Input n) (test : V → Bool) : Bool :=
  rows.any fun (σ,v) => decide (Refines ρ σ) && test v

/-- In particular, all coordinates of a tuple must share one witness. -/
theorem Exact.realizes_iff {m : Worlds W n V} {rows}
    (h : m.Exact rows) (ρ : Input n) (test : V → Bool) :
    realizes rows ρ test = true ↔
      ∃ w, m.allowed w ∧ Refines ρ (m.observe w) ∧
        ∃ v, m.trial w = .ok v ∧ test v = true := by
  simp only [realizes,List.any_eq_true,Prod.exists,Bool.and_eq_true,decide_eq_true_eq]
  constructor
  · rintro ⟨σ,v,mem,le,yes⟩
    obtain ⟨w,ok,rfl,eq⟩ := (h σ v).mp mem
    exact ⟨w,ok,le,v,eq,yes⟩
  · rintro ⟨w,ok,le,v,eq,yes⟩
    exact ⟨_,v,(h _ _).mpr ⟨w,ok,rfl,eq⟩,le,yes⟩

def project (f : V → Truth3) : Worlds W n :=
  ⟨m.allowed,m.observe,fun w => (m.trial w).map f⟩

/-- Project after collecting tuples. All scalar theorems then apply. -/
theorem Exact.project {m : Worlds W n V} {rows}
    (h : m.Exact rows) (f : V → Truth3) :
    (m.project f).Exact (rows.map fun (σ,v) => (σ,f v)) := by
  intro σ v
  simp only [List.mem_map,Prod.exists,Prod.mk.injEq,Worlds.project]
  constructor
  · rintro ⟨τ,x,mem,rfl,rfl⟩
    obtain ⟨w,ok,obs,eq⟩ := (h τ x).mp mem
    exact ⟨w,ok,obs,by rw [eq]; rfl⟩
  · rintro ⟨w,ok,rfl,eq⟩
    cases tr : m.trial w with
    | error e => simp [tr,Except.map] at eq
    | ok x =>
      exact ⟨_,x,(h _ _).mpr ⟨w,ok,rfl,tr⟩,rfl,by simpa [tr,Except.map] using eq⟩

theorem joint_image {k : Nat} (family : Worlds W n (Input k)) :
    ∃ rows, family.Exact rows := by
  classical
  let result := family.tabulateWith (profiles k) mem_profiles (fun σ v =>
    decide (∃ w, family.allowed w ∧ family.observe w = σ ∧ family.trial w = .ok v))
    (fun _ _ => decide_eq_true_iff)
  exact ⟨_,result.property⟩

end Joint

variable (m : Worlds W n)

def tabulate := m.tabulateWith [tTrue,tFalse,tUnknown] (by intro v; cases v <;> simp)

/-- Existence uses classical logic only here. It supplies no decision
    procedure for an arbitrary predicate on W. -/
theorem finite_image : ∃ rows, m.Exact rows := by
  classical
  let result := m.tabulate (fun σ v =>
    decide (∃ w, m.allowed w ∧ m.observe w = σ ∧ m.trial w = .ok v))
    (fun _ _ => decide_eq_true_iff)
  exact ⟨_,result.property⟩

variable {m} {rows : List (Input n × Truth3)}

theorem Exact.possible (h : m.Exact rows) (ρ : Input n) (v : Truth3) :
    v ∈ readings rows ρ ↔ m.Possible ρ v := by
  rw [mem_readings]
  constructor
  · rintro ⟨σ,mem,le⟩
    obtain ⟨w,ok,rfl,trial⟩ := (h σ v).mp mem
    exact ⟨w,ok,le,trial⟩
  · rintro ⟨w,ok,le,trial⟩
    exact ⟨_,(h _ _).mpr ⟨w,ok,rfl,trial⟩,le⟩

theorem Exact.empty (h : m.Exact rows) (ρ : Input n) :
    agreed (readings rows ρ) = none ↔ ¬ ∃ v, m.Possible ρ v := by
  simp only [← h.possible]
  cases readings rows ρ <;> simp [agreed]

/-- The computed meet is the greatest lower bound over the original
    successful cases, and exists only on an inhabited domain. -/
theorem Exact.common (h : m.Exact rows) (ρ : Input n) (v : Truth3) :
    (∃ u, agreed (readings rows ρ) = some u ∧ v.infoLe u = true) ↔
    (∃ u, m.Possible ρ u) ∧
      ∀ w, m.allowed w → Refines ρ (m.observe w) →
        ∀ u, m.trial w = .ok u → v.infoLe u = true := by
  rw [agreed_spec]
  constructor
  · rintro ⟨ne,all⟩
    obtain ⟨u,mem⟩ := List.exists_mem_of_ne_nil _ ne
    exact ⟨⟨_,(h.possible ρ u).mp mem⟩,
      fun w ok le x eq => all x ((h.possible ρ x).mpr ⟨w,ok,le,eq⟩)⟩
  · rintro ⟨⟨u,possible⟩,all⟩
    refine ⟨List.ne_nil_of_mem ((h.possible ρ u).mpr possible),fun x mem => ?_⟩
    obtain ⟨w,ok,le,eq⟩ := (h.possible ρ x).mp mem
    exact all w ok le x eq

/-- Nonvacuous unanimity. -/
def Forces (m : Worlds W n) (ρ : Input n) (v : Truth3) : Prop :=
  (∃ u, m.Possible ρ u) ∧ ∀ w, m.allowed w → Refines ρ (m.observe w) →
    ∀ u, m.trial w = .ok u → u = v

theorem Exact.definite (h : m.Exact rows) (ρ : Input n) (v : Truth3) (hv : v ≠ tUnknown) :
    agreed (readings rows ρ) = some v ↔ m.Forces ρ v := by
  have fixed (u : Truth3) : v.infoLe u = true ↔ u = v := by
    cases v <;> cases u <;> first | contradiction | decide
  simpa only [Forces,fixed,exists_eq_right] using h.common ρ v

theorem Exact.unknown (h : m.Exact rows) (ρ : Input n) (u : m.Possible ρ tUnknown) :
    agreed (readings rows ρ) = some tUnknown := by
  obtain ⟨w,ok,le,trial⟩ := u
  cases eq : agreed (readings rows ρ) with
  | none => exact False.elim ((h.empty ρ).mp eq ⟨_,w,ok,le,trial⟩)
  | some v =>
    by_cases hv : v = tUnknown
    · rw [hv]
    · exact congrArg some (((h.definite ρ v hv).mp eq).2 w ok le _ trial).symm

/-- A pair of observations may have a common refinement in the full cube
    without sharing any feasible case. Apply the standard obstruction test
    to precisely the demands made by the original (possibly infinite) domain. -/
theorem Exact.obstruction_iff (h : m.Exact rows) :
    obstruction rows = none ↔ ∀ ρ σ τ, m.Forces ρ tTrue → m.Forces σ tFalse →
      Refines ρ τ → Refines σ τ → False := by
  rw [obstruction_none_iff,readings_iff]
  simp only [fun ρ => h.definite ρ tTrue (by decide),
    fun ρ => h.definite ρ tFalse (by decide)]

variable {K : Type}

/-- Keep the trial log, including error messages, separate from its successful image. -/
def accepted (log : List (Input n × Except String V)) : List (Input n × V) :=
  log.filterMap fun (σ,result) => result.toOption.map fun v => (σ,v)

/-- A finite key suffices if feasibility is exact and the trial and
    observation both factor through that key. -/
theorem of_keys (allowed : W → Prop) (key : W → K) (keys : List K)
    (cover : ∀ k, k ∈ keys ↔ ∃ w, allowed w ∧ key w = k)
    (observe : K → Input n) (trial : K → Except String V) :
    (Worlds.mk allowed (observe ∘ key) (trial ∘ key)).Exact
      (accepted (keys.map fun k => (observe k,trial k))) := by
  intro σ v
  simp only [accepted,List.mem_filterMap,List.mem_map,Function.comp_apply]
  constructor
  · rintro ⟨_,⟨k,mem,rfl⟩,eq⟩
    obtain ⟨w,ok,rfl⟩ := (cover k).mp mem
    cases tr : trial (key w) with
    | error e => simp [tr,Except.toOption] at eq
    | ok u =>
      simp [tr,Except.toOption] at eq
      exact ⟨w,ok,eq.1,tr.trans (congrArg Except.ok eq.2)⟩
  · rintro ⟨w,ok,rfl,eq⟩
    refine ⟨_,⟨key w,(cover _).mpr ⟨w,ok,rfl⟩,rfl⟩,?_⟩
    simp [eq,Except.toOption]

namespace Thresholds
variable {k : Nat} (cuts : Fin k → Nat)

def key (x : Nat) : Fin k → Bool := fun i => decide (cuts i ≤ x)

/-- The zero cell and the left endpoints cover the unbounded domain.
    No sorting or choice of a maximum value of x is required. -/
private theorem floor_exists (bounds : List Nat) (x : Nat) :
    ∃ y ∈ 0 :: bounds, y ≤ x ∧ ∀ b ∈ bounds, b ≤ x → b ≤ y := by
  induction bounds with
  | nil => exact ⟨0,by simp,Nat.zero_le _,by simp⟩
  | cons b bs ih =>
    obtain ⟨y,mem,le,all⟩ := ih
    by_cases hb : y < b ∧ b ≤ x
    · refine ⟨b,by simp,hb.2,?_⟩
      intro a ha ax
      rcases List.mem_cons.mp ha with rfl | tail
      · exact Nat.le_refl _
      · exact Nat.le_trans (all a tail ax) (Nat.le_of_lt hb.1)
    · refine ⟨y,by (simp at mem ⊢; exact mem.imp_right Or.inr),le,?_⟩
      intro a ha ax
      rcases List.mem_cons.mp ha with rfl | tail
      · omega
      · exact all a tail ax

def keys (allow : (Fin k → Bool) → Bool) : List (Fin k → Bool) :=
  ((0 :: (Array.ofFn cuts).toList).map (key cuts)).filter allow

theorem keys_iff (allow : (Fin k → Bool) → Bool) (b : Fin k → Bool) :
    b ∈ keys cuts allow ↔ ∃ x, allow (key cuts x) = true ∧ key cuts x = b := by
  rw [keys,List.mem_filter]
  constructor
  · rintro ⟨mem,ok⟩
    obtain ⟨x,_,rfl⟩ := List.mem_map.mp mem
    exact ⟨x,ok,rfl⟩
  · rintro ⟨x,ok,rfl⟩
    obtain ⟨y,mem,le,all⟩ := floor_exists ((Array.ofFn cuts).toList) x
    refine ⟨List.mem_map.mpr ⟨y,mem,?_⟩,ok⟩
    funext i
    have b : cuts i ∈ (Array.ofFn cuts).toList := by
      exact List.mem_iff_getElem.mpr ⟨i.val,by simp,by simp⟩
    have iff : cuts i ≤ y ↔ cuts i ≤ x := ⟨fun h => Nat.le_trans h le,all _ b⟩
    simp [key,iff]

theorem exact (allow : (Fin k → Bool) → Bool) (observe : (Fin k → Bool) → Input n)
    (trial : (Fin k → Bool) → Except String V) :
    (Worlds.mk (fun x => allow (key cuts x) = true)
      (observe ∘ key cuts) (trial ∘ key cuts)).Exact
        (accepted ((keys cuts allow).map fun b => (observe b,trial b))) :=
  of_keys _ _ _ (keys_iff cuts allow) observe trial

end Thresholds
end Worlds
end LexKernel.Completion
