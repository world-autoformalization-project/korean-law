import LexKernel.Semantics.Roster

namespace LexKernel.RosterTests

private def population := rosterOf [⟨"a","x",.tTrue⟩,⟨"b","y",.tUnknown⟩,⟨"c","x",.tFalse⟩] false
private def plan : RosterSpec := ⟨"pool",["x","y"],["y"],[("x",3),("y",2)]⟩

example : (countRange (some population) ["x"]).val = .exact 1 := by decide
example : (countRange (some population) ["x","y"]).val = ⟨some 1,some 2⟩ := by decide
example : (countRange none ["x"]).val = ⟨some 0,none⟩ := by decide

example : plan.shares population =
    [⟨"a",⟨3,5⟩,⟨3,3⟩⟩,⟨"b",⟨0,1⟩,⟨2,5⟩⟩,⟨"c",⟨0,1⟩,⟨0,1⟩⟩] := by decide
example : (plan.shares {population with openWorld := true}).map (·.lower) =
    [⟨0,1⟩,⟨0,1⟩,⟨0,1⟩] := by decide

private def rule : StatutoryRule where
  id := "measure"
  title := "measure"
  source := ⟨"src","art",⟨2000,1,1⟩,none,"fixture"⟩
  proponent := "a"
  pre := .cmp .gt (.count "pool" ["x"]) (.const 0)
  primary := .institution "qualified" []
  roster := some plan

#guard (checkRosterDecl rule).toOption.isSome
#guard (checkRosterDecl {rule with roster := none}).toOption.isNone
#guard (checkRosterDecl {rule with pre := .cmp .gt (.count "pool" ["z"]) (.const 0)}).toOption.isNone
#guard (checkRosters [rule] [("pool",population)]).toOption.isSome
#guard (checkRosters [rule] [("pool",rosterOf [⟨"a","y",.tUnknown⟩,⟨"b","y",.tTrue⟩] false)]).toOption.isNone

end LexKernel.RosterTests
