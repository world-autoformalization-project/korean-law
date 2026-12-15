import LexKernel.Laws.Constitution.RepublicOfKorea
import LexKernel.Laws.Statutes.PromulgationAct
import LexKernel.Laws.Statutes.RoadAct.Concepts
import LexKernel.Laws.Statutes.RoadAct.Slots

namespace LexKernel.Laws.Statutes.RoadAct

private def powerSource : Source :=
  ⟨"ROAD-ART-61-3","제6장 도로의 점용 제61조 제3항",⟨2025,8,1⟩,none,
    "48b361a0513331b8ab50373d9c6f84be02f0a132262dea67dc6bb240e6075184"⟩

private def distinct := some "시설 종류에 관한 위임과 그 행사, 일반 기간 경과에 따른 시행을 구별하여 같은 안건에 연결함"

def decreePower : Office.Power :=
  ⟨⟨⟨"president"⟩,⟨"presidency"⟩⟩,{id := "issue_road_facility_decree"},⟨"decree"⟩⟩

def RULE_ROAD_61_3 : 규범 where
  id := "RULE-ROAD-61-3"
  title := "도로점용허가 대상 시설 종류에 관한 위임"
  source := powerSource
  coupledArticleJustification := distinct
  regime := .literalOnly
  category := .competence
  proponent := "president"
  pre := .supportedBy Constitution.RepublicOfKorea.RULE_KR_75.id
      Constitution.RepublicOfKorea.RULE_KR_75.primary 그리고
    사실 "decreeConcernsRoadFacilityKinds" "안건은 이 조의 도로점용허가 대상 시설 종류에 관한 대통령령임"
  primary := decreePower.template "assembly"
  authorizes := ["roadFacilityKinds"]
  references := [Constitution.RepublicOfKorea.RULE_KR_75.id]
  interpretiveCommitments := [
    {phrase := "시설의 종류와 허가의 기준"
     choice := "시설 종류에 관한 위임만 이 권능에 연결함"
     rationale := "허가 기준이나 다른 조항의 위임은 별도 수권 검토가 필요함"}]

def RULE_ROAD_61_3_ISSUE : 규범 where
  id := "RULE-ROAD-61-3-ISSUE"
  title := "위임받은 도로점용 대상 시설 종류에 관한 대통령령 공포"
  source := powerSource
  coupledArticleJustification := distinct
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  exerciseAt := some "decreePublicationDate"
  pre := .supportedBy RULE_ROAD_61_3.id RULE_ROAD_61_3.primary 그리고
    사실 "roadDecreePublished" "심사한 대통령령안과 같은 내용의 발령·공포 및 공포 절차 확인" 그리고
    Constitution.RepublicOfKorea.presidentialExerciseAt "decreePublicationDate" "대통령령 공포"
      "decreeByImpeachedOfficer" "decreeAlternativeAuthorized" "issue_road_facility_decree" decreePower
  primary := Concepts.decreePublished.template
  references := [RULE_ROAD_61_3.id,"RULE-KR-71","RULE-KR-65-3","RULE-NA-134-2"]
  interpretiveCommitments := [
    {phrase := "대통령령으로 정한다"
     choice := "같은 날 발령·공포된 한 안건에서 대통령직의 행사 자격을 공포일에 판단함"
     rationale := "국무회의 심의 등 별도 절차의 충족은 검토 기록으로 받음"}]

def RULE_ROAD_61_3_START : 규범 where
  id := "RULE-ROAD-61-3-START"
  title := "도로점용 대상 시설 종류에 관한 위임명령의 일반 시행 경로"
  source := powerSource
  coupledArticleJustification := distinct
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  pre := .supportedBy RULE_ROAD_61_3_ISSUE.id RULE_ROAD_61_3_ISSUE.primary 그리고
    .supportedBy PromulgationAct.RULE_PROM_13.id PromulgationAct.decreeWaitingPeriod.template
  primary := Concepts.decreeInForce.template
  references := [RULE_ROAD_61_3_ISSUE.id,PromulgationAct.RULE_PROM_13.id]
  interpretiveCommitments := [
    {phrase := "대통령령으로 정한다"
     choice := "위임에 따른 공포와 법령 등 공포에 관한 법률 제13조의 일반 시행 기간을 함께 요구함"
     rationale := "특별 시행일이 정해진 대통령령의 효력은 이 경로에서 판단하지 않음"}]

private def permitSource : Source :=
  ⟨"ROAD-ART-61-1","제6장 도로의 점용 제61조 제1항",⟨2025,8,1⟩,none,
    "4835d0a9640cb49d73de50d72e9728c55de0bc0ec4a9cf4eea8b86387e39bd71"⟩

private def permits := some "신규 점용허가 권능의 요건과 신청인에 대한 실제 허가 처분을 나눔"
def permitPower : Office.Power :=
  ⟨⟨⟨"roadAuthority"⟩,⟨"roadAdministrator"⟩⟩,{id := "permit_road_occupation"},⟨"roadApplication"⟩⟩

def RULE_ROAD_61_1 : 규범 where
  id := "RULE-ROAD-61-1"
  title := "민간의 신규 점용신청에 대한 도로관리청의 허가 권능"
  source := permitSource
  coupledArticleJustification := permits
  regime := .literalOnly
  category := .competence
  proponent := "applicant"
  pre := 사실 "newPrivateRoadOccupation" "민간의 시설 신설을 위한 신규 도로점용허가 신청" 그리고
    사실 "competentRoadAuthority" "신청 도로를 관할하는 도로관리청" 그리고
    판단 Concepts.listedKind.template 그리고 (.both (.slot additionalConditionsFacts) (.slot additionalConditions))
  primary := permitPower.template "applicant"
  references := [RULE_ROAD_61_3.id]
  interpretiveCommitments := [
    {phrase := "도로관리청의 허가"
     choice := "시설 종류는 시행령 제55조제1호 경로에서 확인하고 나머지 허가 요건은 신청인 부담 슬롯으로 둠"
     rationale := "허가 대상 시설 해당만으로 허가 의무나 허가 처분을 인정하지 않음. 기간 연장·변경은 범위 밖임"}]

def RULE_ROAD_61_1_PERMIT : 규범 where
  id := "RULE-ROAD-61-1-PERMIT"
  title := "신규 도로점용허가 처분의 행사 근거"
  source := permitSource
  coupledArticleJustification := permits
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  exerciseAt := some "roadPermitDate"
  pre := .supportedBy RULE_ROAD_61_1.id RULE_ROAD_61_1.primary 그리고
    사실 "roadPermitIssued" "그 도로관리청이 이 신청인에게 해당 시설의 점용허가 처분을 함"
  primary := Concepts.permitIssued.template
  references := [RULE_ROAD_61_1.id]
  interpretiveCommitments := [
    {phrase := "허가를 받아야 한다"
     choice := "처분일의 권능과 개별 처분을 확인함"
     rationale := "처분의 도달·무효·취소나 효력 존속은 이 판단만으로 확정하지 않음"}]

def statute : StatutePackage where
  lawPath := "statutes/road_act"
  statuteId := "KR-LAW-ROAD"
  title := "도로법"
  rules := [RULE_ROAD_61_3,RULE_ROAD_61_3_ISSUE,RULE_ROAD_61_3_START,RULE_ROAD_61_1,RULE_ROAD_61_1_PERMIT]

end LexKernel.Laws.Statutes.RoadAct
