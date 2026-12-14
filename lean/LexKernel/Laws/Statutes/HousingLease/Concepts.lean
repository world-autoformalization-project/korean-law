import LexKernel.NormativeIR.Grounding

/-! The Act and its implementing decree share one tenant and property vocabulary.
    Deposit limits, eligibility and priority remain different judgments. -/
namespace LexKernel.Laws.Statutes.HousingLease.Concepts
open Grounding

def tenant : Field := ⟨"tenant",.party⟩
def landlord : Field := ⟨"landlord",.party⟩
def house : Field := ⟨"house",.asset⟩

private def tenantAndHouse (predicate : String) : Signature :=
  ⟨predicate,[tenant,house],by decide⟩

def opposingPower : Signature := tenantAndHouse "opposing_power"

def priorityRepayment : Signature := tenantAndHouse "priority_repayment_qualification"

def decreeThresholdMet : Signature := tenantAndHouse "decree_threshold_met"

def superPriorityEligible : Signature := tenantAndHouse "super_priority_eligible"

private def tenancy (predicate : String) : Signature :=
  ⟨predicate,[tenant,landlord,house],by decide⟩

def housingScope : Signature := tenancy "housing_lease_act_applies"
def temporaryExclusion : Signature := tenancy "housing_lease_temporary_exclusion"

def revisedNoticePeriod : Signature := tenancy "revised_lease_notice_period"
def priorLeaseCovered : Signature := tenancy "prior_lease_covered_by_17470"
def priorLeaseExcluded : Signature := tenancy "prior_lease_excluded_by_17470"

def demandExercised : Signature := tenancy "lease_renewal_demand_exercised"

def impliedRenewal : Signature := tenancy "implied_lease_renewal"

def renewedLeaseTerminated : Signature := tenancy "renewed_lease_terminated"

private def leaseParties (predicate : String) : Signature :=
  ⟨predicate,[tenant,landlord],by decide⟩

def damagesLiability : Signature := leaseParties "damages_liability"

end LexKernel.Laws.Statutes.HousingLease.Concepts
