/**
 * Infrastructure Adapter: External Formal Prover Runner (Lean 4 / lake & TLA+ / TLC).
 */

import { spawnSync } from "node:child_process";
import { existsSync } from "node:fs";
import { resolve } from "node:path";
import type { ExternalProverPort, ExternalProverResult } from "../ports/index.ts";

export class CliExternalProverAdapter implements ExternalProverPort {
  private readonly projectRoot: string;

  constructor(projectRoot: string = process.cwd()) {
    this.projectRoot = resolve(projectRoot);
  }

  runLeanBuild(): ExternalProverResult {
    const lakeCheck = spawnSync("lake", ["--version"], { encoding: "utf-8" });
    if (lakeCheck.status !== 0) {
      return {
        tool: "lean4",
        available: false,
        passed: false,
        summary: "로컬에 Lean 4(lake)/TLA+(tlc) 미설치 — GitHub Actions CI(lean4-verify, tla-verify)에서 강제 검증됨",
      };
    }
    const build = spawnSync("lake", ["build"], {
      cwd: resolve(this.projectRoot, "lean"),
      encoding: "utf-8",
    });
    return {
      tool: "lean4",
      available: true,
      passed: build.status === 0,
      summary:
        build.status === 0
          ? "Lean 4 `lake build` 커널 증명 검증 성공"
          : `Lean 4 빌드 실패: ${build.stderr || build.stdout}`,
    };
  }

  runTlcCheck(tlaRelativePath: string, cfgRelativePath: string): ExternalProverResult {
    const jarPath = resolve(this.projectRoot, "tla2tools.jar");
    const javaCheck = spawnSync("java", ["-version"], { encoding: "utf-8" });
    if (javaCheck.status !== 0 || !existsSync(jarPath)) {
      return {
        tool: "tlc",
        available: false,
        passed: false,
        summary: `로컬에 Java 또는 tla2tools.jar 미설치 (${tlaRelativePath}) — CI(tla-verify)에서 검증됨`,
      };
    }
    const run = spawnSync(
      "java",
      [
        "-XX:+UseParallelGC",
        "-cp",
        jarPath,
        "tlc2.TLC",
        "-config",
        resolve(this.projectRoot, cfgRelativePath),
        resolve(this.projectRoot, tlaRelativePath),
      ],
      { cwd: this.projectRoot, encoding: "utf-8" },
    );
    return {
      tool: "tlc",
      available: true,
      passed: run.status === 0,
      summary:
        run.status === 0
          ? `TLA+ TLC 검증 성공 (${tlaRelativePath})`
          : `TLA+ TLC 반례/오류 (${tlaRelativePath}): ${(run.stdout || run.stderr).slice(0, 300)}`,
    };
  }
}
