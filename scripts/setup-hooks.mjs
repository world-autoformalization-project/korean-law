/**
 * Configures Git to use version-controlled hooks in `.githooks/`.
 */

import { execFileSync } from "node:child_process";

execFileSync("git", ["config", "core.hooksPath", ".githooks"], { stdio: "inherit" });
console.log("Git hooks installed: core.hooksPath -> .githooks (pre-commit & commit-msg active).");
