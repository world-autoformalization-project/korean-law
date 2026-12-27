import { nativeSuite, scenarioFiles, testPlan } from "./verification.mjs";
import { replay } from "./authority-replay.mjs";
import { spawnSync } from "node:child_process";
import { existsSync, readdirSync, readFileSync, writeFileSync, mkdtempSync, copyFileSync, rmSync } from "node:fs";
import { join, resolve, delimiter } from "node:path";
import { tmpdir } from "node:os";

const win = process.platform === "win32";
const local = resolve(".git/lex-tools");
const env = { ...process.env };
if (win && existsSync(join(local, "rust/bin/cargo.exe"))) {
  // process.env is case insensitive on Windows. Its spread copy is not.
  const pathKey = Object.keys(env).find(key => key.toUpperCase() === "PATH") ?? "Path";
  const lean = readFileSync("lean/lean-toolchain", "utf8").trim().split(":v").at(-1);
  const bins = [`lean-${lean}-windows/bin`, "rust/bin", "java/bin"].map(p => join(local,p));
  env[pathKey] = [...bins, env[pathKey]].filter(Boolean).join(delimiter);
  env.CARGO_HOME = join(local, "cargo");
  env.CARGO_TARGET_X86_64_PC_WINDOWS_GNU_LINKER = "rust-lld.exe";
}

function run(cmd, args, opts = {}) {
  const result = spawnSync(cmd, args, {env, stdio:"inherit", ...opts});
  if (result.error) throw result.error;
  if (result.status !== 0) process.exit(result.status || 1);
}

function tlc() {
  const dir = "tla/generated";
  const protocols = JSON.parse(readFileSync("tla/protocols.json"));
  const jar = resolve(process.env.TLA_JAR || "tla2tools.jar");
  if (!existsSync(jar)) throw Error("Set TLA_JAR or install tla2tools.jar in the checkout root");
  const models = readdirSync(dir).filter(p => p.endsWith(".tla")).map(p => p.slice(0,-4));
  for (const p of protocols) if (!models.includes(p.moduleName)) throw Error("missing model " + p.moduleName);
  function check(folder, name, violation, config) {
    const cwd = mkdtempSync(join(tmpdir(), "lex-tlc-"));
    try {
      copyFileSync(join(folder,name+".tla"),join(cwd,name+".tla"));
      writeFileSync(join(cwd,name+".cfg"),config ?? readFileSync(join(folder,name+".cfg")));
      const r = spawnSync("java",["-XX:+UseParallelGC","-cp",jar,"tlc2.TLC","-workers","1","-config",name+".cfg",name+".tla"],{env,cwd,encoding:"utf8"});
      if (r.error) throw r.error;
      const log = r.stdout+r.stderr;
      const ok = violation ? r.status === 12 && log.includes("Invariant "+violation+" is violated")
        : r.status === 0 && log.includes("No error has been found");
      if (!ok) throw Error(name+" exit "+r.status+"\n"+log);
      if (name.endsWith("Norms")) {
        const source = readFileSync(join(folder, name + ".tla"), "utf8");
        function members(id) {
          const line = source.split(/\r?\n/).find(s => s.startsWith(id + " == {"));
          if (!line || !line.endsWith("}")) throw Error(name + " missing " + id);
          return JSON.parse("[" + line.slice(line.indexOf("{") + 1, -1) + "]");
        }
        const rules = members("Rules"), interacting = members("InteractingRules");
        const expected = (1n << BigInt(interacting.length)) + BigInt(rules.length - interacting.length);
        const count = log.match(/([\d,]+) distinct states found/);
        if (!rules.length || !count || BigInt(count[1].replaceAll(",", "")) !== expected)
          throw Error(name + " incomplete rule coverage, expected " + expected + " states");
      }
      console.log(name, violation || "OK", log.match(/\d+ distinct states found/)?.[0] ?? "");
    } finally { rmSync(cwd,{recursive:true,force:true}); }
  }
  for (const name of models) {
    const p = protocols.find(p => p.moduleName === name);
    check(dir, name, p?.expectedOutcome === "MUST_VIOLATE_INVARIANT" && p.expectedViolatedInvariant);
  }
  // Every safety property in the independent experiment must also detect
  // its own deliberately faulty transition. Only temporary configs change.
  const research = "tla/research";
  const name = "InstitutionalAuthority";
  const config = readFileSync(join(research,name+".cfg"),"utf8");
  check(research, name, false, config);
  const faults = [...config.matchAll(/^INVARIANT (\w+)\r?$/gm)].map(m => m[1]).filter(p => p !== "TypeOK");
  if (new Set(faults).size !== 8) throw Error("incomplete institutional mutation suite");
  for (const property of faults) {
    check(research, name, property, config.replace('Fault = "None"', `Fault = "${property}"`));
  }
  replay(env, jar, faults);
}

const [mode,...args] = process.argv.slice(2);
const ctrl = resolve("rust/target/debug/lexctl"+(win?".exe":""));
// The CLI and the integration tests both launch the checkout's debug binary.
const manifest = ["--locked","--manifest-path","rust/Cargo.toml","--target-dir",resolve("rust/target")];
const build = (...targets) => {
  run("lake",["build",...targets],{cwd:"lean",stdio:["ignore",2,2]});
  run("cargo",["build",...manifest],{stdio:["ignore",2,2]});
};
// The executable imports the production closure rooted at Main. Only the
// default Lake build includes the independent proof and regression library.
const buildEngines = () => build("lexkernel");
const buildSuite = () => {
  const native = nativeSuite(args);
  if (native) buildEngines();
  else build();
  return native;
};
const inventory = () => testPlan(readdirSync("tests"));
const runFiles = (files, ordered = false) => run(process.execPath, [
  ordered ? "scripts/ordered-tests.mjs" : "--test", ...files.map(file => join("tests",file))
]);

switch (mode) {
  case "port-law": run("cargo",["build",...manifest]); run(ctrl,[mode,...args]); break;
  case "arch":
    buildSuite();
    runFiles(inventory().architecture);
    break;
  case "build": build(); break;
  case "review": case "sync": case "compare": case "check": build(); run(ctrl,[mode,...args]); break;
  case "enact": case "eval": buildEngines(); run(ctrl,[mode,...args]); break;
  case "tlc": tlc(); break;
  case "test-suites":
    console.log(JSON.stringify(inventory().workers.map(w => w.id)));
    break;
  case "test": {
    const plan = inventory();
    if (args.length === 2 && args[0] === "--scenario-suite") {
      runFiles(scenarioFiles(plan,args[1]), true);
      break;
    }
    const native = buildSuite();
    run("cargo",["test",...manifest]);
    runFiles(native ? plan.native : plan.all, !native);
    break;
  }
  case "harness":
    if (!args.length) build();
    else if (args.length !== 1 || args[0] !== "--prebuilt") throw Error("invalid harness arguments");
    run(ctrl,["check"]);
    runFiles(inventory().harness);
    break;
  default: throw Error("unknown command");
}
