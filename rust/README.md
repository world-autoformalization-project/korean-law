# Rust adapters

The audit checks the compatibility fields against the first eligible item in the full conclusion list. A pending validity tag binds one nonempty JSON string.

`lexctl` runs at the checkout root. `main.rs` composes Lean subprocesses, file access and the isolated interpretation adapter. The pinned dependency graph is in `Cargo.lock`.

- [strict_json.rs](src/strict_json.rs) checks evaluation requests, repository records, review sheets and Lean responses. It detects duplicate names after unescaping within each object. Object keys such as `$serde_json::private::Number` remain ordinary names even in first position. The decoder doubles the first dollar in every dollar-prefixed key and removes it after decoding. This preserves distinct keys and arbitrary-precision numbers. The shared JSON limit counts at most 127 nested containers including the root.
- `eval` forwards JSONL to the Lean executable. The [Lean decoder](../lean/LexKernel/Ports/Evaluation.lean) validates record scope and evidence channels before the adapter considers proposals. `eval --explore` applies proposals only to unspecified slots and compares rule outcomes with a separate strict run.
- `check` loads the Lean export and source records, checks delegation and override references and tags, verifies hashes, compares the reviewed expression pointers and checks deterministic reports and TLA+ files. Lean validates authority for delegation and overrides before both evaluation and export. `sync` writes the same projections after validation.
- `audit.rs` operates on values. `projections.rs` owns filesystem effects. `protocol.rs` evaluates a finite protocol definition by breadth-first search and emits TLC inputs. Keep statutory decisions in Lean.
- `port-law` creates a source template, vector file and Lean module. `--lock-all` updates record digests only. Verify and update Lean anchors separately.

Build with `npm run build` first. Rust mutation tests use the compiled Lean export. Run `cargo test --locked --manifest-path rust/Cargo.toml` or `npm test`.

## Audit flow

1. [main.rs](src/main.rs) parses the Lean export once. [audit::validate](src/audit/registry.rs) checks the module and rule identities, builds indices and returns a `Registry` borrowing that exact export. Its constructors are private. Both review and projection commands require this checked value.
2. [judgments](src/audit/judgments.rs) checks each conclusion and its compatibility fields. [occurrences](src/audit/occurrences.rs) decodes `judgmentLinks` and `validityUses` once per rule. [links](src/audit/links.rs) verifies every site against the expression tree, position classes, allowed premises and declared producers. Graphs use the checked declarations. Repeated sites share a graph neighbor but remain separate in a comparison.
3. [expression](src/audit/expression.rs) checks expression references throughout the module, including nested outputs. [references](src/audit/references.rs) checks declarations and cross-rule targets. [obligations](src/audit/obligations.rs) checks payment paths and displays their terms. Lean determines which grounds apply and computes the amounts.
4. [review::Materials](src/review.rs) reads the source records, trace file and examples. [source](src/audit/source.rs) verifies hashes, edition bindings, trace targets and table dates. [comparison](src/audit/comparison.rs) uses these records and the checked rule views to build both the standalone review and the module report. The review fingerprint covers Rust sources, so implementation changes require fresh review sheets even when the displayed terms are unchanged.
5. [projections/statutes.rs](src/projections/statutes.rs) builds graphs and conflict models in memory. [projections.rs](src/projections.rs) checks the inventory and compares or writes the files. Source intake, the audit and review fingerprints share [digest.rs](src/digest.rs) for text normalization and SHA-256.

The audit, digest, protocol and statute projection modules do no filesystem or process I/O. [Architecture tests](../tests/architecture.test.mjs) guard their import boundaries and reject independent reads of judgment links by review and projection code.

Transition audits display the producer, participants, object, jurisdiction, act, event, delay and observed state. Lean verifies the authorization and executes the change of state.

역번역에는 판본 적용 기간 밖의 경로 부재 선언(`closedHistory`), 기존 상태의 종료(`terminatesState`), 판본 종료 후 전이 효과의 처리(`transitionExpiry`)를 표시합니다. 세 필드를 원문 대조 경로로 지정할 수 있습니다. 의무와 전이 모두 존속·종료·미정 중 선언된 처리 방식을 표시합니다.

The [declaration renderer](src/audit/declarations.rs) includes module input constraints, permitted premises, allocation limits and mutual exclusions. Rule comparisons show rank, category, interpretation, parties, references, delegations and adaptations. Candidate conflicts and judgment dependencies are static indices from Lean. A new rule or module field must be classified before the audit can be published.

For an adapted rule, `adaptationContext` identifies the replaced clause and both source declarations. The audit displays each declaration's edition anchor and commitments separately. It checks that the generated path carries the invoking provision's anchor. Use the declarations themselves for source phrase links. Lean determines the permitted interpretations of the generated path.

The audit lists each grouped allocation rule’s identity, shared membership, input sum and consistency keys. Group formation and all amount decisions remain in Lean.

Roster rows pass through to Lean. The audit renders class filters, uniqueness constraints and fractional weights.

The CLI forwards optional quantity units to Lean. The statute scaffolder accepts `literalOnly` for explicitly restricted interpretation.

`node scripts/run.mjs compare`는 별도 JSONL 스트림을 Lean의 논증 비교기에 전달한다. 등록 법령이나 해석 제안을 불러오지 않는다. [요청 형식](../docs/semantics/justification.md)을 참조한다.

## 독립 검토용 비교표

[대기 목록](../reports/review_queue.md)에서 규칙을 선택한다. `node scripts/run.mjs review --queue`는 마지막 의견을 포함한 미결 목록을 JSON으로 출력한다. 다음 명령은 저장소 루트에 새 파일을 만든다. 같은 이름의 파일은 덮어쓰지 않는다.

```sh
node scripts/run.mjs review RULE-CIVIL-5-2 --export RULE-CIVIL-5-2.json
```

한 비교표의 범위는 해당 규칙 한 개와 연결된 대조 항목 전부다. 검토자는 판본·시행일·원문과 요건·예외·효과를 대조하고 해석 선택, 역번역, 조문 연결, 직접 지목한 사례를 확인한다. 직접 지목한 사례가 없는 규칙도 있다. `review/2`의 `annotation`만 채우고 UTF-8(BOM 없음), LF로 저장한다.

| 필드 | 작성 내용 |
|---|---|
| `reviewer` | 등록된 검토자 ID |
| `reviewedOn` | 검토일 YYYY-MM-DD |
| `evidence` | 대조한 공식 판본과 근거 문구·위치 또는 검토 문서의 확인 가능한 참조 |
| `rationale` | 일치 근거, 수정할 내용, 판단을 보류하거나 검토를 철회한 이유 |
| `decision` | `consistent` 승인, `needsChanges` 수정 요청, `uncertain` 판단 보류, `withdrawn` 철회 |

작성한 JSON을 `node scripts/run.mjs review RULE-CIVIL-5-2 --check`의 표준 입력으로 전달하면 현재 비교표와 대조한다. 초안에서는 검토일과 근거를 함께 비워 둘 수 있다. 이 명령은 입력을 저장하거나 서명을 검증하지 않는다. `humanReview`는 이미 저장된 해당 규칙의 상태다.

### 서명과 검증

관리자는 검토자의 신원·자격과 공개키 지문을 독립적으로 확인한 뒤 [신뢰 목록](../reviews/allowed_signers)에 `검토자ID ssh-ed25519 공개키본문` 한 줄을 별도 PR로 등록한다. ID에는 영문자·숫자와 `._@-`만 허용한다. 공개키의 주석은 생략한다. 최초 목록은 비어 있다. 개인키는 저장소 밖에 보관한다. 서명과 테스트에는 `ssh-keygen -Y`를 지원하는 OpenSSH가 필요하다.

검토를 마친 당사자가 직접 자신의 키로 서명한다. 예시의 키 경로는 본인의 키 경로로 바꾼다.

```sh
ssh-keygen -Y sign -f ~/.ssh/reviewer -n lexkernel-review RULE-CIVIL-5-2.json
```

완성한 JSON과 같은 이름에 `.sig`가 붙은 서명 파일을 함께 `reviews/`에 넣는다. `npm run sync-projections`와 `npm run harness`로 검증하고 함께 PR에 제출한다. 규칙 ID마다 한 쌍만 유지하며 재검토·철회는 새로 작성하고 서명한 한 쌍으로 교체한다. 이전 기록은 Git 이력에 남는다. 키를 폐기할 때는 해당 키로 작성된 기록도 함께 제거하고 검토를 다시 요청한다.

검사기는 누락된 서명, 미등록 검토자, 잘못된 서명, 중복 필드와 대상이 없는 파일을 거부한다. 기록이 없으면 `pending`이다. 전체 Lean 내보내기·구현 소스, 원문, 대조표 생성 코드, 연결, 등록 검사 벡터의 지문이 달라지면 다른 규칙의 변경도 포함해 `stale`로 분류한다. 현재 비교표와 일치하고 서명이 유효한 `consistent`만 `approved`로 집계한다. [전체 상태](../reports/harness_report.json)가 승인되려면 모든 규칙이 승인되어야 한다.

서명은 허용된 키가 해당 파일을 서명했음을 확인한다. 신뢰 목록 변경, 이전 서명본 재제출이나 기록 삭제는 PR에서 이력과 대조해야 한다. 도구가 사람의 자격, 실제 검토일, 근거의 타당성이나 법률적 동등성을 판정하지 않는다.

## Other adapter details

Transition comparisons include an optional exclusive end event and the IDs of any displaced effects declared by the law.

The comparison records the exercise event used to evaluate historical premises.

The audit renders fixed dates, record-relative dates and day offsets. Lean calculates the calendar comparison.

`enact` forwards JSONL to the [registered plans](../docs/semantics/enactment.md). Lean checks each record before considering any downstream dispute.

법령 원자가 사건의 증명책임 배정을 명시적으로 수용한 경우 역번역에 `fromRecord`를 표시합니다. 배정을 허용할지는 Lean 선언이 정합니다.

The Korean audit renders branch selection from the observation names and canonical stipulation keys exported by Lean. A listed key is a potential trigger. The interface still checks whether callers may supply that judgment.

Lean emits judgmentLinks per occurrence. The graph projects their producer IDs for every edition, including imported rules. External premises have no internal producer. References identify citations. Read the selected judgment paths in an evaluation to see which branches survived.

검토표를 읽을 때 줄바꿈을 LF로 확인합니다. 대조표 생성·판정 및 서명 검증 코드의 변경도 재검토 사유입니다.

원문 해시 갱신은 대상 파일을 모두 파싱하고 검증한 뒤 쓰기를 시작합니다. 디스크 쓰기 실패 시 여러 파일을 함께 되돌리지는 않습니다. 저장소 JSON과 평가 입출력은 중복 필드를 거부하는 공통 디코더를 사용합니다. 규칙별 검토표와 모듈 보고서는 같은 `RuleComparison`을 사용합니다. 원문 안의 마크다운 제목은 규칙 경계를 결정하지 않습니다. 검토 지문은 `lean/LexKernel`과 `rust/src` 아래의 구현 파일을 하위 모듈까지 수집하며 Rust 의존성 선언과 잠금 파일도 포함합니다.

[판단 인용 감사](src/audit/links.rs)는 Lean이 내보낸 `positionViews`에서 관계의 두 관점을 조회합니다. 원 표현식 순회는 사용 위치·극성·생산자와 등록된 규범 효력 참조의 누락을 검사하는 데만 씁니다. 그래프의 출처는 `judgmentLinks`와 `validityUses`입니다.

[경계 검사](src/tests.rs)는 [합성 법령](../tests/position_views.lean)을 Lake로 내보내 감사와 비교표에 전달합니다. 지위가 결론·합의·반박 대상 중 하나 이상에 등장하면 두 관점을 하나의 관계로 대조합니다. 생산자가 없을 때 합의가 허용되면 `externalPremise`, 반박 대상으로만 등장하면 `unresolvedJudgment`로 표시합니다. 생산자가 있고 합의도 가능한 공개 판단은 그래프에 생산자를 연결하고 비교표에 합의 가능 여부를 표시합니다. 지정 경로의 합의는 허용하지 않습니다.

[유한 프로토콜](src/protocol.rs)에서 `Model::parse`가 모든 분기와 갱신 대상을 검사합니다. 탐색과 TLA+ 생성은 같은 변수 순서와 타입이 정해진 식을 공유합니다. 연산자 해석은 [식 모듈](src/protocol/expr.rs)에 두고, 입력 구조와 이름 검증은 [파서](src/protocol/parse.rs)가 맡습니다.

개별 검토표도 채택한 입력 정책과 기준표를 함께 표시합니다. 각 규칙의 검토문과 공통 선언은 같은 모듈 대조표에서 가져옵니다. 자동 계산한 규범 효력 참조 목록의 정확성은 원 표현식과 대조하며 원문 구절의 직접 연결 대상에서는 제외합니다.

The static rule projection uses `fiction` for a deeming statement and `presumption: "exception"` to identify the declared rebuttal route. The latter requires an exception on the same producer. The adapter preserves that distinction and never synthesizes proof evidence from either label.

`requiredClauses` links each protected conclusion to a unique marker in the precondition. The audit checks those links and identifies the marker in the rendered rule. Lean checks mandatory occurrence and agreement between producers and applies the selected clause to supplemental arguments.
