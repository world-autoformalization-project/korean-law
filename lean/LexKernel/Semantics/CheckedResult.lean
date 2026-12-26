namespace LexKernel

/-- Retain the equation of a successful computation. It is erased at
    runtime. The error channel, including its payload, is unchanged. -/
@[inline] def certifyResult {ε α : Type} (x : Except ε α) : Except ε { v // x = .ok v } :=
  match x with
  | .error e => .error e
  | .ok v => .ok ⟨v,rfl⟩

@[simp] theorem certifyResult_map_val {ε α : Type} (x : Except ε α) :
    Except.map Subtype.val (certifyResult x) = x := by
  cases x <;> rfl

theorem certifyResult_forget {ε α β : Type} (x : Except ε α)
    (lift : { a // x = .ok a } → β) (get : β → α)
    (inverse : ∀ a, get (lift a) = a.val) :
    ((certifyResult x).map lift).map get = x := by
  cases x with
  | error => rfl
  | ok a => exact congrArg Except.ok (inverse ⟨a,rfl⟩)

theorem certifyResult_ok {ε α : Type} {x : Except ε α} {v : α} (h : x = .ok v) :
    certifyResult x = .ok ⟨v,h⟩ := by
  subst x
  rfl

end LexKernel
