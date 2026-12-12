import LexKernel.Semantics.CompiledSafety
import LexKernel.Semantics.Composition

/-!
Recursive judgment links share one well-founded model. Monetary and historical
links use checked return edges over the existing two-stage interpreter.
-/
namespace LexKernel.CyclicComposition
open Semantics

/-- A single record and evaluation layer, with all rule, public judgment
    and private support rows in the same index space. -/
structure Frame where
  core : CoreProgram
  env : CaseEnv
  layer : EvalLayer
  programWf : core.wf
  envWf : env.wf

namespace Frame

def compiled (p : Program) (c : Case) (l : EvalLayer) : Frame :=
  ⟨p.compile c l,p.environment c,l,p.compile_wf c l,p.environment_wf c⟩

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

end Frame

/-- Judgment recursion can cross any number of package boundaries. Keep
    source selection, path allocation, validation and lowering global. -/
structure Joint (packages : List StatutePackage) (raw : Case) where
  program : Program
  built : buildProgram packages raw = .ok program
  ordinary : program.editions.all (fun r => r.transition.isNone && r.premiseDate.isNone) = true
  unstipulated : raw.stipulations.isEmpty = true

private def checked {α : Type} (x : Except String α) : Except String {y // x = .ok y} :=
  match x with
  | .error e => .error e
  | .ok y => .ok ⟨y,rfl⟩

section
variable (reserved : String → Bool)

private def indirect : {u : Dimension} → ValueExpr u → Bool
  | _, .add a b | _, .least a b | _, .greatest a b | _, .applyRate a b =>
    indirect a || indirect b
  | _, .scale a _ | _, .divFloor a .. | _, .percentToBps a => indirect a
  | _, .ifAbsent k a b => reserved k || indirect a || indirect b
  | _, .lookup _ _ k _ | _, .input k | _, .count k _ => reserved k
  | _, .const _ => false

private def unsafeRead (allowed : List String) : ConditionExpr → Bool
  | .neg a | .clause _ a => unsafeRead allowed a
  | .both a b | .either a b => unsafeRead allowed a || unsafeRead allowed b
  | .guarded ks a b => ks.any reserved || unsafeRead allowed a || unsafeRead allowed b
  | .absent k => reserved k
  | .cmp _ a b => indirect reserved a || indirect reserved b
  | .slot s => reserved s.id
  | .fact k _ std bearer role fallback =>
    reserved k && (!allowed.contains k || std.isSome || bearer.isSome || role.isSome || fallback != .leaveOpen)
  | .judgment _ | .supportedBy .. | .normValid _ | .temporal _ => false

private def invalidChannel (allowed : List String) (r : StatutoryRule) : Bool :=
  unsafeRead reserved allowed r.pre || r.exc.any (unsafeRead reserved allowed) ||
  r.outputs.any (fun x => indirect reserved x.2) ||
  r.transition.any (fun s => [s.exercise,s.observed].any reserved || s.lawful.any reserved)

end

/-- Do not turn an omitted package into evidence for a negated premise.
    Date selection and coverage of declared editions stay with buildProgram. -/
private def checkLinks (p : Program) (staged := false) : Except String Unit := do
  let claims := p.editions.flatMap StatutoryRule.claims
  let reserved := fun (k : String) => k.startsWith "@stage/" || k.startsWith "@cycle/"
  for r in p.editions do
    if !staged && invalidChannel reserved [] r then throw "unlinked channel"
    for leaf in r.leaves do
      match leaf with
      | .judgment k =>
        unless claims.contains k.canonical || p.externalPremises.contains k.canonical do throw ("missing judgment producer: " ++ r.id)
      | _ => pure ()

def link (packages : List StatutePackage) (raw : Case) : Except String (Joint packages raw) := do
  if h : raw.stipulations.isEmpty then
    let p ← checked (buildProgram packages raw)
    checkLinks p.val
    if hh : p.val.editions.all (fun r => r.transition.isNone && r.premiseDate.isNone) then
      return ⟨p.val,p.property,hh,h⟩
    else throw "historical acts require the history evaluator"
  else throw "external judgment input in recursive link"

namespace Joint
variable {packages : List StatutePackage} {raw : Case} (j : Joint packages raw)

def decision := j.program.decideCase raw.atRecord

def operative : Frame :=
  Frame.compiled j.program raw.atRecord (if raw.atRecord.procedure == .civilPleading
    then .pleadingClosure else .adjudicative)

theorem closure_eq : j.decision.closure = j.operative.eval := by
  simp only [decision,Program.decideCase,operative]
  split <;> rfl

theorem closure_sound {r : RefEvalResult} (h : j.operative.Stable r) :
    stateLe j.operative.size j.decision.closure.lower r.lower ∧
    stateLe j.operative.size r.upper j.decision.closure.upper := by
  rw [j.closure_eq]
  exact j.operative.encloses h

end Joint

/-- One coordinate per consumer rule, read at its own primary support.
    Forward links remain the original typed monetary and historical ports. -/
structure Feedback where
  producers : List StatutePackage
  consumers : List StatutePackage
  plan : Composition.Plan
  sources : List String

namespace Feedback

abbrev Values (f : Feedback) := Fin f.sources.length → Truth3
private def key (source : String) := "@cycle/support/" ++ source
private def reserved (k : String) := k.startsWith "@cycle/"
def premise (source : String) : ConditionExpr := .fact (key source) "operative support"

private def flag : Truth3 → Option Fact
  | .tTrue => some (.flag true)
  | .tFalse => some (.flag false)
  | .tUnknown => none

variable (f : Feedback) (c : Case)

/-- Return edges have no force at an earlier exercise date. -/
def bind (v : f.Values) : Case :=
  let keys := f.sources.map key
  {c with
    fact := fun k =>
      let i := keys.indexOf k
      if h : i < f.sources.length then flag (v ⟨i,h⟩) else c.fact k
    evidenceFrom := fun k => if keys.contains k then some c.timeline.asOf else c.evidenceFrom k}

private def delivered (v : f.Values) : Bool :=
  decide (∀ i, (f.bind c v).fact (key (f.sources.get i)) = flag (v i))

private theorem premise_read (p : Program) (v : f.Values) (h : f.delivered c v)
    (i : Fin f.sources.length) (l : EvalLayer) (who : String) (negative : Bool) :
    p.lower (f.bind c v) l who negative (premise (f.sources.get i)) = .cConst (.ok (v i)) := by
  have hv : ∀ i, (f.bind c v).fact (key (f.sources.get i)) = flag (v i) := of_decide_eq_true h
  simp only [premise,Program.lower,evidence,hv i]
  cases v i <;> cases l <;> rfl

/-- One synchronous trial. The forward program is run once for the entire
    assignment, including when several coordinates compete for the same cap. -/
def trial (v : f.Values) : Except String f.Values := do
  if !f.delivered c v then throw "incomplete feedback"
  let keys := f.sources.map key
  if keys.isEmpty || f.sources.any isBlankString || keys.eraseDups != keys then
    throw "empty or ambiguous feedback"
  if keys.any (fun k => c.present k || (c.recorded k).isSome || (c.evidenceFrom k).isSome ||
      (c.disclosed k).isSome || (c.rosters.lookup k).isSome) then
    throw "feedback input collision"
  let r ← Composition.run f.producers f.consumers (f.bind c v) f.plan
  checkLinks r.producer true
  checkLinks r.consumer true
  if r.producer.editions.any (invalidChannel reserved keys) || r.consumer.editions.any (invalidChannel reserved []) then
    throw "indirect or reclassified feedback"
  let readings ← f.sources.mapM fun source => do
    let some rule := r.consumer.rules.find? (·.id == source) | throw "missing feedback source"
    return r.consumer.supportTruth r.closure rule rule.primary
  if h : readings.length = f.sources.length then
    return fun i => readings.get (Fin.cast h.symm i)
  else throw "incomplete support vector"

theorem trial_read {v y : f.Values} (h : f.trial c v = .ok y)
    (p : Program) (i : Fin f.sources.length) (l : EvalLayer) (who : String) (negative : Bool) :
    p.lower (f.bind c v) l who negative (premise (f.sources.get i)) = .cConst (.ok (v i)) := by
  apply f.premise_read c p v _ i l who negative
  cases he : f.delivered c v with
  | true => rfl
  | false =>
    simp only [trial,he,Bool.not_false,↓reduceIte] at h
    contradiction

/-- Information grows pointwise, never by flipping a definite decision. -/
def Below {n : Nat} (x y : Fin n → Truth3) : Prop := ∀ i, (x i).infoLe (y i) = true
instance {n : Nat} (x y : Fin n → Truth3) : Decidable (Below x y) := by
  unfold Below
  infer_instance

theorem Below.antisymm {n : Nat} {x y : Fin n → Truth3}
    (xy : Below x y) (yx : Below y x) : x = y := by
  funext i
  have h1 := xy i
  have h2 := yx i
  cases hx : x i <;> cases hy : y i <;> simp [hx,hy,Truth3.infoLe] at h1 h2 ⊢

/-- A finite derivation from unknown inputs. Every step is checked against
    every refinement of its premises, including non-fixed assignments. -/
inductive Grounded : f.Values → Prop where
  | start : Grounded (fun _ => .tUnknown)
  | step {x y} (prior : Grounded x) (computed : f.trial c x = .ok y)
      (safe : ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t) : Grounded y

structure Solution where
  value : f.Values
  grounded : f.Grounded c value
  fixed : f.trial c value = .ok value
  invariant : ∀ z, Below value z → ∃ t, f.trial c z = .ok t ∧ Below value t

namespace Solution
variable {f : Feedback} {c : Case} (s : Solution f c)

theorem least (x : f.Values) (h : f.trial c x = .ok x) : Below s.value x := by
  suffices ∀ y, f.Grounded c y → Below y x from this _ s.grounded
  intro y hy
  induction hy with
  | start => exact fun _ => rfl
  | step _ _ safe ih =>
    obtain ⟨z,hz,sub⟩ := safe _ ih
    rw [h] at hz
    cases hz
    exact sub

theorem unique (i : Fin f.sources.length) (d : s.value i ≠ .tUnknown)
    (x : f.Values) (h : f.trial c x = .ok x) : x i = s.value i := by
  have hl := s.least x h i
  cases hs : s.value i <;> cases hx : x i <;> simp [hs,hx,Truth3.infoLe] at d hl ⊢

theorem ambiguous (i : Fin f.sources.length) {x y : f.Values}
    (hx : f.trial c x = .ok x) (hy : f.trial c y = .ok y) (hne : x i ≠ y i) :
    s.value i = .tUnknown := by
  by_cases h : s.value i = .tUnknown
  · exact h
  · exact False.elim (hne ((s.unique i h x hx).trans (s.unique i h y hy).symm))

end Solution

private def assignments : (n : Nat) → List (Fin n → Truth3)
  | 0 => [fun _ => .tUnknown]
  | n+1 => (assignments n).flatMap fun rest =>
    [Truth3.tUnknown,.tTrue,.tFalse].map fun a => Fin.cases a rest

private theorem complete {n : Nat} (x : Fin n → Truth3) : x ∈ assignments n := by
  induction n with
  | zero =>
    have eq : x = fun _ => .tUnknown := funext fun i => Fin.elim0 i
    simp [assignments,eq]
  | succ n ih =>
    rw [assignments]
    refine List.mem_flatMap.mpr ⟨fun i => x i.succ,ih _,List.mem_map.mpr ⟨x 0,?_,?_⟩⟩
    · cases x 0 <;> simp
    · funext i
      cases i using Fin.cases <;> rfl

private abbrev Row (f : Feedback) := f.Values × Except String f.Values

private def compatible (x y : f.Values) (r : f.Row) : Bool :=
  if Below x r.1 then
    match r.2 with
    | .ok z => decide (Below y z)
    | .error _ => false
  else true

private def unknowns : {n : Nat} → (Fin n → Truth3) → Nat
  | 0, _ => 0
  | _+1, x => unknowns (fun i => x i.succ) + if x 0 == .tUnknown then 1 else 0

private theorem initial_size (n : Nat) :
    unknowns (n := n) (fun _ => .tUnknown) = n := by
  induction n with
  | zero => rfl
  | succ n ih => rw [unknowns,ih]; rfl

private theorem progress {n : Nat} {x y : Fin n → Truth3} (h : Below x y) :
    unknowns y < unknowns x ∨ ∀ i, x i = y i := by
  induction n with
  | zero => exact .inr fun i => Fin.elim0 i
  | succ n ih =>
    have tail := ih (x := fun i => x i.succ) (y := fun i => y i.succ) (fun i => h i.succ)
    have hd := h 0
    simp only [unknowns,Fin.forall_fin_succ]
    rcases tail with ht | ht
    · left
      cases hx : x 0 <;> cases hy : y 0 <;> simp [hx,hy,Truth3.infoLe] at hd ⊢ <;> omega
    · by_cases eq : x 0 = y 0
      · exact .inr ⟨eq,ht⟩
      left
      have eqTail : (fun i : Fin n => x i.succ) = fun i => y i.succ := funext ht
      rw [eqTail]
      cases hx : x 0 <;> cases hy : y 0 <;> simp [hx,hy,Truth3.infoLe] at hd eq ⊢

/-- A successful trial and any more precise input have compatible outputs.
    A failure on a refinement of a successful trial is not admissible. -/
def Monotone : Prop :=
  ∀ x y, f.trial c x = .ok y → ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t

private def search (verify : f.Values → f.Values → Bool)
    (sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t) :
    (fuel : Nat) → (x : f.Values) → f.Grounded c x → unknowns x < fuel → Except String (f.Solution c)
  | 0, _, _, h => False.elim (Nat.not_lt_zero _ h)
  | fuel+1, x, hx, bound => do
    let y ← checked (f.trial c x)
    if h : verify x y.val then
      have safe := sound x y.val y.property h
      if eq : ∀ i, x i = y.val i then
        return ⟨x,hx,y.property.trans (congrArg Except.ok (funext eq).symm),
          by rw [← funext eq] at safe; exact safe⟩
      else if grows : Below x y.val then
        have lt := (progress grows).resolve_right eq
        search verify sound fuel y.val (.step hx y.property safe) (by omega)
      else throw "feedback lost information"
    else throw "unsafe feedback refinement"

/-- The caller budgets the number of assignments before any enumeration.
    At most n strict increases can occur along a chain in K₃ⁿ. -/
def solve (maxAssignments : Nat := 729) : Except String (f.Solution c) := do
  let n := f.sources.length
  if n > maxAssignments || 3^n > maxAssignments then throw "feedback assignment budget"
  let rows := (assignments n).map fun x => (x,f.trial c x)
  have full : ∀ x, (x,f.trial c x) ∈ rows :=
    fun x => List.mem_map.mpr ⟨x,complete x,rfl⟩
  let verify := fun x y => rows.all (f.compatible x y)
  have sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t := by
    intro x y _ h z hz
    have a := List.all_eq_true.mp h _ (full z)
    simp only [compatible, hz, ↓reduceIte] at a
    cases he : f.trial c z with
    | error e => simp [he] at a
    | ok t => exact ⟨t,rfl,by simpa [he] using a⟩
  search f c verify sound (n+1) (fun _ => .tUnknown) .start (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- No assignment table is built when Lean has already verified monotonicity
    for this exact transfer plan and record. At most n + 1 trials are needed.
    This certificate is erased at runtime and cannot come from case data. -/
def solveMonotone (proof : f.Monotone c) : Except String (f.Solution c) :=
  search f c (fun _ _ => true) (fun x y hy _ => proof x y hy)
    (f.sources.length+1) (fun _ => .tUnknown) .start (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- The proof includes definedness. Ignoring a shared cap, an indirect
    edge or a failure on a refinement is not licensed by a dependency list. -/
abbrev Index (f : Feedback) := Fin f.sources.length

def Local (reads : f.Index → List f.Index) : Prop :=
  ∀ i x y, f.trial c x = .ok y → ∀ z, (∀ j ∈ reads i, x j = z j) →
    ∃ t, f.trial c z = .ok t ∧ t i = y i

private def indicesOf : (n : Nat) → List (Fin n)
  | 0 => []
  | n+1 => 0 :: (indicesOf n).map Fin.succ

private theorem indexed {n : Nat} (i : Fin n) : i ∈ indicesOf n := by
  induction n with
  | zero => exact Fin.elim0 i
  | succ n ih =>
    cases i using Fin.cases with
    | zero => simp [indicesOf]
    | succ i => exact List.mem_cons_of_mem _ (List.mem_map_of_mem Fin.succ (ih i))

private def embed : (js : List f.Index) → (Fin js.length → Truth3) → f.Values
  | [], _ => fun _ => .tUnknown
  | k::ks, v => fun i => if k = i then v ⟨0,by simp⟩ else embed ks (fun j => v j.succ) i

private def localRows (js : List f.Index) : List f.Row :=
  (assignments js.length).map fun v =>
    let x := f.embed js v
    (x,f.trial c x)

private theorem covers (js : List f.Index) (z : f.Values) :
    ∃ x, (x,f.trial c x) ∈ f.localRows c js ∧ ∀ j ∈ js, x j = z j := by
  let v := fun i => z (js.get i)
  refine ⟨f.embed js v,List.mem_map.mpr ⟨v,complete v,rfl⟩,?_⟩
  intro j hj
  dsimp [v]
  induction js with
  | nil => contradiction
  | cons k ks ih =>
    by_cases eq : k = j
    · simp [embed,eq]
    · simp only [embed,eq,↓reduceIte]
      exact ih ((List.mem_cons.mp hj).resolve_left (Ne.symm eq))

private def consistent (i : f.Index) (js : List f.Index) (x y : f.Values) (r : f.Row) : Bool :=
  if js.all fun j => (x j).infoLe (r.1 j) then
    match r.2 with
    | .ok t => (y i).infoLe (t i)
    | .error _ => false
  else true

/-- One cached table per output. The budget counts the sum of the sizes
    before allocating any table. The same least-solution proof is reused. -/
def solveLocal (reads : f.Index → List f.Index) (proof : f.Local c reads)
    (maxAssignments : Nat := 729) : Except String (f.Solution c) := do
  let indices := indicesOf f.sources.length
  if indices.any (fun i => (reads i).length > maxAssignments) ||
      (indices.map fun i => 3^(reads i).length).sum > maxAssignments then
    throw "feedback assignment budget"
  let tables := indices.map fun i => (i,f.localRows c (reads i))
  let verify := fun x y => tables.all fun r => r.2.all (f.consistent r.1 (reads r.1) x y)
  have sound : ∀ x y, f.trial c x = .ok y → verify x y = true →
      ∀ z, Below x z → ∃ t, f.trial c z = .ok t ∧ Below y t := by
    intro x y h pass z hz
    have per : ∀ i, ∃ t, f.trial c z = .ok t ∧ (y i).infoLe (t i) = true := by
      intro i
      obtain ⟨a,ha,same⟩ := f.covers c (reads i) z
      have hi : (i,f.localRows c (reads i)) ∈ tables :=
        List.mem_map.mpr ⟨i, indexed i,rfl⟩
      have ok := List.all_eq_true.mp (List.all_eq_true.mp pass _ hi) _ ha
      have sub : ((reads i).all fun j => (x j).infoLe (a j)) = true :=
        List.all_eq_true.mpr fun j hj => by rw [same j hj]; exact hz j
      simp only [consistent, sub, ↓reduceIte] at ok
      cases he : f.trial c a with
      | error e => simp [he] at ok
      | ok b =>
        obtain ⟨t,ht,e⟩ := proof i a b he z same
        exact ⟨t,ht,by rw [e]; simpa [he] using ok⟩
    by_cases hn : f.sources.length = 0
    · have ez : z = x := funext fun i => Fin.elim0 (Fin.cast hn i)
      exact ⟨y,by rw [ez,h],fun i => Fin.elim0 (Fin.cast hn i)⟩
    obtain ⟨t,ht,_⟩ := per ⟨0,by omega⟩
    refine ⟨t,ht,?_⟩
    intro i
    obtain ⟨u,hu,le⟩ := per i
    rw [ht] at hu
    cases hu
    exact le
  search f c verify sound (f.sources.length+1) (fun _ => .tUnknown) .start
    (by rw [initial_size]; exact Nat.lt_succ_self _)

/-- Includes agreement of the table and proof-directed solvers when both
    succeed. The default budget is still enforced by solve. -/
theorem Solution.agree {f : Feedback} {c : Case} (a b : f.Solution c) : a.value = b.value :=
  Below.antisymm (a.least _ b.fixed) (b.least _ a.fixed)

end Feedback

namespace Frame
private def repeatStep {α : Type} (fn : α → α) : Nat → α → α
  | 0, x => x
  | n+1, x => repeatStep fn n (fn x)

private theorem stopped {α : Type} {fn : α → α} {x : α} (h : fn x = x) (n : Nat) :
    repeatStep fn n x = x := by
  induction n with
  | zero => rfl
  | succ _ ih => rw [repeatStep,h,ih]

private theorem extend {α : Type} (fn : α → α) (n m : Nat) (x : α)
    (h : fn (repeatStep fn n x) = repeatStep fn n x) :
    repeatStep fn (n+m) x = repeatStep fn n x := by
  induction n generalizing x with
  | zero => rw [Nat.zero_add]; exact stopped h m
  | succ n ih => rw [Nat.succ_add]; exact ih (fn x) h

/-- The larger program may need more rounds to converge. Synchronize
    both computations only after each has reached its proved bound. -/
private theorem transport {α : Type} (fn gn view : α → α) (n m : Nat)
    (good : α → Prop) (pres : ∀ x, good x → good (fn x))
    (comm : ∀ x, good x → view (fn x) = gn (view x)) (x : α) (hx : good x)
    (hf : fn (repeatStep fn n x) = repeatStep fn n x)
    (hg : gn (repeatStep gn m (view x)) = repeatStep gn m (view x)) :
    view (repeatStep fn n x) = repeatStep gn m (view x) := by
  rw [← extend _ _ m _ hf, ← extend _ _ n _ hg, Nat.add_comm m n]
  suffices ∀ k y, good y → view (repeatStep fn k y) = repeatStep gn k (view y) from this _ x hx
  intro k
  induction k with
  | zero => exact fun _ _ => rfl
  | succ k ih =>
    intro y hy
    rw [repeatStep,repeatStep,ih _ (pres y hy),comm y hy]

private theorem inner (fn : List Bool → List Bool) (n : Nat) (x : List Bool) :
    lfpLoop fn n x = repeatStep fn n x := by
  induction n generalizing x with
  | zero => rfl
  | succ n ih =>
    rw [lfpLoop]
    split
    · rename_i he
      exact (stopped (eq_of_beq he) _).symm
    · exact ih _

private abbrev Pair := List Bool × List Bool
private def advance (s : Frame) (z : Pair) : Pair := (s.close false z.2,s.close true z.1)
private def start (s : Frame) : Pair := (allFalse s.size,allTrue s.size)

private theorem outer (s : Frame) (n : Nat) (z : Pair) :
    refWfsLoop s.core s.env s.layer n z.1 z.2 = repeatStep s.advance n z := by
  induction n generalizing z with
  | zero => rfl
  | succ n ih =>
    simp only [refWfsLoop]
    split
    · rename_i he
      obtain ⟨a,b⟩ := Bool.and_eq_true_iff.mp he
      have stop : s.advance z = z := Prod.ext (eq_of_beq a) (eq_of_beq b)
      exact (stopped stop _).symm
    · exact ih (s.advance z)

private theorem result (s : Frame) :
    repeatStep s.advance (s.size+1) s.start = (s.eval.lower,s.eval.upper) :=
  (s.outer _ _).symm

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

private theorem closes (up : Bool) (y : List Bool) (hy : y.length = a.size) :
    p.view (a.close up y) = b.close up (p.view y) := by
  have la := (a.close_spec up hy).2.1
  have lb := (b.close_spec up (p.length _ hy)).2.1
  simp only [close,computeLfp,inner] at la lb ⊢
  rw [← p.bot] at lb ⊢
  exact transport (fun x => a.step up x y) (fun x => b.step up x (p.view y))
    p.view a.size b.size (fun x => x.length = a.size)
    (fun _ _ => length_stepProgram ..) (fun x h => p.commutes up x y h hy)
    _ (length_mkBoolList ..) la lb

theorem preserves : p.view a.eval.lower = b.eval.lower ∧ p.view a.eval.upper = b.eval.upper := by
  let v := fun z : Pair => (p.view z.1,p.view z.2)
  have init : v a.start = b.start := Prod.ext p.bot p.top
  have fix (s : Frame) : s.advance (repeatStep s.advance (s.size+1) s.start) =
      repeatStep s.advance (s.size+1) s.start := by
    rw [s.result]
    exact Prod.ext s.stable.lower s.stable.upper
  have h := transport a.advance b.advance v (a.size+1) (b.size+1)
    (fun z => z.1.length = a.size ∧ z.2.length = a.size)
    (fun z h => ⟨(a.close_spec false h.2).1,(a.close_spec true h.1).1⟩)
    (fun z h => Prod.ext (p.closes false z.2 h.2) (p.closes true z.1 h.1))
    a.start ⟨length_mkBoolList ..,length_mkBoolList ..⟩ (fix a) (by rw [init]; exact fix b)
  rw [init,a.result,b.result] at h
  exact ⟨congrArg Prod.fst h,congrArg Prod.snd h⟩

end Projection
end Frame

end LexKernel.CyclicComposition
