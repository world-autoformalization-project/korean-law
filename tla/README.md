# `tla/` — TLA+ Temporal & Normative Model Checking

Formal **TLA+ / TLC** specifications verifying multi-actor temporal legal protocols (safety invariants, race conditions, and deadlock freedom).

## Specification Structure

| Path | Source | What TLC Verifies |
| :--- | :---: | :--- |
| `HousingLeaseProtocol.{tla,cfg}` | Handcrafted | **Current Law (Art. 3(1) next-day 00:00 opposing power):** TLC proves the existence of the Jeonse-fraud same-day mortgage race condition by emitting the minimal counterexample trace violating `NoJeonseFraudRace`. |
| `HousingLeaseAmendment.{tla,cfg}` | Handcrafted | **Proposed Amendment (immediate opposing power):** TLC exhaustively verifies `0 violations` across all reachable states. |
| `generated/*.{tla,cfg}` | **Auto-Projected** | Deterministically generated from `TemporalProtocolIR` and normative rules by `tla_projector.ts` (`HousingLeaseProtocol`, `HousingLeaseAmendment`, `HousingLeaseRenewalLifecycle`, `*Norms`). **Do not edit manually** — run `npm run sync-projections`. |

## Verification

```bash
npm run tla:check-current     # expects NoJeonseFraudRace counterexample
npm run tla:check-amendment   # expects 0 violations
```

All handcrafted and generated TLA+ modules are verified automatically in [GitHub Actions CI](../.github/workflows/ci.yml).

Run all generated models with `node scripts/run.mjs tlc`. The runner checks the declared invariant name and TLC exit code for each expected counterexample in `protocols.json`.
