import LexKernel.Application.Enactment
import LexKernel.Application.Arguments
import LexKernel.Application.Requests
import LexKernel.Laws.Registry

open Lean LexKernel LexKernel.Ports

private def configuration : Application.Configuration where
  registry := Laws.registry
  profiles := Laws.profiles
  partyConstraints := Laws.partyConstraints
  pathBindings := Laws.pathBindings
  reviewPolicy := Laws.reviewPolicy
  jointFamilies := Laws.jointFamilies
  jointContexts := Laws.jointContexts
  courtInventory := Laws.courtInventory

/-- Return a value containing the line reader. A curried function can
    otherwise be eta-expanded so that linking runs inside the line loop. -/
@[noinline] private def reader (args : List String) : Except String (String → Except String Json) := do
  if args == ["--arguments"] then
    return fun line => Arguments.parseLine line >>= Application.compareArguments
  if args == ["--enact"] then
    return fun line => StrictJson.parse line >>= EnactmentInput.parse Laws.enactments >>= Application.EnactmentReport.execute
  let handle ← configuration.prepare (args == ["--fixture"])
  return fun line => StrictJson.parse line >>= handle

def main (args : List String) : IO UInt32 := do
  if args == ["export"] then
    match exportRegistry Laws.registry with
    | .ok v => IO.println v.compress
    | .error e => IO.eprintln e; return 1
  else if args == [] || args == ["--fixture"] || args == ["--arguments"] || args == ["--enact"] then
    let input ← IO.getStdin
    let handle := reader args
    repeat
      let line ← input.getLine
      if line.isEmpty then break
      let response := handle >>= (· line)
      match response with
      | .ok v => IO.println v.compress
      | .error e => IO.println (Json.mkObj [("error",.str e)]).compress
      (← IO.getStdout).flush
  else
    IO.eprintln "usage: lexkernel [export | --fixture | --arguments | --enact]"
    return 2
  return 0
