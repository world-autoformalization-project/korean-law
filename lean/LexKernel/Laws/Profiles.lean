import LexKernel.Laws.Statutes.ConstitutionalCourtAct.Concepts
import LexKernel.Laws.Statutes.Administration.Judgments.Concepts
import LexKernel.Laws.Statutes.Administration.Concepts
import LexKernel.Laws.Statutes.CivilProcedureAct.Concepts
import LexKernel.NormativeIR.Profile
import LexKernel.Laws.Constitution.RepublicOfKorea.Concepts
import LexKernel.Laws.Statutes.CivilCode.Concepts
import LexKernel.Laws.Statutes.CivilCode.Kinship
import LexKernel.Laws.Statutes.HousingLease.Concepts
import LexKernel.Laws.Statutes.CriminalAct.Concepts
import LexKernel.Laws.Statutes.CriminalProcedureAct.Concepts

import LexKernel.Laws.Statutes.RoadAct.Concepts
import LexKernel.Laws.Statutes.PromulgationAct

namespace LexKernel.Laws
open Grounding Statutes.Administration
open Constitution.RepublicOfKorea.Concepts Statutes.CivilCode.Concepts
open Statutes.HousingLease.Concepts Statutes.CriminalAct.Concepts Statutes.CriminalProcedureAct.Concepts

private def kinship : Profile :=
  ⟨"kinship",[bloodRelative,linealDegreeMatches,collateralDegreeMatches]⟩

def pathBindings : List Reachability.PathBinding := [
  {profile := kinship.name, projection := Statutes.CivilCode.Kinship.parents
   sourceRole := "self", targetRole := "relative", numericScope := some ("bloodDegree","bloodDegree")}]

private def capacity : Profile :=
  ⟨"capacity",[ageMajority,deemedMajority,independentDisposition,consentRequired,capacityTrickBarsRescission,
    consentTrickBarsRescission,minorConsentGround,mistakeGround,fraudOrDuressGround,
    thirdPartyRestrictionCleared,noticeReceived,representedNotice,cancelled,voidFromInception]⟩

def partyConstraints : List PartyConstraint := [
  ⟨capacity,["cancellerIsDeclarant"],"canceller","declarant",.same⟩,
  ⟨Statutes.Administration.Judgments.profile,["adminAgencyIsParty","adminThirdParty"],
    "boundAgency","thirdParty",.distinct⟩]

/-- Explicit joins of shared roles within a transaction, never inferred
    across legal questions based on similar labels. -/
def profiles : List Profile := [
  ⟨"constitutionalReview",[
    Statutes.ConstitutionalCourtAct.Concepts.binds,Statutes.ConstitutionalCourtAct.Concepts.prospective,
    Statutes.ConstitutionalCourtAct.Concepts.retroactive,Statutes.ConstitutionalCourtAct.Concepts.limited,
    Statutes.ConstitutionalCourtAct.Concepts.temporalOverlap,
    Statutes.ConstitutionalCourtAct.Concepts.retrialAvailable,Statutes.ConstitutionalCourtAct.Concepts.retrialInvoked,
    Statutes.ConstitutionalCourtAct.Concepts.adaptedProcedure,
    Statutes.ConstitutionalCourtAct.Concepts.refersDismissal,Statutes.ConstitutionalCourtAct.Concepts.refersRepeat,
    Statutes.CriminalProcedureAct.Concepts.retrialForum,
    Statutes.CriminalProcedureAct.Concepts.dismissalDue,Statutes.CriminalProcedureAct.Concepts.repeatBar]⟩,
  Statutes.CivilProcedureAct.Concepts.profile,
  ⟨"proceduralCure",Statutes.CivilProcedureAct.Concepts.cureTerms ++
    [cureAbroad,cureBasis,cureAdapted,cureExclusion]⟩,
  Statutes.Administration.Judgments.profile,
  ⟨"administrativePartyAction",[partyPeriodSet,partyPeriodFixed]⟩,
  ⟨"administrativeAction",[recorded, operative, voidInitially, reviewRequired, reviewOptional,
    showingRequired, withoutDecision, withoutAppeal, filedWithoutDecision, filedWithoutAppeal,
    appealRoute, knowledgePending, filedBeforeKnowledge, shortPending, longPending,
    shortElapsed, shortElapsedAtFiling, longElapsed, shortPeriod,
    longPeriod, fixedPeriod, timelyFiling]⟩,
  ⟨"roadDecree",[Statutes.PromulgationAct.decreeWaitingPeriod, Statutes.RoadAct.Concepts.decreePublished,
    Statutes.RoadAct.Concepts.decreeInForce]⟩,
  ⟨"roadPermit",[Statutes.RoadAct.Concepts.listedKind, Statutes.RoadAct.Concepts.permitIssued]⟩,
  ⟨"assembly",[ordinaryQuorum,motionPassed,motionRejectedOnTie]⟩,
  ⟨"legislation",[passedBillReceived,partialOrAmendedReturn,reconsiderationRequested,
    billReconsidered,initialPromulgationDeadlineMissed,lawPromulgated,
    lawConfirmedOnRevote,lawConfirmedByInaction,confirmedLawRequiresPromulgation,promulgatedLawInForce]⟩,
  ⟨"impeachment",[impeachmentResolution,impeachmentExerciseSupported,resolutionServed,officialAuthoritySuspended,
    impeachmentConcurrenceThreshold,removedFromOffice,noCivilExemptionFromImpeachment,
    noCriminalExemptionFromImpeachment]⟩,
  ⟨"actingPresidency",[actingPresidency]⟩,
  ⟨"appointment",[justiceSelected,justiceAppointed]⟩,
  ⟨"court",[fullConstitutionalCourt]⟩,
  ⟨"lease",[leaseFormed,opposingPower,priorityRepayment,decreeThresholdMet,superPriorityEligible,
    revisedNoticePeriod,priorLeaseCovered,priorLeaseExcluded,
    housingScope,temporaryExclusion,impliedRenewal,demandExercised,renewedLeaseTerminated,damagesLiability]⟩,
  capacity,
  ⟨"guardianship",[act10429Commenced,guardianshipEvent,fiveYearsElapsed,formerRulesApply,declarationLapsed]⟩,
  kinship,
  ⟨"succession",[equalShares,sharesWithSpouse,descendantsTakeRank,spouseSubstitutes,branchLimit,
    soleDescendantShare,branchShares,priorLossApplies,priorLossTakesRank,priorLossWithinShare,
    priorLossSole,priorLossSeveral]⟩,
  ⟨"offence",[unawarenessException,negligenceProvision,underCriminalAge,negligenceBasis,justifiedDefense]⟩,
  ⟨"criminalProof",[evidenceBasis,chargedFactsEstablished,legallyNotCrime]⟩]

end LexKernel.Laws
