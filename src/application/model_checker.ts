/**
 * Application Service: Explicit-State BFS Temporal Model Checker (Gate 4)
 * Pure Application Layer: ZERO I/O.
 */

import type {
  InvariantViolation,
  ModelCheckResult,
  ProtocolModel,
  TraceStep,
} from "../domain/index.ts";

export function runModelCheck<S>(model: ProtocolModel<S>): ModelCheckResult<S> {
  const maxStates = model.maxStates ?? 50_000;
  const visited = new Set<string>();
  const queue: Array<{ state: S; trace: TraceStep<S>[] }> = [];
  const violations: InvariantViolation<S>[] = [];
  const violatedNames = new Set<string>();
  const deadlocksFound: TraceStep<S>[][] = [];
  let transitionsExplored = 0;

  for (const init of model.initialStates) {
    const key = model.serializeState(init);
    if (!visited.has(key)) {
      visited.add(key);
      queue.push({
        state: init,
        trace: [{ step: 0, action: "Init", state: init }],
      });
    }
  }

  let head = 0;
  while (head < queue.length && visited.size <= maxStates) {
    const current = queue[head++]!;

    for (const inv of model.invariants) {
      if (!violatedNames.has(inv.name) && !inv.check(current.state)) {
        violatedNames.add(inv.name);
        violations.push({
          invariantName: inv.name,
          description: inv.description,
          trace: current.trace,
        });
      }
    }

    const outgoing = model.nextTransitions(current.state);
    if (outgoing.length === 0 && !model.isTerminal(current.state)) {
      deadlocksFound.push(current.trace);
      continue;
    }

    for (const tr of outgoing) {
      transitionsExplored++;
      const nextKey = model.serializeState(tr.nextState);
      if (!visited.has(nextKey)) {
        visited.add(nextKey);
        queue.push({
          state: tr.nextState,
          trace: [
            ...current.trace,
            {
              step: current.trace.length,
              action: tr.action,
              state: tr.nextState,
            },
          ],
        });
      }
    }
  }

  return {
    protocolName: model.name,
    statesExplored: visited.size,
    transitionsExplored,
    deadlocksFound,
    violations,
    passed: violations.length === 0 && deadlocksFound.length === 0,
  };
}

export function checkProtocolExpectation<S>(
  model: ProtocolModel<S>,
  result: ModelCheckResult<S>,
): { matchedExpectation: boolean; summary: string } {
  if (result.deadlocksFound.length > 0) {
    return {
      matchedExpectation: false,
      summary: `${model.name}: 의도되지 않은 Deadlock ${result.deadlocksFound.length}건 발견`,
    };
  }
  if (model.expectedOutcome === "MUST_PASS") {
    return {
      matchedExpectation: result.passed,
      summary: result.passed
        ? `${model.name}: 0 위반 증명 (${result.statesExplored}상태)`
        : `${model.name}: 불변식 위반 발생 (${result.violations.map((v) => v.invariantName).join(", ")})`,
    };
  }
  const target = model.expectedViolatedInvariant;
  const hit = result.violations.find((v) => !target || v.invariantName === target);
  return {
    matchedExpectation: Boolean(hit),
    summary: hit
      ? `${model.name}: 기대된 성문법 경합 반례(${hit.invariantName}) 검출 (${hit.trace.length - 1}단계)`
      : `${model.name}: 기대된 반례(${target ?? "any"})가 검출되지 않음`,
  };
}
