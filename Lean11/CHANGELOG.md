# Changelog

## 1.0.1

Bug fixes, safety tightening, and usability improvements.

- `Safe` level now touches only privacy, telemetry, AI/suggestion policies and
  telemetry/CEIP scheduled tasks. Visual tweaks, Storage Sense, and OneDrive
  sync/startup changes moved to `Balanced` and `Aggressive`.
- `Lean11.ps1` now backs up exact registry value types (`ExpandString`,
  `MultiString`, `Binary`, etc.) and restores
  `SystemRestorePointCreationFrequency` right after creating a restore point.
- `-DryRun` preview now skips items already at their target value and includes
  `C:\Windows\Logs\CBS\*.cab` and running OneDrive processes.
- Checked exit codes for `Dism.exe`, `powercfg.exe`, `Clear-RecycleBin`,
  `Delete-DeliveryOptimizationCache`, and `C:\Windows.old` removal instead of
  reporting success unconditionally.
- Skipped `NonRemovable` AppX packages (such as `Microsoft.XboxGameCallableUI`)
  and added optional `keep-apps.txt` allowlist support.
- `Rollback.ps1` now prefers completed backups (`_DONE.txt`), restores registry
  entries in reverse order with full value-type support, restores
  `DelayedAutoStart` on services, logs warnings/transcript to `rollback.log`,
  and prints verified `winget` reinstall hints for removed Store apps.
- `Preview.cmd` and `Run-Lean11.cmd` now include a `Safe` / `Balanced` /
  `Aggressive` level picker and accept a level argument. Fixed elevation
  quoting when the folder path contains special characters such as `'`.
- Replaced placeholder `support@example.com` and removed stale tip wording in
  `README.md` and `EULA.txt`.
- Rebuilt release ZIP with standard forward-slash (`/`) paths.

## 1.0.0

First public release.

- Three levels: Safe, Balanced, Aggressive.
- `-DryRun` preview mode that lists every change without applying it.
- Per-run backup folder with services, tasks, app list, registry state and a
  machine-readable report.
- `Rollback.ps1` restores services, tasks and registry values from the newest
  backup.
- Edge auto-launch entries are now matched by pattern instead of a hardcoded
  machine-specific registry name.
- Removed the machine-specific "kill hung process by PID" workaround from the
  original internal script.
- Irreversible operations (`C:\Windows.old`, DISM `/ResetBase`, reserved
  storage) are isolated to the Aggressive level.
- Print Spooler, Windows Search and per-user services are only touched at
  Aggressive level, and are set to Manual rather than Disabled.
- Released free for personal use under the PolyForm Noncommercial License
  1.0.0 (`LICENSE`). Commercial use requires a separate paid licence.
