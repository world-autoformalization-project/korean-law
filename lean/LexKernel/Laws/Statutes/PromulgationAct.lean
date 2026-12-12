import LexKernel.NormativeIR.Grounding

namespace LexKernel.Laws.Statutes.PromulgationAct

def decreeWaitingPeriod : Grounding.Signature :=
  ⟨"decree_default_wait_elapsed",[⟨"decree",.action⟩],by decide⟩

def RULE_PROM_13 : 규범 where
  id := "RULE-PROM-13"
  title := "특별한 규정이 없는 대통령령의 시행 대기기간 경과"
  source := ⟨"PROM-ART-13","제13조",⟨2018,10,16⟩,none,
    "8fc8094171f2f1295032f89ac88a8a478b904488c44b0f5b0810fb4bbacf7fc4"⟩
  regime := .literalOnly
  category := .constitutive
  proponent := "president"
  pre := 사실 "decreeNoSpecialCommencement" "이 대통령령의 시행일에 특별한 규정이 없음" 그리고
    pastDue "decreePublicationDate" 20
  primary := decreeWaitingPeriod.template
  interpretiveCommitments := [
    {phrase := "공포한 날부터 20일이 경과함으로써"
     choice := "대통령령에 한해 공포일을 제외한 20일이 지난 다음 날부터 기간 경과를 인정함"
     rationale := "발령 권능, 공포 행위와 시행유예기간 준수는 독립된 문제여서 이 기간 판단으로 인정하지 않음"}]

def statute : StatutePackage where
  lawPath := "statutes/promulgation_act"
  statuteId := "KR-LAW-PROMULGATION"
  title := "법령 등 공포에 관한 법률"
  rules := [RULE_PROM_13]

end LexKernel.Laws.Statutes.PromulgationAct
