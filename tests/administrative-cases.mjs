import assert from "node:assert/strict";
import { execFileSync } from "node:child_process";
import { readFileSync } from "node:fs";

const exe = "lean/.lake/build/bin/lexkernel" + (process.platform === "win32" ? ".exe" : "");
export const samples = JSON.parse(readFileSync("tests/vectors/administrative_litigation_act.json"));
export const yes = { kind: "proved", std: "highProbability" };
export const no = { ...yes, kind: "disproved" };
export const cause = samples.find(x=>x.vectorId==="AL_8_CURE").request.slotInputs["CIVPROC-173-UNAVOIDABLE"];
export const domestic = {kind:"assessment",value:false,basis:"행정소송법 제5조",
  reason:"해당 소송행위의 보완은 국내에서 이루어지는 것으로 보았다."};
export const atFault = {...cause,value:false,reason:"가정한 장애는 당사자에게 책임을 돌릴 수 있다."};
export const referral = {kind:"assessment",value:true,basis:"행정소송법 제8조 제2항",
  reason:"이 제3자 재심청구의 추후보완을 제한하는 별도의 특별규정이 없다고 보았다."};
export const rejected = {kind:"assessment",value:false,basis:"행정소송법 제8조 제2항",
  reason:"이 사건에서는 특별규정이 민사소송법 제173조의 준용을 배제한다고 가정했다."};

const legal = (value, basis, subject) => ({kind:"assessment",value,basis,
  reason:subject+(value?"에 해당한다고 가정한다.":"에 해당하지 않는다고 가정한다.")});
export const related = value => legal(value,"행정소송법 제30조","이 사건 관계행정청");
export const foreign = value => legal(value,"행정소송법 제5조","이 제3자의 국외 재심청구");

export function evaluate(name, { facts, events, slots, asOf, grounding, evidenceFrom } = {}) {
  const original = samples.find(x => x.vectorId === "AL_" + name).request;
  const request = { grounding,
    facts: { ...original.facts, ...facts }, slotInputs: { ...original.slotInputs, ...slots },
    timeline: { asOf: asOf ?? original.timeline.asOf, events: { ...original.timeline.events, ...events },evidenceFrom }
  };
  const out = JSON.parse(execFileSync(exe, [], { input: JSON.stringify(request) + "\n", maxBuffer: 8e6 }));
  assert.equal(out.error, undefined);
  const rule = id => out.rules["RULE-" + id];
  const state = id => rule(id).epistemic;
  const debts = out.obligations.filter(d => d.rule === "RULE-AL-30-2-DUTY");
  const binding = out.judgments.find(j => j.key.args[0] === "administrative_binding_on_agency");
  return { rule, state, debts, gaps: out.coverageGaps, supportGaps:out.supportGaps, binding };
}
