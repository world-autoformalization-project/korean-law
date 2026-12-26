import LexKernel.Core

/-! Participant shares with lower and optional upper bounds. -/
namespace LexKernel.Semantics
open LexKernel

/-- Exact concrete pro-rata allocation for non-negative claim `a`, other claims sum `sOther`, and cap `c`:
    `min(a, ⌊a * c / (a + sOther)⌋)`. Note `a = 0` or `c = 0` yields `0` cleanly (even at `sOther = 0`). -/
def proRataNat (a sOther c : Nat) : Nat :=
  min a ((a * c) / (a + sOther))

/-- Extended non-negative pro-rata bound (`none` represents `+∞` for upper bounds / open world). -/
def proRataExt (a sOther c : Option Nat) : Option Nat :=
  match a, sOther, c with
  | some 0, _, _          => some 0
  | _, _, some 0          => some 0
  | _, none, _            => some 0             -- `sOther = +∞` forces pro-rata share to `0`
  | some av, some _, none => some av            -- `cap = +∞`, finite `sOther`: uncapped `av`
  | none, some _, none    => none               -- `a = +∞, cap = +∞`: unbounded
  | none, some _, some cv => some cv            -- `a = +∞`, finite `cap`: approaches `cv`
  | some av, some sv, some cv => some (proRataNat av sv cv)

/-- Interval pro-rata bound for a single participant given `isMust`, claim `[lo, hi]`,
    other-participants sum `[sMin, sMax]` (`sMax = none` if open world or unbounded),
    and cap `[capLo, capHi]`. -/
def evalParticipantProRataBound
    (isMust : Bool)
    (claimLo : Nat) (claimHi : Option Nat)
    (sOtherMin : Nat) (sOtherMax : Option Nat)
    (capLo : Nat) (capHi : Option Nat) : Nat × Option Nat :=
  let allocLo : Nat :=
    if !isMust then 0
    else
      match sOtherMax with
      | none    => 0
      | some sm => proRataNat claimLo sm capLo
  let allocHi : Option Nat :=
    proRataExt claimHi (some sOtherMin) capHi
  (allocLo, allocHi)

end LexKernel.Semantics
