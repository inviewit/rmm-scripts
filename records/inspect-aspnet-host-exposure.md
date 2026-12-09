# inspect-aspnet-host-exposure

## v2: reviewed, not marked safe yet

- File: [`scripts/A-420-inspect-aspnet-host-exposure.ps1`](../scripts/A-420-inspect-aspnet-host-exposure.ps1)
- SHA-256: `b9c47a0e407378f12be1e3ba55d73d539247c8edb24a3f55955d739340c0b976`
- Impact: read-only
- Reviewed: 2026-12-09
- Runs: 2 ok, 0 failed
- Review: Inspects TCP listeners, associated processes, System.Web module matches and machine-wide installed software; reports inspection failures and coverage limits.
- Changes: None; reads and prints listener, process, module and machine-wide software inventory information.
- Undo: Not applicable; no changes.
- Risks: Per-user installs and managed assemblies can be missed; process access, dormant applications and other hosting limit coverage. Listeners do not establish network exposure or patch status. Some failures may return exit code 1.
- Changed in this version: Disclose per-user and managed assembly blind spots and report process lookup failures.

| Date | Log |
|---|---|
| 2026-12-09 | ran ok on 2 devices |
