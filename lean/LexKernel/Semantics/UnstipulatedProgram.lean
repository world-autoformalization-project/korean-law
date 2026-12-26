import LexKernel.Semantics.Selection

namespace LexKernel

/-- A compilation witness for reasoning that excludes stipulated judgments.
    The original record and the precise list of allowed editions are indices.
    There is no comparison of rule IDs in place of a successful build. -/
structure UnstipulatedProgram (packages : List StatutePackage) (raw : Case)
    (slice : List String := []) where
  program : Program
  built : buildProgram packages raw slice = .ok program
  unstipulated : raw.stipulations.isEmpty = true
  original : raw.derivedKeys.isEmpty = true

def selectUnstipulated (packages : List StatutePackage) (raw : Case)
    (slice : List String := []) : Except String (UnstipulatedProgram packages raw slice) :=
  if clear : raw.stipulations.isEmpty = true ∧ raw.derivedKeys.isEmpty = true then
    match built : buildProgram packages raw slice with
    | .error e => .error e
    | .ok p => .ok ⟨p,built,clear.1,clear.2⟩
  else .error "external judgment in argument network"

theorem UnstipulatedProgram.unique {laws raw slice} (x y : UnstipulatedProgram laws raw slice) :
    x.program = y.program :=
  Except.ok.inj (x.built.symm.trans y.built)

end LexKernel
