# Builds Mushroom Tales for one device, all manifest devices, or the store package.
#   .\tools\build.ps1 -Device fr165
#   .\tools\build.ps1 -All
#   .\tools\build.ps1 -Device fr165 -Test
#   .\tools\build.ps1 -ExportIq
param(
    [string]$Device = "fr165",
    [string]$KeyPath = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der",
    [switch]$Test,
    [switch]$ExportIq,
    [switch]$All
)

$ErrorActionPreference = "Stop"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
$monkeyc = Join-Path $sdk "bin\monkeyc.bat"
$monkeydo = Join-Path $sdk "bin\monkeydo.bat"
$jungle = Join-Path $proj "monkey.jungle"
$manifest = Join-Path $proj "manifest.xml"
$bin = Join-Path $proj "bin"
New-Item -ItemType Directory -Force -Path $bin | Out-Null

if (-not (Test-Path $KeyPath)) {
    throw "Signing key not found: $KeyPath"
}

function Invoke-MonkeyC([string[]]$arguments) {
    & $monkeyc @arguments
    if ($LASTEXITCODE -ne 0) {
        throw "monkeyc failed with exit code $LASTEXITCODE"
    }
}

if ($ExportIq) {
    $out = Join-Path $bin "MushroomTales-v1.0.0.iq"
    Write-Host "Exporting signed Connect IQ store package..."
    Invoke-MonkeyC @("-e", "-f", $jungle, "-o", $out, "-y", $KeyPath, "-r")
    $f = Get-Item $out
    "signed {0} ({1:N0} bytes)" -f $f.FullName, $f.Length
    exit 0
}

if ($Test) {
    $out = Join-Path $bin "MushroomTales-test.prg"
    Write-Host "Building unit-test PRG for $Device..."
    Invoke-MonkeyC @("-d", $Device, "-f", $jungle, "-o", $out, "-y", $KeyPath, "--unit-test")
    if (Get-Process simulator -ErrorAction SilentlyContinue) {
        Write-Host "Running 6 unit tests in the simulator..."
        & $monkeydo $out $Device /t
        exit $LASTEXITCODE
    }
    Write-Host "Test PRG built. Start the simulator, then run:"
    Write-Host "  monkeydo `"$out`" $Device /t"
    exit 0
}

if ($All) {
    $devices = Select-String -Path $manifest -Pattern 'iq:product id="([^"]+)"' -AllMatches |
        ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value }
} else {
    $devices = @($Device)
}

foreach ($d in $devices) {
    $out = Join-Path $bin "MushroomTales-$d.prg"
    Write-Host "Building $d..."
    Invoke-MonkeyC @("-d", $d, "-f", $jungle, "-o", $out, "-y", $KeyPath, "-w")
    Write-Host "OK $d"
}
