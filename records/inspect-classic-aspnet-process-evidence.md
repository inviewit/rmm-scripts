# inspect-classic-aspnet-process-evidence

## v2: reviewed, not marked safe yet

- File: [`scripts/A-423-inspect-classic-aspnet-process-evidence.ps1`](../scripts/A-423-inspect-classic-aspnet-process-evidence.ps1)
- SHA-256: `d4430dbddc4322a78e463755689f868fa519ec837859c88f55930a3b83ae93e2`
- Impact: read-only
- Reviewed: 2026-12-09
- Runs: 0 ok, 2 failed
- Review: Reads .NET Framework file versions and checks running process modules for classic ASP.NET evidence; reports lookup failures and coverage limits.
- Changes: None; reads file metadata and process module information and prints diagnostic results.
- Undo: None needed.
- Risks: Point-in-time module inspection can miss managed assemblies, protected processes, other architectures and inactive applications. Normal process exits or access failures can cause a nonzero exit. File versions do not establish exposure or patch applicability.
- Changed in this version: Fix module enumeration syntax and report file and process lookup errors separately from missing files and zero matches.

| Date | Log |
|---|---|
| 2026-12-09 | failed, exit code 1 on 2 devices |
