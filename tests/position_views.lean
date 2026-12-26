import LexKernel.Ports.Export

/-! Synthetic registry for the Rust audit. This test driver never enters the CLI. -/
open LexKernel LexKernel.Ports

private def duty (act : String) := Judgment.position (.duty "B" "A" {id := act})
private def claim (act : String) := Judgment.position (.claim "A" "B" {id := act})

private def producer : StatutoryRule where
  id := "producer"
  title := "fixture"
  source := ⟨"SOURCE","1",⟨2026,1,1⟩,none,
    "f16d05ec6b29248d2c61adb1e9263f78e4f7bace1b955014a2d17872cfe4064d"⟩
  proponent := "A"
  pre := .fact "event" "fixture"
  primary := duty "shared"

private def consumer := {producer with
  id := "consumer"
  primary := .institution "notice" []
  pre := .both (.judgment (claim "external"))
    (.both (.judgment (duty "shared")) (.supportedBy producer.id (claim "shared")))
  rebuts := [duty "external", duty "challenged"]}

private def fixture : StatutePackage where
  lawPath := "statutes/fixture"
  title := "fixture"
  statuteId := "FIX"
  rules := [producer,consumer]
  stipulable := [duty "external",claim "shared"]

-- Neither the external agreement nor a rebuttal can replace a named producer.
#guard (exportRegistry [{fixture with rules := [producer,
  {consumer with pre := .supportedBy producer.id (claim "external")}]}]).toOption.isNone
#guard (exportRegistry [{fixture with rules := [producer,
  {consumer with pre := .judgment (claim "challenged")}]}]).toOption.isNone

def main : IO Unit := do
  match exportRegistry [fixture] with
  | .ok result => IO.println result.compress
  | .error e => throw (IO.userError e)
