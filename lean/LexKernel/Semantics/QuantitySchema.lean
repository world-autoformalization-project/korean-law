import LexKernel.Semantics.ObservationKeys

namespace LexKernel.QuantitySchema

/-- List lookup reads the first binding. A JSON object can keep just one
    field, so duplicate declarations are ambiguous even for equal amounts. -/
private def names (label : String) (keys : List String) : Except String Unit := do
  unless keys.all hasVisibleText && keys.eraseDups == keys do
    throw ("empty or duplicate " ++ label)

private def overlaps (a b : BiTemporalRow) : Bool :=
  a.effectiveTo.all (b.effectiveFrom.lt ·) && b.effectiveTo.all (a.effectiveFrom.lt ·)

private def checkTable (t : BiTemporalTable) : Except String Unit := do
  if t.rows.isEmpty then throw ("empty table: " ++ t.id)
  let mut seen : List BiTemporalRow := []
  for row in t.rows do
    unless hasVisibleText row.sourceRecordId && !row.values.isEmpty do
      throw ("missing table source or values: " ++ t.id)
    let valid := fun (d : Date) => Date.parse d.iso == some d
    unless valid row.effectiveFrom &&
        row.effectiveTo.all (fun stop => valid stop && row.effectiveFrom.lt stop) do
      throw ("invalid table interval: " ++ t.id)
    names ("table column: " ++ t.id) (row.values.map Prod.fst)
    names ("selector: " ++ t.id) (row.matchKeys.map Prod.fst)
    unless row.matchKeys.all (fun pair => hasVisibleText pair.2) do
      throw ("empty selector value: " ++ t.id)
    if seen.any (fun other => overlaps row other && other.matchKeys.length == row.matchKeys.length &&
        rowMatchesKeys other row.matchKeys) then
      throw ("overlapping table rows: " ++ t.id)
    seen := row :: seen

private def requireTable (tables : List BiTemporalTable) (id : String) :
    Except String BiTemporalTable := do
  let some t := tables.find? (·.id == id) | throw ("unknown table: " ++ id)
  return t

/-- Check all expanded editions before selecting any case, date or guard.
    The current ValueExpr lookup supplies exactly one selector. Tables used
    only as historical coverage can also contain unkeyed rows. -/
def check (rules : List StatutoryRule) (reads : List TableRead)
    (tables : List BiTemporalTable) (constraints : List InputConstraint)
    (caps : List AggregateCap) : Except String Unit := do
  for rule in rules do
    if !rule.outputs.isEmpty then names ("output: " ++ rule.id) (rule.outputs.map Prod.fst)
  names "aggregate amount" (caps.map (·.amountKey))
  for cap in caps do
    unless hasVisibleText cap.scopeRole && hasVisibleText cap.capKey do throw "invalid aggregate scheme"
    if let some id := cap.entitlementId then
      let some basis := rules.find? (·.id == id) | throw ("missing aggregate entitlement: " ++ id)
      -- A primary judgment may be required by several amounts. A further
      -- award would also require its own grouping and eligibility checks.
      if !hasVisibleText id || caps.any (fun c => (basis.outputs.lookup c.amountKey).isSome) then
        throw ("expected an independent aggregate entitlement: " ++ id)
    let producers := rules.filter fun r => (r.outputs.lookup cap.amountKey).isSome
    if producers.isEmpty then throw ("missing aggregate amount: " ++ cap.amountKey)
    for r in producers do
      unless (r.outputs.lookup cap.capKey).isSome do
        throw ("missing aggregate limit: " ++ r.id)
  names "table ID" (tables.map (·.id))
  for t in tables do checkTable t
  for read in reads do
    let t ← requireTable tables read.table
    unless hasVisibleText read.anchor && t.rows.all (fun row =>
        row.matchKeys.map Prod.fst == [read.selector] && (row.values.lookup read.column).isSome) do
      throw ("unbound selector, column or anchor: " ++ read.table)
  for constraint in constraints do
    if let .tableKey id key := constraint then
      let t ← requireTable tables id
      unless t.rows.all (fun row => (row.matchKeys.lookup key).isSome) do
        throw ("unknown table selector: " ++ key)

end LexKernel.QuantitySchema
