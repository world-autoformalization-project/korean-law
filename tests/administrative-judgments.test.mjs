import test from "node:test";
import assert from "node:assert/strict";
import { related, evaluate } from "./administrative-cases.mjs";

test("a cancellation follows the finality date across editions and a missing edition stays open", () => {
  const asOf = "2026-09-20";
  for (const [date, producer] of [
    ["2026-05-11", "AL-29-1-CANCEL-2017"], ["2026-05-12", "AL-29-1-CANCEL"]
  ]) {
    const x = evaluate("29_PRIOR", { asOf, events: { adminFinalDate: date } });
    for (const layer of ["epistemic", "adjudicative", "pleadingClosure"]) {
      assert.equal(x.rule(producer)[layer], "true");
      assert.equal(x.rule("AL-29-1")[layer], "true");
      assert.equal(x.rule("ADMIN-15")[layer], "false");
    }
    assert.equal(x.rule(date === "2026-05-11" ? "AL-29-1-CANCEL" : "AL-29-1-CANCEL-2017"), undefined);
  }
  const earlier = facts => evaluate("29_HISTORY_GAP", { facts });
  const gap = earlier();
  const omitted = gap.gaps.find(g => g.key.args[0] === "administrative_court_cancelled_part");
  assert.deepEqual(omitted.excludedSourceVersions.sort(), ["AL-ART-29-1", "AL-ART-29-1-2017"]);
  for (const layer of ["epistemic", "adjudicative", "pleadingClosure"]) {
    assert.equal(gap.rule("ADMIN-15")[layer], "unknown");
  }
  for (const key of ["adminAnnuls", "adminFinal", "adminPartCovered"]) {
    assert.equal(earlier({ [key]: false }).state("ADMIN-15"), "true");
  }
  assert.equal(earlier({ noWithdrawal: false }).state("ADMIN-15"), "false");
  const first = evaluate("29_HISTORY_GAP", { events: { adminFinalDate: "2017-07-26" } });
  assert.equal(first.state("ADMIN-15"), "false");
  const noDate = evaluate("29_PRIOR", { asOf, events: { adminFinalDate: undefined } });
  assert.equal(noDate.state("ADMIN-15"), "unknown");
  assert.equal(noDate.gaps.some(g => g.key.args[0] === "administrative_court_cancelled_part"), false);
});

test("only an effective cancellation of this part can displace the same operative act", () => {
  const ab = options => evaluate("29_ORDER", options).state("ADMIN-15");
  assert.equal(ab(), "false");
  assert.equal(ab({ events: { adminFinalDate: "2026-09-21" } }), "true");
  assert.equal(ab({ facts: { adminFinal: false } }), "true");
  assert.equal(ab({ facts: { adminAnnuls: false } }), "true");
  assert.equal(ab({ facts: { adminPartCovered: undefined } }), "unknown");
  assert.equal(ab({ events: { adminFinalDate: "2026-07-01" } }), "true");
  assert.equal(ab({ facts: { adminPartCovered: false, noAnnulment: undefined } }), "unknown");
  assert.equal(evaluate("29_ORDER", { facts: { adminThirdParty: false } }).state("AL-29-1"), "false");
});

test("a stay or its lifting has a separate producer and cannot ground a third-party retrial", () => {
  const stay = evaluate("29_STAY");
  assert.equal(stay.state("AL-29-2-STAY-APPLIED"), "true");
  assert.equal(stay.state("AL-31-1"), "false");
  assert.equal(stay.state("ADMIN-15"), "true");
  assert.equal(evaluate("29_LIFT", { events: { adminLiftDate: "2026-06-30" } })
    .state("AL-29-2-LIFT-APPLIED"), "false");
  assert.equal(evaluate("29_LIFT", { facts: { adminThirdParty: false } })
    .state("AL-29-2-LIFT-APPLIED"), "false");
});

test("a stay binds the party agency without a third party or a cancellation judgment", () => {
  const facts = {adminAgencyIsParty:true,adminThirdParty:false,adminPriorApplication:true,adminRefusal:true};
  const x = evaluate("29_STAY",{facts});
  for (const layer of ["epistemic","adjudicative","pleadingClosure"]) {
    assert.equal(x.rule("AL-23-2")[layer],"true");
    assert.equal(x.rule("AL-23-6-APPLIED")[layer],"true");
    assert.equal(x.binding[layer],"true");
    for (const id of ["AL-29-2-STAY-APPLIED","AL-30-1","AL-30-1-CONFLICT","AL-30-2-DUTY","AL-31-1"]) {
      assert.equal(x.rule(id)[layer],"false",id);
    }
  }
  const other = proof => evaluate("29_STAY",{facts:{adminAgencyIsParty:false},
    slots:{"AL-SLOT-30-RELATED":proof}});
  assert.equal(other(related(true)).binding.epistemic,"true");
  assert.equal(other(related(false)).binding.epistemic,"false");
  assert.equal(other(related(false)).state("AL-29-2-STAY-APPLIED"),"true");
  assert.equal(other(undefined).binding.epistemic,"unknown");
  assert.equal(evaluate("29_STAY",{facts:{...facts,adminStay:undefined}}).binding.epistemic,"unknown");
  assert.equal(evaluate("29_STAY",{facts:{...facts,adminStay:false}}).binding.epistemic,"false");
  assert.equal(evaluate("29_STAY",{facts,asOf:"2026-07-19"}).binding.epistemic,"false");
});

test("a lifting affects only the specified stay, with order required on a shared day", () => {
  const d = (date,after) => evaluate("29_STAY",{
    facts:{adminAgencyIsParty:true,adminLift:true,adminLiftLaterSameDay:after},events:{adminLiftDate:date}
  });
  const lifted = d("2026-08-10");
  assert.equal(lifted.state("AL-29-2-LIFT-APPLIED"),"true");
  assert.equal(lifted.state("AL-29-2-STAY-APPLIED"),"false");
  assert.equal(lifted.binding.epistemic,"false");
  assert.equal(lifted.state("ADMIN-15"),"true");
  assert.equal(d("2026-09-21").binding.epistemic,"true");
  assert.equal(d("2026-07-20").binding.epistemic,"unknown");
  assert.equal(d("2026-07-20",true).binding.epistemic,"false");
  assert.equal(d("2026-07-20",false).binding.epistemic,"true");
});

test("both grounds for a new decision create just one debt, owed on the same application", () => {
  const debt = options => {
    const { debts } = evaluate("30_PROCEDURE", options);
    assert.equal(debts.length, 1);
    return debts[0];
  };
  const d = debt({ facts: { adminRefusal: true } });
  assert.equal(d.triggerDate, "2026-09-01");
  assert.equal(d.discharged, "true");
  assert.equal(d.outstanding, "false");
  assert.equal(debt({ facts: { adminSameApplication: false } }).outstanding, "true");
  assert.equal(debt({ slots: { "AL-SLOT-30-COMPLIANCE": {"kind":"assessment","value":false,"basis":"행정소송법 제30조","reason":"재처분이 확정된 주문과 그 전제인 위법사유에 부합하지 않는다고 가정한다."} } }).outstanding, "true");
  assert.equal(debt({ slots: { "AL-SLOT-30-COMPETENCE": {"kind":"assessment","value":false,"basis":"행정소송법 제30조","reason":"해당 기관의 현재 관할과 재처분 권한이 인정하지 않는다고 가정한다."} } }).outstanding, "true");
  assert.equal(debt({ events: { adminReconsideredDate: "2026-08-28" } }).outstanding, "true");
  assert.equal(debt({ facts: { adminPriorApplication: false } }).created, "false");
});

test("the exact accrued duty grounds performance across the article 43 amendment", () => {
  const evaluatePrior = opts => evaluate("30_PRIOR",opts);
  for (const date of ["2026-05-11","2026-05-12"]) {
    for (const [adminRefusal,adminProceduralGround] of [[false,true],[true,false],[true,true]]) {
      const x = evaluatePrior({events:{adminFinalDate:date},facts:{adminRefusal,adminProceduralGround}});
      assert.equal(x.debts.length,1);
      const [debt] = x.debts;
      assert.equal(debt.created,"true");
      assert.equal(debt.triggerDate,date);
      assert.equal(debt.discharged,"true");
      assert.equal(debt.outstanding,"false");
      for (const id of ["DUTY","AUTHORITY","PERFORM"]) assert.equal(x.state("AL-30-2-"+id),"true");
    }
  }
  const before = evaluatePrior({asOf:"2026-05-11"});
  assert.equal(before.debts[0].created,"true");
  assert.equal(before.debts[0].discharged,"false");
  assert.equal(before.state("AL-30-2-PERFORM"),"false");
  for (const key of ["adminPartCovered","adminPriorApplication","adminProceduralGround"]) {
    const x = evaluatePrior({evidenceFrom:{[key]:"2026-05-12"}});
    assert.equal(x.debts[0].created,"unknown",key);
    for (const id of ["DUTY","AUTHORITY","PERFORM"]) {
      assert.equal(x.state("AL-30-2-"+id),"unknown",key+id);
    }
  }
  const delayed = evaluatePrior({evidenceFrom:{"AL-SLOT-30-COMPETENCE":"2026-05-21"}});
  assert.equal(delayed.state("AL-30-2-AUTHORITY"),"true");
  assert.equal(delayed.state("AL-30-2-PERFORM"),"unknown");
  assert.equal(delayed.debts[0].discharged,"unknown");
  const narrower = evaluatePrior({facts:{adminPartCovered:false}});
  assert.equal(narrower.debts[0].created,"false");
  assert.equal(narrower.state("AL-30-2-PERFORM"),"false");
  const gap = evaluatePrior({events:{dispositionDate:"2017-06-01",adminJudgmentDate:"2017-07-08",
    adminFinalDate:"2017-07-25"}});
  assert.equal(gap.debts[0].created,"unknown");
  assert.equal(gap.state("AL-30-2-PERFORM"),"unknown");
});

test("the protected part and the identity of the agency are assessed at the later act", () => {
  const late = evaluate("30_AGENCY",{evidenceFrom:{adminAgencyIsParty:"2026-09-04"}});
  assert.equal(late.state("AL-30-1"),"true");
  assert.equal(late.state("AL-30-1-AT-ACT"),"unknown");
  assert.equal(late.state("AL-30-1-CONFLICT"),"unknown");
  const d = (date,after) => evaluate("30_AGENCY",{events:{adminLaterActDate:date},facts:{adminLaterAct:after}});
  assert.equal(d("2026-08-31",true).state("AL-30-1-CONFLICT"),"false");
  assert.equal(d("2026-09-01",false).state("AL-30-1-AT-ACT"),"false");
  assert.equal(d("2026-09-01",true).state("AL-30-1-CONFLICT"),"true");
  assert.equal(d("2026-09-01",undefined).state("AL-30-1-AT-ACT"),"unknown");
});

test("the two editions independently adapt the same stay and its subsequent lifting", () => {
  for (const [day,suffix] of [["2026-05-11","-2017"],["2026-05-12",""]]) {
    for (const lifted of [true,false]) {
      const d = evaluate("29_PRIOR_STAY",{asOf:day,
        facts:{adminLift:lifted},events:{adminLiftDate:"2026-05-11"}});
      assert.equal(d.state("AL-24-1"),String(lifted));
      assert.equal(d.state("AL-23-6-APPLIED"),String(!lifted));
      assert.equal(d.state("AL-29-2-STAY"+suffix+"-APPLIED"),String(!lifted));
      assert.equal(d.state("AL-29-2-LIFT"+suffix+"-APPLIED"),String(lifted));
      assert.equal(d.state("ADMIN-15"),"true");
    }
  }
  const gap = evaluate("29_PRIOR_STAY",{asOf:"2026-06-01",events:{dispositionDate:"2017-06-01",
    adminStayDate:"2017-06-15",adminLiftDate:"2017-07-25"},facts:{adminLift:true}});
  assert.equal(gap.state("AL-29-2-LIFT-APPLIED"),"unknown");
  assert.equal(gap.state("AL-23-6-APPLIED"),"unknown");
});

test("the conflict identifies the court order, original part, agency and later act", () => {
  const bindings = [
    ["disposition","action","old"],["part","scope","January"],["judicialAct","action","judgment"],
    ["boundAgency","party","B"],["laterDisposition","action","new"],["priorApplication","action","P"],
    ["agency","party","A"],["applicant","party","C"],["thirdParty","party","D"]
  ].map(([role,kind,id]) => ({ role,kind,id }));
  const grounding = { profile: "administrativeJudgment", scope: "case", bindings };
  const x = evaluate("30_AGENCY", { grounding });
  assert.equal(x.state("AL-30-1-CONFLICT"), "true");
  assert.deepEqual(x.rule("AL-30-1-CONFLICT").conclusions[0].args[1], [
    "administrative_repeat_conflict","caseScope","scope","case",
    "disposition","action","old","part","scope","January","judicialAct","action","judgment",
    "boundAgency","party","B","laterDisposition","action","new"
  ]);
});
