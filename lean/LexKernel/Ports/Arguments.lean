import LexKernel.Ports.CaseInput
import LexKernel.Semantics.Justification

/-! Isolated input for contextual argument networks. Descriptive text never
    becomes evidence, a statutory condition, a priority or an executable URL. -/
namespace LexKernel.Ports.Arguments
open Lean Semantics.Justification

structure Reading where
  id : String
  conclusion : String
  inference : String
  sourceReferences : List String
  interpretation : String
  deriving ToJson

structure Objection where
  attacker : String
  target : String
  undercut : Bool
  deriving BEq

structure Request where
  context : Context
  question : String
  facts : List String
  sources : List Json
  arguments : List Reading
  attacks : List Objection
  preferences : List Preference

private def checkFields (j : Json) (allowed : List String) : Except String Unit := do
  for (k,_) in ← fields j do
    unless allowed.contains k do throw ("unknown argument network field: " ++ k)

private def textField (j : Json) (k : String) : Except String String := do
  let s ← string j k
  if isBlankString s then throw ("blank field: " ++ k)
  return s

private def array (j : Json) (k : String) : Except String (List Json) := do
  return (← (← j.getObjVal? k).getArr?).toList

private def distinct {α : Type} [BEq α] (xs : List α) (k : String) : Except String Unit := do
  if xs.eraseDups.length != xs.length then throw ("duplicate " ++ k)

private def strings (j : Json) (k : String) : Except String (List String) := do
  let xs ← (← array j k).mapM Json.getStr?
  if xs.any isBlankString then throw ("blank entry in " ++ k)
  distinct xs k
  return xs

private def parseContext (j : Json) : Except String Context := do
  let v ← j.getObjVal? "context"
  checkFields v ["issue","stage"]
  return ⟨← textField v "issue", ← textField v "stage"⟩

private def sourceId (j : Json) : Except String String := do
  checkFields j ["id","title","url","date","location"]
  let _ ← textField j "title"
  let _ ← textField j "location"
  let _ ← parseDate (← textField j "date")
  let url ← textField j "url"
  let host := (((url.splitOn "://").tail.headD "").splitOn "/").headD ""
  unless (url.startsWith "https://" || url.startsWith "http://") &&
      !host.isEmpty && !url.data.any isWhitespaceChar do
    throw "invalid source URL"
  textField j "id"

private def reading (sources : List String) (j : Json) : Except String Reading := do
  checkFields j ["id","conclusion","inference","sourceReferences","interpretation"]
  let refs ← strings j "sourceReferences"
  if refs.isEmpty then throw "missing source reference"
  for id in refs do
    unless sources.contains id do throw ("unbound source: " ++ id)
  return ⟨← textField j "id", ← textField j "conclusion", ← textField j "inference",
    refs, ← textField j "interpretation"⟩

private def parsePreference (j : Json) : Except String Preference := do
  checkFields j ["context","stronger","weaker","ground"]
  return ⟨← parseContext j, ← textField j "stronger", ← textField j "weaker", ← textField j "ground"⟩

def parse (j : Json) : Except String Request := do
  checkFields j ["context","question","facts","sources","arguments","attacks","preferences"]
  let sources ← array j "sources"
  let ids ← sources.mapM sourceId
  distinct ids "source ID"
  let args ← (← array j "arguments").mapM (reading ids)
  if args.isEmpty then throw "empty argument network"
  distinct (args.map (·.id)) "argument ID"
  -- A target ID must resolve to exactly one inference, even if conclusions coincide.
  distinct (args.map (·.inference)) "inference"
  let attacks ← (← array j "attacks").mapM fun a => do
    checkFields a ["attacker","target","kind"]
    let kind ← (optional a "kind" (.str "challenge")).getStr?
    unless ["challenge","undercut"].contains kind do throw "unknown attack kind"
    return Objection.mk (← textField a "attacker") (← textField a "target") (kind == "undercut")
  distinct attacks "attack"
  let prefs ← (← (optional j "preferences" (.arr #[])).getArr?).toList.mapM parsePreference
  distinct (prefs.map fun p => (p.context,p.stronger,p.weaker)) "preference"
  return ⟨← parseContext j, ← textField j "question", ← strings j "facts", sources, args, attacks, prefs⟩

/-- On valid JSON each colon outside a string denotes exactly one object field.
    Lean's JSON map folds duplicate keys, including escaped spellings. Comparing
    field counts before and after serialization detects that information loss. -/
private def fieldCount (line : String) : Nat := Id.run do
  let mut quoted := false
  let mut escaped := false
  let mut count := 0
  for c in line.data do
    if escaped then escaped := false
    else if c == '\\' then escaped := true
    else if c == '"' then quoted := !quoted
    else if !quoted && c == ':' then count := count + 1
  return count

def parseLine (line : String) : Except String Request := do
  let j ← Json.parse line
  unless fieldCount line == fieldCount j.compress do throw "duplicate JSON field"
  parse j

end LexKernel.Ports.Arguments
