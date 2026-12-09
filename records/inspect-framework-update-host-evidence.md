# inspect-framework-update-host-evidence

## v1: reviewed, not marked safe yet

- File: [`scripts/A-422-inspect-framework-update-host-evidence.ps1`](../scripts/A-422-inspect-framework-update-host-evidence.ps1)
- SHA-256: `9baa3e39520d312eb7034d2121aca945fd01e8e52dace68d0258df595e38552c`
- Impact: read-only
- Reviewed: 2026-12-09
- Runs: 2 ok, 0 failed
- Review: Reads OS, .NET Framework file versions, selected servicing packages, and listener process and service details; reports inspection failures.
- Changes: None; reads and prints local diagnostic evidence.
- Undo: Not applicable; no changes.
- Risks: Package matching is limited to specified name patterns; inventory is point-in-time and does not establish loaded assemblies, exposure, update applicability, or absence of compromise. Listener processes can exit during inspection.

| Date | Log |
|---|---|
| 2026-12-09 | ran ok on 2 devices |
