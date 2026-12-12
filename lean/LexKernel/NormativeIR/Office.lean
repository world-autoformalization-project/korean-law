import LexKernel.NormativeIR.Grounding

/-! An institution's power and a person's authority to exercise it have
    distinct identities. These declarations lower to ordinary premises.
    The list of applicable mandates is closed. Their evidence remains open. -/
namespace LexKernel.Office
open Grounding

structure Seat where
  institution : Entity .party
  office : Entity .scope
  deriving DecidableEq

structure Power where
  seat : Seat
  act : ActionTerm
  context : Entity .action

/-- Prefixing preserves nested context, polarity and all user qualifiers. -/
def Power.action (p : Power) (parameter := false) : ActionTerm :=
  {p.act with scopes := ⟨p.seat.office.id,p.context.id,parameter,none⟩ :: p.act.scopes}

def Power.position (p : Power) (subject : String) : Judgment :=
  .position (.power p.seat.institution.id subject p.action)

def Power.templatePosition (p : Power) (subject : String) : Position :=
  .power p.seat.institution.id subject (p.action true)

def Power.template (p : Power) (subject : String) : Judgment :=
  .position (p.templatePosition subject)

theorem Power.identity (p q : Power) (a b : String) :
    p.position a = q.position b ↔ p = q ∧ a = b := by
  rcases p with ⟨⟨⟨_⟩,⟨_⟩⟩,⟨_,_,_,_⟩,⟨_⟩⟩
  rcases q with ⟨⟨⟨_⟩,⟨_⟩⟩,⟨_,_,_,_⟩,⟨_⟩⟩
  simp [position,action,and_assoc,and_left_comm,and_comm]

structure Exercise where
  power : Power
  person : Entity .party
  event : String

/-- An omitted boundary is unrestricted. A named but unobserved date is unknown.
    A mandate covers either the whole office or a particular act or matter. -/
structure Mandate where
  seat : Seat
  person : Entity .party
  basis : ConditionExpr
  act : Option ActionTerm := none
  context : Option (Entity .action) := none
  starts : Option String := none
  ends : Option String := none

def Exercise.specific (e : Exercise) (basis : ConditionExpr) : Mandate where
  seat := e.power.seat
  person := e.person
  act := some e.power.act
  context := some e.power.context
  basis := basis

def Mandate.covers (m : Mandate) (e : Exercise) : Bool :=
  m.seat == e.power.seat && m.person == e.person &&
  m.act.all (· == e.power.act) && m.context.all (· == e.power.context)

private def Mandate.atEvent (m : Mandate) (event : String) : ConditionExpr :=
  let started := match m.starts with
    | some k => m.basis 그리고 .temporal (.onOrBefore k event)
    | none => m.basis
  match m.ends with
  | some k => started 그리고 .temporal (.dayLE (.event event) (.event k) 1)
  | none => started

structure Authority where
  holders : List Mandate := []
  substitutes : List Mandate := []
  suspensions : List Mandate := []

private def Exercise.applies (e : Exercise) (ms : List Mandate) : ConditionExpr :=
  match ms.filter (·.covers e) with
  | [] => .cmp (u := .scalar) .gt (.const 0) (.const 0)
  | m :: rest => rest.foldl (fun prev x => prev 또는 x.atEvent e.event) (m.atEvent e.event)

/-- Suspension follows the matching person across both routes. It neither
    removes the institutional power nor transfers it to a substitute. -/
def Exercise.authorized (e : Exercise) (a : Authority) : ConditionExpr :=
  .temporal (.window e.event e.event 0 0) 그리고
    (e.applies a.holders 또는 e.applies a.substitutes) 그리고
    .neg (e.applies a.suspensions)

/-- Requires a specific independent grant. Use with StatutoryRule.exerciseAt. -/
def Exercise.condition (e : Exercise) (a : Authority) (producer subject : String) : ConditionExpr :=
  .supportedBy producer (e.power.position subject) 그리고 e.authorized a

end LexKernel.Office
