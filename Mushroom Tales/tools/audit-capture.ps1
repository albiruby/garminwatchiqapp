# Audit-only captures for edge states. Writes docs/audit/*.png and restores
# Preview.ON = false. This does not touch docs/screens/final-*.png.
param(
    [string]$Device = "fr165",
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der",
    [string]$Only = ""
)
$ErrorActionPreference = "Continue"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
. (Join-Path $PSScriptRoot "CapWin.ps1")
. (Join-Path $PSScriptRoot "MinimizeSdkWindow.ps1")
$out = Join-Path $proj "docs\audit"
New-Item -ItemType Directory -Force $out | Out-Null
$preview = Join-Path $proj "source\Preview.mc"

function Write-Preview($on, $screen) {
@"
// Audit mode. tools/audit-capture.ps1 rewrites ON and SCREEN while it runs and
// always restores ON = false.
module Preview {
    const ON = $on;
    const SCREEN = $screen;
}
"@ | Set-Content -Encoding ascii $preview
}

$shots = @(
    @{name="audit-dex-detail"; screen=10},
    @{name="audit-dex-page2"; screen=11},
    @{name="audit-forest-no-tickets"; screen=12},
    @{name="audit-forest-full-decor"; screen=13},
    @{name="audit-forest-night"; screen=14},
    @{name="audit-card-long"; screen=15},
    @{name="audit-onboard-3"; screen=16},
    @{name="audit-empty-forest"; screen=17},
    @{name="audit-gear-decor"; screen=18},
    @{name="audit-biomes-locked"; screen=19},
    @{name="audit-settings-reset"; screen=20},
    @{name="audit-gear-blessing"; screen=21}
)

if ($Only -ne "") {
    $shots = @($shots | Where-Object { $_.name -eq $Only })
    if ($shots.Count -eq 0) { throw "No audit shot named $Only" }
}

$wx = -1260; $wy = 266; $ww = 760; $wh = 900

function Move-SimToLeft {
    for ($i = 0; $i -lt 12; $i++) {
        $p = Get-Process simulator -ErrorAction SilentlyContinue | Select-Object -First 1
        if ($p -and $p.MainWindowHandle -ne 0) {
            [CapW5]::Move($p.MainWindowHandle, $wx, $wy, $ww, $wh)
            return
        }
        Start-Sleep 1
    }
}

try {
    foreach ($s in $shots) {
        if (Get-Process simulator -ErrorAction SilentlyContinue) {
            Stop-Process -Name simulator -Force
            Start-Sleep 2
        }
        Start-Process "$sdk\bin\simulator.exe"
        Start-Sleep 10
        Move-SimToLeft
        Minimize-SdkTerminal
        Write-Preview "true" $s.screen
        $prg = Join-Path $proj "bin\preview.prg"
        $r = & "$sdk\bin\monkeyc.bat" -d $Device -f (Join-Path $proj "monkey.jungle") -o $prg -y $Key -w 2>&1
        if (($r | Out-String) -match "ERROR") { throw ($r | Out-String) }
        Start-Process -WindowStyle Hidden cmd -ArgumentList "/c `"`"$sdk\bin\monkeydo.bat`" `"$prg`" $Device`""
        Start-Sleep 5
        Minimize-SdkTerminal
        Start-Sleep 12
        $h = (Get-Process simulator).MainWindowHandle
        $raw = [CapW5]::GrabAt($h, $wx, $wy, $ww, $wh)
        $img = [CapW5]::Extract($raw)
        $f = Join-Path $out ($s.name + "-" + $Device + ".png")
        $img.Save($f, [System.Drawing.Imaging.ImageFormat]::Png)
        $raw.Dispose(); $img.Dispose()
        "saved $f"
    }
} finally {
    Write-Preview "false" 0
}
