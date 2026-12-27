import LexKernel.NormativeIR.Rule

namespace LexKernel.Reachability

/-- A declaration and the input adapter use the same names for the derived
    observations. These keys are reserved in every record. -/
structure Projection where
  name : String

/-- An ordered link between one observation and the roles of a statutory
    profile. A numeric question may also identify one scope by its value. -/
structure PathBinding where
  profile : String
  projection : Projection
  sourceRole : String
  targetRole : String
  numericScope : Option (String × String) := none

inductive Direction where
  | forward | reverse | common
  deriving Repr

inductive Length where
  | forwardDistance | reverseDistance | firstLeg | secondLeg
  deriving Repr

private def channel := "pathQuery/"

def Projection.reserved (k : String) : Bool := k.startsWith channel

def Projection.valid (p : Projection) : Bool := !isBlankString p.name && !p.name.contains '/'

private def Projection.key (p : Projection) (field : String) := channel ++ p.name ++ "/" ++ field

private def directionName : Direction → String
  | .forward => "forward"
  | .reverse => "reverse"
  | .common => "common"

private def lengthName : Length → String
  | .forwardDistance => "forwardDistance"
  | .reverseDistance => "reverseDistance"
  | .firstLeg => "firstLeg"
  | .secondLeg => "secondLeg"

def Projection.flagKey (p : Projection) (d : Direction) := p.key (directionName d)

def Projection.lengthKey (p : Projection) (l : Length) := p.key (lengthName l)

/-- Recognize the same typed keys used by the declaration constructors. -/
private def Projection.reads (key : String) (fields : Projection → List String) : Bool :=
  if !Projection.reserved key then true else
  match (key.drop channel.length).splitOn "/" with
  | [name,_] =>
    let p : Projection := ⟨name⟩
    p.valid && (fields p).contains key
  | _ => false

def Projection.acceptsFlag (key : String) : Bool :=
  reads key fun p => [.forward,.reverse,.common].map p.flagKey

def Projection.acceptsLength (key : String) : Bool :=
  reads key fun p => [.forwardDistance,.reverseDistance,.firstLeg,.secondLeg].map p.lengthKey

def Projection.test (p : Projection) (d : Direction) (label : String) : ConditionExpr :=
  .fact (p.flagKey d) label

def Projection.distance (p : Projection) (l : Length) : ValueExpr .scalar :=
  .input (p.lengthKey l)

end LexKernel.Reachability
