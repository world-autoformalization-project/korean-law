import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync} from "node:child_process";

const ext = process.platform==="win32" ? ".exe" : "";
for (const [exe,args] of [["lean/.lake/build/bin/lexkernel",[]],["rust/target/debug/lexctl",["eval"]]]) {
  const run = (changes={}) => JSON.parse(execFileSync(exe+ext,args,{
    input: JSON.stringify({timeline:{asOf:"2026-05-20"},facts:{depositWon:100},...changes})+"\n",encoding:"utf8"
  }));
  test(exe+" rejects incompatible dimensions and missing requested dates",()=>{
    assert.equal(run({units:{depositWon:"won"}}).error,undefined);
    assert.match(run({units:{depositWon:"months"}}).error,/unit mismatch/);
    assert.match(run({units:{monthsBeforeExpiry:"months"}}).error,/unit without value/);
    assert.match(run({facts:{monthsBeforeExpiry:"12"}}).error,/integer|number/);
    const t={asOf:"2026-05-20",requiredEvents:["earliestMortgageDate"]};
    assert.match(run({timeline:t}).error,/required event missing/);
    assert.equal(run({timeline:{...t,events:{earliestMortgageDate:"2024-01-01"}}}).error,undefined);
  });
}
