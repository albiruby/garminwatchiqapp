# Captures PAWTRAIL marketing screenshots from a preview-only copy of the project.
# The production project is never modified; only docs/screens receives the PNGs.
#   tools\store\capture.ps1
#   tools\store\capture.ps1 -Shots "theme-warm-oak,0,0,0,0"
param(
    [string[]]$Shots = @(),
    [string]$Project = "C:\Users\ALBIREO\AppData\Local\Temp\opencode\Pawtrail-preview",
    [string]$OutDir = "",
    [string]$Device = "fr165",
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der"
)
$ErrorActionPreference = "Stop"
$main = Resolve-Path (Join-Path $PSScriptRoot "..\..")
if ($OutDir -eq "") { $OutDir = Join-Path $main "docs\screens" }
New-Item -ItemType Directory -Force $OutDir | Out-Null
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
. (Join-Path $PSScriptRoot "CapWin.ps1")

if ($Shots.Count -eq 0) {
    $Shots = @(
        "theme-warm-oak,0,0,0,0",
        "theme-sage,0,0,0,1",
        "theme-midnight,0,0,0,2",
        "theme-sakura,0,0,0,5",
        "run-reward,1,0,0,0",
        "quests,0,1,0,0",
        "league,0,2,0,0",
        "catdex,0,6,0,0",
        "cat-profile,4,0,0,0",
        "adopt,0,3,0,0",
        "build,2,0,0,0",
        "habitats,0,4,0,0",
        "events,0,5,0,0",
        "event-card,3,0,0,0",
        "box-hunt,0,10,0,0"
    )
}

function Write-Preview($p) {
    $on = "true"
    if ($null -eq $p -or $p.Count -lt 5) { $on = "false"; $p = @("", 0, 0, 0, 0) }
    @"
// Rewritten by tools/store/capture.ps1. Always restored to ON = false afterwards.
module Preview {
    const ON = $on;
    const STYLE = $($p[3]);
    const THEME = $($p[4]);
    const MODE = $($p[1]);
    const SCREEN = $($p[2]);
}
"@ | Set-Content -Encoding ascii (Join-Path $Project "source\Preview.mc")
}

# Start from a clean simulator so every shot is deterministic.
Get-Process simulator -ErrorAction SilentlyContinue | Stop-Process -Force
Start-Sleep 3
$ini = "$env:APPDATA\Garmin\ConnectIQ\simulator.ini"
if (Test-Path $ini) {
    $t = Get-Content $ini -Raw
    $t = $t -replace '(?m)^Glance=.*$', 'Glance=0'
    [IO.File]::WriteAllText($ini, $t)
}
Start-Process -FilePath "$sdk\bin\simulator.exe" | Out-Null
Start-Sleep 9

$Shots = @($Shots | ForEach-Object { $_ -split ";" } | Where-Object { $_ })
try {
    foreach ($spec in $Shots) {
        $p = $spec.Split(",")
        if ($p.Count -lt 5) { throw "Bad shot spec: $spec" }
        Write-Preview $p
        $r = & "$sdk\bin\monkeyc.bat" -f "$Project\monkey.jungle" -d $Device -o "$Project\bin\preview.prg" -y $Key 2>&1
        if (($r | Out-String) -match "ERROR") { throw ($r | Out-String) }
        Start-Process -WindowStyle Hidden cmd -ArgumentList "/c `"`"$sdk\bin\monkeydo.bat`" `"$Project\bin\preview.prg`" $Device`""
        Start-Sleep 9
        $sim = Get-Process simulator -ErrorAction SilentlyContinue | Select-Object -First 1
        if (-not $sim) { throw "Simulator disappeared" }
        $raw = [CapW5]::Grab($sim.MainWindowHandle)
        $img = [CapW5]::Extract($raw)
        $f = Join-Path $OutDir ($p[0] + ".png")
        $img.Save($f, [System.Drawing.Imaging.ImageFormat]::Png)
        $raw.Dispose(); $img.Dispose()
        "saved $f"
    }
} finally {
    Write-Preview $null
}
