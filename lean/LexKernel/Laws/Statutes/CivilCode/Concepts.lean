import LexKernel.NormativeIR.Grounding

/-! The same civil act can have several grounds of avoidance.
    Receipt by a counterparty and attribution to a principal have distinct roles.
    The degree label and substitute roster identify scopes, not quantities. -/
namespace LexKernel.Laws.Statutes.CivilCode.Concepts
open Grounding

private def leaseParties (predicate : String) : Signature :=
  ⟨predicate,[⟨"tenant",.party⟩,⟨"landlord",.party⟩],by decide⟩

def leaseFormed : Signature := leaseParties "lease_formed"

private def capacity (predicate : String) : Signature :=
  ⟨predicate,[⟨"declarant",.party⟩,⟨"civilAct",.action⟩],by decide⟩

def ageMajority : Signature := capacity "civil_age_majority"

def deemedMajority : Signature := capacity "civil_deemed_majority"

def independentDisposition : Signature := capacity "independent_disposition"

def consentRequired : Signature := capacity "representative_consent_required"

def capacityTrickBarsRescission : Signature := capacity "capacity_trick_precludes_rescission"

def consentTrickBarsRescission : Signature := capacity "consent_trick_precludes_rescission"

private def act (predicate : String) : Signature :=
  ⟨predicate,[⟨"civilAct",.action⟩],by decide⟩

def minorConsentGround : Signature := act "voidable_for_minor_consent"

def mistakeGround : Signature := act "voidable_for_mistake"

def fraudOrDuressGround : Signature := act "voidable_for_fraud_or_duress"

/-- Source and cause are scoped to one act. The original public predicates
    are preserved separately, so a different producer cannot supply a ground. -/
inductive CancellationCause where
  | minor | mistake | inducement
  deriving DecidableEq

def CancellationCause.code : CancellationCause → String
  | .minor => "MINOR"
  | .mistake => "MISTAKE"
  | .inducement => "INDUCEMENT"

def rescissionGround : Signature :=
  ⟨"rescission_ground",[⟨"civilAct",.action⟩,⟨"cause",.scope⟩,⟨"source",.scope⟩],by decide⟩

def cancellationByGround : Signature :=
  ⟨"civil_act_cancelled_by_ground",[⟨"civilAct",.action⟩,⟨"cause",.scope⟩,⟨"source",.scope⟩,
    ⟨"canceller",.party⟩,⟨"counterparty",.party⟩,⟨"receipt",.time⟩],by decide⟩

def groundKey (cause : CancellationCause) (source : Source) : Judgment :=
  rescissionGround.ground (⟨"civilAct"⟩,⟨cause.code⟩,⟨source.id⟩,())

def cancellationKey (cause : CancellationCause) (source : Source) : Judgment :=
  cancellationByGround.ground (⟨"civilAct"⟩,⟨cause.code⟩,⟨source.id⟩,
    ⟨"canceller"⟩,⟨"counterparty"⟩,⟨"cancellationReceiptDate"⟩,())

def thirdPartyRestrictionCleared : Signature :=
  ⟨"third_party_inducement_restriction_cleared",[⟨"counterparty",.party⟩,⟨"civilAct",.action⟩],by decide⟩

def noticeReceived : Signature :=
  ⟨"cancellation_notice_received",[⟨"canceller",.party⟩,⟨"counterparty",.party⟩,⟨"civilAct",.action⟩],by decide⟩

private def betweenParties (predicate : String) : Signature :=
  ⟨predicate,[⟨"declarant",.party⟩,⟨"counterparty",.party⟩,⟨"civilAct",.action⟩],by decide⟩

def representedNotice : Signature := betweenParties "cancellation_notice_attributed_to_principal"

def cancelled : Signature := betweenParties "civil_act_cancelled"

def voidFromInception : Signature := betweenParties "civil_act_void_from_inception"

def act10429Commenced : Signature :=
  ⟨"civil_10429_commenced",[],by decide⟩

private def guardianship (predicate : String) : Signature :=
  ⟨predicate,[⟨"person",.party⟩],by decide⟩

def guardianshipEvent : Signature := guardianship "civil_10429_guardianship_event"

def fiveYearsElapsed : Signature :=
  ⟨"civil_10429_five_years_elapsed",[],by decide⟩

def formerRulesApply : Signature := guardianship "civil_10429_former_rules_apply"

def declarationLapsed : Signature := guardianship "civil_10429_declaration_lapsed"

def bloodRelative : Signature :=
  ⟨"blood_relative",[⟨"self",.party⟩,⟨"relative",.party⟩],by decide⟩

private def kinshipDegree (predicate : String) : Signature :=
  ⟨predicate,[⟨"self",.party⟩,⟨"relative",.party⟩,⟨"bloodDegree",.scope⟩],by decide⟩

def linealDegreeMatches : Signature := kinshipDegree "lineal_degree_matches"

def collateralDegreeMatches : Signature := kinshipDegree "collateral_degree_matches"

private def estateShares (predicate : String) : Signature :=
  ⟨predicate,[⟨"estate",.asset⟩],by decide⟩

def equalShares : Signature := estateShares "equal_statutory_shares"

def sharesWithSpouse : Signature := estateShares "statutory_shares_with_spouse"

private def branch (predicate : String) : Signature :=
  ⟨predicate,[⟨"civilSubstitutes",.scope⟩,⟨"predecessor",.party⟩],by decide⟩

def descendantsTakeRank : Signature := branch "descendants_take_predecessor_rank"

def spouseSubstitutes : Signature := branch "predeceased_spouse_substitutes"

def branchLimit : Signature := branch "limited_to_predecessor_share"

def soleDescendantShare : Signature := branch "sole_descendant_takes_predecessor_share"

def branchShares : Signature := branch "relative_shares_within_predecessor_share"

/-- The enacted edition is selected at the record date. Its reach to an
    earlier succession is a separate, defeasible statutory determination. -/
def priorLossApplies : Signature :=
  ⟨"earlier_succession_loss_provisions_apply",
   [⟨"estate",.asset⟩,⟨"predecessor",.party⟩,⟨"lossConduct",.action⟩],by decide⟩

def priorLossTakesRank := branch "earlier_loss_substitution"
def priorLossWithinShare := branch "earlier_loss_predecessor_limit"
def priorLossSole := branch "earlier_loss_sole_share"
def priorLossSeveral := branch "earlier_loss_descendant_shares"

end LexKernel.Laws.Statutes.CivilCode.Concepts
