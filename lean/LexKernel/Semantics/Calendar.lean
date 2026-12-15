import LexKernel.NormativeIR.Rule

namespace LexKernel

def monthDays (y m : Nat) : Nat :=
  if m == 2 then
    if y % 400 == 0 || (y % 4 == 0 && y % 100 != 0) then 29 else 28
  else if [4, 6, 9, 11].contains m then 30 else 31

/-- Calendar domain of the four-digit statutory input format. -/
def Date.isValid (d : Date) : Bool :=
  d.year > 0 && d.year ≤ 9999 && d.month > 0 && d.month ≤ 12 &&
    d.day > 0 && d.day ≤ monthDays d.year d.month

def Date.parse (s : String) : Option Date := do
  let [ys,ms,ds] := s.splitOn "-" | none
  guard (ys.length == 4 && ms.length == 2 && ds.length == 2)
  let d : Date := ⟨← ys.toNat?, ← ms.toNat?, ← ds.toNat?⟩
  guard d.isValid
  return d

theorem Date.valid_of_parse {s : String} {d : Date} (ok : Date.parse s = some d) :
    d.isValid = true := by
  unfold Date.parse at ok
  split at ok
  · simp [Option.bind_eq_some,guard] at ok
    obtain ⟨_,y,_,m,_,n,_,valid,rfl⟩ := ok
    exact valid
  · contradiction

/-- Empty periods are necessary for an edition wholly cut off by a
    cessation decision. Reversed intervals and invalid days are errors. -/
def Source.validPeriod (s : Source) : Bool :=
  s.startDate.isValid &&
    s.endDate.all (fun d => d.isValid && s.startDate.le d)

def Source.specified (s : Source) : Bool :=
  ![s.id,s.article,s.sha256].any isBlankString && s.validPeriod

def Date.shift (d : Date) (months : Int) : Date :=
  let k := (Int.ofNat (12*d.year + d.month - 1) + months).toNat
  let (y,m) := (k/12, k%12+1)
  ⟨y,m,min d.day (monthDays y m)⟩

def Date.next (d : Date) : Date :=
  if d.day < monthDays d.year d.month then { d with day := d.day + 1 }
  else { d.shift 1 with day := 1 }

/-- First elapsed day. A missing corresponding day makes month-end the last included day. -/
def Date.elapsed (d : Date) (months : Nat) (excludeFirst := true) : Date :=
  let start := if excludeFirst then d.next else d
  let target := start.shift months
  if target.day < start.day then target.next else target

/-- Number of elapsed days from the first day of year one. -/
def Date.dayIndex (d : Date) : Nat :=
  let y := d.year - 1
  let earlier := ((List.range (d.month - 1)).map fun m => monthDays d.year (m+1)).sum
  (365*y + y/4 - y/100 + y/400 + earlier + d.day - 1)

/-- Monday is 0 in the proleptic Gregorian calendar. -/
def Date.weekday (d : Date) : Nat := d.dayIndex % 7

def Date.nextBusinessDay (d : Date) (holidays : List Date) : Date :=
  let rec advance : Nat → Date → Date
    | 0, day => day
    | n+1, day => if day.weekday ≥ 5 || holidays.contains day then advance n day.next else day
  advance (3 * (holidays.length + 1)) d

def Date.previous (d : Date) : Date :=
  if d.day > 1 then {d with day := d.day - 1}
  else
    let prev := d.shift (-1)
    {prev with day := monthDays prev.year prev.month}

/-- Opt in to holiday extension only for a period whose last day can be extended. -/
def Date.periodEnd (d : Date) (months : Nat) (excludeFirst := true)
    (extend := false) (holidays : List Date := []) : Date :=
  let last := (d.elapsed months excludeFirst).previous
  if extend then last.nextBusinessDay holidays else last

structure EventTimeline where
  asOf : Date
  event : String → Option Date

def DatePoint.resolve (t : EventTimeline) : DatePoint → Option Date
  | .fixed d => do
    guard d.isValid
    return d
  | .event k => t.event k
  | .asOf => some t.asOf

def TemporalEffect.holds (t : EventTimeline) : TemporalEffect → Option Bool
  | .dayLE a b n => do
    return (← a.resolve t).dayIndex + n ≤ (← b.resolve t).dayIndex
  | .nextDay keys byEvent => do
    let reference ← match byEvent with
      | none => some t.asOf
      | some k => t.event k
    let dates ← keys.mapM t.event
    guard (!dates.isEmpty)
    return dates.all (·.lt reference)
  | .onOrBefore earlier later => do return (← t.event earlier).le (← t.event later)
  | .elapsed k n => do return ((← t.event k).elapsed n).le t.asOf
  | .window k e a b => do
    let d ← t.event k
    let whenHeld ← t.event e
    return whenHeld.le t.asOf && (d.shift (-Int.ofNat a)).le whenHeld && whenHeld.le (d.shift (-Int.ofNat b))
  | .duration _ => none

end LexKernel
