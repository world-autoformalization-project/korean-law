import LexKernel.Semantics.DefeatReport

/-! Cross-check definite, possible and invalidating attacks. -/
namespace LexKernel.DefeatReportTests
open Semantics


private def row : CoreRule where
  id := "original"
  rankLevel := 1
  proponent := "A"
  pre := .cConst (.ok .tTrue)
  exc := none
  conclusions := [0]
  excludes := []
  invalidates := []
  rebuts := []

private def network : CoreProgram :=
  ⟨[row, {row with id := "exclude", excludes := [0,0]},
    {row with id := "invalidate", invalidates := [0]},
    {row with id := "rebut", rebuts := [0]},
    {row with id := "both", excludes := [0], invalidates := [0]}],[.measure "example" []]⟩

private def reported (l u : List Bool) := (network.defeatIndex ⟨l,u⟩).atRule ⟨0,by decide⟩

#guard reported [true,true] [true,true] == ⟨["exclude"],[],.tTrue⟩
#guard reported [false,true] [false,true,true] == ⟨["exclude"],["invalidate"],.tUnknown⟩
#guard reported [false,true,true] [false,true,true] == ⟨["exclude","invalidate"],[],.tFalse⟩
#guard reported [false,false,false,true] [false,false,false,true] == ⟨[],[],.tTrue⟩
#guard reported [] [false,true,true,true,true] == ⟨[],["exclude","invalidate","both"],.tUnknown⟩

-- A short observation, an extra bit, or an out-of-domain target keeps
-- total lookup semantics. The target must not become an allocation size.
#guard ((network.defeatIndex ⟨[],[]⟩).lookup 5).isNone
private def sparse : CoreProgram := ⟨[{row with invalidates := [90000000]}],[]⟩
#guard sparse.invalidations [true,true] 90000000
#guard !sparse.invalidations [] 90000000
#guard !sparse.invalidations [true] 0

end LexKernel.DefeatReportTests
