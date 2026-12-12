import {execFileSync, spawnSync} from "node:child_process";
import {copyFileSync, readFileSync, writeFileSync, mkdtempSync, rmSync} from "node:fs";
import {tmpdir} from "node:os";
import {join} from "node:path";

const atom = x => {
  if (typeof x === "boolean") return x ? "TRUE" : "FALSE";
  if (typeof x === "string" && /^[a-zA-Z]+$/.test(x)) return JSON.stringify(x);
  throw Error("invalid protocol atom");
};

const tuple = values => "<<" + values.join(",") + ">>";
function state(s) {
  const p = s.publication;
  const publication = p === null ? "NoPublication" :
    `[actor |-> ${atom(p.actor)}, atStage |-> ${atom(p.atStage)}, authorized |-> ${atom(p.authorized)}]`;
  return tuple([atom(s.quorum),atom(s.passed),atom(s.stage),atom(s.acting),publication,atom(s.elapsed),
    atom(s.active)]);
}
const edge = x => `[event |-> ${atom(x.event)}, before |-> ${state(x.before)}, after |-> ${state(x.after)}]`;

export function replay(env, jar, faults) {
  execFileSync("lake",["build","lexrefine"],{env,cwd:"lean",stdio:"inherit"});
  const kernel = "lean/.lake/build/bin/lexrefine" + (process.platform === "win32" ? ".exe" : "");
  const traces = JSON.parse(execFileSync(kernel,[],{env,encoding:"utf8"}));
  if (traces.length !== 18 || traces.flat().length !== 150) throw Error("missing projection cases");
  const expected = traces.flat().length + traces.length;
  const input = tuple(traces.map(t => tuple(t.map(edge))));
  const name = "AuthorityReplay";
  const root = "tla/research/";
  const module = readFileSync(root + name + ".tla.in","utf8").replace("@TRACES@",input);
  const config = readFileSync(root + name + ".cfg","utf8");
  for (const fault of ["None",...faults]) {
    const cwd = mkdtempSync(join(tmpdir(),"lex-refinement-"));
    try {
      const law = "InstitutionalAuthority.tla";
      copyFileSync(root + law,join(cwd,law));
      writeFileSync(join(cwd,name+".tla"),module);
      writeFileSync(join(cwd,name+".cfg"),config.replace('"None"',JSON.stringify(fault)));
      const r = spawnSync("java",["-XX:+UseParallelGC","-cp",jar,"tlc2.TLC","-workers","1",
        "-config",name+".cfg",name+".tla"],{env,cwd,encoding:"utf8"});
      if (r.error) throw r.error;
      const log = r.stdout+r.stderr;
      const ok = fault === "None" ? r.status === 0 && log.includes("No error has been found") &&
        Number(log.match(/(\d+) distinct states found/)?.[1]) === expected
        : r.status === 13 && log.includes("Action property Refinement is violated");
      if (!ok) throw Error(name+" "+fault+" exit "+r.status+"\n"+log);
      console.log(name,fault,"OK",log.match(/\d+ distinct states found/)?.[0] ?? "");
    } finally { rmSync(cwd,{recursive:true,force:true}); }
  }
}
