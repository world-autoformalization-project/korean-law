import LexKernel.Ports.Grounding
import LexKernel.NormativeIR.Joint

/-! Read unqualified rows, then decode the fields against the bound producer and observation names. -/
namespace LexKernel.Ports.Joint
open Lean Grounding Grounding.Joint

private abbrev exact := onlyFields "unexpected joint field: "

private def parseRow (j : Json) : Except String Row := do
  exact j ["grounding","timeline","rosters","facts","slotInputs","units"]
  parseProfileInput (← j.getObjVal? "grounding")

structure Request where
  private mk ::
  common : Json
  entries : List (Row × Json)

def parse (j : Json) : Except String Request := do
  exact j ["joint","openWorld","timeline","procedure"]
  if ← (optional j "openWorld" (.bool true)).getBool? then throw "joint requires a closed domain"
  let input := (← (← j.getObjVal? "joint").getArr?).toList
  let entries ← input.mapM fun entry => do return (← parseRow entry,entry)
  return ⟨j,entries⟩

def Request.rows (request : Request) : List Row := request.entries.map Prod.fst

end LexKernel.Ports.Joint
