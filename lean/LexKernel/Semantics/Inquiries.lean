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

def groups (laws : List StatutePackage) : List Inquiry :=
  let pairs := (laws.flatMap (·.inputs)).filterMap fun
    | .assessmentContext k flag => some (k,flag)
    | _ => none
  (pairs.map Prod.snd).eraseDups.map fun flag =>
    ⟨flag, ((pairs.filter (·.2 == flag)).map Prod.fst).eraseDups⟩

def selected (g : Inquiry) (c : Case) : Bool :=
  match c.fact g.flag with
  | some (.flag true) => true
  | _ => false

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
def Case.withInquiries (laws : List StatutePackage) (c : Case)
    (request : Inquiry.Request) : Except String Case := do
  let flags ← Inquiry.resolve (Inquiry.groups laws) request
  for k in flags do
    if (c.fact k).isSome || (c.disclosed k).isSome || (c.evidenceFrom k).isSome then
      throw ("duplicate inquiry context: " ++ k)
  return {c with fact := fun k => if flags.contains k then some (.flag true) else c.fact k}

theorem Case.inquiries_preserve_answers {laws c request updated}
    (h : Case.withInquiries laws c request = .ok updated) :
    updated.slot = c.slot ∧ updated.assessment = c.assessment := by
  unfold Case.withInquiries at h
  simp only [bind, Except.bind, pure, Except.pure] at h
  split at h <;> try contradiction
  split at h <;> try contradiction
  cases h
  exact ⟨rfl,rfl⟩

end LexKernel
