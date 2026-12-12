import LexKernel.Laws.Statutes.CivilProcedureAct.Binding
import LexKernel.Laws.Statutes.CivilProcedureAct.Cure

namespace LexKernel.Laws.Statutes.CivilProcedureAct

def statute : StatutePackage where
  lawPath := "statutes/civil_procedure_act"
  title := "민사소송법"
  statuteId := "KR-LAW-CIVIL-PROCEDURE-ACT"
  inputs := [.nonnegative "RULE-CIVPROC-216-2" ["civilSetOffOpposedWon","civilSetOffQueryWon"]]
  rules := [RULE_CIVPROC_173_1_START,RULE_CIVPROC_173_1,RULE_CIVPROC_173_2,RULE_CIVPROC_498_BAR,RULE_CIVPROC_498,
    RULE_CIVPROC_216_1,RULE_CIVPROC_216_2,RULE_CIVPROC_216_2_FULL,
    RULE_CIVPROC_218_1,RULE_CIVPROC_218_2,RULE_CIVPROC_218_3,
    RULE_CIVPROC_218_4_1,RULE_CIVPROC_218_4_2,RULE_CIVPROC_218_4_3,RULE_CIVPROC_218_4,
    RULE_CIVPROC_216_BIND]

end LexKernel.Laws.Statutes.CivilProcedureAct
