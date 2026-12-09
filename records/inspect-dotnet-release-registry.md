# inspect-dotnet-release-registry

## v1: reviewed, not marked safe yet

- File: [`scripts/A-424-inspect-dotnet-release-registry.ps1`](../scripts/A-424-inspect-dotnet-release-registry.ps1)
- SHA-256: `a9288ecd0c59fa8510ef843beb630441d92e9b8bc76dfebd0c42bfa768a93a99`
- Impact: read-only
- Reviewed: 2026-12-09
- Runs: 2 ok, 0 failed
- Review: Reads .NET Framework v4 Full registry values and selected servicing package entries; reports inspection errors without changing the host.
- Changes: None; reads registry values and prints diagnostic output.
- Undo: Not applicable; no changes.
- Risks: Package matching covers only the specified name patterns, not all .NET servicing packages. Results reflect the registry view available to the PowerShell process; registry evidence alone does not establish applicability or exposure.

| Date | Log |
|---|---|
| 2026-12-09 | ran ok on 2 devices |
