# `src/laws/` — Korean Legal Hierarchy Corpus (Plane 1)

Modular encoding of enacted Republic of Korea statutory provisions, organized strictly by the official Kelsenian hierarchy and codification structure.

## Directory Hierarchy (Enforced by ArchRules 4, 7 & 8)

```text
src/laws/
├── registry.ts                          # Central LawModule registry (all directories MUST register here)
├── constitution/<slug>/                 # Tier 1: 헌법 (rank: "constitution")
├── statutes/<slug>/                     # Tier 2: 법률 (rank: "statute")
│   ├── civil_code/                      #   민법 (일반사법 — 제3편 제2장 제7절 임대차)
│   └── housing_lease/                   #   주택임대차보호법 (민법 특별법 — 제3조~제10조)
├── decrees/<slug>/                      # Tier 3: 대통령령 (rank: "presidentialDecree", delegatedFrom required)
│   └── housing_lease_decree/            #   주택임대차보호법 시행령 (제10·11조 Bi-Temporal 2021/2023)
└── ministerial_rules/<slug>/            # Tier 4: 총리령·부령 (rank: "ministerialRule", delegatedFrom required)
```

## Required SRP Layout per Law Module
Every `<tier>/<slug>/` directory must contain:
* `source_texts.json` — Verbatim official Korean provisions + SHA-256 hashes (`schemas/source_texts.schema.json`)
* `slots.ts` — Empty Plane 1 `StatutorySlot` declarations (zero case law / commentary)
* `rules/*.ts` + `rules/index.ts` — Atomic 1-paragraph = 1-rule encodings split by statutory chapters/articles
* `protocols.ts` — Declarative `TemporalProtocolIR` state machines (compiled to both BFS and TLA+)
* `scenarios.ts` — Self-contained Gate 3 semantic, Cut-Set, Bi-Temporal, and `ValueExpr` verification scenarios
* `index.ts` — Exports `create<Law>Module(repo: SourceRepositoryPort): LawModule`

## Adding a New Law
Follow [`docs/LAW_PORTING_PROCEDURE.md`](../../docs/LAW_PORTING_PROCEDURE.md) and start with `npm run port-law`.
