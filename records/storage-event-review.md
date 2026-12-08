# storage-event-review

## v2: reviewed, not marked safe yet

- File: [`scripts/A-414-storage-event-review.ps1`](../scripts/A-414-storage-event-review.ps1)
- SHA-256: `0b72f42c2ef38afbf5118c22df484241429c544d5d3d39082510cac798544461`
- Impact: read-only
- Reviewed: 2026-12-08
- Runs: 0 ok, 1 failed
- Review: Reads selected System log events from the past seven days, reports retained-log coverage, and prints matching event details.
- Changes: None; reads and prints System event data.
- Undo: None required; no changes made.
- Risks: Only selected System providers and IDs are reviewed; other logs and events are omitted. Retention may cover less than seven days. A busy log can consume substantial memory or exceed the launcher limit.
- Changed in this version: Include informational restart and crash events, show log coverage and make selection limits explicit.

| Date | Log |
|---|---|
| 2026-12-08 | failed, exit code 1 on 1 device |
