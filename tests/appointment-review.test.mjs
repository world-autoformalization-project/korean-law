import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const record = JSON.parse(readFileSync("src/interpretive/fixtures/appointment-review.json", "utf8"));

test("a shared outcome can survive a change of reason without authorizing a different remedy", () => {
  const preference = record.preferences[0];
  const separate = {...record, preferences: [{...preference, stronger:"vote", weaker:"noVote",
    ground:"별개의견의 추인 경로를 검토하는 모의 조건"}]};
  const open = {...record, context:{...record.context, stage:"independentReview"}};
  const [majority, minority, pending] = execFileSync(cli, ["compare"], {
    input:[record,separate,open].map(r=>JSON.stringify(r)).join("\n")+"\n", encoding:"utf8"
  }).trim().split(/\r?\n/).map(s=>JSON.parse(s));
  const paths = r => ["filed","ratified"].map(id=>r.arguments.find(a=>a.id===id).status);
  assert.deepEqual(paths(majority),["true","false"]);
  assert.deepEqual(paths(minority),["false","true"]);
  assert.deepEqual(paths(pending),["unknown","unknown"]);
  for (const r of [majority, minority]) assert.equal(r.conclusions.admissible,"true");
  assert.equal(pending.conclusions.admissible,"unknown");
  for (const r of [majority,minority,pending]) {
    assert.equal(r.conclusions.selectionPowerInfringed,"true");
    assert.equal(r.conclusions.appointmentOrderInadmissible,"true");
  }
  const invalid = JSON.parse(execFileSync(cli,["eval"],{input:JSON.stringify(record)+"\n",encoding:"utf8"}));
  assert.ok(invalid.error);
});
