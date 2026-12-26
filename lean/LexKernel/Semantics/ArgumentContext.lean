import LexKernel.Core

/-! An issue and stage locate each burden and proposed priority. Declaring a preference does not decide an attack. -/
namespace LexKernel.Semantics.Justification

structure Context where
  issue : String
  stage : String
  deriving DecidableEq, Repr

inductive EvidenceRef where
  | fact (key : String)
  | slot (key : String)
  deriving DecidableEq, Repr

structure Burden where
  context : Context
  proposition : EvidenceRef
  party : String
  standard : Option ProofStandard
  deriving DecidableEq, Repr

structure Preference where
  context : Context
  stronger : String
  weaker : String
  ground : String

end LexKernel.Semantics.Justification
