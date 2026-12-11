/**
 * Port: External Formal Prover Adapter (Lean 4 / TLA+ TLC)
 */

export interface ExternalProverResult {
  readonly tool: "lean4" | "tlc";
  readonly available: boolean;
  readonly passed: boolean;
  readonly summary: string;
}

export interface ExternalProverPort {
  runLeanBuild(): ExternalProverResult;
  runTlcCheck?(tlaRelativePath: string, cfgRelativePath: string): ExternalProverResult;
}
