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

end LexKernel
