import {test} from "node:test";
import assert from "node:assert/strict";
import {execFileSync, spawnSync} from "node:child_process";

const suffix = process.platform === "win32" ? ".exe" : "";
const lean = "lean/.lake/build/bin/lexkernel" + suffix;
const rust = "rust/target/debug/lexctl" + suffix;
function lines(program, args, rows) {
  return execFileSync(program, args, {
    input:rows.join("\n")+"\n", encoding:"utf8", maxBuffer:32*1024*1024
  }).trim().split(/\r?\n/).map(line => JSON.parse(line));
}

const duplicates = [
  '{"normReview":{"sourceId":"x","sourceId":"y"}}',
  '{"normReview":{},"norm\\u0052eview":{}}',
  '{"joint":[{"grounding":{"bindings":[{"id":"x","\\u0069d":"x"}]}}]}',
  '{"facts":{"a":1,"b":2,"\\u0061":{"nested":true}}}',
  '{"x":[{"\\\\":0,"\\u005c":1}]}',
  '{"가":1,"\\uac00":2}',
  '{"😀":null,"\\uD83D\\uDE00":false}',
  '{"facts":{"$serde_json::private::Number":"42","\\u0024serde_json::private::Number":0}}',
  '{"x":[{"$serde_json::private::RawValue":{},"$serde_json::private::Raw\\u0056alue":{}}]}',
];
const valid = '{"timeline":{"asOf":"2026-06-01"},"facts":' +
  '{"prefix:quote\\\"":"slash\\\\:quoted\\\":","timeline":true,"\\\\u0061":1,"a":2,' +
  '"\\ud83d\\ude00":3,"\\ud83d\\ude03":4}}';

for (const [program,args] of [[lean,[]],[lean,["--fixture"]],[rust,["eval"]],[rust,["eval","--explore"]]]) {
  test(program+" "+args.join(" ")+" rejects colliding keys and keeps the next line intact", () => {
    const [reserved] = lines(program,args,['{"timeline":{"asOf":"2026-06-01"},"facts":{"asOf":true}}']);
    assert.match(reserved.error,/asOf is reserved/);
    const rows = lines(program,args,[...duplicates,'{"bad":"\\uD800"}','{"bad":"\\uDC00"}',valid]);
    assert.equal(rows.length,duplicates.length+3);
    for (const row of rows.slice(0,duplicates.length)) assert.match(row.error,/duplicate JSON field/);
    assert.ok(rows.at(-3).error);
    assert.ok(rows.at(-2).error);
    assert.equal(rows.at(-1).error,undefined);
    assert.ok(rows.at(-1).rules);
  });
}
test("object names and field order cannot change JSONL interpretation", () => {
  const prefix = '{"timeline":{"asOf":"2026-06-01"},"facts":{';
  const requests = [
    '"$serde_json::private::Number":true,"other":1',
    '"other":1,"$serde_json::private::Number":true',
    '"\\u0024serde_json::private::Number":"42"',
    '"$serde_json::private::RawValue":"{\\"hidden\\":true}"',
    '"$serde_json::private::Number":-1234567890123456789012345678901234567890',
  ].map(fields => prefix+fields+'}}');
  for (const [program,args] of [[lean,[]],[rust,["eval"]]]) {
    const results = lines(program,args,requests);
    assert.equal(results.length,requests.length);
    for (const row of results) assert.ok(row.rules,row.error);
    assert.deepEqual(results[0],results[1]);
  }
});

test("both JSONL decoders admit 127 containers and reject deeper lines before evaluation", () => {
  const nested = depth => '{"unused":'+'['.repeat(depth-1)+'"{[\\\"["'+']'.repeat(depth-1)+'}';
  for (const [program,args] of [[lean,[]],[rust,["eval"]]]) {
    const [allowed,deep,next] = lines(program,args,[nested(127),nested(128),valid]);
    assert.match(allowed.error,/unsupported case field/);
    assert.equal(deep.error,"JSON nesting limit exceeded");
    assert.ok(next.rules);
  }
});

test("argument networks reject duplicates before checking their schema", () => {
  for (const [program,args] of [[lean,["--arguments"]],[rust,["compare"]]]) {
    for (const row of lines(program,args,duplicates)) assert.match(row.error,/duplicate JSON field/);
  }
});
test("review sheets reject overwritten decisions", () => {
  const checked = spawnSync(rust,["review","RULE-CIVIL-5-2","--check"],{
    encoding:"utf8",input:'{"annotation":{"decision":"needsChanges","decision":"consistent"}}'
  });
  assert.notEqual(checked.status,0);
  assert.match(checked.stderr,/duplicate JSON field/);
});
