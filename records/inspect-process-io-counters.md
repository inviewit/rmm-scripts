# inspect-process-io-counters

## v1: reviewed, not marked safe yet

- File: [`scripts/A-459-inspect-process-io-counters.ps1`](../scripts/A-459-inspect-process-io-counters.ps1)
- SHA-256: `7e995d69ab800618b68fabeff61092b264dd0d31339d888d992cb57856ab21d7`
- Impact: read-only
- Reviewed: 2026-12-11
- Runs: 1 ok, 0 failed
- Review: Reads process I/O counter samples, reports collection warnings and invalid final samples, and prints the 15 highest valid rates.
- Changes: None; reads performance counters and prints results.
- Undo: Not needed; no changes.
- Risks: Shows only the top 15 valid instances and no process IDs; duplicate names may be ambiguous. Counter availability and localized counter names can limit collection; errors are reported.

| Date | Log |
|---|---|
| 2026-12-11 | ran ok on 1 device |
