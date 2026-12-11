/**
 * Domain Temporal Protocol Types & Declarative `TemporalProtocolIR`
 * (Single Source of Truth for BOTH Built-in Explicit-State BFS and TLA+ TLC Codegen).
 * Pure module: ZERO I/O.
 */

export interface Transition<S> {
  readonly action: string;
  readonly nextState: S;
}

export interface InvariantSpec<S> {
  readonly name: string;
  readonly description: string;
  readonly check: (state: S) => boolean;
}

export interface ProtocolModel<S> {
  readonly name: string;
  readonly description: string;
  readonly sourceRuleIds: ReadonlyArray<string>;
  readonly expectedOutcome: "MUST_PASS" | "MUST_VIOLATE_INVARIANT";
  readonly expectedViolatedInvariant?: string;
  readonly initialStates: ReadonlyArray<S>;
  readonly serializeState: (state: S) => string;
  readonly isTerminal: (state: S) => boolean;
  readonly nextTransitions: (state: S) => ReadonlyArray<Transition<S>>;
  readonly invariants: ReadonlyArray<InvariantSpec<S>>;
  readonly maxStates?: number;
}

export interface TraceStep<S> {
  readonly step: number;
  readonly action: string;
  readonly state: S;
}

export interface InvariantViolation<S> {
  readonly invariantName: string;
  readonly description: string;
  readonly trace: ReadonlyArray<TraceStep<S>>;
}

export interface ModelCheckResult<S> {
  readonly protocolName: string;
  readonly statesExplored: number;
  readonly transitionsExplored: number;
  readonly deadlocksFound: ReadonlyArray<ReadonlyArray<TraceStep<S>>>;
  readonly violations: ReadonlyArray<InvariantViolation<S>>;
  readonly passed: boolean;
}

// ---------------------------------------------------------------------------
// v0.3 Declarative TemporalProtocolIR (SSOT -> TS BFS + TLA+ Codegen)
// ---------------------------------------------------------------------------

export type ProtocolValue = number | boolean | string;
export type ProtocolState = Readonly<Record<string, ProtocolValue>>;

export type StateVarSpec =
  | {
      readonly name: string;
      readonly kind: "intRange";
      readonly min: number;
      readonly max: number;
      readonly initial: number;
      readonly comment?: string;
    }
  | {
      readonly name: string;
      readonly kind: "bool";
      readonly initial: boolean;
      readonly comment?: string;
    }
  | {
      readonly name: string;
      readonly kind: "enum";
      readonly values: ReadonlyArray<string>;
      readonly initial: string;
      readonly comment?: string;
    };

export type ProtocolComparator = "=" | "#" | "<" | "<=" | ">" | ">=";

export type ProtocolExpr =
  | { readonly op: "const"; readonly value: ProtocolValue }
  | { readonly op: "var"; readonly name: string }
  | { readonly op: "add"; readonly left: ProtocolExpr; readonly right: ProtocolExpr }
  | { readonly op: "sub"; readonly left: ProtocolExpr; readonly right: ProtocolExpr }
  | {
      readonly op: "cmp";
      readonly comparator: ProtocolComparator;
      readonly left: ProtocolExpr;
      readonly right: ProtocolExpr;
    }
  | { readonly op: "not"; readonly arg: ProtocolExpr }
  | { readonly op: "and"; readonly args: ReadonlyArray<ProtocolExpr> }
  | { readonly op: "or"; readonly args: ReadonlyArray<ProtocolExpr> }
  | {
      readonly op: "if";
      readonly cond: ProtocolExpr;
      readonly thenExpr: ProtocolExpr;
      readonly elseExpr: ProtocolExpr;
    };

export interface DeclarativeTransition {
  /** Valid TLA+ action identifier (e.g. `TenantMoveInAndRegister`) */
  readonly name: string;
  readonly comment?: string;
  readonly guard: ProtocolExpr;
  /** Next-state assignments; omitted state variables remain UNCHANGED */
  readonly updates: Readonly<Record<string, ProtocolExpr>>;
}

export interface DeclarativeInvariant {
  /** Valid TLA+ invariant identifier (e.g. `NoJeonseFraudRace`) */
  readonly name: string;
  readonly description: string;
  readonly expr: ProtocolExpr;
}

export interface TemporalProtocolIR {
  /** Valid TLA+ module name (e.g. `HousingLeaseProtocol`) */
  readonly moduleName: string;
  readonly description: string;
  readonly sourceRuleIds: ReadonlyArray<string>;
  readonly expectedOutcome: "MUST_PASS" | "MUST_VIOLATE_INVARIANT";
  readonly expectedViolatedInvariant?: string;
  readonly variables: ReadonlyArray<StateVarSpec>;
  readonly terminalCondition: ProtocolExpr;
  readonly transitions: ReadonlyArray<DeclarativeTransition>;
  readonly invariants: ReadonlyArray<DeclarativeInvariant>;
  readonly maxStates?: number;
}

export function evalProtocolExpr(expr: ProtocolExpr, state: ProtocolState): ProtocolValue {
  switch (expr.op) {
    case "const":
      return expr.value;
    case "var": {
      const val = state[expr.name];
      if (val === undefined) {
        throw new Error(`Protocol variable '${expr.name}' is undefined in state`);
      }
      return val;
    }
    case "add":
      return Number(evalProtocolExpr(expr.left, state)) + Number(evalProtocolExpr(expr.right, state));
    case "sub":
      return Number(evalProtocolExpr(expr.left, state)) - Number(evalProtocolExpr(expr.right, state));
    case "cmp": {
      const l = evalProtocolExpr(expr.left, state);
      const r = evalProtocolExpr(expr.right, state);
      switch (expr.comparator) {
        case "=":
          return l === r;
        case "#":
          return l !== r;
        case "<":
          return l < r;
        case "<=":
          return l <= r;
        case ">":
          return l > r;
        case ">=":
          return l >= r;
      }
    }
    case "not":
      return !Boolean(evalProtocolExpr(expr.arg, state));
    case "and":
      return expr.args.every((a) => Boolean(evalProtocolExpr(a, state)));
    case "or":
      return expr.args.some((a) => Boolean(evalProtocolExpr(a, state)));
    case "if":
      return Boolean(evalProtocolExpr(expr.cond, state))
        ? evalProtocolExpr(expr.thenExpr, state)
        : evalProtocolExpr(expr.elseExpr, state);
  }
}

/**
 * Compiles a declarative `TemporalProtocolIR` into an executable `ProtocolModel<ProtocolState>`
 * for the built-in BFS model checker, ensuring 0% drift with the TLA+ projector.
 */
export function compileProtocolIRToModel(ir: TemporalProtocolIR): ProtocolModel<ProtocolState> {
  const varNames = ir.variables.map((v) => v.name);
  const initialState: Record<string, ProtocolValue> = {};
  for (const v of ir.variables) {
    initialState[v.name] = v.initial;
  }

  return {
    name: ir.moduleName,
    description: ir.description,
    sourceRuleIds: ir.sourceRuleIds,
    expectedOutcome: ir.expectedOutcome,
    expectedViolatedInvariant: ir.expectedViolatedInvariant,
    initialStates: [Object.freeze(initialState)],
    serializeState: (s) => varNames.map((n) => `${n}=${String(s[n])}`).join("|"),
    isTerminal: (s) => Boolean(evalProtocolExpr(ir.terminalCondition, s)),
    nextTransitions: (s) => {
      const out: Transition<ProtocolState>[] = [];
      for (const tr of ir.transitions) {
        if (!Boolean(evalProtocolExpr(tr.guard, s))) continue;
        const next: Record<string, ProtocolValue> = { ...s };
        for (const [k, expr] of Object.entries(tr.updates)) {
          next[k] = evalProtocolExpr(expr, s);
        }
        out.push({ action: tr.name, nextState: Object.freeze(next) });
      }
      return out;
    },
    invariants: ir.invariants.map((inv) => ({
      name: inv.name,
      description: inv.description,
      check: (s) => Boolean(evalProtocolExpr(inv.expr, s)),
    })),
    maxStates: ir.maxStates,
  };
}
