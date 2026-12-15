import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const ext = process.platform === "win32" ? ".exe" : "";
const endpoints = [["lean/.lake/build/bin/lexkernel", []], ["rust/target/debug/lexctl", ["eval"]]];
const example = (file, id) => JSON.parse(readFileSync("tests/vectors/" + file + ".json"))
  .find(v => v.vectorId === id).request;
const weak = { kind: "proved", std: "primaFacie" };
const path = (out, id) => out.judgments.flatMap(j => j.paths).find(p => p.rule === id);
function readings(row, read) {
  for (const [key, value] of Object.entries(row.layers.pleadingClosure)) {
    assert.deepEqual(row[key], value, key);
  }
  return [row.layers.epistemic, row.layers.adjudicative, row.layers.pleadingClosure].map(read);
}

for (const [exe, args] of endpoints) {
  function run(row) {
    const input = JSON.stringify(row) + "\n";
    const out = JSON.parse(execFileSync(exe + ext, args, { input, maxBuffer: 4 * 1024 * 1024 }));
    assert.equal(out.error, undefined);
    return out;
  }

  test(exe + " closing an exception changes the historical grant and just its own path", () => {
    const request = {
      timeline: { asOf: "2026-05-01", events: { terminationNoticeReceiptDate: "2026-01-31" } },
      facts: { tenantSentTerminationNotice: true, renewedByDemand: false, tenantDemandedRenewal: false,
        landlordNotifiedIn6To2Months: false, tenantNotifiedBefore2Months: false,
        rentPeriodsInArrearsAtExpiry: 0, depositUnreturned: true }
    };
    const id = "RULE-HL-6_2-1";
    const out = run(request);
    const notice = out.transitions.find(r => r.rule === id);
    for (const key of ["power", "valid", "support", "effective", "state"]) {
      assert.deepEqual(readings(notice, x => x[key]), ["unknown", "unknown", "true"]);
    }
    const other = out.transitions.find(r => r.rule === "RULE-HL-6_3-4-DERIVED");
    assert.deepEqual(readings(other, x => x.support), ["false", "false", "false"]);
    assert.equal(other.layers.pleadingClosure.state, "true");
    assert.equal(path(out, id).applicableContext.exerciseAt, "2026-01-31");
    for (const [layer, v] of Object.entries(notice.layers)) {
      assert.equal(path(out, id).supportByLayer[layer], v.support);
      assert.equal(out.rules["RULE-HL-4-2"][layer], v.state);
    }
    const open = run({ ...request, procedure: "openRecord" }).transitions.find(r => r.rule === id);
    assert.deepEqual(open.layers.adjudicative, open.layers.pleadingClosure);
    assert.equal(open.state, "unknown");
    request.timeline.evidenceFrom = { tenantSentTerminationNotice: "2026-02-01" };
    const late = run(request);
    const evidence = path(late, id).evidenceReferences.find(e => e.reference.key === "tenantSentTerminationNotice");
    assert.equal(evidence.reference.present, false);
    assert.equal(late.transitions.find(r => r.rule === id).exercise, "unknown");
  });

  test(exe + " compliance requires legal reasons even when performance is recorded", () => {
    const request = example("administrative_litigation_act", "AL_30_PROCEDURE");
    const key = "AL-SLOT-30-COMPLIANCE";
    const duty = () => run(request).obligations.find(r => r.rule === "RULE-AL-30-2-DUTY");
    const assessment = request.slotInputs[key];
    request.slotInputs[key] = weak;
    const out = JSON.parse(execFileSync(exe + ext, args, {input:JSON.stringify(request)+"\n",maxBuffer:4*1024*1024}));
    assert.equal(out.error,"wrong slot input kind: "+key);
    request.slotInputs[key] = "undecided";
    assert.deepEqual(readings(duty(), x => x.performances[0].effective), ["unknown", "unknown", "unknown"]);
    request.slotInputs[key] = assessment;
    request.timeline.evidenceFrom = { [key]: "2026-09-09" };
    assert.deepEqual(readings(duty(), x => x.discharged), ["unknown", "unknown", "unknown"]);
  });

  test(exe + " retrospective application checks the question and support separately", () => {
    const request = example("civil_code", "CIVIL_THIRD_PARTY_FRAUD");
    request.slotInputs["CIVIL-SLOT-COULD-KNOW-FACTS"] = weak;
    const query = person => run({ ...request, effectQuery: {
      legalDate: "2026-04-01", person, objectId: "civilAct", jurisdiction: "KR"
    }}).rules["RULE-CIVIL-141"].scopedEffect;
    const inside = query("declarant");
    assert.deepEqual(readings(inside, x => x.applies), ["unknown", "false", "false"]);
    const outside = query("thirdParty");
    assert.deepEqual(readings(outside, x => x.applies), ["false", "false", "false"]);
    assert.deepEqual(readings(outside, x => x.support), ["unknown", "false", "false"]);
  });
}
