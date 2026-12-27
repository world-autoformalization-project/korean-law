// Relative scheduling hints from full test logs. Unknown files start at one.
// These numbers affect placement only and never determine membership.
const weights = new Map([
  ["relational-refinement.test.mjs", 8],
  ["slot-analysis.test.mjs", 6],
  ["constitutional-review.test.mjs", 5],
  ["civil-cancellation.test.mjs", 4],
  ["relations.test.mjs", 4],
  ["constitutional-institutions.test.mjs", 4],
  ["administrative-prior-review.test.mjs", 3],
  ["civil-procedure.test.mjs", 3],
  ["constitutional-legislation.test.mjs", 3],
  ["constitutional-office-suspension.test.mjs", 3],
  ["interpretation.test.mjs", 3]
]);
const weight = file => weights.get(file) ?? 1;
const heavierFirst = (a, b) => weight(b) - weight(a);

// The local run and the CI matrix take their file inventory from one place.
// A new scenario belongs to a worker as soon as it is discovered.
export function testPlan(entries) {
  const all = entries.filter(name => name.endsWith(".test.mjs")).sort();
  const architecture = ["architecture.test.mjs"];
  const native = ["cli.test.mjs", "verification-plan.test.mjs"];
  const harness = ["adversarial-semantics.test.mjs", "kernel.test.mjs"];
  const fixed = new Set([...architecture, ...native, ...harness]);
  const other = all.filter(name => !fixed.has(name));
  const workers = Array.from({length: Math.min(4, other.length)}, (_, i) => ({
    id: "suite-" + (i + 1), files: []
  }));
  if (!workers.length) throw Error("no scenario files");
  const loads = workers.map(() => 0);
  for (const file of other.sort(heavierFirst)) {
    const index = loads.indexOf(Math.min(...loads));
    workers[index].files.push(file);
    loads[index] += weight(file);
  }

  // Require equality as multisets too. A missing fixed suite, a repeated
  // assignment or a silently unassigned file must fail before dispatch.
  const assigned = [...architecture,...native,...harness,...workers.flatMap(w => w.files)].sort();
  if (new Set(all).size !== all.length || all.length !== assigned.length ||
      all.some((file,i) => file !== assigned[i])) throw Error("invalid test partition");
  return {all: all.sort(heavierFirst), architecture, native, harness, workers};
}

export function scenarioFiles(plan, id) {
  const suite = plan.workers.find(worker => worker.id === id);
  if (!suite?.files.length) throw Error("unknown or empty scenario suite");
  return suite.files;
}

export function nativeSuite(args) {
  if (!args.length) return false;
  if (args.length === 1 && args[0] === "--native-suite") return true;
  throw Error("invalid test suite arguments");
}
