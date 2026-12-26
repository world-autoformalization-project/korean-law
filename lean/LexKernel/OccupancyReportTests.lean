import LexKernel.Application.Occupancy
namespace LexKernel.OccupancyReportTests
open Lean Grounding.Joint Application

private def day : Date := ⟨2025,1,1⟩
private def policy (quota : Nat) : Occupancy :=
  ⟨"group","entry","entry","dated","person","seat","end","exit","exit","leave",
    "officer","office","roster",["A"],quota,"inventory","read","qualified","included"⟩

private def appointee (id : String) : Instance where
  profile := "entry"
  scope := id
  object := id
  bindings := [⟨"group",.party,"body"⟩,⟨"person",.party,id⟩,⟨"seat",.party,"seat" ++ id⟩]
  rules := [address id "entry"]
  keys := []
  matter := []

private def entry (id : String) : StatutoryRule where
  id := address id "entry"
  title := id
  source := ⟨"source" ++ id,id,day,none,"hash"⟩
  proponent := "A"
  roster := some {id := address id "roster", classes := ["A"]}
  pre := .both (.fact (address id "accepted") "appointment")
    (.cmp .eq (.count (address id "roster") ["A"]) (.const 1))
  primary := .institution "appointment" [id]

private def rows := [appointee "p",appointee "q"]
private def observer : StatutoryRule where
  id := address "court" "read"
  title := "observation"
  proponent := "A"
  pre := .both (.fact (address "court" "qualified") "qualified")
    (.cmp .eq (.count "list" ["included"]) (.const 2))
  roster := some {id := "list", classes := ["included"]}
  primary := .institution "complete" []
  source := ⟨"source","1",day,none,"hash"⟩

private def cohort : Instance where
  profile := "inventory"
  scope := "court"
  object := "body"
  bindings := []
  rules := [observer.id]
  keys := []
  matter := []

private def laws : List StatutePackage :=
  [{lawPath := "test",title := "test",statuteId := "test",rules := [entry "p",entry "q",observer]}]
private def record : Case where
  timeline := ⟨day,fun key => if rows.any (fun r => r.observation "dated" == key) then some day else none⟩
  fact k := if rows.any (fun r => r.observation "accepted" == k) then some (.flag true) else none
  slot _ := none
  rosters := rows.map fun r => (r.observation "roster",rosterOf [⟨r.scope,"A",.tTrue⟩] false)

private def observed (quota : Nat) : Except String (Nat × Nat × List String) := do
  let (active,[group]) ← deriveOccupancy (policy quota) laws (cohort :: rows) record
    | throw "expected one group"
  let some list := active.rosters.lookup "list" | throw "missing observed inventory"
  let claims ← (← group.getObjVal? "claims").getArr?
  let statuses ← claims.toList.mapM fun x => do (← x.getObjVal? "membership").getStr?
  let lower := (list.rows.filter (·.included == .tTrue)).length
  unless (← group.getObjVal? "linkedLower") == toJson lower &&
      (← group.getObjVal? "linkedUpper") == toJson list.rows.length do
    throw "report and observer disagree"
  return (lower,list.rows.length,statuses)

-- Changing capacity must change the observed roster and the returned
-- memberships at the same time. An arbitrary second policy is rejected.
#guard (observed 1).toOption == some (0,1,["unknown","unknown"])
#guard (observed 2).toOption == some (2,2,["true","true"])

example (_v : Occupancy.Inventory) : True := by
  fail_if_success have : Json := Application.occupancy (policy 2) _v
  fail_if_success have : List Json := [Application.inventoryJson _v]
  fail_if_success have : Occupancy.Inventory := {_v with linkedUpper := 3}
  trivial

end LexKernel.OccupancyReportTests
