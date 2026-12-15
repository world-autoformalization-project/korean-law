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

def main (args : List String) : IO UInt32 := do
  if args == ["export"] then
    match exportRegistry Laws.registry with
    | .ok v => IO.println v.compress
    | .error e => IO.eprintln e; return 1
  else if args == [] || args == ["--fixture"] || args == ["--arguments"] || args == ["--enact"] then
    let input ← IO.getStdin
    repeat
      let line ← input.getLine
      if line.isEmpty then break
      let response := if args == ["--arguments"] then
          Arguments.parseLine line >>= Application.compareArguments
        else if args == ["--enact"] then
          StrictJson.parse line >>= EnactmentInput.parse Laws.enactments >>= Application.EnactmentReport.execute
        else StrictJson.parse line >>= configuration.request (args == ["--fixture"])
      match response with
      | .ok v => IO.println v.compress
      | .error e => IO.println (Json.mkObj [("error",.str e)]).compress
      (← IO.getStdout).flush
  else
    IO.eprintln "usage: lexkernel [export | --fixture | --arguments | --enact]"
    return 2
  return 0
