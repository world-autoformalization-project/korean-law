import Lean.Data.Json

namespace LexKernel.Ports.StrictJson
open Lean

private def unitValue (a b c d : Char) : Except String Nat := do
  let hex := fun ch => Std.Internal.Parsec.String.Parser.run Json.Parser.hexChar (String.singleton ch)
  return 4096 * (← hex a) + 256 * (← hex b) + 16 * (← hex c) + (← hex d)

/-- Lean 4.14 decodes each escaped UTF-16 code unit independently. Combine
    valid pairs before comparing keys and reject unpaired surrogates.
    Leave every other escape, including a literal backslash, to Json.parse. -/
private def combine : List Char → String → Except String String
  | '\\' :: 'u' :: a :: b :: c :: d :: rest, out => do
    let n ← unitValue a b c d
    if 0xD800 ≤ n && n ≤ 0xDBFF then
      let '\\' :: 'u' :: e :: f :: g :: h :: tail := rest | throw "missing low surrogate"
      let m ← unitValue e f g h
      unless 0xDC00 ≤ m && m ≤ 0xDFFF do throw "invalid low surrogate"
      combine tail (out.push (Char.ofNat (0x10000 + (n - 0xD800) * 1024 + (m - 0xDC00))))
    else
      if 0xDC00 ≤ n && n ≤ 0xDFFF then throw "unexpected low surrogate"
      combine rest (out ++ String.mk ['\\','u',a,b,c,d])
  | '\\' :: x :: rest, out => combine rest ((out.push '\\').push x)
  | x :: rest, out => combine rest (out.push x)
  | [], out => .ok out

/-- On valid JSON each colon outside a string denotes exactly one object
    field. Decoding can remove but never add fields, even in nested arrays. -/
private def rawFields (line : String) : Except String Nat := do
  let mut quoted := false
  let mut escaped := false
  let mut count := 0
  let mut depth := 0
  for c in line.data do
    if escaped then escaped := false
    else if c == '\\' then escaped := true
    else if c == '"' then quoted := !quoted
    else if !quoted && c == ':' then count := count + 1
    else if !quoted && (c == '{' || c == '[') then
      -- The Rust adapter admits 127 nested containers, counting the root.
      depth := depth + 1
      if depth > 127 then throw "JSON nesting limit exceeded"
    else if !quoted && (c == '}' || c == ']') then depth := depth - 1
  return count

/-- A valid JSON input uses at least one character per node. Traverse the
    decoded tree directly so arbitrary precision numbers need no rendering. -/
private def decodedFields (j : Json) (limit : Nat) : Except String Nat := do
  let mut left := [j]
  let mut count := 0
  for _ in [:limit] do
    let x :: xs := left | break
    left := xs
    match x with
    | .obj fields =>
      let children := fields.fold (fun a _ v => v :: a) []
      count := count + children.length
      left := children ++ left
    | .arr vs => left := vs.toList ++ left
    | _ => pure ()
  unless left.isEmpty do throw "invalid JSON tree size"
  return count

def parse (line : String) : Except String Json := do
  let expected ← rawFields line
  let normalized ← if line.contains '\\' then combine line.data "" else pure line
  let j ← Json.parse normalized
  unless expected == (← decodedFields j line.length) do throw "duplicate JSON field"
  return j

end LexKernel.Ports.StrictJson
