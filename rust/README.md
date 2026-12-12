# Rust adapters

`lexctl` runs at the checkout root. `main.rs` composes Lean subprocesses, file access and the isolated interpretation adapter. The pinned dependency graph is in `Cargo.lock`.

- `eval` forwards JSONL to the Lean executable. `eval --explore` applies proposals only to unspecified slots and compares rule outcomes with a separate strict run.
- `check` loads the Lean export and source records, checks authorization and overrides, verifies hashes, compares the reviewed expression pointers and checks deterministic reports and TLA+ files. `sync` writes the same projections after validation.
- `audit.rs` operates on values. `projections.rs` owns filesystem effects. `protocol.rs` evaluates a finite protocol definition by breadth-first search and emits TLC inputs. Keep statutory decisions in Lean.
- `port-law` creates a source template, vector file and Lean module. `--lock-all` updates record digests only. Verify and update Lean anchors separately.

Build with `npm run build` first. Rust mutation tests use the compiled Lean export. Run `cargo test --locked --manifest-path rust/Cargo.toml` or `npm test`.

Transition audits display the producer, participants, object, jurisdiction, act, event, delay and observed state. Lean verifies the authorization and executes the change of state.

The audit lists each grouped allocation rule’s identity, shared membership, input sum and consistency keys. Group formation and all amount decisions remain in Lean.

Roster rows pass through to Lean. The audit renders class filters, uniqueness constraints and fractional weights.

The CLI forwards optional quantity units to Lean. The statute scaffolder accepts `literalOnly` for explicitly restricted interpretation.

`node scripts/run.mjs compare`는 별도 JSONL 스트림을 Lean의 논증 비교기에 전달한다. 등록 법령이나 해석 제안을 불러오지 않는다. [요청 형식](../docs/semantics/justification.md)을 참조한다.
