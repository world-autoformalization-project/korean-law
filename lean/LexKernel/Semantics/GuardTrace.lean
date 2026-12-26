import LexKernel.Semantics.Compile

/-! Selection reads the presence of an observation, independently of its value. -/
namespace LexKernel

structure GuardSelection where
  detailed : Bool
  keys : List String
  present : List String
  deferred : List String
  stipulations : List Judgment

/-- The same switch that chooses the body in `Program.lower`. -/
def Program.guardSelection (c : Case) (ks : List String) (a : ConditionExpr) : GuardSelection :=
  ⟨guardSelected c ks a,ks,ks.filter c.present,ks.filter c.deferred,
    a.stipulationKeys.filter (fun k => (c.stipulation k).isSome)⟩

/-- A record fact or event can select the branch on its own. Otherwise
    retain all active slot and stipulation selectors together: removing
    only one at a time can miss the entire family. Classify deferred
    observations against the admitted record, never against a raw case. -/
def GuardSelection.assertions (g : GuardSelection) (record : Case) : List String × List Judgment :=
  let keys := g.present ++ g.deferred
  if g.detailed && keys.all record.hasSlot then (keys,g.stipulations) else ([],[])

structure ConditionSelection where
  guards : List GuardSelection := []
  leaves : List (ConditionExpr × Bool) := []

/-- Select only one guard branch. Boolean dependencies still include
    both operands, with the polarity at each selected occurrence. -/
def ConditionExpr.selection (c : Case) (negative : Bool) : ConditionExpr → ConditionSelection
  | .both a b | .either a b =>
    let x := a.selection c negative
    let y := b.selection c negative
    ⟨x.guards ++ y.guards,x.leaves ++ y.leaves⟩
  | .guarded keys a b =>
    let g := Program.guardSelection c keys a
    let body := if g.detailed then a.selection c negative else b.selection c negative
    {body with guards := g :: body.guards}
  | .neg a => a.selection c (!negative)
  | .clause _ a => a.selection c negative
  | atom => {leaves := [(atom,negative)]}

end LexKernel
