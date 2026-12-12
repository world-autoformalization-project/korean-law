import LexKernel.NormativeIR.Grounding

/-! Declarative plans fix the exact editions and their institutional paths
    before the record is supplied. A profile also closes the input vocabulary
    separately for each proceeding and for the subsequent dispute. -/
namespace LexKernel.Enactment
open Grounding

abbrev Instrument := Entity .action

inductive Change where
  | enact (text : StatutePackage)
  | replace (prior : Instrument) (text : StatutePackage)
  | repeal (prior : Instrument)

def Change.prior : Change → Option Instrument
  | .enact _ => none
  | .replace i _ | .repeal i => some i

def Change.text : Change → Option StatutePackage
  | .enact t | .replace _ t => some t
  | .repeal _ => none

/-- The named exercise must be a prerequisite of the constitutive path.
    Both concern the same instrument in this single-action case. -/
structure Measure where
  id : Instrument
  date : Date
  producer : String
  power : Position
  exercise : String
  event : String
  commencement : String
  conclusion : Signature
  change : Change

def Measure.key (m : Measure) : Except String Judgment := do
  let [⟨role,.action⟩] := m.conclusion.fields | throw "expected one instrument"
  m.conclusion.instantiate [arg role m.id]

structure Plan where
  authorities : List StatutePackage
  standing : List StatutePackage
  measures : List Measure
  rank : NormRank := .statute

structure Profile where
  name : String
  plan : Plan
  proceedings : List (Instrument × List StatutoryRule)
  dispute : List StatutoryRule

end LexKernel.Enactment
