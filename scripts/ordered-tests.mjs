import { run } from "node:test";
import { spec } from "node:test/reporters";
import { pipeline } from "node:stream/promises";

// Give Node the planned file order, including when running a single CI group.
const files = process.argv.slice(2);
if (!files.length || new Set(files).size !== files.length) throw Error("invalid test inventory");
const stream = run({files, concurrency:true, isolation:"process"});
let summary;
stream.on("test:summary", data => {
  if (!data.success) process.exitCode = 1;
  if (data.file === undefined) summary = data;
});
await pipeline(stream, new spec(), process.stdout, {end:false});
if (!summary?.success || !(summary.counts.tests > 0)) process.exitCode = 1;
