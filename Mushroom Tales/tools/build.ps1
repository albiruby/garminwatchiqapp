# Builds Mushroom Tales for every product in manifest.xml.
#   build.ps1                 build all devices into bin\
#   build.ps1 -Only fr165     build one or more devices
#   build.ps1 -Run            build and load one device in the simulator
#   build.ps1 -Test           build with unit tests and run them (needs exclusive simulator)
param(
    [switch]$Run,
    [switch]$Test,
    [string]$Device = "fr165",
    [string[]]$Only = @(),
    [string]$Key = "$env:USERPROFILE\.Garmin\ConnectIQ\developer_key.der"
)
# monkeyc prints type-check warnings on stderr; "Stop" would turn those into failures.
$ErrorActionPreference = "Continue"
$proj = Resolve-Path (Join-Path $PSScriptRoot "..")
$sdk = (Get-Content "$env:APPDATA\Garmin\ConnectIQ\current-sdk.cfg").Trim()
. (Join-Path $PSScriptRoot "MinimizeSdkWindow.ps1")
$bin = Join-Path $proj "bin"
New-Item -ItemType Directory -Force $bin | Out-Null
$jungle = Join-Path $proj "monkey.jungle"

function Invoke-Build($dev, $out, $extra) {
    & "$sdk\bin\monkeyc.bat" -f $jungle -d $dev -o $out -y $Key -w @extra
    if ($LASTEXITCODE -ne 0) { throw "Build failed for $dev" }
}

if ($Test) {
    $out = Join-Path $bin "MushroomTales-test.prg"
    Invoke-Build $Device $out @("--unit-test")
    if (-not (Get-Process simulator -ErrorAction SilentlyContinue)) {
        Start-Process "$sdk\bin\simulator.exe"; Start-Sleep -Seconds 8
    }
    Minimize-SdkTerminal
    & "$sdk\bin\monkeydo.bat" $out $Device /t
    Minimize-SdkTerminal
    exit $LASTEXITCODE
}

if ($Run) {
    $out = Join-Path $bin "MushroomTales-$Device.prg"
    Invoke-Build $Device $out @()
    if (-not (Get-Process simulator -ErrorAction SilentlyContinue)) {
        Start-Process "$sdk\bin\simulator.exe"; Start-Sleep -Seconds 8
    }
    Minimize-SdkTerminal
    & "$sdk\bin\monkeydo.bat" $out $Device
    exit $LASTEXITCODE
}

$devices = Select-String -Path (Join-Path $proj "manifest.xml") -Pattern 'iq:product id="([^"]+)"' -AllMatches |
    ForEach-Object { $_.Matches } | ForEach-Object { $_.Groups[1].Value }
if ($Only.Count -gt 0) { $devices = $Only }
foreach ($d in $devices) {
    Invoke-Build $d (Join-Path $bin "MushroomTales-$d.prg") @()
    Write-Host "OK $d"
}
