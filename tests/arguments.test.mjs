import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { test } from "node:test";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
const context = {issue: "coverage", stage: "review"};
const preference = {context, stronger: "broad", weaker: "narrow", ground: "Scope of clause 2"};
const network = {
  context, question: "Which reading?", facts: ['Form: "A" was signed.'],
  sources: [{id: "text", title: "Example", url: "https://example.org/one",
    date: "2025-01-01", location: "§ 2"}],
  arguments: [
    {id: "narrow", inference: "literal", conclusion: "excluded", sourceReferences: ["text"],
      interpretation: "Only form B qualifies."},
    {id: "broad", inference: "purpose", conclusion: "included", sourceReferences: ["text"],
      interpretation: "Either form qualifies."},
  ],
  attacks: [{attacker: "narrow", target: "broad"}, {attacker: "broad", target: "narrow"}],
  preferences: [preference],
};

function lines(requests, args = ["--arguments"]) {
  const input = requests.map(q => typeof q === "string" ? q : JSON.stringify(q)).join("\n") + "\n";
  const rows = execFileSync(exe, args, {input, encoding: "utf8"}).trim().split(/\r?\n/);
  assert.equal(rows.length, requests.length);
  return rows.map(row => JSON.parse(row));
}

test("contextual preference blocks an attack only in its own issue and stage", () => {
  const [held, reordered, ...unresolved] = lines([
    network, {...network, arguments: network.arguments.toReversed()},
    {...network, preferences: undefined},
    {...network, context: {...context, issue: "other"}},
    {...network, context: {...context, stage: "initial"}},
    {...network, preferences: [preference, {...preference, stronger: "narrow", weaker: "broad"}]},
  ]);
  assert.equal(held.status, "CONVERGED");
  assert.deepEqual(held.conclusions, {included: "true", excluded: "false"});
  assert.deepEqual(reordered.conclusions, held.conclusions);
  assert.deepEqual(held.preferences, [{...preference, active: true}]);
  assert.deepEqual(held.arguments, network.arguments.map((a, i) => ({...a, status: i ? "true" : "false"})));
  assert.deepEqual(held.attacks, [
    {...network.attacks[0], blockedByPreference: true, attackerStatus: "false"},
    {...network.attacks[1], blockedByPreference: false, attackerStatus: "true"},
  ]);
  for (const key of ["context", "question", "facts", "sources"]) assert.deepEqual(held[key], network[key]);
  for (const row of unresolved) {
    assert.equal(row.status, "WELL_FOUNDED_UNDECIDED");
    assert.deepEqual(row.conclusions, {included: "unknown", excluded: "unknown"});
    assert.ok(row.preferences.every(p => !p.active));
    assert.ok(row.attacks.every(a => !a.blockedByPreference && a.attackerStatus === "unknown"));
  }
});

test("only locally witnessed residual cycles receive a cycle status at either port",()=>{
  const one={...network,preferences:[],attacks:[{attacker:"narrow",target:"narrow"}]};
  const two={...network,preferences:[]};
  const requests=[network,one,two];
  const direct=lines(requests);
  const cli="rust/target/debug/lexctl"+(process.platform==="win32"?".exe":"");
  const publicRows=execFileSync(cli,["compare"],{
    input:requests.map(x=>JSON.stringify(x)).join("\n")+"\n",encoding:"utf8"
  }).trim().split(/\r?\n/).map(line=>JSON.parse(line));
  assert.deepEqual(publicRows,direct);
  const [decided,self,mutual]=direct;
  assert.equal(decided.cycleDiagnostics,undefined);
  assert.equal(self.status,"ODD_CYCLE_UNDECIDED");
  assert.deepEqual(self.cycleDiagnostics.oneStep.witnesses,[
    {source:{rule:"narrow"},target:{rule:"narrow"},negative:true,lower:true,upper:true}
  ]);
  assert.equal(mutual.status,"WELL_FOUNDED_UNDECIDED");
  assert.equal(mutual.cycleDiagnostics.structural.cyclicEdges,2);
  assert.equal(mutual.cycleDiagnostics.oneStep.positiveRecursion,false);
  assert.deepEqual(mutual.cycleDiagnostics.oneStep.witnesses.map(w=>[w.source.rule,w.target.rule]),
    [["narrow","broad"],["broad","narrow"]]);
});

test("an indirect reverse path defeats a preference without licensing indirect preference", () => {
  const third = {...network.arguments[0], id: "third", inference: "context", conclusion: "other"};
  const chain = [preference, {...preference, stronger: "narrow", weaker: "third"}];
  const back = {...preference, stronger: "third", weaker: "broad"};
  const cycle = {
    ...network, arguments: [...network.arguments, third],
    attacks: [network.attacks[0], {attacker: "third", target: "narrow"}, {attacker: "broad", target: "third"}],
    preferences: [...chain, back],
  };
  const [closed, reordered, open, separate] = lines([
    cycle, {...cycle, preferences: cycle.preferences.toReversed()},
    {...cycle, preferences: chain, attacks: [{attacker: "third", target: "broad"}]},
    {...cycle, preferences: [...chain, {...back, context: {...context, stage: "initial"}}]},
  ]);
  for (const row of [closed, reordered]) {
    assert.deepEqual(row.conclusions, {included: "unknown", excluded: "unknown", other: "unknown"});
    assert.ok(row.preferences.every(p => !p.active));
    assert.ok(row.attacks.every(a => !a.blockedByPreference));
  }
  assert.equal(open.attacks[0].blockedByPreference, false);
  assert.equal(open.conclusions.included, "false");
  assert.deepEqual(separate.preferences.map(p => p.active), [true, true, false]);
});

test("an attack on a named inference leaves another producer of its conclusion intact", () => {
  const extra = {...network.arguments[0], id: "extra", inference: "independent"};
  const [row] = lines([{...network, arguments: [...network.arguments, extra]}]);
  assert.deepEqual(row.arguments.map(a => a.status), ["false", "true", "true"]);
  assert.deepEqual(row.conclusions, {included: "true", excluded: "true"});
});

test("malformed references and duplicates fail per line without contaminating the next request", () => {
  const alter = patch => [{...network.arguments[0], ...patch}, network.arguments[1]];
  const errors = [
    [{arguments: []}, /empty argument/],
    [{arguments: alter({sourceReferences: []})}, /missing source/],
    [{arguments: alter({sourceReferences: ["missing"]})}, /unbound source/],
    [{arguments: alter({sourceReferences: ["text", "text"]})}, /duplicate sourceReferences/],
    [{arguments: alter({id: "broad"})}, /duplicate argument/],
    [{arguments: alter({inference: "purpose"})}, /duplicate inference/],
    [{arguments: alter({authority: "external"})}, /unknown .*field/],
    [{sources: [...network.sources, ...network.sources]}, /duplicate source/],
    [{sources: [{...network.sources[0], date: "2025-02-30"}]}, /invalid date/],
    [{attacks: [{attacker: "absent", target: "broad"}]}, /unbound attack/],
    [{attacks: [{attacker: "broad", target: "absent"}]}, /unbound attack/],
    [{attacks: [...network.attacks, network.attacks[0]]}, /duplicate attack/],
    [{preferences: [{...preference, ground: "\u3000"}]}, /blank field/],
    [{preferences: [{...preference, weaker: "absent"}]}, /invalid preference/],
    [{preferences: [{...preference, stronger: "narrow"}]}, /invalid preference/],
    [{preferences: [preference, {...preference, ground: "another"}]}, /duplicate preference/],
    [{context: {...context, stage: ""}}, /blank field/],
    [{facts: {x: true}}, /array/i],
    [{slotInputs: {}}, /unknown .*field/],
  ];
  const duplicate = JSON.stringify(network).replace('"issue":', '"\\u0069ssue":"x","issue":');
  const results = lines([...errors.map(([patch]) => ({...network,...patch})), duplicate, network]);
  errors.forEach(([,reason], i) => assert.match(results[i].error, reason));
  assert.match(results.at(-2).error, /duplicate JSON field/);
  assert.equal(results.at(-1).conclusions.included, "true");
  assert.ok(lines([network], [])[0].error);
});

test("a contextual preference cannot authorize an inference whose warrant fails", () => {
  const challenge = network.attacks[0];
  const undercut = {...challenge,kind:"undercut"};
  const [weak, strong, both, malformed] = lines([[challenge], [undercut],
    [challenge,undercut], [{...challenge,kind:"untyped"}]].map(attacks=>({...network,attacks})));
  assert.equal(weak.conclusions.included,"true");
  for (const out of [strong,both]) {
    assert.equal(out.conclusions.included,"false");
    assert.equal(out.conclusions.excluded,"true");
    assert.equal(out.attacks.find(a=>a.kind==="undercut").blockedByPreference,false);
  }
  assert.match(malformed.error,/attack kind/);
});
