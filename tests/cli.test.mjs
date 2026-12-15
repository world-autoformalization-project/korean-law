import {test} from "node:test";
import assert from "node:assert/strict";
import {mkdirSync,mkdtempSync, writeFileSync,readFileSync,rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join,resolve} from "node:path";
import {spawnSync} from "node:child_process";
import {createHash} from "node:crypto";

const exe=resolve("rust/target/debug/lexctl"+(process.platform==="win32"?".exe":""));

test("scaffold is isolated and cannot overwrite sources or auto-approve Lean changes",()=>{
  const cwd=mkdtempSync(join(tmpdir(),"lex-port-"));
  try {
    const run=(...args)=>spawnSync(exe,["port-law",...args],{cwd,encoding:"utf8"});
    const create=id=>run("--tier","statutes","--id",id,"--statute-id","KR-SAMPLE","--title","검증용","--regime","taxStrict");
    assert.notEqual(create("../unsafe").status,0);
    assert.equal(create("trial_law").status,0);
    const source=join(cwd,"src/laws/statutes/trial_law/source_texts.json");
    const lean=join(cwd,"lean/LexKernel/Laws/Statutes/TrialLaw.lean");
    const code=readFileSync(lean,"utf8");
    assert.match(code,/\.taxStrict/);
    assert.match(code,/검증용/);
    const records=[{id:"A",verbatimText:"  가\r\n나  "}];
    writeFileSync(source,JSON.stringify(records));
    assert.notEqual(create("trial_law").status,0);
    assert.equal(run("--lock-all").status,0);
    const locked=JSON.parse(readFileSync(source));
    assert.equal(locked[0].verbatimHash,createHash("sha256").update("가\n나").digest("hex"));
    assert.equal(readFileSync(lean,"utf8"),code);
  } finally {rmSync(cwd,{recursive:true,force:true});}
});

test("source locking refuses duplicate keys before rewriting any record",()=>{
  const cwd=mkdtempSync(join(tmpdir(),"lex-duplicate-"));
  try {
    const source=(tier,contents)=>{
      const dir = join(cwd,"src/laws",tier,"record");
      mkdirSync(dir,{recursive:true});
      const path = join(dir,"source_texts.json");
      writeFileSync(path,contents);
      return path;
    };
    const valid = '[{"id":"S","verbatimText":"first"}]';
    const bad = String.raw`[{"id":"D","verbatimText":"before","verbatim\u0054ext":"after"}]`;
    const first = source("statutes",valid);
    const second = source("decrees",bad);
    const result=spawnSync(exe,["port-law","--lock-all"],{cwd,encoding:"utf8"});
    assert.notEqual(result.status,0);
    assert.match(result.stderr,/duplicate JSON field/);
    assert.equal(result.stdout,"");
    assert.equal(readFileSync(first,"utf8"),valid);
    assert.equal(readFileSync(second,"utf8"),bad);
  } finally {rmSync(cwd,{recursive:true,force:true});}
});

test("JSONL resumes after malformed input and preserves large integers",()=>{
  const line='{"timeline":{"asOf":"2026-06-01"},"facts":{"currentRentWon":90071992547409930,"requestedRentWon":90071992547409930,"localOrdinanceCapBps":null,"monthsSinceLastIncrease":13},"slotInputs":{"HL-SLOT-7-1-INCREASE-ASSESSMENT":{"kind":"assessment","value":true,"basis":"주택임대차보호법 제7조","reason":"약정액이 낮아 조정 필요"},"HL-SLOT-7-1-INCREASE-FACTS":{"kind":"proved","std":"highProbability"}}}';
  const res=spawnSync(exe,["eval"],{input:"{bad\n"+line+"\n",encoding:"utf8"});
  assert.equal(res.status,0);
  const [error,valid]=res.stdout.trim().split(/\r?\n/);
  assert.ok(JSON.parse(error).error);
  assert.match(valid,/94575592174780426/);
  assert.equal(JSON.parse(valid).rules["RULE-HL-7-1"].callerSlotDependent,true);
});

test("the documented example is executable through the public wrapper",()=>{
  const example=readFileSync("README.md","utf8").match(/echo '(.+)' \| node scripts\/run\.mjs eval/)[1];
  const res=spawnSync(process.execPath,["scripts/run.mjs","eval"],{input:example+"\n",encoding:"utf8"});
  assert.equal(res.status,0,res.stderr);
  const {rules}=JSON.parse(res.stdout);
  assert.equal(rules["RULE-HL-6_2-NOTICE"].pleadingClosure,"true");
  assert.equal(rules["RULE-HL-6_2-1"].pleadingClosure,"false");
});
