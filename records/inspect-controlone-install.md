# inspect-controlone-install

## v2: reviewed, not marked safe yet

- File: [`scripts/A-408-inspect-controlone-install.ps1`](../scripts/A-408-inspect-controlone-install.ps1)
- SHA-256: `7ae09622d840ee5ba6e5f68ffbdff666f819d10cd383e300327ff7ecd05668da`
- Impact: **changes the PC**
- Reviewed: 2026-12-08
- Runs: 2 ok, 0 failed
- Review: Reads matching uninstall entries and service details; reports missing keys and errors. Loaded user profiles only. Matches identify candidates, not a verified supported uninstall method.
- Changes: None. Reads registry and service information and prints matching entries and uninstall commands.
- Undo: None needed; read-only.
- Risks: Unloaded user profiles are not inspected. Broad publisher and name matches may include unrelated products; verify the exact target and supported uninstall method before removal.
- Changed in this version: Handle missing registry keys explicitly, fail on registry errors, and report when no matching entries are found.

| Date | Log |
|---|---|
| 2026-12-08 | ran ok on 2 devices |
