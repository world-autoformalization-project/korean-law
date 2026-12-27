import LexKernel.Semantics.Transitions

/-! Track stipulations and support paths through the execution that read them. -/
namespace LexKernel.Semantics.Justification

/-- Include rebuttals of this path without borrowing alternative producers. -/
@[nospecialize] def supportNode (p : Program) [table : p.OriginTable] (producer : Nat) (r : StatutoryRule) (k : Judgment) : Nat :=
  let path := (r.id,k.canonical)
  if table.paths.contains path then p.rules.length + p.keys.length + table.paths.indexOf path
  else producer

/-- Reachability is computed on the actual compiled guards. A stipulation can
    be discharged by a successful producer that neither reads another assertion
    nor circles back through this same stipulation. Never switch to a different
    fallback branch merely by deleting the stipulation and re-lowering. -/
@[nospecialize] def stipulationDependencies (p : Program) [p.OriginTable] (c : Case) (d : Decision)
    (compiled : CoreProgram) (graph : List (List SignedNode))
    (prior : Nat → HistoricalInputs := fun _ => {}) : Nat → List Judgment :=
  if c.stipulations.isEmpty then fun _ => []
  else
    let public := c.stipulations.map fun (k,_) => (p.rules.length + p.keys.indexOf k.canonical,k.canonical)
    let reaches := fun node =>
      let visited := reachable graph (fun _ => true) (node,false)
      public.filterMap fun (j,k) => if visited.any (·.1 == j) then some k else none
    let indexed := p.rules.zip (List.range p.rules.length)
    let independent := public.filterMap fun (j,k) =>
      if d.closure.ruleTruth j == .tTrue && indexed.any (fun (r,i) =>
        let path := supportNode p i r k
        p.supportTruth d.closure r k == .tTrue && (reaches path).isEmpty &&
          (prior path).allStipulations.isEmpty &&
          !(slotDependencies compiled graph path ++ (prior path).allSlots).any c.hasSlot)
      then some k else none
    fun node => ((reaches node).filter (fun k => !independent.contains k) ++
      (prior node).allStipulations).eraseDups

end LexKernel.Semantics.Justification
