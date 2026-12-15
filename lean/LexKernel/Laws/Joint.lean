import LexKernel.NormativeIR.Joint
import LexKernel.Laws.Constitution.RepublicOfKorea
import LexKernel.Laws.Statutes.NationalAssemblyAct

/-! The registered constitutional joins are defined over entities, before
    observing any facts or decisions. A supplied motion cannot be ignored
    by omitting a link or declaring an alternative source of authority. -/
namespace LexKernel.Laws
open Grounding Grounding.Joint Constitution.RepublicOfKorea
open Statutes.NationalAssemblyAct

def courtInventory : Occupancy where
  groupRole := "constitutionalCourt"
  entryProfile := "appointment"
  entryRule := RULE_KR_111_2_EXERCISE.id
  entryDate := "justiceAppointmentDate"
  person := "candidate"
  seat := "justiceSeat"
  termEnd := "justiceTermEnd"
  exitProfile := "impeachment"
  exitRule := RULE_KR_65_4.id
  exitDate := "impeachmentDecisionDate"
  officer := "officer"
  office := "office"
  routeRoster := "justiceSeats"
  routes := ["assemblyCandidate","chiefJusticeCandidate","residualCandidate"]
  routeCapacity := seatsPerRoute
  inventory := "court"
  observer := RULE_KR_111_2.id
  credential := "justicesQualifiedAndAppointed"
  memberClass := "notParticipating"

def jointFamilies : List Family := [
  {name := "assembly", identity := "motion"
   rules := [RULE_KR_49_QUORUM.id,RULE_KR_49_PASS.id,RULE_KR_49_TIE.id]},
  {name := "legislation", identity := "bill", rules := legislationRules.map (·.id)
   participants := [⟨"assembly",.party⟩,⟨"incumbent",.party⟩,⟨"promulgator",.party⟩,⟨"returningOfficer",.party⟩]},
  {name := "impeachment", identity := "impeachmentMotion"
   rules := ((impeachmentRules.filter fun r => r.id != RULE_KR_111_2.id && r.id != RULE_KR_111_4.id) ++
     Statutes.NationalAssemblyAct.statute.rules).map (·.id)
   participants := [⟨"constitutionalCourt",.party⟩]},
  {name := "actingPresidency", identity := "actingTerm", rules := [RULE_KR_71.id]
   exclusive := some ⟨"president","actingPresidencyStart","actingPresidencyEnd"⟩},
  {name := courtInventory.inventory, identity := courtInventory.groupRole,
   rules := [courtInventory.observer], internalEvidence := true},
  {name := "appointment", identity := "justiceAppointment", rules := appointmentRules.map (·.id)
   extraEvents := [courtInventory.termEnd]
   participants := [⟨"constitutionalCourt",.party⟩,⟨"incumbent",.party⟩,⟨"appointer",.party⟩]}]

private def supervision (all : List Instance) (row : Instance)
    (actorRole act same alternate : String) : Except String (List (List Context)) := do
  let president ← row.get "incumbent"
  let actor ← row.get actorRole
  let terms ← (all.filter (·.profile == "actingPresidency")).filterM fun t =>
    return (← t.get "president") == president
  let acting := president != actor
  let candidates ← terms.filterM fun t => return !acting || (← t.get "substitute") == actor
  if acting && candidates.isEmpty then throw "missing acting term for actor"
  let grants := if candidates.isEmpty then [none] else candidates.map some
  let termInputs := ["actingPresidencyStart","actingPresidencyEnd","presidencyVacant",presidentialInabilityFacts.id,presidentialInability.id,
    "substituteIsPrimeMinister","primeMinisterAvailable","substituteIsCouncilMember",
    "substituteNextInOrder","actingPresidencyContinues"]
  let motions ← (all.filter (·.profile == "impeachment")).filterM fun m =>
    return (← m.get "officer") == actor && ((← m.get "office") == "presidency") == !acting
  let selected := if motions.isEmpty then [none] else motions.map some
  let requirements := if acting then selected.map fun m => grants.map (·,m)
    else grants.flatMap fun term => selected.map fun m => [(term,m)]
  requirements.mapM fun pairs => pairs.mapM fun (term,motion) => do
    let grant := Context.fromRow term termInputs [Concepts.actingPresidency]
    let review := Context.fromRow motion ["impeachmentVoteDate","impeachmentServiceDate",
      "impeachmentDecisionDate","impeachingPresident","otherImpeachableOfficer",
      "impeachmentStillPending","impeachmentGranted","impeachmentNotServed",suspensionReachesSubstitute.id]
      [Concepts.impeachmentResolution,Concepts.resolutionServed,Concepts.officialAuthoritySuspended]
    let prohibited := [alternate] ++ (if acting then [] else [act ++ ".inActingScope"]) ++
      (if term.isSome then [] else [act ++ ".bySubstitute"]) ++
      (if motion.isSome then [] else [same])
    let identities := (if term.isSome then [(act ++ ".bySubstitute",acting)] else []) ++
      (if motion.isSome then [(same,true),("impeachingPresident",!acting)] else [])
    return (grant.combine review).combine {
      owners := prohibited.map (·,none), fixed := identities
      commitments := [{
        phrase := "그 권한을 대행한다"
        choice := "신고한 재직자와 행사자의 동일성으로 대행 필요성을 정하고 해당 행사자와 직위에 연결되는 모든 소추에 대해 행사 요건을 확인함"
        rationale := "폐쇄 명단을 전제로 하며 한 사건의 송달이나 종료를 다른 소추에 전용하지 않음" }]}

def jointContexts (all : List Instance) (row : Instance) (id : String) :
    Except String (List (List Context)) := do
  -- A vote and its bill deliberately share an act. An appointment
  -- or an impeachment cannot reuse that vote or one another.
  if ["impeachment","appointment"].contains row.profile &&
      all.any (fun r => r.scope != row.scope && !["actingPresidency",courtInventory.inventory].contains r.profile && r.object == row.object) then
    throw "incompatible joint actions"
  match row.profile with
  | "court" =>
    return [[{commitments := [{
      phrase := "9인의 재판관"
      choice := "완전한 임명과 퇴임 기록을 신고한 기관에 한해 입증된 임명 행사와 같은 기관·직위·사람의 파면 및 별도 확인된 임기 종료를 반영함"
      rationale := "동시 재직이 다투어지는 사람과 자리는 확정하지 않으며 구성의 하한과 상한으로 정원을 심사함" }]}]]
  | "legislation" =>
    let [motion] := all.filter (fun m => m.profile == "assembly" && m.object == row.object)
      | throw "missing or ambiguous bill motion"
    unless (← motion.get "assembly") == (← row.get "assembly") do throw "wrong voting assembly"
    if id == RULE_KR_53_1.id then
      return [[Context.fromRow (some motion) ["billVoteDate"] [Concepts.motionPassed]]]
    if id == RULE_KR_53_2.id then
      return ← supervision all row "returningOfficer" "request_reconsideration_of_bill"
        "billReturnByImpeachedOfficer" "billReturnAlternativeAuthorized"
    if [RULE_KR_53_1_PUBLISH.id,RULE_KR_53_6_PUBLISH.id].contains id then
      return ← supervision all row "promulgator" "promulgate_law"
        "billPublicationByImpeachedOfficer" "billPublicationAlternativeAuthorized"
  | "appointment" =>
    if id == RULE_KR_111_2_EXERCISE.id then
      return ← supervision all row "appointer" "appoint_constitutional_justice"
        "justiceAppointmentByImpeachedOfficer" "justiceAppointmentAlternativeAuthorized"
  | "impeachment" =>
    return [[{fixed := [("impeachingPresident",(← row.get "office") == "presidency")]
              commitments := [{
               phrase := "대통령"
               choice := "직위 식별자 presidency만 대통령직으로 지정함"
               rationale := "소추별 정족수와 행사 정지 대상의 신원을 함께 확정하는 입력 규약임" }]}]]
  | "actingPresidency" =>
    if (← row.get "president") == (← row.get "substitute") then throw "self substitution"
  | _ => pure ()
  return [[{}]]

end LexKernel.Laws
