import LexKernel.Laws.Statutes.RoadAct

namespace LexKernel.Laws.Decrees.RoadActDecree
open Statutes.RoadAct

def delegation : Delegation :=
  ⟨RULE_ROAD_61_3.id,"roadFacilityKinds","도로점용허가 대상 공작물·물건 및 시설의 종류"⟩

def RULE_ROAD_DEC_55_1 : 규범 where
  id := "RULE-ROAD-DEC-55-1"
  title := "도로점용허가 대상 시설 중 제1호 해당 여부"
  source := ⟨"ROAD-DEC-55-1","제55조 본문 및 제1호",⟨2026,9,18⟩,none,
    "897ba1cec9b45b1db132c21e36d5639ade7e21e5d50b43e153e3233fe0b362a4"⟩
  rank := .presidentialDecree
  regime := .literalOnly
  category := .constitutive
  proponent := "applicant"
  pre := 사실 "roadFacilityIsLamp" "신청 시설이 가로등임" 또는
    사실 "roadFacilityOtherNamedKind" "가로등 외에 제1호에 명시적으로 열거된 종류임" 또는
    .slot similarKind
  primary := Concepts.listedKind.template
  delegatedFrom := some delegation
  references := [RULE_ROAD_61_3.id]
  interpretiveCommitments := [
    {phrase := "그 밖에 이와 유사한 것"
     choice := "가로등·나머지 명시 열거·유사성을 독립 경로로 두고 유사성은 열거된 시설과의 비교 근거를 갖춘 법률 평가로 둠"
     rationale := "제1호 불해당만으로 다른 호의 대상까지 부정하지 않음"}]

theorem authorized : Authorizes RULE_ROAD_61_3 RULE_ROAD_DEC_55_1 delegation := by
  unfold Authorizes
  decide

def statute : StatutePackage where
  lawPath := "decrees/road_act_decree"
  statuteId := "KR-DECREE-ROAD"
  title := "도로법 시행령"
  rules := [RULE_ROAD_DEC_55_1]

end LexKernel.Laws.Decrees.RoadActDecree
