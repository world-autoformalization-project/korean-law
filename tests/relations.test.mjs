import { test } from "node:test";
import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";

const ext = process.platform === "win32" ? ".exe" : "";
const endpoints = [
  ["lean/.lake/build/bin/lexkernel" + ext, []],
  ["rust/target/debug/lexctl" + ext, ["eval"]]
];
const row = (id, depositWon, roleBindings = {}, scope = "home") => ({
  id, scope, roleBindings,
  timeline: { asOf: "2026-06-01", events: { earliestMortgageDate: "2024-03-01" } },
  facts: { depositWon, region: "seoul", houseValueWon: 220_000_000,
    hasOpposingPowerBeforeAuctionReg: true, subsequentToLeaseholdRegOrder: false }
});
function run(relations, openWorld = false, [exe,args] = endpoints[0]) {
  return JSON.parse(execFileSync(exe, args, {
    input: JSON.stringify({ relations, openWorld }) + "\n", encoding: "utf8"
  }));
}
const fixed = (id, value) => ({ id, lo: value, hi: value });
const home = { household: "family" };

for (const endpoint of endpoints) {
  test(endpoint[0] + " sums household deposits before eligibility", () => {
    const a = row("A", 100_000_000, { tenant: "p", ...home });
    const b = row("B", 65_000_000, { tenant: "q", ...home });
    const closed = run([b, a], false, endpoint);
    assert.deepEqual(closed.allocations, [fixed("A", 55_000_000)]);
    assert.deepEqual(closed.groups[0].members, ["A", "B"]);
    for (const rule of ["RULE-HL-8-1","RULE-HL-DEC-10-11-2023"]) {
      assert.deepEqual(closed.groups[0].sharedSupport[rule].map(r => r.relation),["A","B"]);
    }
    assert.equal(closed.groups[0].observedTotal, 165_000_000);
    assert.equal(closed.boundEffects.filter(e => e.rule === "RULE-HL-8-1").length, 1);
    b.facts.depositWon++;
    const over = run([a, b], false, endpoint);
    assert.deepEqual(over.allocations, [fixed("A", 0)]);
    assert.equal(over.groups[0].eligible, "false");
    assert.ok(!over.boundEffects.some(e => e.rule === "RULE-HL-8-1"));
    assert.deepEqual(run([a, row("B", 65_000_001, { tenant: "q" })], false, endpoint).allocations,
      [fixed("A", 55_000_000), fixed("B", 55_000_000)]);
  });
}

test("only declared roles can name participants and the scope has one asset ID", () => {
  const member = (id, extra) => row(id, 90_000_000, {tenant:id, landlord:"owner-"+id, ...extra});
  for (const endpoint of endpoints) {
    const check = (...rows) => run(rows,false,endpoint);
    const a = member("A", {household:"f", house:"home"});
    const b = member("B", {household:"f"});
    assert.deepEqual(check(a,b).allocations, [fixed("A",0)]);
    // A misspelled common household used to split the group into two awards.
    for (const bad of ["f",null]) {
      const typo = id => member(id,{househ0ld:bad});
      assert.match(check(typo("A"),typo("B")).error, /unknown/);
    }
    const other = member("C",{household:"other",house:"another"});
    for (const rows of [[a,other],[other,a]]) {
      assert.match(check(...rows).error,/scope role/);
    }
    assert.equal(check(a,{...other,scope:"another"}).error,undefined);
  }
});

test("coalescing one actor is transitive across contracts but scoped to one property", () => {
  const a = row("A", 40_000_000, { tenant: "p" });
  const b = row("B", 30_000_000, { tenant: "p", ...home });
  const c = row("C", 30_000_000, { tenant: "q", ...home });
  const d = row("D", 5_000_000, { tenant: "p", ...home }, "other");
  assert.deepEqual(run([a,b]).allocations, [fixed("A", 55_000_000)]);
  const out = run([c,b,a,d]);
  assert.deepEqual(out.groups.map(g => g.members), [["A","B","C"], ["D"]]);
  assert.deepEqual(out.allocations, [fixed("A", 55_000_000), fixed("D", 5_000_000)]);
  assert.equal(run([a,b], true).allocations[0].lo, 0);
});

test("a household participates once in exact pro-rata division", () => {
  const rows = [row("A", 40_000_000, home), row("B", 40_000_000, home), row("C", 45_000_000)];
  // The two applicants have capped claims of 55M and 45M against a 60M pool.
  for (const r of rows) r.facts.houseValueWon = 120_000_000;
  assert.deepEqual(run(rows).allocations, [fixed("A", 33_000_000), fixed("C", 27_000_000)]);
});

test("uncertain grouping gives safe bounds for both completions and leaves other scopes intact", () => {
  const sample = household => run([row("A", 100_000_000, home),
    row("B", 90_000_000, { household }), row("C", 12_345, {}, "other")]);
  const unresolved = sample(null);
  assert.deepEqual(unresolved.allocations, [
    { id:"A", lo:0, hi:55_000_000 }, { id:"B", lo:0, hi:55_000_000 }, fixed("C", 12_345)
  ]);
  assert.deepEqual(unresolved.groups.map(g => g.groupingCertain), [false,false,true]);
  assert.deepEqual(unresolved.boundEffects.filter(e => e.rule === "RULE-HL-8-1").map(e => e.relation), ["C"]);
  for (const h of ["family", "separate"]) {
    for (const a of sample(h).allocations) {
      const bound = unresolved.allocations.find(b => b.id === a.id);
      assert.ok(bound.lo <= a.lo && a.hi <= bound.hi);
    }
  }
});

test("missing amounts and mixed eligibility cannot fix a household award", () => {
  const a = row("A", 10_000_000, home);
  const b = row("B", undefined, home);
  const partial = run([a,b]);
  assert.equal(partial.groups[0].observedTotal, null);
  assert.deepEqual(partial.allocations, [{ id:"A", lo:0, hi:55_000_000 }]);
  b.facts.depositWon = 15_000_000;
  b.facts.hasOpposingPowerBeforeAuctionReg = false;
  assert.deepEqual(run([a,b]).allocations, [{ id:"A", lo:0, hi:25_000_000 }]);
});

for (const endpoint of endpoints) {
  test(endpoint[0] + " unresolved membership preserves known upper and lower bounds", () => {
    const a = row("A", 1, { household:null });
    const b = row("B", 1, home);
    const check = (...rows) => run(rows, false, endpoint);
    assert.deepEqual(check(a,b).allocations, [{id:"A",lo:0,hi:2},{id:"B",lo:0,hi:2}]);
    assert.deepEqual(check(a).allocations, [fixed("A",1)]);
    a.facts.hasOpposingPowerBeforeAuctionReg = false;
    assert.deepEqual(check(a).allocations, [fixed("A",0)]);
    assert.equal(check(a).groups[0].eligible, "false");
    assert.deepEqual(check(a,b).allocations[0], {id:"A",lo:0,hi:2});
    assert.deepEqual(check({...a,roleBindings:home},b).allocations, [{id:"A",lo:0,hi:2}]);
    const high = row("H", 200_000_000, home);
    assert.deepEqual(check(high,{...b,roleBindings:{household:null}}).allocations[0], fixed("H",0));
    b.facts.hasOpposingPowerBeforeAuctionReg = false;
    assert.deepEqual(check(a,b).allocations, [fixed("A",0),fixed("B",0)]);
    assert.deepEqual(check(high,a).allocations[0], fixed("H",0));
    assert.deepEqual(check(high,row("M",undefined,home)).allocations, [fixed("H",0)]);
  });

  test(endpoint[0] + " keeps a supported parent when the delegated amount is unresolved", () => {
    const c = { id:"C", scope:"home", timeline:{ asOf:"2026-06-01", events:{} },
      facts:{withinDecreeSmallTenantThreshold:true,hasOpposingPowerBeforeAuctionReg:true,
        subsequentToLeaseholdRegOrder:false} };
    const out = run([c], false, endpoint);
    assert.ok(out.boundEffects.some(e => e.rule === "RULE-HL-8-1"));
    assert.ok(!out.boundEffects.some(e => e.rule.startsWith("RULE-HL-DEC")));
    assert.equal(out.allocations[0].lo, 0);
  });
}

test("counterparties resolve across the group and generated actors have a reserved namespace", () => {
  const a = row("A", 10, home);
  const b = row("B", 20, { ...home, auctionCourt:"court2" });
  for (const rows of [[a,b],[b,a]]) {
    const parent = run(rows).boundEffects.find(e => e.rule === "RULE-HL-8-1");
    assert.equal(parent.effect.counterparty, "court2");
  }
  assert.match(run([{...a,roleBindings:{...home,auctionCourt:"court1"}},b]).error, /counterparty/);
  for (const tenant of [JSON.stringify(["A","tenant"]), JSON.stringify(["household",["home","family"]])]) {
    assert.match(run([a,b,row("C",1,{tenant})]).error, /reserved/);
  }
});

test("reject inconsistent identities, context, hidden negatives and unavailable versions", () => {
  const a = row("A", 40_000_000, { tenant:"p", ...home });
  assert.match(run([a,row("B", 1, { tenant:"p", household:"other" })]).error, /inconsistent/);
  assert.match(run([a,row("B", -1, home)]).error, /negative/);
  assert.match(run([row("B", 1, { household:" " })]).error, /empty/);
  assert.match(run([row("B", 1, { tenant:null })]).error, /unknown/);
  const b = row("B", 1, home);
  b.timeline.events.earliestMortgageDate = "2021-05-10";
  assert.match(run([a,b]).error, /inconsistent/);
  assert.match(run([b]).error, /no applicable aggregate rule/);
});

test("household aggregation uses the selected edition and original threshold", () => {
  for (const endpoint of endpoints) {
    const rows = [row("A",90_000_000,home),row("B",60_000_001,home)];
    for (const r of rows) r.timeline.events.earliestMortgageDate="2023-02-20";
    assert.deepEqual(run(rows,false,endpoint).allocations,[fixed("A",0)]);
    for (const r of rows) r.timeline.events.earliestMortgageDate="2023-02-21";
    assert.deepEqual(run(rows,false,endpoint).allocations,[fixed("A",55_000_000)]);
    rows[1].facts.depositWon=90_000_000;
    assert.deepEqual(run(rows,false,endpoint).allocations,[fixed("A",0)]);
  }
});

test("scope observations agree before partition into distinct households", () => {
  const a = row("A", 100_000_000, {tenant:"A", household:"aa"});
  const b = row("B", 100_000_000, {tenant:"B", household:"bb"});
  for (const change of [
    r => r.facts.region = "other",
    r => r.facts.houseValueWon = 110_000_000,
    r => r.timeline.events.earliestMortgageDate = "2021-06-01",
    r => r.timeline.asOf = "2026-01-01",
    r => r.procedure = "openRecord"
  ]) {
    const c = structuredClone(b);
    change(c);
    assert.match(run([a,c]).error, /inconsistent group context/);
    assert.match(run([c,a]).error, /inconsistent group context/);
    c.scope = "another";
    assert.equal(run([a,c]).error, undefined);
  }
});
