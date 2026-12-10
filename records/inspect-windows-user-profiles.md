# inspect-windows-user-profiles

## v3: reviewed, not marked safe yet

- File: [`scripts/A-440-inspect-windows-user-profiles.ps1`](../scripts/A-440-inspect-windows-user-profiles.ps1)
- SHA-256: `e668957eabc95efdf0b72de0b4a92a4162ee5f29bff64a957622f368560ed496`
- Impact: read-only
- Reviewed: 2026-12-10
- Runs: 1 ok, 0 failed
- Review: Lists non-special Windows profiles with SID, account lookup, path and loaded state; explicitly reports unresolved accounts and unchecked folder existence.
- Changes: None; reads profile and account metadata and prints results.
- Undo: Not applicable; no changes.
- Risks: Special profiles are excluded. Account lookup may not resolve domain or deleted accounts; folder existence is not checked. An empty result prints no profile rows.
- Changed in this version: Use CIM account lookup by SID as an alternative to SID translation while plan-fit review is stalled; report unresolved identities explicitly.

| Date | Log |
|---|---|
| 2026-12-10 | ran ok on 1 device |
