import LexKernel.ExpressiveBoundary
import LexKernel.Semantics.KernelTheorems
import LexKernel.Semantics.ExpressionCheck

/-!
A partial table leaves some inputs outside its domain. On admitted
inputs it may require a genuinely unknown result. A single condition
still has to respect refinements through the entire ambient cube.
-/
namespace LexKernel.Completion
open Semantics ExpressiveBoundary

private theorem chain {ρ σ τ : Input n} (a : Refines ρ σ) (b : Refines σ τ) :
    Refines ρ τ := by
  intro i
  have trans (x y z : Truth3) :
      x.infoLe y = true → y.infoLe z = true → x.infoLe z = true := by
    cases x <;> cases y <;> cases z <;> decide
  exact trans _ _ _ (a i) (b i)

private theorem fixed {v w : Truth3} (hv : v ≠ .tUnknown)
    (h : v.infoLe w = true) : w = v := by
  cases v <;> cases w <;> first | rfl | contradiction

/-- The first condition concerns two admitted inputs. In the second
    condition the common refinement τ need not itself be admitted. -/
structure Compatible (f : Input n → Option Truth3) : Prop where
  monotone : ∀ ρ σ v w, f ρ = some v → f σ = some w → Refines ρ σ → v.infoLe w = true
  consistent : ∀ ρ σ τ, f ρ = some .tTrue → f σ = some .tFalse →
    Refines ρ τ → Refines σ τ → False

def Matches (f : Input n → Option Truth3) (c : CoreCond) : Prop :=
  ∀ ρ v, f ρ = some v → run ρ c = .ok v

/-- Even allowing errors off the domain cannot remove the obstruction,
    provided no evaluation yields the empty set of outcomes. -/
theorem necessary {f : Input n → Option Truth3} {c : CoreCond}
    (fit : Matches f c) (wf : c.wf) : Compatible f := by
  have inhabited (ρ : Input n) : (run ρ c).nonEmpty := by
    have env : (inputs ρ).wf :=
      ⟨fun _ => Or.inl rfl,fun _ => Or.inl rfl,fun _ _ h => by contradiction⟩
    exact evalCondPolarity_nonEmpty _ _ env _ _ _ _ _ wf _
  constructor
  · intro ρ σ v w h k r
    obtain ⟨t,eq,le⟩ := run_refines r (fit ρ v h) (inhabited σ)
    rw [fit σ w k] at eq
    cases eq
    exact le
  · intro ρ σ τ h k p q
    obtain ⟨v,hv,le⟩ := run_refines p (fit ρ _ h) (inhabited τ)
    obtain ⟨w,hw,ge⟩ := run_refines q (fit σ _ k) (inhabited τ)
    rw [fixed (by decide) le] at hv
    rw [fixed (by decide) ge, hv] at hw
    contradiction

private def Forced (f : Input n → Option Truth3) (σ : Input n) (v : Truth3) : Prop :=
  ∃ ρ, f ρ = some v ∧ Refines ρ σ

private instance (f : Input n → Option Truth3) (σ : Input n) (v : Truth3) :
    Decidable (Forced f σ v) :=
  decidable_of_iff ((profiles n).any (fun ρ => f ρ == some v && decide (Refines ρ σ)) = true)
    (by simp [Forced,List.any_eq_true,mem_profiles])

def leastExtension (f : Input n → Option Truth3) (_ : Compatible f) (σ : Input n) : Truth3 :=
  if Forced f σ .tTrue then .tTrue else if Forced f σ .tFalse then .tFalse else .tUnknown

/-- Outside the domain propagate only definite values forced from below.
    No closure of the domain, or even an admitted input, is required. -/
theorem extend {f : Input n → Option Truth3} (h : Compatible f) :
    PreservesInfo (leastExtension f h) ∧ (∀ ρ v, f ρ = some v → leastExtension f h ρ = v) ∧
      ∀ k, PreservesInfo k → (∀ ρ v, f ρ = some v → k ρ = v) →
        ∀ σ, (leastExtension f h σ).infoLe (k σ) = true := by
  have only (σ) (t : Forced f σ .tTrue) (u : Forced f σ .tFalse) : False := by
    obtain ⟨x,hx,rx⟩ := t
    obtain ⟨y,hy,ry⟩ := u
    exact h.consistent x y σ hx hy rx ry
  have set (σ v) (known : v ≠ .tUnknown) (fired : Forced f σ v) : leastExtension f h σ = v := by
    cases v with
    | tTrue => simp [leastExtension,fired]
    | tFalse => simp [leastExtension,fired,show ¬ Forced f σ .tTrue from fun t => only σ t fired]
    | tUnknown => contradiction
  refine ⟨?_,?_,?_⟩
  · intro ρ σ r
    have up (v) (fired : Forced f ρ v) : Forced f σ v := by
      obtain ⟨x,hx,rx⟩ := fired
      exact ⟨x,hx,chain rx r⟩
    by_cases t : Forced f ρ .tTrue
    · rw [set ρ _ (by decide) t, set σ _ (by decide) (up _ t)]
      rfl
    by_cases u : Forced f ρ .tFalse
    · rw [set ρ _ (by decide) u, set σ _ (by decide) (up _ u)]
      rfl
    have eq : leastExtension f h ρ = .tUnknown := by simp [leastExtension,t,u]
    rw [eq]
    rfl
  · intro ρ v val
    by_cases known : v ≠ .tUnknown
    · exact set ρ v known ⟨ρ,val,fun i => truth3_infoLe_refl _⟩
    have unknown : v = .tUnknown := by cases v <;> first | rfl | contradiction
    have no (w : Truth3) (hw : w ≠ .tUnknown) : ¬Forced f ρ w := by
      rintro ⟨x,hx,rx⟩
      exact hw ((fixed hw (h.monotone x ρ w v hx val rx)).symm.trans unknown)
    simp [leastExtension,no .tTrue (by decide),no .tFalse (by decide),unknown]
  · intro k mono agrees σ
    have bound (v) (h : Forced f σ v) : v.infoLe (k σ) = true := by
      obtain ⟨ρ,hρ,r⟩ := h
      rw [← agrees ρ v hρ]
      exact mono ρ σ r
    unfold leastExtension
    split
    · exact bound _ (by assumption)
    split
    · exact bound _ (by assumption)
    · rfl

/-- Synthesize only for a compatible table. This is an exponential
    construction over the comparison atoms, separate from case evaluation. -/
def condition (f : Input n → Option Truth3) (h : Compatible f) : CoreCond :=
  synthesize n (leastExtension f h) projection

theorem condition_correct (f : Input n → Option Truth3) (h : Compatible f) :
    (condition f h).wf ∧ Matches f (condition f h) := by
  obtain ⟨mono,eq,_⟩ := extend h
  obtain ⟨wf,eval⟩ := synthesis mono
  refine ⟨wf,fun ρ v hv => ?_⟩
  rw [condition,eval,eq ρ v hv]

/-- One well-formed condition agrees with every specified
    reading iff the partial table is compatible. Unspecified rows remain
    outside the contract even when the resulting condition can be run there. -/
theorem representable_on_iff (f : Input n → Option Truth3) :
    (∃ c : CoreCond, c.wf ∧ Matches f c) ↔ Compatible f := by
  constructor
  · rintro ⟨_,wf,fit⟩
    exact necessary fit wf
  · exact fun h => ⟨_,condition_correct f h⟩

theorem mem_readings (worlds : List (Input n × Truth3)) (ρ : Input n) (v : Truth3) :
    v ∈ readings worlds ρ ↔ ∃ σ, (σ,v) ∈ worlds ∧ Refines ρ σ := by
  simp [readings,List.mem_map,List.mem_filter]

theorem narrows (worlds : List (Input n × Truth3)) {ρ σ : Input n}
    (h : Refines ρ σ) : readings worlds σ ⊆ readings worlds ρ := by
  intro v hv
  obtain ⟨τ,mem,le⟩ := (mem_readings worlds σ v).mp hv
  exact (mem_readings worlds ρ v).mpr ⟨τ,mem,chain h le⟩

theorem domain_downward (worlds : List (Input n × Truth3)) {ρ σ : Input n}
    (h : Refines ρ σ) (valid : readings worlds σ ≠ []) : readings worlds ρ ≠ [] := by
  obtain ⟨v,mem⟩ := List.exists_mem_of_ne_nil _ valid
  exact List.ne_nil_of_mem (narrows worlds h mem)

/-- Restricting the comparison to a nonempty subfamily never loses
    common information, even when every surviving reading is unknown. -/
theorem restrict (xs ys : List Truth3) (sub : ys ⊆ xs) (v w : Truth3)
    (x : agreed xs = some v) (y : agreed ys = some w) : v.infoLe w = true := by
  have lower := ((agreed_spec xs v).mp ⟨v,x,truth3_infoLe_refl v⟩).2
  have ne := ((agreed_spec ys w).mp ⟨w,y,truth3_infoLe_refl w⟩).1
  obtain ⟨u,eq,le⟩ := (agreed_spec ys v).mpr ⟨ne,fun z hz => lower z (sub hz)⟩
  rw [y] at eq
  cases eq
  exact le

/-- For these tables monotonicity is automatic. Only incompatible
    requirements on a shared refinement can prevent representation. -/
theorem readings_iff (worlds : List (Input n × Truth3)) :
    (∃ c : CoreCond, c.wf ∧ Matches (fun ρ => agreed (readings worlds ρ)) c) ↔
    ∀ ρ σ τ, agreed (readings worlds ρ) = some .tTrue →
      agreed (readings worlds σ) = some .tFalse → Refines ρ τ → Refines σ τ → False := by
  rw [representable_on_iff]
  exact ⟨fun h => h.consistent,fun h =>
    ⟨fun ρ σ v w a b r => restrict _ _ (narrows worlds r) v w a b,h⟩⟩

/-- Full coverage suffices. A common refinement now has a reading,
    preventing two opposite demands on it. -/
theorem covered (worlds : List (Input n × Truth3)) (all : ∀ ρ, readings worlds ρ ≠ []) :
    ∃ c : CoreCond, c.wf ∧ Matches (fun ρ => agreed (readings worlds ρ)) c := by
  apply (readings_iff worlds).mpr
  intro ρ σ τ pos neg a b
  obtain ⟨v,hv⟩ := List.exists_mem_of_ne_nil _ (all τ)
  have lo := ((agreed_spec _ .tTrue).mp ⟨_,pos,rfl⟩).2 v (narrows worlds a hv)
  have hi := ((agreed_spec _ .tFalse).mp ⟨_,neg,rfl⟩).2 v (narrows worlds b hv)
  cases v <;> contradiction

section Search
open Truth3

private theorem least_mem {α : Type} {size : α → Nat} {xs : List α} {x : α}
    (h : leastBy size xs = some x) : x ∈ xs := by
  induction xs with
  | nil => contradiction
  | cons y ys ih =>
    rw [leastBy] at h
    split at h
    · cases h; simp
    · rename_i z hz
      split at h
      · cases h; simp
      · cases h; exact List.mem_cons_of_mem _ (ih hz)

private theorem least_bound {α : Type} (size : α → Nat) {xs : List α} {y : α}
    (h : y ∈ xs) : ∃ x, leastBy size xs = some x ∧ size x ≤ size y := by
  induction xs with
  | nil => contradiction
  | cons a xs ih =>
    rw [leastBy]
    rcases List.mem_cons.mp h with rfl | tail
    · split
      · exact ⟨_,rfl,Nat.le_refl _⟩
      · split <;> exact ⟨_,rfl,by omega⟩
    · obtain ⟨x,hx,le⟩ := ih tail
      rw [hx]
      simp only
      split <;> exact ⟨_,rfl,by omega⟩

private theorem total_above (τ : Input n) : ∃ z ∈ totals n, Refines τ z := by
  let z := fun i => if τ i == tUnknown then tTrue else τ i
  refine ⟨z,List.mem_filter.mpr ⟨mem_profiles _,decide_eq_true ?_⟩,?_⟩
  · intro i
    unfold z
    cases τ i <;> decide
  · intro i
    unfold z
    cases τ i <;> rfl

private theorem candidate_sound {worlds : List (Input n × Truth3)} {a b : Input n}
    (mem : (a,b) ∈ candidates worlds) :
    agreed (readings worlds a) = some tTrue ∧ agreed (readings worlds b) = some tFalse ∧
    Refines b (combine a b) := by
  obtain ⟨z,_,h⟩ := List.mem_filterMap.mp mem
  split at h
  · rename_i x y hx hy
    cases h
    obtain ⟨p,r⟩ := List.mem_filter.mp (least_mem hx)
    obtain ⟨q,s⟩ := List.mem_filter.mp (least_mem hy)
    exact ⟨(mem_forcing _ _ _).mp p,(mem_forcing _ _ _).mp q,
      combine_right (of_decide_eq_true r) (of_decide_eq_true s)⟩
  · contradiction

/-- Every pair admitting a common refinement has a candidate at least
    as economical under a Boolean refinement of that same input. -/
private theorem candidate_bound {worlds : List (Input n × Truth3)} {a b τ : Input n}
    (pos : agreed (readings worlds a) = some tTrue)
    (neg : agreed (readings worlds b) = some tFalse)
    (x : Refines a τ) (y : Refines b τ) :
    ∃ p ∈ candidates worlds, cost p ≤ cost (a,b) := by
  obtain ⟨z,hz,r⟩ := total_above τ
  have best (u v) (h : agreed (readings worlds u) = some v) (le : Refines u τ) :
      ∃ p, below (forcing (table worlds) v) z = some p ∧ specified p ≤ specified u :=
    least_bound _ (List.mem_filter.mpr ⟨(mem_forcing _ _ _).mpr h,decide_eq_true (chain le r)⟩)
  obtain ⟨u,hu,lu⟩ := best a _ pos x
  obtain ⟨v,hv,lv⟩ := best b _ neg y
  refine ⟨(u,v), List.mem_filterMap.mpr ⟨z,hz,?_⟩,Nat.add_le_add lu lv⟩
  rw [hu,hv]

theorem obstruction_minimal {worlds : List (Input n × Truth3)} {pair : Input n × Input n}
    (found : obstruction worlds = some pair) {a b τ : Input n}
    (pos : agreed (readings worlds a) = some tTrue)
    (neg : agreed (readings worlds b) = some tFalse)
    (x : Refines a τ) (y : Refines b τ) : cost pair ≤ specified a + specified b := by
  obtain ⟨p,mem,le⟩ := candidate_bound pos neg x y
  obtain ⟨q,hq,bound⟩ := least_bound cost mem
  unfold obstruction at found
  rw [found] at hq
  cases hq
  exact Nat.le_trans bound le

/-- The positive and negative readings each have at least one witness.
    Their shared refinement has none in the admitted table. -/
theorem obstruction_sound {worlds : List (Input n × Truth3)} {a b : Input n}
    (found : obstruction worlds = some (a,b)) :
    agreed (readings worlds a) = some tTrue ∧ agreed (readings worlds b) = some tFalse ∧
    Refines a (combine a b) ∧ Refines b (combine a b) ∧ readings worlds (combine a b) = [] := by
  obtain ⟨pos,neg,both⟩ := candidate_sound (least_mem found)
  refine ⟨pos,neg,combine_left a b,both,?_⟩
  cases eq : readings worlds (combine a b) with
  | nil => rfl
  | cons z zs =>
    have hz : z ∈ readings worlds (combine a b) := by simp [eq]
    have lo := ((agreed_spec _ tTrue).mp ⟨_,pos,rfl⟩).2 z (narrows worlds (combine_left a b) hz)
    have hi := ((agreed_spec _ tFalse).mp ⟨_,neg,rfl⟩).2 z (narrows worlds both hz)
    cases z <;> contradiction

theorem obstruction_none_iff (worlds : List (Input n × Truth3)) :
    obstruction worlds = none ↔
    ∃ c : CoreCond, c.wf ∧ Matches (fun ρ => agreed (readings worlds ρ)) c := by
  rw [readings_iff]
  constructor
  · intro h a b c t f x y
    obtain ⟨p,mem,_⟩ := candidate_bound t f x y
    obtain ⟨_,found,_⟩ := least_bound cost mem
    unfold obstruction at h
    rw [h] at found
    contradiction
  · intro h
    cases eq : obstruction worlds with
    | none => rfl
    | some pair =>
      obtain ⟨a,b⟩ := pair
      obtain ⟨t,f,x,y,_⟩ := obstruction_sound eq
      exact False.elim (h a b _ t f x y)

/-- Given a successful check, materialize the formula only on explicit
    request. An empty list has no case result to explain. -/
def checkedCondition (worlds : List (Input n × Truth3)) (_ : worlds ≠ [])
    (ok : obstruction worlds = none) : CoreCond :=
  condition (fun ρ => agreed (readings worlds ρ))
    ((representable_on_iff _).mp ((obstruction_none_iff worlds).mp ok))

theorem checkedCondition_correct (worlds : List (Input n × Truth3)) (ne : worlds ≠ [])
    (ok : obstruction worlds = none) :
    (checkedCondition worlds ne ok).wf ∧
    Matches (fun ρ => agreed (readings worlds ρ)) (checkedCondition worlds ne ok) :=
  condition_correct _ _

-- The public query only checks existence. This example also executes the
-- synthesized term and checks a row that remains unknown.
private def sample : List (Input 1 × Truth3) :=
  [(fun _ => tTrue,tTrue),(fun _ => tFalse,tUnknown)]

private def sampleCondition := checkedCondition sample (by intro h; contradiction) (by rfl)

#guard run (n := 1) (fun _ => tTrue) sampleCondition == .ok tTrue
#guard run (n := 1) (fun _ => tFalse) sampleCondition == .ok tUnknown
#guard run (n := 1) (fun _ => tUnknown) sampleCondition == .ok tUnknown

end Search

namespace Exclusive
open Truth3

private def pair (x y : Truth3) : Input 2 := fun i => if i.val == 0 then x else y

/-- Exactly one positive coordinate. Read the first coordinate. -/
def worlds := [(pair tTrue tFalse,tTrue),(pair tFalse tTrue,tFalse)]
def table (ρ : Input 2) := agreed (readings worlds ρ)

example : table (pair tTrue tUnknown) = some tTrue ∧
    table (pair tUnknown tTrue) = some tFalse ∧
    table (pair tUnknown tUnknown) = some tUnknown ∧ table (pair tTrue tTrue) = none := by
  decide

theorem not_representable : ¬∃ c : CoreCond, c.wf ∧ Matches table c := by
  intro h
  exact (readings_iff worlds).mp h (pair tTrue tUnknown) (pair tUnknown tTrue)
    (pair tTrue tTrue) (by decide) (by decide) (by decide) (by decide)

/-- Dropping wf would let an empty constant produce impossible outputs.
    The following ill-formed term is solely a counterexample. -/
private def malformed : CoreCond :=
  let empty := CoreCond.cConst ⟨none,false⟩
  let x := projection (0 : Fin 2)
  let y := projection (1 : Fin 2)
  (x.cAnd (y.nand empty)).cOr (y.cNot.cAnd (x.cNot.nand empty))

theorem empty_loophole : Matches table malformed ∧
    run (pair tTrue tTrue) malformed = ⟨none,false⟩ ∧ ¬malformed.wf := by
  refine ⟨?_,by decide,fun wf => ?_⟩
  · intro ρ v h
    have eq : ρ = pair (ρ 0) (ρ 1) := by
      funext i
      cases i using Fin.cases with
      | zero => rfl
      | succ i => cases i using Fin.cases with
        | zero => rfl
        | succ i => exact Fin.elim0 i
    rw [eq] at h ⊢
    revert h
    cases ρ 0 <;> cases ρ 1 <;> cases v <;> decide
  · simp [malformed,CoreCond.cOr,CoreCond.cAnd,CoreCond.cNot,CoreCond.wf,
      ApproxResult.nonEmpty] at wf

end Exclusive
end LexKernel.Completion
