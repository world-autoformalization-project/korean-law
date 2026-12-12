import LexKernel.NormativeIR.Rule

namespace LexKernel.Cessation

structure Target where
  statute : String
  source : Option String := none

def Target.matches (t : Target) (m : StatutePackage) (r : StatutoryRule) : Bool :=
  t.statute == m.statuteId && t.source.all (· == r.source.id)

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
