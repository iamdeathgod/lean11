# Lean11

![Lean11: Every change, on the record](og-image.png)

[![CI](https://github.com/iamdeathgod/lean11/actions/workflows/ci.yml/badge.svg)](https://github.com/iamdeathgod/lean11/actions/workflows/ci.yml)
[![Release v1.0.1](https://img.shields.io/github/v/release/iamdeathgod/lean11?label=release)](https://github.com/iamdeathgod/lean11/releases/latest)
[![Licence: PolyForm Noncommercial 1.0.0](https://img.shields.io/badge/licence-PolyForm%20Noncommercial%201.0.0-0A1D2E)](Lean11/LICENSE)

**Every change, on the record.** A free, source-available Windows 11 tune-up with a dry-run preview before anything changes and a timestamped backup folder for rollback.

- **Website:** https://iamdeathgod.github.io/lean11/
- **Latest release:** [`v1.0.1`](https://github.com/iamdeathgod/lean11/releases/tag/v1.0.1) — [`Lean11-1.0.1.zip`](Lean11-1.0.1.zip) (21 KB) · [`Lean11-1.0.1.zip.sha256`](Lean11-1.0.1.zip.sha256)
- **Full script documentation:** [`Lean11/README.md`](Lean11/README.md)
- **Changelog:** [`Lean11/CHANGELOG.md`](Lean11/CHANGELOG.md)

## Quick start (Windows 11)

1. Download [`Lean11-1.0.1.zip`](Lean11-1.0.1.zip) (or from the [website](https://iamdeathgod.github.io/lean11/)) and unzip it anywhere.
2. *(Optional)* Open `Lean11/keep-apps.txt` and uncomment apps you want to keep (for example Phone Link or Media Player).
3. Double-click `Preview.cmd` and pick `Safe`, `Balanced`, or `Aggressive` to review every change without modifying anything.
4. Right-click `Run-Lean11.cmd` → **Run as administrator**, pick the same level, then restart when done.
5. To undo, right-click `Run-Rollback.cmd` → **Run as administrator**.

## Levels at a glance

| Work item | Safe | Balanced *(default)* | Aggressive |
| --- | :---: | :---: | :---: |
| Privacy & telemetry settings | Yes | Yes | Yes |
| Disable telemetry / CEIP tasks | Yes | Yes | Yes |
| Startup, visuals, Storage Sense & OneDrive sync policy | — | Yes | Yes |
| Background services (disable / Manual) | — | Yes | Yes |
| Remove bundled apps (respects `keep-apps.txt`) | — | Yes | Yes + extras |
| Temp, recycle bin & CBS `.cab` cleanup | — | Yes | Yes |
| Windows Update download cache | — | — | Yes |
| Remove `C:\Windows.old` | — | — | Yes |
| Reserved storage & hibernation shrink | — | — | Yes |
| DISM component cleanup (`/ResetBase`) | — | — | Yes |

## Verify the download (PowerShell)

```powershell
Get-FileHash .\Lean11-1.0.1.zip -Algorithm SHA256
Get-Content .\Lean11-1.0.1.zip.sha256
```

Expected SHA-256:

```text
53bd1317e1da56f2016a76a7d058ddba3db828d53326eae3794d2dc0dd73c725
```

## Repository layout

| Path | Description |
| --- | --- |
| [`Lean11/`](Lean11/) | Unpacked source for the Windows 11 kit (`Lean11.ps1`, `Rollback.ps1`, `*.cmd`, `keep-apps.txt`, docs, licence). |
| [`Lean11-1.0.1.zip`](Lean11-1.0.1.zip) | Release archive built from `Lean11/` using standard `/` paths. |
| [`Lean11-1.0.1.zip.sha256`](Lean11-1.0.1.zip.sha256) | SHA-256 checksum for verifying the archive. |
| [`index.html`](index.html), [`thank-you.html`](thank-you.html) | Static storefront and setup note served via GitHub Pages. |
| [`og-image.svg`](og-image.svg), [`og-image.png`](og-image.png), [`generate_og_image.py`](generate_og_image.py) | Social preview artwork and cross-platform generator script. |
| [`.github/workflows/ci.yml`](.github/workflows/ci.yml) | Automated checks for PowerShell syntax, zip integrity, checksum, and SVG validity. |

## Regenerating social preview assets

```bash
python3 generate_og_image.py
```

## Licence & Support

Free for personal use under the **PolyForm Noncommercial License 1.0.0** ([`Lean11/LICENSE`](Lean11/LICENSE)). Commercial use requires a separate paid licence.

Questions or issues: **amityadav160907@gmail.com** (attach the `backup-*` folder if reporting a bug; it contains no personal files). Not affiliated with Microsoft Corporation.
