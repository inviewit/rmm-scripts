# inspect-controlone-residual

## v1: reviewed, not marked safe yet

- File: [`scripts/A-412-inspect-controlone-residual.ps1`](../scripts/A-412-inspect-controlone-residual.ps1)
- SHA-256: `e70f955edd19ba724d8f098a445829f302bd1b277eccf646680c2712c56bf7a0`
- Impact: read-only
- Reviewed: 2026-12-08
- Runs: 1 ok, 0 failed
- Review: Lists immediate entries in the known installation directory without traversing a reparse-point root. Does not establish ownership or inspect nested contents.
- Changes: None; reads directory metadata and prints entry names, types, reparse status and sizes.
- Undo: Not applicable; no changes.
- Risks: Directory names may include unexpected information in private output. An inaccessible directory fails the inspection; nested contents and other locations are not checked.

| Date | Log |
|---|---|
| 2026-12-08 | ran ok on 1 device |
