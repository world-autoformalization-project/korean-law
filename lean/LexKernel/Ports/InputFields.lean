import Lean.Data.Json
import LexKernel.Semantics.Calendar

namespace LexKernel.Ports
open Lean

abbrev Fields := List (String × Json)

def fields (j : Json) : Except String Fields := do
  return (← j.getObj?).fold (fun xs k v => (k,v)::xs) []

def optional (j : Json) (key : String) (fallback : Json := Json.null) :=
  (j.getObjVal? key).toOption.getD fallback

def string (j : Json) (key : String) : Except String String := do
  (← j.getObjVal? key).getStr?

def parseDate (s : String) : Except String Date :=
  match Date.parse s with
  | some d => .ok d
  | none => .error ("invalid date " ++ s)

/-- Only named fields are admissible. Required fields and their values are
    checked by the decoder for the enclosing object, never by a second wire
    protocol in an adapter. Dynamic observation maps have their own schemas. -/
def onlyFields (errorPrefix : String) (j : Json) (keys : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless keys.contains k do throw (errorPrefix ++ k)

end LexKernel.Ports
