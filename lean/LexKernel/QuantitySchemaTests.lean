import LexKernel.Semantics.Quantity
import LexKernel.Semantics.Selection
import LexKernel.Semantics.CompiledSafety
import LexKernel.Ports.Export

namespace LexKernel.QuantitySchemaTests
open Lean Ports

private def day : Date := ⟨2026,3,1⟩
private def old : BiTemporalRow :=
  ⟨"previous",⟨2024,2,29⟩,some day,[("area","A")],[("limit",10)]⟩
private def current : BiTemporalRow :=
  ⟨"current",day,none,[("area","A")],[("limit",20)]⟩
private def table (rows : List BiTemporalRow) : BiTemporalTable := ⟨"limits",rows⟩
private def fee : Money := .lookup "limits" "limit" "area" "asOf"
private def rule : StatutoryRule where
  id := "duty"
  title := "fee"
  source := ⟨"current","article",day,none,"hash"⟩
  proponent := "owner"
  pre := .cmp (u := .won) .gt (.const 1) (.const 0)
  primary := .institution "fee" []
  outputs := [("fee",fee)]
private def law : StatutePackage where
  lawPath := "fixture"
  title := "fees"
  statuteId := "fixture"
  rules := [rule]
  tables := [table [old,current]]
  inputs := [.tableKey "limits" "area"]
private def record (date : Date) : Case where
  timeline := ⟨date,fun _ => none⟩
  fact := fun k => if k == "area" then some (.text "A") else none
  slot := fun _ => none

-- A completed world supplies only missing observations. It cannot fill
-- a gap on resolved coordinates or override a known cell.
private def alternative : NumericWorld := { lookup := fun _ _ _ _ => 99 }
private def noArea : Case := {record day with fact := fun _ => none}
private def anchored : Money := .lookup "limits" "limit" "area" "filing"
#guard alternative.evaluate (record day.previous) law.tables fee == some 10
#guard alternative.evaluate (record day) law.tables fee == some 20
#guard alternative.evaluate noArea law.tables fee == some 99
#guard alternative.evaluate (record day) law.tables anchored == some 99
#guard (alternative.evaluate (record day) [table [old]] fee).isNone
#guard (alternative.evaluate (record day) [table [{current with values := []}]] fee).isNone
#guard (fee.eval (record day) [table [old]]).canErr
#guard (fee.eval noArea law.tables).val == some .top
#guard (anchored.eval (record day) law.tables).val == some .top

-- Contract from the lookup, without a manually repeated table key.
private def implicitLaw := {law with inputs := []}
private def selectorCase (v : Fact) := {record day with fact := fun k => if k == "area" then some v else none}
#guard (buildProgram [implicitLaw] (record day)).toOption.isSome
#guard (buildProgram [implicitLaw] noArea).toOption.isSome
#guard (buildProgram [implicitLaw] (selectorCase (.text "unlisted"))).toOption.isNone
#guard (buildProgram [implicitLaw] (selectorCase (.number 1))).toOption.isNone
#guard (buildProgram [implicitLaw] {(selectorCase (.text "unlisted")) with
  disclosed := fun k => if k == "area" then some day.next else none}).toOption.isSome
#guard (buildProgram [implicitLaw] {(selectorCase (.number 1)) with
  disclosed := fun k => if k == "area" then some day.next else none}).toOption.isNone
-- The vocabulary can span several tables, regions and historical rows.
private def other : BiTemporalTable := ⟨"other",[{current with matchKeys := [("area","B")]}]⟩
private def combined := {implicitLaw with
  tables := other :: law.tables
  rules := [{rule with outputs := ("second",.lookup "other" "limit" "area" "asOf") :: rule.outputs}]}
#guard (buildProgram [combined] (selectorCase (.text "B"))).toOption.isSome
#guard (buildProgram [{combined with inputs := law.inputs}] (selectorCase (.text "B"))).toOption.isNone
#guard (buildProgram [implicitLaw] (record ⟨2024,1,5⟩)).toOption.isSome

private def rejected (laws : List StatutePackage) : Bool :=
  (buildProgram laws (record day)).toOption.isNone && (exportRegistry laws).toOption.isNone

private def valid (rows : List BiTemporalRow) : Except String Unit := do
  let laws := [{law with tables := [table rows]}]
  let _ ← exportRegistry laws
  for (date,price) in [(day.previous,10),(day,20)] do
    let c := record date
    let p ← buildProgram laws c
    unless (fee.eval c p.tables).val == some (.exact price) do throw "wrong selected amount"

-- Adjacent half-open periods and simultaneous different selectors are independent.
#guard (valid [old,current]).toOption.isSome
#guard (valid [current,old,{current with matchKeys := [("area","B")]}]).toOption.isSome
#guard rejected [law,{law with rules := [], inputs := []}]
#guard rejected [{law with rules := [{rule with outputs := [("fee",.const 10),("fee",.const 20)]}]}]
#guard rejected [{law with rules := [{rule with outputs := [(" ",fee)]}]}]

private def cap : AggregateCap := { scopeRole := "scope", amountKey := "fee", capKey := "maximum" }
private def capped : StatutePackage :=
  {law with aggregateCaps := [cap], rules := [{rule with outputs := [("fee",fee),("maximum",.const 30)]}]}
#guard (exportRegistry [capped]).toOption.isSome
#guard rejected [{capped with aggregateCaps := [cap,cap]}]
#guard rejected [{capped with aggregateCaps := [{cap with amountKey := "unknown"}]}]
#guard rejected [{law with aggregateCaps := [cap]}]
#guard rejected [{law with inputs := [.tableKey "limits" "other"]}]
#guard rejected [{law with inputs := [.tableKey "missing" "area"]}]
#guard rejected [{law with tables := [table []]}]
#guard rejected [{law with tables := [⟨"",[current]⟩], rules := [], inputs := []}]

private def invalid (row : BiTemporalRow) := rejected [{law with tables := [table [row,current]]}]
#guard invalid {old with effectiveTo := none}
#guard invalid {old with effectiveTo := some day.next}
#guard invalid {old with effectiveTo := some old.effectiveFrom}
#guard invalid {old with effectiveFrom := ⟨2025,2,29⟩}
#guard invalid {old with sourceRecordId := " "}
#guard invalid {old with values := []}
#guard invalid {old with values := [("limit",10),("limit",20)]}
#guard invalid {old with values := [("other",10)]}
#guard invalid {old with values := [("limit",10),(" ",20)]}
#guard invalid {old with matchKeys := [("area","A"),("area","B")]}
#guard invalid {old with matchKeys := [("area","A"),("extra","B")]}
#guard invalid {old with matchKeys := [("other","A")]}
#guard invalid {old with matchKeys := [("area"," ")]}

-- Unqueried tables can have multiple selectors. Their order is irrelevant.
private def byClass (stop : Option Date) : StatutePackage :=
  let keys := [("area","A"),("class","basic")]
  {law with inputs := [], rules := [], tables := [table [
    {old with effectiveTo := stop, matchKeys := keys},
    {current with matchKeys := keys.reverse}]]}
#guard (exportRegistry [byClass (some day)]).toOption.isSome
#guard rejected [byClass none]

-- Every lookup is bound before edition and branch selection.
private def hidden : Money := .ifAbsent "missing" (.const 0) (.lookup "limits" "typo" "area" "asOf")
private def future : StatutoryRule :=
  {rule with source := {rule.source with startDate := day.next}
             outputs := [("fee",.least hidden fee)]}
#guard rejected [{law with rules := [future]}]
#guard rejected [{law with rules := [{rule with exc := some (.cmp .lt hidden fee)}]}]
#guard rejected [{law with inputs := [], tables := []}]

end LexKernel.QuantitySchemaTests
