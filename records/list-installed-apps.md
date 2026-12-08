# list-installed-apps

## v3: reviewed, not marked safe yet

- File: [`scripts/A-406-list-installed-apps.ps1`](../scripts/A-406-list-installed-apps.ps1)
- SHA-256: `c7f242224f33e79e398bbb88437ae862b5c6bcc353cb1f6aceb1485ddf67e8a0`
- Impact: read-only
- Reviewed: 2026-12-08
- Runs: 1 ok, 0 failed
- Review: Reads installed application details and uninstall commands from machine and loaded-user registry views; reports registry access errors and exits nonzero on failure.
- Changes: None on the PC. Prints application inventory, uninstall commands and access errors to private logs.
- Undo: None needed on the PC; recorded output cannot be recalled.
- Risks: Private logs can contain sensitive data embedded in registry values or uninstall commands. Unloaded profiles and software without uninstall entries are omitted; entries can appear in both views.
- Changed in this version: Add UninstallString and QuietUninstallString to the inventory to identify uninstallers.

| Date | Log |
|---|---|
| 2026-12-08 | ran ok on 1 device |
