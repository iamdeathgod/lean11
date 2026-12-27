# Lean11

**A cleaner, quieter Windows 11 — with a preview first and a rollback folder after.**

Lean11 turns off telemetry, disables unnecessary background services, removes bundled consumer apps you never asked for, and reclaims disk space. Every change is recorded in a backup folder, so you can see exactly what happened and roll it back.

---

## Quick start

1. Unzip the folder anywhere (your Desktop is fine).
2. **Optional:** Open `keep-apps.txt` and uncomment any apps you want to keep (for example Phone Link or Media Player).
3. **Preview first.** Double-click `Preview.cmd` and pick a level (`Safe`, `Balanced`, or `Aggressive`). This shows every change Lean11 *would* make and changes nothing.
4. Happy with it? Right-click `Run-Lean11.cmd` → **Run as administrator**, then pick the same level.
5. Restart your PC when it finishes (recommended for `Balanced` and `Aggressive`).

That's it. There is no installer and nothing is left running in the background.

---

## What the levels do

| | **Safe** | **Balanced** (default) | **Aggressive** |
|---|---|---|---|
| Privacy + telemetry settings | Yes | Yes | Yes |
| Disable telemetry / CEIP tasks | Yes | Yes | Yes |
| Startup, visual tweaks, Storage Sense & OneDrive sync policy | — | Yes | Yes |
| Disable / set background services to Manual | — | Yes | Yes |
| Remove bundled apps (respects `keep-apps.txt`) | — | Yes | Yes + extras |
| Temp / recycle bin / CBS log cleanup | — | Yes | Yes |
| Windows Update download cache | — | — | Yes |
| `C:\Windows.old` removal | — | — | Yes |
| Reserved storage + hibernation shrink | — | — | Yes |
| DISM component cleanup (`/ResetBase`) | — | — | Yes |

**Start with Balanced.** Use Safe on a work laptop where you want privacy and telemetry tweaks only. Use Aggressive on a machine you can afford to reinstall.

You can also pass a level directly from Command Prompt or PowerShell:

```bat
Preview.cmd Safe
Run-Lean11.cmd Aggressive
```

Or run the script directly:

```powershell
powershell -ExecutionPolicy Bypass -File .\Lean11.ps1 -Level Aggressive
```

---

## Undo

Every run creates a folder called `backup-<date>-<time>` containing:

- `services.csv` — startup type, delayed-start flag, and status of every service before the run
- `tasks.csv` — state of every scheduled task before the run
- `appx.csv` — installed apps before the run
- `startup.csv` — startup commands before the run
- `registry.json` — every registry value changed, with its original value and type
- `removed-appx.txt` — apps removed (written when app removal runs)
- `report.json` — before/after metrics and counts
- `lean11.log` — full transcript log
- `_DONE.txt` — marker written when a run finishes cleanly

To undo, right-click `Run-Rollback.cmd` → **Run as administrator**. It picks the most recent completed backup folder (marked with `_DONE.txt`) and restores services (including delayed-start flags), scheduled tasks, and registry values (in reverse order). A `rollback.log` transcript is saved in the backup folder.

**One limitation, stated plainly:** Store apps that were removed are not reinstalled automatically. Rollback lists them along with verified `winget install --id ... --source msstore` commands where available, so you can reinstall any app you want back.

If a restore point was created, you can also use **System Restore** (Start → "Create a restore point" → System Restore).

---

## What Lean11 does not touch

- Windows Update itself (only the download cache, and only on Aggressive)
- Microsoft Defender / Windows Security
- Your files, documents, photos or OneDrive contents (Balanced/Aggressive disables OneDrive sync/autostart without deleting files)
- The Microsoft Store
- Your Wi-Fi, network or user account
- Drivers

---

## Requirements

- Windows 11 (build 22000 or newer). Windows 10 works for most tweaks but is not the target.
- Administrator rights (needed to change services and remove apps).
- PowerShell 5.1 or newer — already included in Windows.

---

## Troubleshooting

**"Running scripts is disabled on this system"**
You opened the `.ps1` directly. Use `Preview.cmd` / `Run-Lean11.cmd` instead — they set the execution policy for that one run only.

**SmartScreen says "Windows protected your PC"**
Lean11 is a PowerShell script, not a signed installer. Click **More info → Run anyway**. You can open every `.ps1` file in Notepad and read exactly what it does before running it — that is the point of shipping it as plain text.

**The restore point step seems to hang**
Windows can take several minutes to create a restore point. If it is stuck for more than 10 minutes, close the window and run again with `-NoRestorePoint`:

```powershell
powershell -ExecutionPolicy Bypass -File .\Lean11.ps1 -NoRestorePoint
```

Your changes are still backed up in the `backup-*` folder either way.

**Something broke**
Run `Run-Rollback.cmd`, then restart. If that does not fix it, use System Restore.

---

## Price & Licence

Lean11 is free for personal use under the **PolyForm Noncommercial License 1.0.0** (`LICENSE`). There is no trial timer, no account, and no paid tier hiding features. It is source-available, not OSI-approved open source: personal and other noncommercial use is permitted; commercial use requires a separate paid licence.

For commercial licensing or questions, email **amityadav160907@gmail.com**.

---

## Support

Email **amityadav160907@gmail.com** with your `backup-*` folder attached (it contains no personal files — only service, task, app, and registry state).

The software is provided as-is. See `EULA.txt` for the risk notice.
