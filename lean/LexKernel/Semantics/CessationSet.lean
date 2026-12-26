import LexKernel.Semantics.Cessation

namespace LexKernel.Cessation

/-- A temporal limit for the interval proofs. The calendar proof says
    nothing about authority. Application.ReviewedFinding carries that evidence. -/
structure Finding where
  id : String
  edition : Edition
  recorded : Date
  outcome : Outcome
  calendar : outcome.endDate.all Date.isValid = true
  deriving DecidableEq

def Finding.limit (f : Finding) := f.edition.limit f.outcome

/-- Compare dates as values. The decimal order key alone is not injective
    on arbitrary triples of natural numbers. -/
private theorem calendar_digits (d : Date) (valid : d.isValid = true) :
    d.month < 100 ∧ d.day < 100 := by
  simp [Date.isValid] at valid
  obtain ⟨⟨⟨_,mm⟩,_⟩,nn⟩ := valid
  unfold monthDays at nn
  split at nn <;> split at nn <;> omega

private theorem same_stop (a b : Finding) (start : Date)
    (eq : (a.outcome.stop start).toOrd = (b.outcome.stop start).toOrd) :
    a.outcome.stop start = b.outcome.stop start := by
  have stop (f : Finding) : f.outcome.stop start = start ∨
      start.toOrd < (f.outcome.stop start).toOrd ∧
        (f.outcome.stop start).isValid = true := by
    have cal := f.calendar
    unfold Outcome.stop
    cases h : f.outcome.endDate with
    | none => simp
    | some d =>
      simp [h] at cal
      by_cases h' : d.toOrd ≤ start.toOrd
      · simp [Date.le,h']
      · simp [Date.le,h',cal,Nat.lt_of_not_le h']
  rcases stop a with x | ⟨x,p⟩ <;> rcases stop b with y | ⟨y,q⟩
  · rw [x,y]
  · rw [x] at eq; omega
  · rw [y] at eq; omega
  · have dx := calendar_digits _ p
    have dy := calendar_digits _ q
    clear x y p q
    generalize a.outcome.stop start = d at *
    generalize b.outcome.stop start = e at *
    cases d
    cases e
    simp [Date.toOrd] at *
    omega

private theorem shorten_swap (r : StatutoryRule) (d e : Date)
    (same : d.toOrd = e.toOrd → d = e) :
    shorten (shorten r d) e = shorten (shorten r e) d := by
  by_cases tied : d.toOrd = e.toOrd
  · rw [same tied]
  cases h : r.source.endDate with
  | none =>
    rcases Nat.lt_or_gt_of_ne tied with lt | gt
    · simp [shorten,h,Date.lt,lt,Nat.not_lt_of_le (Nat.le_of_lt lt)]
    · simp [shorten,h,Date.lt,gt,Nat.not_lt_of_le (Nat.le_of_lt gt)]
  | some x =>
    by_cases dx : d.toOrd < x.toOrd <;> by_cases ex : e.toOrd < x.toOrd <;>
      rcases Nat.lt_or_gt_of_ne tied with lt | gt <;>
      first | omega | simp [shorten,h,Date.lt,dx,ex,lt,Nat.not_lt_of_le (Nat.le_of_lt lt)]
                    | simp [shorten,h,Date.lt,dx,ex,gt,Nat.not_lt_of_le (Nat.le_of_lt gt)]

private theorem stable (a b : Finding) (m : StatutePackage) (r : StatutoryRule) :
    b.edition.matches m (a.limit m r) = b.edition.matches m r ∧
    (a.limit m r).source.startDate = r.source.startDate := by
  unfold Finding.limit Edition.limit shorten
  split <;> try split
  all_goals exact ⟨rfl,rfl⟩

theorem Finding.swap (a b : Finding) (m : StatutePackage) (r : StatutoryRule) :
    b.limit m (a.limit m r) = a.limit m (b.limit m r) := by
  have h := stable a b m r
  have k := stable b a m r
  unfold Finding.limit Edition.limit at *
  rw [h.1,h.2,k.1,k.2]
  cases a.edition.matches m r <;> cases b.edition.matches m r <;> simp only [if_true,if_false,Bool.false_eq_true]
  exact shorten_swap r _ _ (same_stop a b _)

theorem Finding.repeat_limit (f : Finding) (m : StatutePackage) (r : StatutoryRule) :
    f.limit m (f.limit m r) = f.limit m r := by
  have h := stable f f m r
  unfold Finding.limit Edition.limit at *
  rw [h.1,h.2]
  split
  · unfold shorten
    split <;> simp_all [Date.lt]
  · rfl

def limits (fs : List Finding) (m : StatutePackage) (r : StatutoryRule) :=
  fs.foldl (fun rule f => f.limit m rule) r

theorem limits_outside (fs : List Finding) (m : StatutePackage) (r : StatutoryRule)
    (other : ∀ f ∈ fs, f.edition.matches m r = false) : limits fs m r = r := by
  induction fs with
  | nil => rfl
  | cons f fs ih =>
    have skip : f.limit m r = r := by simp [Finding.limit,Edition.limit,other f (by simp)]
    simp only [limits,List.foldl_cons,skip]
    exact ih (fun g hg => other g (by simp [hg]))

/-- Exact interval intersection, including the pre-existing end. -/
theorem limits_before (fs : List Finding) (m : StatutePackage) (r : StatutoryRule) (day : Date) :
    (limits fs m r).source.endDate.all (day.lt ·) = true ↔
      r.source.endDate.all (day.lt ·) = true ∧
      ∀ f ∈ fs, f.edition.matches m r = true → day.lt (f.outcome.stop r.source.startDate) = true := by
  induction fs generalizing r with
  | nil => simp [limits]
  | cons f fs ih =>
    change (limits fs m (f.limit m r)).source.endDate.all (day.lt ·) = true ↔ _
    rw [ih]
    have hit (g : Finding) := (stable f g m r).1
    have start := (stable f f m r).2
    have one : (f.limit m r).source.endDate.all (day.lt ·) = true ↔
        r.source.endDate.all (day.lt ·) = true ∧
        (f.edition.matches m r = true → day.lt (f.outcome.stop r.source.startDate) = true) := by
      unfold Finding.limit Edition.limit
      split
      · rename_i yes
        simp only [yes,true_implies,shorten]
        cases h : r.source.endDate with
        | none => simp
        | some d =>
          simp [Date.lt]
          split <;> simp [Date.lt,h] <;> omega
      · rename_i no
        simp [no]
    simp only [one,hit,start,List.forall_mem_cons,and_assoc]

/-- Values come from an actual matching finding. No other field is rebuilt. -/
theorem limits_origin (fs : List Finding) (m : StatutePackage) (r : StatutoryRule) :
    limits fs m r = r ∨ ∃ f ∈ fs, f.edition.matches m r = true ∧
      limits fs m r = {r with
        closedHistory := false
        source := {r.source with endDate := some (f.outcome.stop r.source.startDate)}} := by
  induction fs generalizing r with
  | nil => exact .inl rfl
  | cons f fs ih =>
    rw [show limits (f :: fs) m r = limits fs m (f.limit m r) from rfl]
    rcases ih (f.limit m r) with same | ⟨g,mem,hit,changed⟩
    · rw [same]
      by_cases yes : f.edition.matches m r = true ∧
          r.source.endDate.all ((f.outcome.stop r.source.startDate).lt ·) = true
      · exact .inr ⟨f,by simp,yes.1,by simp [Finding.limit,Edition.limit,shorten,yes]⟩
      · left
        unfold Finding.limit Edition.limit shorten
        split <;> try split
        all_goals first | exact (yes ⟨by assumption, by assumption⟩).elim | rfl
    · have h := stable f g m r
      rw [h.1] at hit
      rw [h.2] at changed
      refine .inr ⟨g,List.mem_cons_of_mem _ mem,hit,?_⟩
      rw [changed]
      unfold Finding.limit Edition.limit shorten
      split <;> try split
      all_goals rfl

/-- A finding that cuts off a previously available date leaves an open
    support gap even if the original release certified closed history. -/
theorem limits_open_gap (fs : List Finding) (m : StatutePackage) (r : StatutoryRule) (day : Date)
    (before : r.source.endDate.all (day.lt ·) = true)
    (f : Finding) (mem : f ∈ fs) (hit : f.edition.matches m r = true)
    (after : day.lt (f.outcome.stop r.source.startDate) = false) :
    (limits fs m r).source.endDate.all (day.lt ·) = false ∧
      (limits fs m r).closedHistory = false := by
  have ended : (limits fs m r).source.endDate.all (day.lt ·) = false := by
    apply Bool.eq_false_iff.mpr
    intro live
    have earlier := ((limits_before fs m r day).mp live).2 f mem hit
    rw [after] at earlier
    contradiction
  refine ⟨ended,?_⟩
  rcases limits_origin fs m r with same | ⟨_,_,_,changed⟩
  · rw [same,before] at ended
    contradiction
  · rw [changed]

/-- In a complete program a removed named ground is unresolved in either
    polarity. A historical accrual has its own semantics and is excluded. -/
theorem missing_path_open (fs : List Finding) (m : StatutePackage) (r : StatutoryRule) (day : Date)
    (before : r.source.endDate.all (day.lt ·) = true)
    (f : Finding) (mem : f ∈ fs) (hit : f.edition.matches m r = true)
    (after : day.lt (f.outcome.stop r.source.startDate) = false)
    (p : Program) (complete : p.closedSlice = false) (registered : limits fs m r ∈ p.editions)
    (missing : p.rules.any (·.id == r.id) = false)
    (ordinary : p.accrued.lookup (r.id,r.primary.canonical) = none)
    (c : Case) (layer : Semantics.EvalLayer) (who : String) (negative : Bool) :
    p.lower c layer who negative (.supportedBy r.id r.primary) =
      .atom (.fixedJudgment .tUnknown) := by
  have gap := (limits_open_gap fs m r day before f mem hit after).2
  have witness : p.missingOrigin r.id r.primary = true := by
    simp only [Program.missingOrigin,Program.missingEdition,complete,missing,Bool.not_false,Bool.true_and]
    refine List.any_eq_true.mpr ⟨_,registered,?_⟩
    simp only [gap,Bool.not_false,Bool.true_and]
    rcases limits_origin fs m r with same | ⟨_,_,_,changed⟩
    · simp [same,StatutoryRule.claims,StatutoryRule.conclusions]
    · simp [changed,StatutoryRule.claims,StatutoryRule.conclusions]
  simp [Program.lower,Program.resolvedOrigin,ordinary,witness,Option.orElse]

private theorem absorbs (f : Finding) (fs : List Finding) (m : StatutePackage) (r : StatutoryRule)
    (mem : f ∈ fs) : limits fs m (f.limit m r) = limits fs m r := by
  induction fs generalizing r with
  | nil => contradiction
  | cons g fs ih =>
    simp only [limits,List.foldl_cons]
    rcases List.mem_cons.mp mem with rfl | h
    · rw [Finding.repeat_limit]
    · rw [Finding.swap]
      exact ih _ h

private theorem absorbs_all (fs gs : List Finding) (m : StatutePackage) (r : StatutoryRule)
    (sub : ∀ g ∈ gs, g ∈ fs) : limits fs m (limits gs m r) = limits fs m r := by
  induction gs generalizing r with
  | nil => rfl
  | cons g gs ih =>
    change limits fs m (limits gs m (g.limit m r)) = _
    rw [ih _ (fun f h => sub f (by simp [h])), absorbs _ _ _ _ (sub g (by simp))]

private theorem permuted {fs gs : List Finding} (p : fs.Perm gs) (m : StatutePackage)
    (r : StatutoryRule) : limits fs m r = limits gs m r := by
  induction p generalizing r with
  | nil => rfl
  | cons f _ ih => exact ih (f.limit m r)
  | swap f g fs => simp only [limits,List.foldl_cons,Finding.swap f g]
  | trans _ _ ab bc => exact (ab r).trans (bc r)

/-- Same effects, including any repetitions, give the same complete rule. -/
theorem limits_ext {fs gs : List Finding} (same : ∀ f, f ∈ fs ↔ f ∈ gs)
    (m : StatutePackage) (r : StatutoryRule) : limits fs m r = limits gs m r := by
  have eq := permuted (List.perm_append_comm (l₁ := gs) (l₂ := fs)) m r
  simp only [limits,List.foldl_append] at eq
  exact (absorbs_all fs gs m r (fun g => (same g).mpr)).symm.trans
    (eq.trans (absorbs_all gs fs m r (fun f => (same f).mp)))

def admissible (laws : List StatutePackage) (fs : List Finding) : Bool :=
  fs.all fun f => !isBlankString f.id && !isBlankString f.outcome.producer &&
    f.recorded.isValid &&
    (f.edition.validate laws).isOk &&
    fs.all (fun g => f.id != g.id || f == g)

theorem admissible.unique {laws : List StatutePackage} {fs : List Finding}
    (valid : admissible laws fs = true) {a b : Finding} (ha : a ∈ fs) (hb : b ∈ fs)
    (same : a.id = b.id) : a = b := by
  have checked := (List.all_eq_true.mp valid) a ha
  have both := List.all_eq_true.mp (Bool.and_eq_true _ _ |>.mp checked).2 b hb
  simpa [same] using both

namespace Hypothetical

/-- Intersect assumed limits. A caller performing an actual review must
    first establish the authority and preserve the assessed corpus. -/
def projectMany (laws : List StatutePackage) (fs : List Finding) :
    Except String (List StatutePackage) :=
  if admissible laws fs then
    .ok (laws.map fun m => {m with rules := m.rules.map (limits fs m)})
  else .error "invalid or conflicting cessation findings"

/-- Duplicate and order invariance also covers rejection and all package
    metadata, not just ordinal comparisons of the resulting dates. -/
theorem projectMany_ext (laws : List StatutePackage) {fs gs : List Finding}
    (same : ∀ f, f ∈ fs ↔ f ∈ gs) : projectMany laws fs = projectMany laws gs := by
  have valid : admissible laws fs = true ↔ admissible laws gs = true := by
    simp only [admissible,List.all_eq_true,Bool.and_eq_true,same]
  have eq : limits fs = limits gs := funext fun m => funext (limits_ext same m)
  simp only [projectMany,valid,eq]

/-- Reapplying a checked batch cannot change the returned packages. -/
theorem projectMany_repeat {laws once twice : List StatutePackage} {fs : List Finding}
    (first : projectMany laws fs = .ok once) (again : projectMany once fs = .ok twice) :
    twice = once := by
  unfold projectMany at first again
  split at first <;> try contradiction
  split at again <;> try contradiction
  cases again
  cases first
  simp only [List.map_map,Function.comp_def]
  apply List.map_congr_left
  intro m _
  have same : (fun r => limits fs m (limits fs m r)) = limits fs m :=
    funext fun r => absorbs_all fs fs m r (fun _ h => h)
  rw [show limits fs {m with rules := m.rules.map (limits fs m)} = limits fs m from rfl]
  simp only [same]

end Hypothetical
end LexKernel.Cessation
