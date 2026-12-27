# =====================================================================
#  Lean11 - Rollback
#  Restores services, scheduled tasks and registry values captured by
#  Lean11.ps1 before it made changes.
#
#  Usage:
#    Rollback.ps1 -Latest
#    Rollback.ps1 -BackupFolder "C:\path\to\backup-20260101-120000"
#
#  NOTE: apps removed by Lean11 cannot always be reinstalled automatically.
#  Rollback.ps1 lists them (with winget hints where known) so you can
#  reinstall any app you want back.
# =====================================================================
[CmdletBinding()]
param(
    [string]$BackupFolder,
    [switch]$Latest
)

$ErrorActionPreference = 'Continue'
$root = Split-Path -Parent $MyInvocation.MyCommand.Path
$restored = 0
$failures = 0

function Log  { param([string]$m) Write-Host ("[{0}] {1}" -f (Get-Date -Format 'HH:mm:ss'), $m) }
function Warn { param([string]$m) Write-Host ("[{0}] ! {1}" -f (Get-Date -Format 'HH:mm:ss'), $m) -ForegroundColor Yellow }

$isAdmin = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
if (-not $isAdmin) {
    Write-Host 'Rollback must run as Administrator.' -ForegroundColor Red
    Write-Host 'Right-click Run-Rollback.cmd and choose "Run as administrator".' -ForegroundColor Red
    exit 1
}

if ($Latest -or -not $BackupFolder) {
    $allCandidates = @(Get-ChildItem -Path $root -Directory -Filter 'backup-*' -ErrorAction SilentlyContinue |
        Sort-Object Name -Descending)
    if ($allCandidates.Count -eq 0) {
        Write-Host 'No backup folders found next to Rollback.ps1.' -ForegroundColor Red
        exit 1
    }
    $completed = @($allCandidates | Where-Object { Test-Path -LiteralPath (Join-Path $_.FullName '_DONE.txt') })
    if ($completed.Count -gt 0) {
        $BackupFolder = $completed[0].FullName
        Log ('Using most recent completed backup: {0}' -f $BackupFolder)
    } else {
        $BackupFolder = $allCandidates[0].FullName
        Warn ('No completed backup marker (_DONE.txt) found. Using newest folder: {0}' -f $BackupFolder)
    }
}

if (-not (Test-Path -LiteralPath $BackupFolder)) {
    Write-Host ('Backup folder not found: {0}' -f $BackupFolder) -ForegroundColor Red
    exit 1
}

try { Start-Transcript -Path (Join-Path $BackupFolder 'rollback.log') -Append -Force | Out-Null } catch {}

# ---- services ----
$svcCsv = Join-Path $BackupFolder 'services.csv'
if (Test-Path -LiteralPath $svcCsv) {
    Log 'Restoring service start types...'
    foreach ($r in @(Import-Csv -LiteralPath $svcCsv)) {
        try {
            $cur = Get-Service -Name $r.Name -ErrorAction SilentlyContinue
            if (-not $cur) { continue }
            if ($cur.StartType.ToString() -ne $r.StartType) {
                Set-Service -Name $r.Name -StartupType $r.StartType -ErrorAction Stop
                Log ('  service {0} -> {1}' -f $r.Name, $r.StartType)
                $restored++
            }
            if ($r.PSObject.Properties.Name -contains 'DelayedAutoStart' -and $r.DelayedAutoStart -ne '') {
                $svcKey = "HKLM:\SYSTEM\CurrentControlSet\Services\$($r.Name)"
                if (Test-Path -LiteralPath $svcKey) {
                    $want = [int]$r.DelayedAutoStart
                    $curD = (Get-ItemProperty -LiteralPath $svcKey -Name 'DelayedAutostart' -ErrorAction SilentlyContinue).DelayedAutostart
                    if ($curD -ne $want) {
                        New-ItemProperty -LiteralPath $svcKey -Name 'DelayedAutostart' -Value $want -PropertyType DWord -Force | Out-Null
                    }
                }
            }
        } catch {
            Warn ('  could not restore service {0}: {1}' -f $r.Name, $_.Exception.Message)
            $failures++
        }
    }
}

# ---- scheduled tasks ----
$taskCsv = Join-Path $BackupFolder 'tasks.csv'
if (Test-Path -LiteralPath $taskCsv) {
    Log 'Restoring scheduled tasks...'
    foreach ($r in @(Import-Csv -LiteralPath $taskCsv)) {
        if ($r.State -ne 'Disabled') {
            try {
                $curTask = Get-ScheduledTask -TaskPath $r.TaskPath -TaskName $r.TaskName -ErrorAction Stop
                if ($curTask.State -eq 'Disabled') {
                    Enable-ScheduledTask -TaskPath $r.TaskPath -TaskName $r.TaskName -ErrorAction Stop | Out-Null
                    Log ('  task {0}{1} -> enabled' -f $r.TaskPath, $r.TaskName)
                    $restored++
                }
            } catch {
                Warn ('  could not restore task {0}{1}: {2}' -f $r.TaskPath, $r.TaskName, $_.Exception.Message)
                $failures++
            }
        }
    }
}

# ---- registry (reverse order so earliest captured value wins) ----
$regJson = Join-Path $BackupFolder 'registry.json'
if (Test-Path -LiteralPath $regJson) {
    Log 'Restoring registry values...'
    try {
        $raw = Get-Content -LiteralPath $regJson -Raw
        if (-not [string]::IsNullOrWhiteSpace($raw)) {
            $items = @(ConvertFrom-Json -InputObject $raw)
            [array]::Reverse($items)
            foreach ($i in $items) {
                try {
                    if ($i.Had) {
                        if (-not (Test-Path -LiteralPath $i.Path)) { New-Item -Path $i.Path -Force | Out-Null }
                        $t = switch ($i.Type) {
                            'DWord'        { 'DWord' }
                            'QWord'        { 'QWord' }
                            'String'       { 'String' }
                            'ExpandString' { 'ExpandString' }
                            'MultiString'  { 'MultiString' }
                            'Binary'       { 'Binary' }
                            default        { 'String' }
                        }
                        $val = $i.Old
                        if ($t -eq 'Binary' -and $val -is [string]) {
                            $val = [Convert]::FromBase64String($val)
                        } elseif ($t -eq 'MultiString') {
                            $val = [string[]]@($val)
                        }
                        New-ItemProperty -LiteralPath $i.Path -Name $i.Name -Value $val -PropertyType $t -Force -ErrorAction Stop | Out-Null
                        $restored++
                    } else {
                        if (Test-Path -LiteralPath $i.Path) {
                            Remove-ItemProperty -LiteralPath $i.Path -Name $i.Name -Force -ErrorAction SilentlyContinue
                            $restored++
                        }
                    }
                } catch {
                    Warn ('  could not restore registry {0}\{1}: {2}' -f $i.Path, $i.Name, $_.Exception.Message)
                    $failures++
                }
            }
        }
    } catch {
        Warn ('Could not read registry backup: {0}' -f $_.Exception.Message)
        $failures++
    }
}

# ---- removed apps (manual / winget reinstall hints) ----
$appTxt = Join-Path $BackupFolder 'removed-appx.txt'
if (Test-Path -LiteralPath $appTxt) {
    $removed = @(Get-Content -LiteralPath $appTxt | Where-Object { -not [string]::IsNullOrWhiteSpace($_) })
    if ($removed.Count -gt 0) {
        $wingetHints = @{
            'Clipchamp.Clipchamp'                    = 'winget install --id 9P1J8S7CCWWT --source msstore'
            'Microsoft.BingWeather'                  = 'winget install --id 9WZDNCRFJ3Q2 --source msstore'
            'Microsoft.GamingApp'                    = 'winget install --id 9MV0B5HZVK9Z --source msstore'
            'Microsoft.GetHelp'                      = 'winget install --id 9PKDZBMV1H3T --source msstore'
            'Microsoft.MicrosoftJournal'             = 'winget install --id 9N318R854RHH --source msstore'
            'Microsoft.MicrosoftSolitaireCollection' = 'winget install --id 9WZDNCRFHWD2 --source msstore'
            'Microsoft.MixedReality.Portal'          = 'winget install --id 9NG1H8B3ZC7M --source msstore'
            'Microsoft.MSPaint'                      = 'winget install --id 9NBLGGH5FV99 --source msstore'
            'Microsoft.People'                       = 'winget install --id 9NBLGGH10PG8 --source msstore'
            'Microsoft.PowerAutomateDesktop'         = 'winget install --id 9NFTCH6J7FHV --source msstore'
            'Microsoft.Print3D'                      = 'winget install --id 9PBPCH085S3S --source msstore'
            'Microsoft.Todos'                        = 'winget install --id 9NBLGGH5R558 --source msstore'
            'Microsoft.WindowsFeedbackHub'           = 'winget install --id 9NBLGGH4R32N --source msstore'
            'Microsoft.WindowsMaps'                  = 'winget install --id 9WZDNCRDTBVB --source msstore'
            'Microsoft.WindowsSoundRecorder'         = 'winget install --id 9WZDNCRFHWKN --source msstore'
            'Microsoft.Xbox.TCUI'                    = 'winget install --id 9NKNC0LD5NN6 --source msstore'
            'Microsoft.XboxIdentityProvider'         = 'winget install --id 9WZDNCRD1HKW --source msstore'
            'Microsoft.YourPhone'                    = 'winget install --id 9NMPJ99VJBWV --source msstore'
            'Microsoft.ZuneMusic'                    = 'winget install --id 9WZDNCRFJ3PT --source msstore'
            'Microsoft.ZuneVideo'                    = 'winget install --id 9WZDNCRFJ3P2 --source msstore'
            'MicrosoftCorporationII.QuickAssist'     = 'winget install --id 9P7BP5VNWKX5 --source msstore'
        }
        Write-Host ''
        Log 'These apps were removed. Reinstall any you want from the Microsoft Store or via winget:'
        foreach ($app in $removed) {
            if ($wingetHints.ContainsKey($app)) {
                Log ('  - {0}  ({1})' -f $app, $wingetHints[$app])
            } else {
                Log ('  - {0}' -f $app)
            }
        }
    }
}

Write-Host ''
Log ('Rollback finished. {0} item(s) restored, {1} warning(s)/failure(s).' -f $restored, $failures)
Log 'Restart your PC to finish.'
Write-Host ''

try { Stop-Transcript | Out-Null } catch {}
exit $(if ($failures -gt 0) { 1 } else { 0 })
