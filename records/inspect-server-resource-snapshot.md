# inspect-server-resource-snapshot

## v1: reviewed, not marked safe yet

- File: [`scripts/A-453-inspect-server-resource-snapshot.ps1`](../scripts/A-453-inspect-server-resource-snapshot.ps1)
- SHA-256: `159e7b39b324d7cc450688715c2cd4ee31d9c8911c96d0d89f4bb619badd7f49`
- Impact: read-only
- Reviewed: 2026-12-11
- Runs: 4 ok, 0 failed
- Review: Reads a point-in-time server CPU, memory, process I/O and logical-disk counter snapshot; reports unavailable disk counters.
- Changes: None. Reads system and performance counters and prints diagnostic results.
- Undo: None needed; no changes made.
- Risks: Snapshot is not a historical trend or hypervisor view; brief spikes can be missed. Empty or unavailable performance counters limit coverage; disk-counter errors are reported without a failing exit code.

| Date | Log |
|---|---|
| 2026-12-11 | ran ok on 4 devices |
