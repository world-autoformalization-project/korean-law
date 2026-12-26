import { test } from "node:test";
import assert from "node:assert/strict";
import { existsSync, readFileSync, readdirSync } from "node:fs";
import { execFileSync } from "node:child_process";
const read=p=>readFileSync(p,"utf8").replaceAll("\r","");
const files=dir=>readdirSync(dir,{recursive:true}).map(p=>dir+"/"+p.replaceAll("\\","/"));
const directories=dir=>readdirSync(dir,{withFileTypes:true}).filter(e=>e.isDirectory()).map(e=>e.name);
const root="lean/LexKernel/";
const lean=files("lean/LexKernel").filter(p=>p.endsWith(".lean"));
const rust=files("rust/src").filter(p=>p.endsWith(".rs"));
const exe="lean/.lake/build/bin/lexkernel"+(process.platform==="win32"?".exe":"");
const exportRegistry=()=>execFileSync(exe,["export"],{encoding:"utf8",maxBuffer:32*1024*1024});
const exported=exportRegistry();
const lawInputs=new Set();
const ir=JSON.parse(exported,(_,value)=>{
  if(["input","fact","slot","legalAssessment","absent"].includes(value?.op)) lawInputs.add(value.args[0]);
  return value;
});

function checkLawAgnostic(path,code) {
  assert.doesNotMatch(code,/RULE-[A-Z]/,path);
  for(const [,literal] of code.matchAll(/"([^"\n]+)"/g)) {
    assert.ok(!lawInputs.has(literal),path+" hardcodes statutory input "+literal);
  }
}

// Inspect code and string fields separately. Comments must not create import edges
// or make documentation about proof holes look like an incomplete proof.
function leanCode(source) {
  let depth=0;
  const code=source.replace(/\/-|-\/|--[^\n]*|"(?:\\.|[^"\\])*"|[^/"\n-]+|[/"-]/g, token => {
    if(token==="/-") { depth++; return " "; }
    if(depth) { if(token==="-/") depth--; return " "; }
    return token.startsWith("--") || token.startsWith('"') ? " " : token;
  });
  assert.equal(depth,0,"unclosed Lean comment");
  return code;
}
function imports(code) {
  return [...code.matchAll(/^\s*import\s+([^\n]+)/gm)].flatMap(m=>m[1].trim().split(/\s+/));
}
function checkPure(code,path) {
  assert.doesNotMatch(code,/\b(?:IO|EIO|BaseIO|System|unsafe|run_cmd|initialize|builtin_initialize|extern)\b|\bpartial\s+def\b|#eval\b/,path);
}
function checkProofs(code,path) {
  assert.doesNotMatch(code,/\b(?:axiom|sorry|sorryAx|admit)\b/,path);
}
function checkReachable(graph,roots,required) {
  const reached=new Set(roots);
  for(const name of reached) {
    for(const dep of graph.get(name) ?? []) reached.add(dep);
  }
  for(const name of required) assert.ok(reached.has(name),"unreachable module "+name);
}
const sources=[...lean,"lean/Main.lean","lean/LexKernel.lean"];
const moduleName=p=>p.slice("lean/".length,-".lean".length).replaceAll("/",".");
const graph=new Map(sources.map(p=>[moduleName(p),imports(leanCode(read(p)))]));
function checkGroup(pattern,allowed){
  const modules=lean.filter(f=>pattern.test(f.slice(root.length)));
  assert.ok(modules.length);
  for(const p of modules){
    for(const name of graph.get(moduleName(p))) {
      assert.ok(name==="Lean.Data.Json" || (name.startsWith("LexKernel.") && allowed.includes(name.split(".")[1])),p+" imports "+name);
    }
  }
}
const core=["NormativeIR","Semantics","Core"];
test("1 Core, law declarations and executable semantics point inward",()=>{
  checkGroup(/^Core\./,[]);
  checkGroup(/^NormativeIR\//,["Core","NormativeIR"]);
  checkGroup(/^Semantics\//,core);
});
test("2 Ports cannot reach implementations",()=>checkGroup(/^Ports\//,[...core,"Ports"]));
test("3 Application depends on pure modules and ports",()=>checkGroup(/^Application\//,[...core,"Ports","Application"]));
test("registered-law adapters have explicit roles outside the generic engine",()=>{
  checkGroup(/^CivilReview\.lean$/, [...core,"Laws"]);
  checkGroup(/^ConstrainedWorlds\.lean$/, ["CompletionBoundary"]);
  const adapter=graph.get("LexKernel.CivilReview");
  assert.deepEqual(adapter.filter(m=>m.startsWith("LexKernel.Laws.")),
    ["LexKernel.Laws.Statutes.CivilProcedureAct"]);
  const probes=graph.get("LexKernel.RegisteredCompositionTests");
  assert.deepEqual(probes.filter(m=>m.startsWith("LexKernel.Laws.")),["LexKernel.Laws.Registry"]);
  assert.ok(!graph.get("Main").some(m=>m.endsWith("Tests")));
});
test("4 Statutes are declarative and reachable from the Lean registry",()=>{
  checkGroup(/^Laws\//,["Laws","NormativeIR","Core"]);
  checkReachable(graph,["LexKernel","Main"],graph.keys());
  checkReachable(graph,["LexKernel.Laws.Registry"],[...graph.keys()].filter(name=>name.startsWith("LexKernel.Laws.")));
  for(const file of lean.filter(p=>p.includes("/Laws/")&&!p.endsWith("/Slots.lean"))) {
    assert.doesNotMatch(leanCode(read(file)),/\.institution\b/,"use a named concept signature in "+file);
    assert.doesNotMatch(leanCode(read(file)),/:\s*(?:Statutory|Open)?Slot\s+(?:where|:=)|\bSlot\.legal\b/,file);
  }
});
function checkRustBoundary(path,code) {
  if(path!=="rust/src/main.rs") {
    assert.doesNotMatch(code,/\binterpretive\b(?=\s*(?:::|as\b|[,};]))|src[\\/]interpretive/,path);
  }
  checkLawAgnostic(path,code);
  const pure=/^rust\/src\/(?:audit|protocol|digest)(?:\.rs|\/)/.test(path);
  if(pure || path.startsWith("rust/src/projections/")) {
    // Include nested import groups up to the end of the use declaration.
    const paths=code.replace(/\s*::\s*/g,"::");
    assert.doesNotMatch(paths,/\bstd::(?:\{[^;]*?)?\b(?:fs|process|io|net)\b/,path);
    assert.doesNotMatch(paths,/\b(?:crate|super)::(?:super::)*(?:\{[^;]*?)?\b(?:read|kernel|port|review|projections)\b/,path);
    if(pure) {
      assert.doesNotMatch(paths,/\b(?:crate|super)::(?:super::)*(?:\{[^;]*?)?\b(?:audit|protocol)\b/,path);
    }
  }
  if(/^rust\/src\/(?:projections|review)(?:\.rs|\/)/.test(path)) {
    // Only the checked registry decodes a rule's occurrences.
    assert.doesNotMatch(code,/(?:\[|\.get\s*\()\s*"(?:positionViews|judgmentLinks|validityUses)"/,path);
  }
}
const interpretiveLeak=/대법원(?!규칙|장)|전원합의체|헌재|판례|다수설|소수설|통설|학설|\d{2,4}(?:다|두|도|마|카|가합|헌마|헌바|헌라)\d+|import .*Interpretive/i;
test("the statutory office of Chief Justice may be named without admitting citations",()=>{
  assert.doesNotMatch("대법원장이 지명하는 자",interpretiveLeak);
  for(const text of ["대법원 결정","대법원장이 언급한 판례","대법원장 2020다12345","2025헌라1"])
    assert.match(text,interpretiveLeak);
});
test("5 Interpretation only enters the composition root",()=>{
  for(const p of [...sources,...files("src/laws").filter(p=>p.endsWith(".json"))]) {
    const s=read(p);
    assert.doesNotMatch(s,interpretiveLeak,p);
    if(p.endsWith(".lean")) {
      const code=leanCode(s);
      checkProofs(code,p);
      if(p!=="lean/Main.lean") checkPure(code,p);
    }
  }
  for(const p of rust.filter(p=>p!=="rust/src/tests.rs")) checkRustBoundary(p,read(p));
});
test("6 Composition and harness are law agnostic",()=>{
  assert.deepEqual(graph.get("Main").filter(n=>n.startsWith("LexKernel.Laws.")),["LexKernel.Laws.Registry"]);
  for(const p of ["lean/Main.lean","scripts/run.mjs",...lean.filter(p=>/\/(?:Ports|Application|NormativeIR|Semantics)\//.test(p))]) {
    checkLawAgnostic(p,read(p));
  }
});
test("7 All statute directories are registered in the appropriate tier",()=>{
  const dirs=directories("src/laws").flatMap(tier=>directories("src/laws/"+tier).map(slug=>tier+"/"+slug));
  const paths=ir.modules.map(m=>m.path).sort();
  assert.deepEqual(dirs.sort(),paths);
  const records=files("src/laws").filter(p=>p.endsWith("/source_texts.json"));
  assert.deepEqual(records.sort(),paths.map(path=>"src/laws/"+path+"/source_texts.json").sort());
  const packages=lean.filter(p=>p.includes("/Laws/")).flatMap(p=>
    [...read(p).matchAll(/\blawPath\s*:=\s*"([^"]+)"/g)].map(m=>m[1]));
  assert.deepEqual(packages.sort(),paths);
  assert.deepEqual(files("tests/vectors").filter(p=>p.endsWith(".json")).sort(),
    paths.map(p=>"tests/vectors/"+p.split("/")[1]+".json").sort());
  for(const m of ir.modules) {
    const [tier,slug]=m.path.split("/");
    const rank={statutes:"statute",constitution:"constitution",decrees:"presidentialDecree",ministerial_rules:"ministerialRule"}[tier];
    assert.ok(rank && m.rules.length);
    const vectors=JSON.parse(read("tests/vectors/"+slug+".json"));
    assert.ok(vectors.some(v=>m.rules.some(r=>v.ruleId===r.id ||
      Object.values(v.expected).some(layer=>Object.hasOwn(layer?.rules ?? {},r.id)))),m.path+" needs a regression vector");
    for(const r of m.rules) {
      assert.equal(r.rank,rank);
      if (["presidentialDecree","ministerialRule"].includes(rank)) assert.ok(r.delegation?.parentId);
    }
  }
});
function checkConclusions({id,conclusions,effect,validity}) {
  assert.ok(Array.isArray(conclusions) && conclusions.length > 0,id+" lacks a conclusion");
  const positions=[];
  for(const {op,args} of conclusions) {
    assert.ok(["position","institution","validity","finding"].includes(op),id+" unsupported conclusion "+op);
    assert.ok(Array.isArray(args),id);
    if(op==="position") {
      assert.equal(args.length,1,id);
      const [position]=args;
      assert.ok(["do","refrain"].includes(position.polarity),id+" untyped action");
      for(const key of ["kind","actor","counterparty","action"]) {
        assert.ok(typeof position[key]==="string" && position[key].trim(),id+" missing "+key);
      }
      positions.push(position);
    } else if(op==="finding") {
      assert.equal(args.length,4,id);
      const [act,question,target,affirmed]=args;
      assert.ok(typeof act==="string" && act.trim(),id+" missing act");
      assert.ok(["opposability","enforceability","operativeness","invalidatingGround","lawfulness","reviewability"]
        .includes(question),id+" unknown act question");
      assert.ok(typeof target==="string" && target.trim(),id+" missing target");
      assert.equal(typeof affirmed,"boolean",id+" missing finding polarity");
    } else {
      assert.equal(args.length,2,id);
      assert.ok(typeof args[0]==="string" && args[0].trim(),id);
      if(op==="institution") assert.ok(Array.isArray(args[1]),id);
      if(op==="validity") assert.ok(typeof args[1]==="string" && args[1].trim(),id);
    }
  }
  assert.deepEqual(effect,positions[0] ?? null,id+" effect must project the first declared position");
  const status=conclusions.find(c=>c.op==="validity");
  assert.equal(validity,status ? "LexKernel.LegalValidity."+status.args[1] : null,id+" inconsistent act validity");
}
test("8 Registered law components and review links are complete",()=>{
  const links=JSON.parse(read("tests/trace.json"));
  assert.deepEqual(Object.keys(links).sort(),ir.modules.flatMap(m=>m.rules.map(r=>r.id)).sort());
  for(const m of ir.modules){
    const rules=m.rules;
    for(const r of rules) {
      assert.ok(links[r.id]?.length,r.id);
      checkConclusions(r);
      assert.match(r.sha256,/^[a-f0-9]{64}$/);
      if(r.article.includes("·") || /제\d+항.*제\d+항/.test(r.article)) assert.ok(r.coupled?.trim(),r.id);
    }
  }
  const defs=lean.filter(f=>f.includes("/Laws/")).flatMap(f=>[...read(f).matchAll(/(?:\bid\s*:=|:\s*(?:규범|StatutoryRule)\s*:=\s*\{?\s*\w+)\s*"(RULE-[^"]+)"/g)].map(m=>m[1]));
  assert.deepEqual(defs.sort(),ir.modules.flatMap(m=>m.rules.filter(r=>!r.derivedFrom).map(r=>r.id)).sort());
});

test("a constitutive conclusion cannot invent a position or assert norm validity",()=>{
  const rule={id:"example",conclusions:[{op:"institution",args:["registered",["A"]]}],effect:null,validity:null};
  checkConclusions(rule);
  assert.throws(()=>checkConclusions({...rule,effect:{kind:"claim"}}),/first declared position/);
  assert.throws(()=>checkConclusions({...rule,conclusions:[]}),/lacks a conclusion/);
  assert.throws(()=>checkConclusions({...rule,conclusions:[{op:"normValid",args:["A"]}]}),/unsupported conclusion/);
});
test("a finding identifies a target and carries explicit polarity independently of validity",()=>{
  const finding=(...args)=>({id:"example",effect:null,validity:null,conclusions:[{op:"finding",args}]});
  const rule=finding("contract","opposability","buyer",false);
  checkConclusions(rule);
  assert.throws(()=>checkConclusions({...rule,validity:"LexKernel.LegalValidity.valid"}),/inconsistent act validity/);
  assert.throws(()=>checkConclusions(finding("contract","opposability","",true)),/missing target/);
  assert.throws(()=>checkConclusions(finding("contract","lawfulness","notice","false")),/missing finding polarity/);
  assert.throws(()=>checkConclusions(finding("contract","validity","buyer",true)),/unknown act question/);
});
test("9 Only Lean evaluates statutes, projections are deterministic",()=>{
  for(const p of [...files("src"),...files("tests"),...files("scripts"),...files("lean/LexKernel"),...files("rust/src")]) {
    assert.doesNotMatch(p,/\.[cm]?tsx?$|LexKernel\/Generated\//);
    if(p.startsWith("src/")&&!p.startsWith("src/interpretive/")) assert.doesNotMatch(p,/\.(?:[cm]?jsx?|rs|lean)$/);
  }
  assert.equal(exportRegistry(),exported);
});
test("10 Module docs, changelog, hooks, and CI",()=>{
  for(const path of ["lean","rust","src/laws","src/interpretive","tla","src/domain","src/ports","src/application","src/infrastructure","src/harness"]) assert.ok(read(path+"/README.md").trim().length>100);
  for(const p of ["AGENTS.md","CONTRIBUTING.md","docs/LAW_PORTING_PROCEDURE.md","docs/DOCUMENTATION_GUIDELINES.md",".githooks/pre-commit",".githooks/commit-msg",".github/workflows/ci.yml"]) assert.ok(existsSync(p));
  assert.match(read("CHANGELOG.md"),/^## \[Unreleased\]/m);
});

test("Lean checks reject orphan modules, effect signatures and nested proof holes",()=>{
  const code=leanCode('import LexKernel.Core -- comment\n/-\nimport LexKernel.Laws.Hidden\n-/\ndef label := "sorry"');
  checkProofs(code,"example");
  const fixture=new Map([["Main",imports(code)]]);
  assert.throws(()=>checkReachable(fixture,["Main"],["LexKernel.Laws.Hidden"]),/unreachable module/);
  assert.throws(()=>checkPure("def fetch : IO Nat := pure 1","example"),assert.AssertionError);
  assert.throws(()=>checkProofs("example : True := by exact sorry","example"),assert.AssertionError);
});

test("Rust checks cover grouped imports and production code after a test module",()=>{
  for(const code of ["use std::{collections::HashSet, fs};","use crate::{array, read};","use crate::{interpretive as plugin, V};"]) {
    assert.throws(()=>checkRustBoundary("rust/src/audit.rs",code),assert.AssertionError);
  }
  assert.throws(()=>checkRustBoundary("rust/src/main.rs",'#[cfg(test)]\nmod tests;\nconst ID: &str = "RULE-EXAMPLE";'),assert.AssertionError);
});

test("audit, protocol, digest and projection code cannot call the IO adapters",()=>{
  for(const path of ["rust/src/audit/source.rs","rust/src/protocol/parse.rs","rust/src/digest.rs","rust/src/projections/statutes.rs"]) {
    for(const code of [
      "use std::{collections::{BTreeSet, HashMap}, fs as disk};",
      "use crate::{digest::digest, port};",
      "use super::super::{text, review::Materials};",
      "crate::projections::run(data, true);",
      "super::kernel().output();"
    ]) assert.throws(()=>checkRustBoundary(path, code),assert.AssertionError);
    checkRustBoundary(path,"use crate::{digest::digest, text};");
  }
  assert.throws(()=>checkRustBoundary("rust/src/audit/links.rs","use crate::protocol::Model;"),assert.AssertionError);
  assert.throws(()=>checkRustBoundary("rust/src/protocol.rs","use super::audit::Registry;"),assert.AssertionError);
  for(const code of ['r["validityUses"]','r.get("judgmentLinks")','ir["positionViews"]']) {
    assert.throws(()=>checkRustBoundary("rust/src/projections/statutes.rs",code),assert.AssertionError);
    assert.throws(()=>checkRustBoundary("rust/src/review.rs",code),assert.AssertionError);
  }
  checkRustBoundary("rust/src/projections/statutes.rs","use crate::audit::Rule;");
});
