import LexKernel.Semantics.Case

namespace LexKernel

/-- A submitted party must not impersonate a row-local or collective
    party. The internal names are JSON arrays, generated after admission. -/
def RelationRow.checkIdentifiers (row : RelationRow) : Except String Unit :=
  let roles := row.bindings.map Prod.fst ++ row.unresolved
  if row.bindings.any (fun b => b.2.startsWith "[") then .error "reserved entity ID prefix"
  else if row.bindings.any (fun b => isBlankString b.2) then .error "empty entity ID"
  else if roles.any isBlankString then .error "empty relation role"
  else if roles.eraseDups != roles then .error ("duplicate role in relation: " ++ row.id)
  else if isBlankString row.id || isBlankString row.scope then .error "missing participant or scope"
  else .ok ()

theorem RelationRow.external_actor {row : RelationRow} {role actor : String}
    (ok : row.checkIdentifiers = .ok ()) (binding : (role,actor) ∈ row.bindings) :
    actor.startsWith "[" = false := by
  by_cases reserved : actor.startsWith "[" = true
  · have collision : row.bindings.any (fun b => b.2.startsWith "[") = true :=
      List.any_eq_true.mpr ⟨_,binding,reserved⟩
    simp [checkIdentifiers,collision] at ok
  · simpa using reserved

end LexKernel
