import LexKernel.Semantics.Transitions

namespace LexKernel.Application

def checkStipulations (p : Program) (c : Case) : Except String Unit := do
  let keys := c.stipulations.map fun s => s.1.canonical
  unless keys.eraseDups == keys do throw "duplicate stipulation"
  for (key,v) in c.stipulations do
    unless p.keys.contains key.canonical do throw "no in-force judgment for stipulation"
    if v != .tTrue then
      let direct := p.historyDecision {c with stipulations := c.stipulations.filter (·.1 != key)}
      if direct.closure.ruleTruth (p.rules.length + p.keys.indexOf key.canonical) == .tTrue then
        throw "stipulation contradicts established support"

def checkedDecision (p : Program) (c : Case) : Except String Decision := do
  checkStipulations p c
  let d := p.historyDecision c
  let _ ← p.transitions c d.closure
  return d

end LexKernel.Application
