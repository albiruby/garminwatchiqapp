# Renders the MUSHROOM TALES preview set in the simulator and saves each as a PNG.
# Rewrites source/Preview.mc while running and always restores ON = false.
#   capture.ps1                 ten states on monitor 2 (760x900 window)
#   capture.ps1 -Primary        full-size capture on the primary monitor (760x900)
#   capture.ps1 -Only final-forest
#   capture.ps1 -Device fr165m
param(
    [string]$Device = "fr165",
    [string]$OutDir = "docs\screens",
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der",
    [string]$Jungle = "monkey.jungle",
    [switch]$Primary,
    [string]$Only = ""
)
$ErrorActionPreference = "Continue"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
. (Join-Path $PSScriptRoot "CapWin.ps1")
. (Join-Path $PSScriptRoot "MinimizeSdkWindow.ps1")
$out = Join-Path $proj $OutDir
New-Item -ItemType Directory -Force $out | Out-Null
$preview = Join-Path $proj "source\Preview.mc"

function Write-Preview($on, $screen) {
@"
// Screenshot mode. tools/capture.ps1 rewrites ON and SCREEN while it runs and
// always restores ON = false. No real save is touched when ON is true.
module Preview {
    const ON = $on;
    const SCREEN = $screen;   // 0 forest, 1 dex, 2 gear, 3 biomes, 4 settings,
                              // 5 quick, 6 pick, 7 card, 8 onboarding, 9 menu
}
"@ | Set-Content -Encoding ascii $preview
}

$shots = @(
    @{name="final-forest"; screen=0},
    @{name="final-dex"; screen=1},
    @{name="final-gear"; screen=2},
    @{name="final-biomes"; screen=3},
    @{name="final-settings"; screen=4},
    @{name="final-encounter-quick"; screen=5},
    @{name="final-encounter-pick"; screen=6},
    @{name="final-card"; screen=7},
    @{name="final-onboarding"; screen=8},
    @{name="final-menu"; screen=9}
)

if ($Only -ne "") {
    $shots = @($shots | Where-Object { $_.name -eq $Only })
    if ($shots.Count -eq 0) { throw "No shot named $Only" }
}

# Monitor 2 by default: 1280x720 at x=-1280, y=266. The taller window keeps the
# whole watch in the PrintWindow grab even though its lower part is off-screen.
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
if ($Primary) { $wx = 50; $wy = 20; $ww = 760; $wh = 900 }

if (-not (Get-Process simulator -ErrorAction SilentlyContinue)) {
    Start-Process "$sdk\bin\simulator.exe"
    Start-Sleep 10
    Move-SimToLeft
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
        $r = & "$sdk\bin\monkeyc.bat" -d $Device -f (Join-Path $proj $Jungle) -o $prg -y $Key -w 2>&1
        if ($LASTEXITCODE -ne 0) { throw ($r | Out-String) }
        Start-Process -WindowStyle Hidden cmd -ArgumentList "/c `"`"$sdk\bin\monkeydo.bat`" `"$prg`" $Device`""
        Start-Sleep 5
        Minimize-SdkTerminal
        Start-Sleep 10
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
