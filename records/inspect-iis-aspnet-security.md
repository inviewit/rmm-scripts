# inspect-iis-aspnet-security

## v2: reviewed, not marked safe yet

- File: [`scripts/A-419-inspect-iis-aspnet-security.ps1`](../scripts/A-419-inspect-iis-aspnet-security.ps1)
- SHA-256: `f6359a751c6470f09c1397f44573ecbb45c4cc7c0d1b673c17406633efd91a0f`
- Impact: read-only
- Reviewed: 2026-12-09
- Runs: 0 ok, 2 failed
- Review: Reads IIS features, services, site and application inventory, .NET Framework version and recent hotfix evidence; reports inspection errors and key coverage limits.
- Changes: None; reads local configuration and update evidence and prints results.
- Undo: None needed.
- Risks: Does not inspect classic ASP.NET security settings or establish exposure or compromise. Hotfix output is limited to 25 and may not include all update types. IIS configuration is not checked if the module is unavailable; missing services can cause a nonzero exit.
- Changed in this version: Report IIS service lookup failures, label the 25-hotfix limit, and disclose that classic ASP.NET security settings are not inspected.

| Date | Log |
|---|---|
| 2026-12-09 | failed, exit code 1 on 2 devices |
