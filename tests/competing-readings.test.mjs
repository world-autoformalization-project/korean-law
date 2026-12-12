import { test } from "node:test";
import assert from "node:assert/strict";
import { readFileSync } from "node:fs";
import { execFileSync } from "node:child_process";

const cli = "rust/target/debug/lexctl" + (process.platform === "win32" ? ".exe" : "");
const record = JSON.parse(readFileSync("src/interpretive/fixtures/competing-readings.json","utf8"));

test("same premises support rival conclusions and preferences stay local to the holding", () => {
  const data = [record, {...record,preferences:[]},
    {...record,context:{...record.context,stage:"evaluation"}}];
  const [holding,...others] = execFileSync(cli,["compare"],{
    input:data.map(x=>JSON.stringify(x)).join("\n")+"\n", encoding:"utf8"
  }).trim().split(/\r?\n/).map(s=>JSON.parse(s));
  assert.deepEqual(holding.conclusions,{spouseAlone:"true",spouseWithGrandchildren:"false"});
  assert.equal(holding.attacks.find(a=>a.target==="majority").blockedByPreference,true);
  assert.deepEqual(holding.sources,record.sources);
  for (const out of others) {
    assert.deepEqual(out.facts,record.facts);
    assert.deepEqual(out.conclusions,{spouseAlone:"unknown",spouseWithGrandchildren:"unknown"});
    assert.equal(out.status,"WELL_FOUNDED_UNDECIDED");
    assert.ok(out.attacks.every(a=>!a.blockedByPreference));
  }
  const invalid = JSON.parse(execFileSync(cli, ["eval"],{input:JSON.stringify(record)+"\n", encoding:"utf8"}));
  assert.ok(invalid.error);
});
