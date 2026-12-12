# LexKernel

[한국어](README.md) · [Contribution guide](CONTRIBUTING.md) · [Verification scope](docs/semantics/backend-conformance.md)

The Lean 4 registry defines a limited Korean housing lease corpus. It executes typed statutory rules, derives judgments from independent support paths, and exposes evidence, adjudication and procedural closure separately. The Rust CLI connects source records to exported expressions and explores temporal protocols. Optional interpretations live outside the statutory core.

Use Node 24, elan with the pinned Lean toolchain and stable Rust. Run `npm test` and `npm run harness`. The strict suite additionally needs Java 21 and `TLA_JAR` or `tla2tools.jar` in the checkout root. Send one case per line to `node scripts/run.mjs eval`. See [the API](lean/README.md) and [reports](reports/harness_report.json). Source checks and machine proofs cover a model. Human review of legal fidelity remains pending.
