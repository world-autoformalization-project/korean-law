import LexKernel.NormativeIR.Rule

namespace LexKernel.Cessation

structure Target where
  statute : String
  source : Option String := none
  deriving DecidableEq

def Target.matches (t : Target) (m : StatutePackage) (r : StatutoryRule) : Bool :=
  t.statute == m.statuteId && t.source.all (· == r.source.id)

/-- An optional commencement distinguishes successive editions even when
    source IDs and text digests stay the same. An end is never an address. -/
structure Edition where
  target : Target
  fromDate : Option Date := none
  /-- Restrict this exact text to an independently encoded norm. -/
  norm : Option NormId := none
  deriving DecidableEq

def Edition.matches (e : Edition) (m : StatutePackage) (r : StatutoryRule) : Bool :=
  e.target.matches m r && e.fromDate.all (· == r.source.startDate) &&
    e.norm.all (fun id => r.norms.any (·.id == id))

inductive Boundary where
  | inception
  | event (key : String)
  | dayAfter (key : String)

structure Path where
  producer : String
  boundary : Boundary

structure Policy where
  profile : String
  targetRole : String
  paths : List Path

end LexKernel.Cessation
