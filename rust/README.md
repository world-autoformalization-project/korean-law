# Rust adapters

`lexctl` runs at the checkout root. `main.rs` composes Lean subprocesses, file access and the isolated interpretation adapter. The pinned dependency graph is in `Cargo.lock`.

- [strict_json.rs](src/strict_json.rs) rejects duplicate field names in evaluation requests and review sheets before interpreting the decoded input. Repeating a field name in separate objects is allowed.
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

## 독립 검토용 비교표

`node scripts/run.mjs review RULE-CIVIL-5-2`는 한 규칙의 원문·해석 선택·역번역·조문 연결과 규칙을 직접 지목한 사례를 JSON으로 출력한다. 별도 파일에 보관하고 `annotation`의 세 필드만 작성한다. `reviewer`에 검토자, `rationale`에 판단 이유, `decision`에 `consistent`, `needsChanges`, `uncertain` 중 하나를 넣는다. 검토 전에는 `pending`이다.

작성한 JSON을 `node scripts/run.mjs review RULE-CIVIL-5-2 --check`의 표준 입력으로 전달한다. 전체 Lean 내보내기, 조문 연결, 등록 검사 벡터가 바뀌면 다른 조문 변경도 포함해 재검토가 필요하다. 검사 시 비교표도 다시 만들어 대조한다. 실행 바이너리나 외부 사실의 동일성까지 보증하지 않는다. 한 규칙을 직접 지목한 사례가 없을 수 있다.

성공은 현재 자료와 검토 형식이 일치한다는 의미다. 검토자 신원과 자격, 법률적 동등성은 확인하지 않는다. 검토 의견은 원문이나 규칙, 보고서의 `humanReview` 상태를 변경하지 않는다.

Transition comparisons include an optional exclusive end event and the IDs of any displaced effects declared by the law.

The comparison records the exercise event used to evaluate historical premises.

The audit renders fixed dates, record-relative dates and day offsets. Lean calculates the calendar comparison.

`enact` forwards JSONL to the [registered plans](../docs/semantics/enactment.md). Lean checks each record before considering any downstream dispute.

법령 원자가 사건의 증명책임 배정을 명시적으로 수용한 경우 역번역에 `fromRecord`를 표시합니다. 배정을 허용할지는 Lean 선언이 정합니다.

The Korean audit renders branch selection from the observation names and canonical stipulation keys exported by Lean. A listed key is a potential trigger. The interface still checks whether callers may supply that judgment.

Lean emits judgmentLinks per occurrence. The graph projects their producer IDs for every edition, including imported rules. External premises have no internal producer. References identify citations. Read the selected judgment paths in an evaluation to see which branches survived.
