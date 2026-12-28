import LexKernel.Semantics.ObservationKeys

namespace LexKernel

/-- A question is identified by its declared legal slot. Several questions
    may require the same hearing. Neither the value nor the submission of an
    answer is a request to hold that hearing. -/
structure Inquiry where
  flag : String
  questions : List String
  deriving DecidableEq

namespace Inquiry

def fromInputs (inputs : List InputConstraint) : List Inquiry :=
  let pairs := inputs.filterMap fun
    | .assessmentContext k flag => some (k,flag)
    | _ => none
  (pairs.map Prod.snd).eraseDups.map fun flag =>
    ⟨flag, ((pairs.filter (·.2 == flag)).map Prod.fst).eraseDups⟩

def groups (laws : List StatutePackage) : List Inquiry :=
  fromInputs (laws.flatMap (·.inputs))

def enabled (c : Case) (flag : String) : Bool :=
  match c.fact flag with
  | some (.flag true) => true
  | _ => false

def selected (g : Inquiry) (c : Case) : Bool := enabled c g.flag

/-- No context was declared for an ordinary question. A contingent
    question stays outside the trial until its inquiry has been selected. -/
def permits (groups : List Inquiry) (c : Case) (k : String) : Bool :=
  groups.all fun g => !g.questions.contains k || g.selected c

/-- The switch only authorizes a read in this particular observation.
    It cannot supply the answer, nor count as evidence for an argument. -/
def answer (groups : List Inquiry) (c : Case) (k : String) : Option LegalAssessment :=
  if permits groups c k then c.assessment k else none

def checkEvidence (groups : List Inquiry) (refs : List String) : Except String Unit :=
  if groups.any (fun g => refs.contains g.flag) then .error "inquiry context is not evidence"
  else .ok ()

/-- A rule may inspect the switch. It cannot assign a proof policy to
    the request or treat it as the exercise, state or lawfulness of an act. -/
def checkUses (groups : List Inquiry) (rules : List StatutoryRule) : Except String Unit := do
  if groups.isEmpty then return
  let flags := groups.map (·.flag)
  for r in rules do
    if r.leaves.any (·.invalidPort flags.contains flags) then
      throw ("proof policy on inquiry context: " ++ r.id)
    if let some s := r.transition then
      checkEvidence groups ([s.exercise,s.observed] ++ s.lawful.toList)

theorem permits_iff (groups : List Inquiry) (c : Case) (k : String) :
    permits groups c k = true ↔
      ∀ g ∈ groups, k ∈ g.questions → g.selected c = true := by
  simp [permits]
  constructor
  · exact fun h g hg hk => (h g hg).resolve_left (fun no => no hk)
  · intro h g hg
    by_cases hk : k ∈ g.questions
    · exact Or.inr (h g hg hk)
    · exact Or.inl hk

/-- An independent ground need not prove a particular statutory route.
    The question itself must still be within the requested hearing when
    every route requires an answer from that hearing. Tests on an exception
    are read in the opposite direction. -/
def routeInScope (groups : List Inquiry) (c : Case)
    (select : List String → ConditionExpr → Bool) (r : StatutoryRule) : Bool :=
  let closed : ConditionExpr → Bool := fun
    | .slot s => !permits groups c s.id
    | _ => false
  let blocked := ConditionExpr.requiredOnPaths closed (fun ks a => some (select ks a)) true
  !blocked false r.pre && !r.exc.any (blocked true)

theorem answer_iff (groups : List Inquiry) (c : Case) (k : String) (a : LegalAssessment) :
    answer groups c k = some a ↔ c.assessment k = some a ∧
      ∀ g ∈ groups, k ∈ g.questions → g.selected c = true := by
  rw [← permits_iff]
  cases h : permits groups c k <;> simp [answer,h]

theorem checkEvidence_iff (groups : List Inquiry) (refs : List String) :
    checkEvidence groups refs = .ok () ↔ ∀ g ∈ groups, g.flag ∉ refs := by
  simp [checkEvidence]

/-- Resolve the requested questions before interpreting any answers.
    Selecting the whole declared scope is an explicit operation. -/
inductive Request where
  | all
  | only (keys : List String)

def resolve (groups : List Inquiry) : Request → Except String (List String)
  | .all => pure (groups.map (·.flag))
  | .only keys => do
    if keys.eraseDups != keys then throw "duplicate inquiry"
    for k in keys do
      let matchesKey := groups.filter fun g => g.questions.contains k
      if matchesKey.isEmpty then throw ("unknown inquiry: " ++ k)
      if matchesKey.length != 1 then throw ("ambiguous inquiry: " ++ k)
    return (groups.filter fun g => g.questions.any keys.contains).map (·.flag)

end Inquiry

/-- The request is procedural. Every piece of evidence and every legal
    answer remains independently subject to the ordinary record cutoff. -/
def Case.withInquiries (groups : List Inquiry) (c : Case)
    (request : Inquiry.Request) : Except String Case := do
  let flags ← Inquiry.resolve groups request
  for k in flags do
    if (c.fact k).isSome || (c.disclosed k).isSome || (c.evidenceFrom k).isSome then
      throw ("duplicate inquiry context: " ++ k)
  return {c with fact := fun k => if flags.contains k then some (.flag true) else c.fact k}

theorem Case.inquiries_preserve_answers {groups c request updated}
    (h : Case.withInquiries groups c request = .ok updated) :
    updated.slot = c.slot ∧ updated.assessment = c.assessment := by
  unfold Case.withInquiries at h
  simp only [bind, Except.bind, pure, Except.pure] at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  cases h
  exact ⟨rfl,rfl⟩

end LexKernel
