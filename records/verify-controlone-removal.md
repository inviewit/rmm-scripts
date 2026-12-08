# verify-controlone-removal

## v3: reviewed, not marked safe yet

- File: [`scripts/A-411-verify-controlone-removal.ps1`](../scripts/A-411-verify-controlone-removal.ps1)
- SHA-256: `cc9c3670af9430a63faa962426019826ba6d0f8e60e143b236249e10f89b8bf1`
- Impact: **changes the PC**
- Reviewed: 2026-12-08
- Runs: 0 ok, 1 failed
- Review: Reads uninstall entries, service metadata and the known native installation directory; reports candidates and coverage limitations. Prior registry-view and 32-bit directory issues are addressed.
- Changes: None. Reads registry entries, service metadata and directory existence; prints matching entries and candidates.
- Undo: None needed; read-only.
- Risks: A clean result does not establish removal from unloaded profiles or other file locations, or of components without matching names. Unrelated vendor products or an empty residual directory can cause a nonzero exit.
- Changed in this version: Select native Program Files for the OS architecture and report the directory checked; fix 32-bit Windows verification.

| Date | Log |
|---|---|
| 2026-12-08 | failed, exit code 1 on 1 device |
